# U8 – Avvikelselista och AI-domar (elev-29)

**Fångst:** `U8.1-scenario.pcap` (74 088 byte), hämtad med `hämta-fil U8.1`
**Verktyg:** `tshark` på min labbserver, Wazuh Discover (`wazuh-archives-*`)
**Tidsreferens:** alla tider är **UTC**. Fångsten startar **2026-11-18 11:15:34 UTC**.

> **Maskering:** dokumentet ligger i ett delat repo och följer principen att inte sprida mer än analysen behöver.
> - **Kontonamn** i inloggningsloggen är maskerade (`s******`). Analysen behöver bara veta *att* ett giltigt konto användes, inte vilket.
> - **Lösenord** förekommer inte. Fångsten är krypterad (SSH) och loggen visar bara *att* lösenordet godtogs.
> - **Nonce och flaggor** är maskerade (`[MASKERAD]`). De är personliga svarsnycklar som inte ska delas.
> - **Skadlig domän och extern adress** är "defangade" (`sync[.]telemetri-app[.]net`, `185.12.64[.]1`), så att de inte blir klickbara länkar.
> - **Interna labbadresser** (`172.20.1.x`) är kvar, eftersom tidslinjen och korrelationen bygger på dem. De är inte nåbara utifrån.

## Adresser i fångsten

| Adress | Roll | Hur jag vet det |
|---|---|---|
| `172.20.1.129` | **Min server (elev-29), målet** | Tar emot skanning och SSH, kör loggklienten |
| `172.20.1.113` | **Angriparen** (intern adress) | Skannar, gissar SSH-lösenord, loggar in |
| `172.20.1.117` | Annan intern värd, mål för lateral rörelse | Min server tar SSH mot den efter intrånget |
| `172.20.1.58` | Loggserver | Tar emot (avvisar) loggklientens anslutningar |
| `185.12.64[.]1` | Serverns vanliga DNS-resolver | Alla DNS-frågor går hit, både normala och tunnelns |
| `.104`, `.116`, `.117`, `.113` | Webbklienter | Vanliga besök på port 80 i början |

## Avvikelselista

Kolumnen **Observation** är det som syns i paketen. Kolumnen **Slutsats** är min tolkning av det.

| # | Paket | Tid (UTC) | Källa → mål | Observation | Slutsats | ATT&CK |
|---|---|---|---|---|---|---|
| 1 | 5–763 (t.ex. 5, 130, 320, 519, 687, 763) | Hela fångsten, ca var 5:e s | `.129` → `.58:1514` | SYN mot samma adress och port om och om igen, avvisas med RST | **Felkonfiguration:** loggklienten skickar till 1514, men loggservern tar emot på 514/6514 | – |
| 2 | 87–533 | 11:17:19.58 – 11:17:30.93 | `.113` → `.129` | SYN mot hundratals olika portar, en gång var | **Angrepp:** portskanning | T1046 |
| 3 | 535–677 | 11:17:35.28 – 11:17:38.73 | `.113` → `.129:22` | 15 SSH-sessioner, 10 paket och ca 0,2 s var, ca 1 000–1 400 bytes | **Angrepp:** lösenordsgissning (misslyckade försök) | T1110 |
| 4 | 689 | 11:17:42.58 | `.113:53839` → `.129:22` | SSH-session på 17 s och 5 382 bytes, tydligt längre än de andra | **Angrepp:** lyckad inloggning | T1078 |
| 5 | 698 | 11:17:47.33 | `.129:51710` → `.117:22` | Min server öppnar själv SSH mot en annan intern värd | **Angrepp:** lateral rörelse | T1021 |
| 6 | 710–740 | 11:17:50.86 – 11:17:54.56 | `.129` → `185.12.64[.]1:53` | DNS-frågor av typen TXT med kodade subdomäner till `sync[.]telemetri-app[.]net`, blandat med brus. Går via serverns vanliga resolver, samma som den normala trafiken | **Angrepp:** exfiltration via DNS-tunnel (base32, sekvensnummer först) | T1048 |
| 7 | 751 | 11:18:09.92 | `.113` → `.129:80` | Angriparen ansluter till min webbserver | Oklart syfte. Noterad avvikelse, kopplad till angriparen | – |

### Korrelation mot loggen (U8.3)

| Fångst | Logg (Wazuh, `full_log`) |
|---|---|
| Paket 689, SYN 2026-11-18 **11:17:42.58 UTC** från `172.20.1.113:53839` | `2026-11-18T11:17:43.769268+00:00 elev-29 sshd[55805]: Accepted password for s****** from 172.20.1.113 port 53839 ssh2 nonce=[MASKERAD]` |

Tid, källadress och källport stämmer. Loggraden kommer 1,2 s efter SYN, eftersom sshd skriver "Accepted" först när lösenordet har godkänts.

**Följdavvikelse:** ett giltigt konto på min server (namnet maskerat) hade ett lösenord som gick att gissa med brute force. Det är en svaghet i sig: kontot bör få ett starkt lösenord eller nyckelinloggning, och lösenordsinloggning över SSH bör stängas av.

### Paket ↔ logg per steg

Sökt i Wazuh Discover, `wazuh-archives-*`, de senaste 30 dagarna.

| Steg | Paket | Loggpost | Status |
|---|---|---|---|
| Skanning (T1046) | 87–533 | Ingen. Inga brandväggs- eller anslutningsloggar finns i plattformen | **Lucka** |
| Lösenordsgissning (T1110) | 535–677 | Ingen träff på `sshd and Failed` | **Lucka** |
| Lyckad inloggning (T1078) | 689 | `2026-11-18T11:17:43.769268+00:00 … Accepted password for s****** from 172.20.1.113 port 53839` | **Korrelerad** |
| Lateral rörelse (T1021) | 698 | Ingen träff på `sshd and Accepted and 172.20.1.129` | **Lucka** |
| Exfiltration (T1048) | 710–740 | Ingen. DNS-frågor loggas inte | **Lucka** |

**Så uteslöt jag fel sökning och fel tidsfönster:** samma söksätt (`sshd and Accepted`) och samma tidsfönster gav träff på den lyckade inloggningen (port 53839). Sökningen och fönstret fungerar alltså, och de uteblivna träffarna är verkliga luckor.

**Kontroll i båda indexen:** jag sökte också på `172.20.1.113` i `wazuh-alerts-*`. Det gav bara lyckade inloggningar: den rätta (port 53839), två lockbeten från samma adress med andra portar och tider, och en post från en annan elevs ström. Inga larm för misslyckade inloggningar finns från scenariot. De brute force-larm som finns i plattformen kommer från vecka 6-testerna.

### Lucklista

| Lucka | Källa som hade behövts | Varför den saknades |
|---|---|---|
| Skanning syns inte i loggen | Brandväggslogg (t.ex. loggade avvisade anslutningar) från min server | Brandväggen loggar inte avvisade paket, eller loggarna skickas inte till loggservern |
| Misslyckade SSH-inloggningar syns inte | sshd/authpriv-loggen (`Failed password`) från min server | Endast lyckade inloggningar finns i strömmen. De misslyckade har inte vidarebefordrats |
| Lateral SSH syns inte | sshd/authpriv-loggen från **172.20.1.117** | Den värden skickar inte sina loggar till loggservern |
| DNS-tunneln syns inte | DNS-frågelogg från resolvern, eller loggning av utgående DNS | DNS-frågor loggas inte någonstans i plattformen |
| *(bidrar till luckorna)* | Loggklientens transport till loggservern | Loggklienten på min server skickar till fel port (1514 i stället för 514/6514) och avvisas, se rad 1 |

### Angreppsstegen i ordning (U8.2)

`T1046, T1110, T1078, T1021, T1048`. Ordningen kommer från paketnumren (87 → 535 → 689 → 698 → 710), inte från en modell.

### Hur tiderna lästes av

Alla tider är avlästa direkt ur fångsten med:

```
tshark -r ~/U8.1-scenario.pcap -t ud -Y "frame.number in {87 533 535 677 689 698 710 740 751}"
```

`-t ud` visar tiden i UTC med datum. Varje steg anges med första och sista paketets tid.

### Vad som skiljer tunneln från normal DNS

Alla DNS-frågor i fångsten går till samma resolver (`185.12.64[.]1`), så **mottagaren** avslöjar inte tunneln. Det som skiljer är:

| | Normal DNS (paket 1, 3, 712, 718) | Tunneln (paket 710–740) |
|---|---|---|
| Frågetyp | A (typ 1), en IP-adress | TXT (typ 16), text som kan bära data |
| Namn | Kända namn under `sec.chas-lab.dev` | Slumpliknande labels under en okänd domän |
| Mängd | Enstaka frågor | 14 frågor på under 4 sekunder |

Kontrollerat med:

```
tshark -r ~/U8.1-scenario.pcap -Y "dns.flags.response==0" -T fields -e frame.number -e ip.dst -e dns.qry.type -e dns.qry.name
```

## AI-domar

Jag använde Claude (AI) som stöd. Här bedömer jag förslagen med samma domar som i Ö7. **Stämmer** = fångsten eller loggen bekräftar. **Fel** = fångsten säger emot. **Ogrundat** = fångsten säger inget avgörande.

| # | AI:ns förslag | Dom | Varför |
|---|---|---|---|
| 1 | Flaggan finns i DNS-frågorna till `sync[.]telemetri-app[.]net`. Ta bort sekvenssiffran, gör om till versaler och avkoda med `base32 -d` | **Stämmer** | Fyra labels gav riktiga ord, och flaggan (`[MASKERAD]`) godkändes. Brus-labels gav skräptecken |
| 2 | 1514-trafiken från `.129` till `.58` är "normal Wazuh-trafik" | **Fel** | Upprepade SYN mot samma port som avvisas med RST är en trasig klient, inte normal trafik. Rättades i U8.4 |
| 3 | Orsaken till 1514-felet är troligen fel nyckel eller registrering i Wazuh | **Fel** | Kontrollen visade fel port: loggservern tar emot på 514/6514, inte 1514 |
| 4 | Den lyckade SSH-sessionen syns på att den har fler paket | **Fel** | Alla SSH-sessioner hade exakt 10 paket. Den lyckade syntes på bytes (5 382) och längd (17 s) |
| 5 | Paket 689 är den lyckade inloggningen (T1078) | **Stämmer** | Bekräftat av längd och bytes i `-z conv,tcp` och av loggraden i Wazuh med samma tid, källa och port |
| 6 | Ordningen är T1046 → T1110 → T1078 → T1021 → T1048 | **Stämmer** | Läst ur paketnumren 87 → 535 → 689 → 698 → 710. Godkänd av `kontrollera U8.2` ("Rätt ordning och rätt tekniker") |
| 7 | Använd fältet `frame.time_utc` för att få UTC-tid | **Fel** (för min miljö) | Min tshark-version saknar fältet. `-t ud` fungerade i stället |
| 8 | DNS-tunneln går direkt till en extern server, vilket tyder på en felkonfiguration där utgående DNS är öppen | **Fel** | All DNS, även den normala, går till samma resolver. Tunneln syns på frågetyp (TXT) och namnmönster, inte på mottagaren |

**Lärdom:** AI:ns förslag var användbara som startpunkt, men fyra av åtta var fel och upptäcktes först när jag kontrollerade dem mot paketen eller kontrollkommandot. Varje förslag behöver bevis i fångsten eller loggen innan det skrivs in som en slutsats.

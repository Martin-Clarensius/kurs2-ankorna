# U8 Workshop 2 – Tidslinje, luckor och ändringsförslag

**Underlag:** elev-29:s scenariofångst (`U8.1-scenario.pcap`) och Wazuh Discover (`wazuh-archives-*`)
**Utkast av:** elev-29 – teamet kompletterar med sina fångster och vecka 6-detektioner
**Maskering:** kontonamn, nonce och flaggor är maskerade. Skadlig domän är defangad (`sync[.]telemetri-app[.]net`).

> **Tidsreferens: alla tider är UTC (2026-11-18).**
> Paketfångstens tider är avlästa med `tshark -t ud`. Loggradernas tid är tiden i själva loggraden (`full_log`, RFC 5424-format med `+00:00`), **inte** Wazuhs `@timestamp`, som visar när posten togs emot.

---

## 1. Berättelsen – stegen numrerade

| Nr | Ungefärlig tid (UTC) | Steg | ATT&CK | Paket | Loggpost |
|---|---|---|---|---|---|
| 1 | 11:17:19 – 11:17:31 | Angriparen `172.20.1.113` skannar min server | T1046 | 87–533 | Lucka |
| 2 | 11:17:35 – 11:17:39 | Angriparen gissar SSH-lösenord | T1110 | 535–677 | Lucka |
| 3 | 11:17:42 | Angriparen loggar in med ett giltigt konto | T1078 | 689 | 11:17:43 `Accepted password for s****** from 172.20.1.113 port 53839` |
| 4 | 11:17:47 | Min server tar SSH vidare till `172.20.1.117` | T1021 | 698 | Lucka |
| 5 | 11:17:51 – 11:17:55 | Data smugglas ut via DNS-tunnel | T1048 | 710–740 | Lucka |

Hela kedjan tar **ca 35 sekunder**, från första skanningspaket till sista tunnelfråga.

**Felkonfiguration under hela fångsten (inte ett angreppssteg):** loggklienten på min server försöker var femte sekund nå loggservern `172.20.1.58` på port 1514 och avvisas med RST. Loggservern tar emot på 514/6514.

---

## 2. Larmade våra detektioner från vecka 6?

*[Teamet fyller i: regelnamn/id från vecka 6.]* Sök i `wazuh-alerts-*` med samma tidsfönster.

| Steg | Vår regel från vecka 6 | Larmade? | När? | Kommentar |
|---|---|---|---|---|
| 2 Lösenordsgissning | *[fyll i: vår brute force-regel]* | **Nej** | – | Kunde inte larma: inga `Failed password`-poster finns i strömmen. Sökning på `172.20.1.113` i `wazuh-alerts-*` gav bara lyckade inloggningar. Brute force-larm i plattformen kommer från vecka 6-testerna (andra adresser och tider) |
| 3 Lyckad inloggning | Wazuhs standardregel för lyckad SSH-inloggning *[fyll i rule.id]* | **Ja** | 2026-11-26 08:14:55 UTC (`@timestamp`) | Larmet kom när posten matades in med `kontrollera U8.3`, inte 11:17 den 18/11. Samma larm gick även för lockbetena (andra portar och tider), så larmet ensamt pekar inte ut rätt inloggning |
| 1, 4, 5 | – | Nej | | Ingen loggkälla finns, så ingen regel kan larma |

---

## 3. Tidslinjen

Varje rad är **antingen** en observation (**O**) **eller** en slutsats (**S**). Slutsatserna är märkta och pekar på de observationer de bygger på.

| Rad | Tid (UTC) | Typ | Innehåll | Underlag ("varför tror du det?") |
|---|---|---|---|---|
| T1 | 11:15:34 → | O | Fångsten startar. `172.20.1.129` skickar SYN till `172.20.1.58:1514` ca var 5:e s och får RST, genom hela fångsten | Paket 5, 7, 9 … 763 (SYN-lista i tshark) |
| T2 | – | **S** | Loggklienten på min server är felkonfigurerad (fel port) | T1: en port om och om igen i jämn takt, RST varje gång. Bekräftat av `kontrollera U8.4` |
| T3 | 11:17:19.58 – 11:17:30.93 | O | `172.20.1.113` skickar SYN mot hundratals olika portar på `172.20.1.129`, en gång var | Paket 87–533 |
| T4 | – | **S** | Portskanning (T1046) | T3: en källa, många portar, kort tid |
| T5 | 11:17:35.28 – 11:17:38.73 | O | 15 SSH-sessioner från `172.20.1.113` till port 22, ca 0,2 s och 1 000–1 400 bytes var | Paket 535–677, `tshark -z conv,tcp` |
| T6 | – | **S** | Lösenordsgissning (T1110), misslyckade försök | T5: många korta sessioner från samma källa |
| T7 | 11:17:42.58 | O | SSH-session `172.20.1.113:53839` → `172.20.1.129:22`, 17 s och 5 382 bytes | Paket 689, `tshark -z conv,tcp` |
| T8 | 11:17:43.77 | O | Loggrad på elev-29: `Accepted password for s****** from 172.20.1.113 port 53839` | Wazuh Discover, `full_log` |
| T9 | – | **S** | Lyckad inloggning med giltigt konto (T1078) | T7 + T8: samma källa, samma port, 1,2 s isär |
| T10 | 11:17:47.33 | O | `172.20.1.129:51710` öppnar SSH mot `172.20.1.117:22` | Paket 698 |
| T11 | – | **S** | Lateral rörelse från min server (T1021) | T10: min server startar själv SSH mot en annan intern värd, 5 s efter T9 |
| T12 | 11:17:50.86 – 11:17:54.56 | O | 14 DNS-frågor av typ TXT till slumpliknande subdomäner under `sync[.]telemetri-app[.]net`, via serverns vanliga resolver | Paket 710–740 |
| T13 | – | **S** | Exfiltration via DNS-tunnel (T1048). Fyra labels avkodas (base32) till flaggans ord | T12 + avkodning. Bekräftat av inlämnad flagga U8.1 |
| T14 | 11:18:09.92 | O | `172.20.1.113` ansluter till `172.20.1.129:80` | Paket 751 |
| T15 | – | O | Inga loggposter eller larm hittades för T3, T5, T10 och T12 | `wazuh-archives-*`: `sshd and Failed`, `sshd and Accepted and 172.20.1.129`. `wazuh-alerts-*`: `172.20.1.113` gav bara Accepted-poster. Söksätt och tidsfönster gav träff på T8, så sökningen fungerar |
| T16 | – | **S** | T3, T5, T10 och T12 är **luckor** i loggningen, inte uteblivna händelser | T15 + paketen visar att händelserna inträffade |

---

## 4. Luckor

| Lucka | Tidslinje | Källa som hade behövts | Varför den saknades |
|---|---|---|---|
| L1 Skanning | T3 | Brandväggslogg för avvisade anslutningar på min server | Avvisade paket loggas inte eller skickas inte vidare |
| L2 Misslyckade inloggningar | T5 | sshd/authpriv (`Failed password`) från min server | Bara lyckade inloggningar finns i strömmen |
| L3 Lateral SSH | T10 | sshd/authpriv från `172.20.1.117` | Den värden skickar inte sina loggar till loggservern |
| L4 DNS-tunnel | T12 | DNS-frågelogg (resolver eller nätverkssensor) | DNS-frågor loggas inte någonstans |
| L5 Transport | T1–T2 | Fungerande loggtransport från min server | Loggklienten skickar till fel port och avvisas |

---

## 5. Ändringsförslag – ett per lucka

| Förslag | Typ | Lucka | Tidslinje | Konkret ändring | Vad det hade gett |
|---|---|---|---|---|---|
| Ä1 | **Transport** | L5 | T1, T2 (och indirekt T5) | Ändra loggklientens mål från `172.20.1.58:1514` till `:6514` (syslog över TLS), eller `:514` om TLS inte är uppsatt. Lägg ett larm på "ingen logg från värd X på 10 min" | Loggarna når fram. Ett tyst eller avvisat flöde upptäcks direkt i stället för att ge luckor |
| Ä2 | **Ny källa + regel** | L2 | T5, T6 | Vidarebefordra hela authpriv/sshd-loggen (även `Failed password`) från alla elevservrar. Regel: ≥ 5 misslyckade SSH-inloggningar från samma `srcip` inom 60 s → larm nivå 10 | Loggposter för T5 och ett brute force-larm ca 11:17:37, fem sekunder **före** den lyckade inloggningen i T7 |
| Ä3 | **Regel (korrelation)** | L2 | T5 → T7 | Regel som höjer nivån när en lyckad inloggning (5715) kommer från en `srcip` som just haft misslyckade försök | T9 hade blivit ett högprioriterat larm i stället för en nivå 3-händelse |
| Ä4 | **Ny källa + regel** | L3 | T10, T11 | Vidarebefordra sshd-loggen även från `172.20.1.117` och övriga servrar. Regel: inkommande SSH mellan interna servrar som **inte** kommer från jump → larm | Loggpost och larm för T10 |
| Ä5 | **Segmentering** (alternativ till Ä4) | L3 | T10 | Brandväggsregel i zonmodellen: SSH till servrar tillåts bara från jump. Logga avvisade försök | T10 hade blockerats och gett en loggpost |
| Ä6 | **Ny källa / mätpunkt + regel** | L4 | T12, T13 | Aktivera frågeloggning på resolvern, eller en nätverkssensor (t.ex. Zeek/Suricata) på segmentet som loggar DNS. Regel: > 10 unika subdomäner till samma domän per minut, eller TXT-frågor från servrar → larm | Loggposter och larm för T12 medan exfiltrationen pågick |
| Ä7 | **Ny källa + regel** | L1 | T3, T4 | Logga avvisade inkommande SYN i serverns brandvägg (med hastighetsbegränsning) och skicka vidare. Regel: > 20 olika destinationsportar från samma källa inom 10 s → larm | Skanningslarm ca 11:17:20, det tidigaste möjliga varningstecknet |

**Utöver loggningen (härdning):** stäng av lösenordsinloggning över SSH (`PasswordAuthentication no`) och använd nycklar. Då hade T5–T9 inte kunnat lyckas alls.

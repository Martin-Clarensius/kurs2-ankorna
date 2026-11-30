# Vecka 8 – Avvikelselista (tilldelad fångst)

Källa: `scenario.csv`, Wireshark-export av den tilldelade fångsten. Den har 754 ramar, 2026-11-18 11:10:17.177–11:12:59.665 UTC (från `frame.time_epoch`). Ramnumren är obrutna 1–754.
CSV:en innehåller inte ramlängd eller TXT-svarens innehåll. Payloadstorleken per session är räknad från TCP-sekvens- och kvittensnumren (`Seq`/`Ack`) i Info-kolumnen. Inga byte saknas i någon session.

Värdar (maskade): angripare `.117`, mål `.133`. Övriga är `resolver` (DNS), `värd-1514` (TCP 1514) och `webbklient-1…4` (HTTP mot `.133:80`).

Domskala:
- **Bevisat**: paketen visar själva händelsen.
- **Indikation**: paketen stämmer med händelsen men utesluter inte annan förklaring.
- **Motsägs**: paketen talar emot påståendet.
- **Ej belagt**: påståendet saknar belägg.

## Avvikelser

| # | Ursprunglig hypotes | Tid (UTC) | Vad paketen visar | Dom |
|---|---|---|---|---|
| A1 | T1046 Network Service Discovery | 11:11:59.205–11:12:10.097 | 220 SYN från `.117`, fast källport 44000, mot 220 unika portar (22–1016) i slumpad ordning, ramar 85–531. `.133` svarar med SYN/ACK från 80 (ram 118) och 22 (ram 215) och med RST/ACK från övriga 218. `.117` skickar RST direkt efter varje SYN/ACK (ram 119, 216), alltså en halvöppen SYN-skanning. | **Bevisat** |
| A2 | T1110 Brute Force | 11:12:14.051–11:12:17.667 | 15 korta TCP-sessioner `.117 → .133:22` (ramar 533–684, 10 ramar och ca 0,2 s var), med en ny session var ~0,24 s. Varje session har ett datasegment åt varje håll: 221–510 B klient→server och 175–315 B server→klient. Det är mer än en versionsbanner. Sedan stänger klienten med FIN. Innehållet syns inte, eftersom SSH är krypterat. | **Indikation.** Mönstret stämmer med automatiserade inloggningsförsök som misslyckas, och direkt efter kommer en lyckad inloggning från samma källa (A3). `Failed password`-rader skulle göra det bevisat. Den lokala sshd-loggen på elev-33 för 2026-11-18 har inga poster mellan 10:21 och 12:25, så scenariots händelser finns bara i Wazuh-underlaget. |
| A3 | T1078 Valid Accounts | 11:12:19.901–11:12:39.530 (nät), 11:12:21.442 (logg) | **Nät:** session sport 58270 (ramar 687–734) bär 2 221 B klient→server (ram 690) och 2 621 B server→klient (ram 692), 4–10 gånger mer än någon av de 15. Efter ram 693 skickas ingen mer data i 19,5 s, sedan FIN från klienten. **Logg (Wazuh):** `2026-11-18T11:12:21.442295+00:00 elev-33 sshd[24632]: Accepted password for student from x.x.x.117 port 58270 ssh2 nonce=<maskad>`. | **Bevisat.** Loggraden och fångsten pekar ut samma TCP-session genom källporten 58270. Lösenordet godtogs. |
| A4 | T1048.003 Exfiltration Over Unencrypted Non-C2 Protocol (DNS) | 11:12:30.684–11:12:35.038 | 14 TXT-frågor från **`.133`** till `resolver` mot `<etikett>.sync.telemetri-app.net` (ramar 698–731), alla besvarade. Domänen förekommer inte före 11:12:30. Etiketterna är base32-kodade, och avkodade blir de fyra specifika ord (inlämnade i CTF U8.1, återges inte här). | **Bevisat.** Avkodad data lämnar `.133` i frågenamnen mot en extern domän. |
| A5 | (ny) Felkonfiguration, ej del av intrånget | 11:10:19.664–11:12:59.665 | `.133` försöker ansluta till `värd-1514:1514` var 5:e sekund under hela fångsten (33 försök) och får RST varje gång. Mönstret pågår redan före A1 och har ingen koppling till `.117`. | **Bevisat** att anslutningen nekas. Bedömning: en tjänst på `.133` anropar en port som inte längre används [namnge tjänsten]. Wazuh tar emot loggar från `.133` (se A3), så loggleveransen påverkas inte. |

**Not om A3, tidsavvikelse.** Enligt fångsten skickas den sista datan i 58270 klockan 11:12:20.026 (ram 692). Enligt sshd godtas lösenordet först 11:12:21.442, alltså 1,4 s senare. Inloggningen kan inte ske efter att all data är skickad. Fångstpunktens klocka och klockan på elev-33 går därför isär med minst ~1,4 s. Korrelationen bygger på källporten, inte på tiden.

**Not om A4.** DNS-frågorna skickas från `.133` själv mellan 11:12:30 och 11:12:35, medan den inloggade sessionen 58270 fortfarande är öppen (den stängs 11:12:39). Ingen ny SSH-data skickas under den tiden. Det som orsakade frågorna måste alltså ha skickats med i de första 2 221 byten, till exempel ett kommando i inloggningsanropet, eller redan köras på `.133`. Kopplingen mellan inloggningen och DNS-frågorna är en stark tidskorrelation men bevisas först av en processpost (auditd `EXECVE`) under sshd[24632].

**Baslinje (ej avvikelse).** Webbklient-1…4 gör 5 `GET` mot `.133:80`, alla med `200 OK` (ram 16, 34, 58, 78, 744). A-frågorna i ram 1–4 och 708–711 gäller samma två domäner i början och mitt i fångsten.

## Korrelationstabell

| Steg | Nätverksbevis | Loggbevis | Tidsstämpel (UTC) | Lucka |
|---|---|---|---|---|
| 1 Portskanning | ram 85–531: 220 SYN, SYN/ACK 80 och 22, RST från `.117` | [nft-logg om den finns] | 11:11:59.205–11:12:10.097 | L1: nekade SYN loggas inte, så skanningen syns bara i fångsten. |
| 2 Inloggningsförsök SSH | ram 533–684, 15 sessioner med 175–510 B åt varje håll och ca 0,2 s var | – (inga `Failed`-rader i underlaget) | 11:12:14.051–11:12:17.667 | L2: 15 anslutningar på 3,6 s släpps igenom utan takt-gräns. |
| 3 Lyckad inloggning | ram 687–734, sport 58270, 2 221 / 2 621 B | Wazuh: `Accepted password for student from x.x.x.117 port 58270`, sshd[24632] | nät 11:12:19.901, logg 11:12:21.442 | L3: lösenordsinloggning är tillåten (v7 K1). L6: klockorna i fångstpunkten och på elev-33 skiljer sig med ≥1,4 s. |
| 4 DNS-exfiltrering | ram 698–731, 14 frågor och 14 svar; base32 i etiketterna ger fyra ord (CTF U8.1) | [auditd/Wazuh: process på `.133`, om det finns] | 11:12:30.684–11:12:35.038 | L4: DNS ut mot godtyckliga domäner är tillåtet, och ingen process är kopplad till frågorna. |
| 5 Felkonfiguration | 33 SYN → RST mot `värd-1514:1514` | – | hela fångsten, var 5:e s | L5: en tjänst anropar en port som inte längre används. Det skapar brus i fångsten och kan dölja riktiga anslutningsfel. |

## Tidslinje (utkast)

| Tid (UTC) | Händelse | Ram | Dom |
|---|---|---|---|
| 11:10:17.177 | Fångsten börjar. `.133` gör A-uppslag (baslinje) | 1–4 | – |
| 11:10:19.664 | Första nekade anslutning till `värd-1514:1514` (felkonfiguration), upprepas var 5:e s | 5 → | Bevisat |
| 11:10:37–11:11:55 | 4 vanliga HTTP-förfrågningar mot `.133:80` | 16–80 | Baslinje |
| 11:11:59.205 | SYN-skanning från `.117` börjar | 85 | Bevisat |
| 11:11:59.8 | `.133:80` svarar SYN/ACK, `.117` skickar RST | 118–119 | Bevisat |
| 11:12:02.3 | `.133:22` svarar SYN/ACK, `.117` skickar RST | 215–216 | Bevisat |
| 11:12:10.097 | Sista skannings-SYN | 531 | Bevisat |
| 11:12:14.051 | Första av 15 korta SSH-sessioner (troliga inloggningsförsök) | 533 | Indikation |
| 11:12:17.667 | Sista korta sessionen stängs | 684 | Indikation |
| 11:12:19.901 | Session 58270 öppnas, 2 221 / 2 621 B utbyts fram till 11:12:20.026 | 687–693 | Bevisat |
| 11:12:21.442 | `Accepted password for student from x.x.x.117 port 58270` (elev-33:s klocka, se tidsavvikelse) | Wazuh | Bevisat |
| 11:12:30.684 | `.133` börjar exfiltrera base32-kodad data i TXT-frågor mot `*.sync.telemetri-app.net` | 698 | Bevisat |
| 11:12:35.038 | Fjortonde och sista TXT-frågan | 730–731 | Bevisat |
| 11:12:39.488 | `.117` stänger 58270, utan ny data efter 11:12:20 | 732–734 | Bevisat |
| 11:12:51.107 | Vanlig HTTP-förfrågan mot `.133:80` | 744 | Baslinje |
| 11:12:59.665 | Fångsten slutar | 754 | – |

## Ändringsförslag per lucka

| Lucka | Ändringsförslag | Hur det verifieras |
|---|---|---|
| L1 | Logga nekade nya anslutningar i nft med begränsad takt (`limit rate 10/second log prefix "nft-drop "`). Begränsa :22 till admin-källor, så att en skanning bara hittar :80. | En `nmap -sS` från testvärd ger loggrader centralt och visar bara 80 öppen. |
| L2 | Begränsa takten för nya anslutningar till :22 i nft, per källa (t.ex. högst 5 nya per minut). | 15 snabba `nc .133 22` från testvärd: de sista nekas. |
| L3 | Sätt `PasswordAuthentication no`, alltså bara nycklar (v7 K1), och `LoginGraceTime 10`. Lägg en Wazuh-regel som larmar på `Accepted` från en källa som skannat inom 10 min. | `sshd -T` visar `passwordauthentication no`, och `ssh -o PubkeyAuthentication=no` nekas. |
| L4 | Släpp ut DNS bara via den egna resolvern (nft egress, v7 K4) och slå på resolverns frågelogg. Lägg en auditd-regel på `connect` till port 53 från andra processer än resolvern. Larma på TXT-frågor mot domäner som inte setts förut. | `dig @8.8.8.8` från `.133` nekas, `dig TXT test.example` syns i frågeloggen, och auditd visar processen. |
| L5 | Peka om eller stäng av tjänsten som anropar port 1514 [tjänstnamn]. | Inga SYN mot `värd-1514:1514` i en ny fångst på 1 min. |
| L6 | Synka fångstpunkten och elev-33 mot samma NTP-källa (jfr v7 K4) och ange klockskillnaden i rapporten. | `chronyc tracking` på båda visar en skillnad under 100 ms. |

## Kvar att belägga

- Vilken process på `.133` som skickade TXT-frågorna, auditd under sshd[24632] (A4).
- Gärna `Failed password`-rader för de 15 sessionerna, för att höja A2 till bevisat.
- Namnet på tjänsten som anropar port 1514 (A5).

## Metod

Analysen gjordes med egna Python-skript mot CSV:en. De läser fält och räknar, och skriver bara ut ramnummer, tider, portar, flaggor och maskade adresser. DNS-etiketternas innehåll skrevs inte ut. Base32-avkodningen gjordes separat.

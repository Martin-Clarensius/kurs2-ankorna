# Testprotokoll – brandväggsregler, Team Ankorna

**Projekt:** Nätverksdesign i egna labbmiljöer
**Regelunderlag:** Flödestabell vecka 4 (Förslag), zontabell vecka 2, säkerhetszoner vecka 3, `zon.nft` i `brandvägg/cfg/`
**Testskript:** Bash-skriptet med TCP-test och timeout 3 s (ej sparat i repot)
**Testdatum:** ____-__-__
**Testare:** ______________________
**Testad värd (källa för skriptet):** ______________________

## Tolkning av resultat

| Förväntat | Betyder |
|---|---|
| `oppen` | Anslutningen lyckas. Mottagaren har en tjänst som svarar på porten. |
| `tyst` | Ingen respons inom 3 s. Det är det förväntade utfallet för nekade flöden (DROP). |
| `avvisad` | Snabbt nej (RST eller ICMP). Gäller tillåtna portar utan lyssnande tjänst, eller REJECT. |

Ett tillåtet flöde som blir `avvisad` är en avvikelse om tjänsten ska svara. Ett nekat flöde som blir `oppen` är alltid en avvikelse.

## Förutsättningar och begränsningar

- Skriptet använder inte kolumnen `kalla`. Testet körs från den värd där skriptet startas. Inkommande tester körs från internet eller jump. Interna tester körs från respektive zons värd.
- Skriptet testar bara TCP. UDP-flöden (DNS, NTP, DHCP) är inte testade.
- Tester som förväntar `oppen` kräver att en lyssnare är aktiv på målporten när körningen görs. Lyssnarna måste därför startas precis före körningen. Dokumentera när de startades och stoppades.
- Tester som förväntar `tyst` mot en värd som inte kör något ger `tyst` oavsett regler. De är giltiga först när målvärden är igång.
- Subnätet för applikationszonen (`10.40.2.32/27`) är inte populerat. Testerna som kräver en värd där är därför inte genomförda. Se avsnittet "Ej genomförda tester".

## Del 1 – Flödestest (`testfall_floden.csv`)

| ID | Källa | Mål | Port/proto | Riktning | Förväntat | Faktiskt | ms | Resultat | Kommentar |
|---|---|---|---|---|---|---|---|---|---|
| F1-in-ok | Internet | 10.40.2.10 (webb) | 443/tcp | In | oppen | | | | |
| F1-in-nek | Internet | 10.40.2.10 (webb) | 3389/tcp | In | tyst | | | | |
| F5-in-ok | Jump | 10.40.2.99 (mgmt) | 22/tcp | In | oppen | | | | |
| F5-int-nek | Webb | 10.40.2.99 (mgmt) | 22/tcp | In | tyst | | | | |
| F6-int-ok | Mgmt | 10.40.2.10 (webb) | 22/tcp | Ut | oppen | | | | |
| F6-int-nek | Mgmt | 10.40.2.10 (webb) | 3389/tcp | Ut | tyst | | | | |
| F7-in-ok-kontroll | Internet | 10.40.2.10 (webb) | 443/tcp | In | oppen | | | | Kontroll: visar att testaren når öppet mål |
| F7-in-nek | Internet | 10.40.2.66 (db) | 5432/tcp | In | tyst | | | | |
| F8-in-ok-kontroll | Internet | 10.40.2.10 (webb) | 443/tcp | In | oppen | | | | Kontroll |
| F8-in-nek | Internet | 10.40.2.99 (mgmt) | 22/tcp | In | tyst | | | | |
| F9-int-nek | Webb | 10.40.2.66 (db) | 5432/tcp | Ut | tyst | | | | Tillåtet kontrollfall ej testbart, se nedan |
| F10-in-nek | Internet | 10.40.2.10 (webb) | 8080/tcp | In | tyst | | | | |
| F10-int-ok-kontroll | Mgmt | 10.40.2.10 (webb) | 22/tcp | Ut | oppen | | | | Kontroll |
| F10-int-nek | Övrig källa | 10.40.2.10 (webb) | 8080/tcp | Ut | tyst | | | | Körs från värd utanför zonerna |

## Del 2 – Zontest (`testfall.csv`, drift- och grundregler)

| ID | Källa | Mål | Port/proto | Riktning | Förväntat | Faktiskt | ms | Resultat | Kommentar |
|---|---|---|---|---|---|---|---|---|---|
| D1/F5a | Mgmt | 172.20.1.2 (jump) | 22/tcp | Ut | tyst | tyst | 3011 | OK |  |
| D3a | Mgmt | 185.12.64.1 | 53/tcp | Ut | oppen | oppen | 9 | OK | DNS, TCP |
| D3b | Mgmt | 185.12.64.2 | 53/tcp | Ut | oppen | oppen | 11 | OK | DNS, TCP |
| D3c | Mgmt | 8.8.8.8 | 53/tcp | Ut | tyst | tyst | 3008 | OK | Ej godkänd resolver |
| D7a | Mgmt | 146.75.122.132 (Rocky) | 443/tcp | Ut | oppen | ej körd | – | Ej testad | Målet ändrat till Rocky, ej körd i körning 1 |
| D7c | Mgmt | example.com | 443/tcp | Ut | tyst | tyst | 3009 | OK | Körd i körning 1 som gammalt D7a mot example.com |
| D7b | Mgmt | example.com | 80/tcp | Ut | tyst | tyst | 3007 | OK |  |
| F6a | Mgmt | 10.40.2.10 (webb) | 22/tcp | Ut | oppen | tyst | 3009 | Ej OK | Avvikelse, se nedan |
| F6c | Mgmt | 10.40.2.66 (db) | 22/tcp | Ut | oppen | oppen | 14 | OK |  |
| F6d | Mgmt | 10.40.2.82 (logg) | 22/tcp | Ut | oppen | oppen | 11 | OK |  |
| F10a | Mgmt | 10.40.2.10 (webb) | 80/tcp | Ut | tyst | tyst | 3007 | OK |  |
| F10b | Mgmt | 10.40.2.10 (webb) | 443/tcp | Ut | tyst | tyst | 3008 | OK |  |
| F10d | Mgmt | 10.40.2.66 (db) | 5432/tcp | Ut | tyst | tyst | 3005 | OK |  |
| F10e | Mgmt | 10.40.2.66 (db) | 3306/tcp | Ut | tyst | tyst | 3008 | OK |  |
| F10f | Mgmt | 10.40.2.82 (logg) | 80/tcp | Ut | tyst | tyst | 3009 | OK |  |
| F10g | Mgmt | 10.40.2.82 (logg) | 3389/tcp | Ut | tyst | tyst | 3007 | OK |  |
| F10h | Mgmt | 10.40.2.98 | 22/tcp | Ut | tyst | tyst | 3008 | OK | Ej tilldelad adress, verifiera |
| F10i | Mgmt | example.com | 22/tcp | Ut | tyst | tyst | 3005 | OK |  |
| F10j | Mgmt | example.com | 25/tcp | Ut | tyst | tyst | 3009 | OK |  |

## Ej genomförda tester

| Område | Orsak |
|---|---|
| F2 Webb → Applikation (TCP 80) | Applikationsvärd saknas på `10.40.2.34`. |
| F3 Applikation → Databas (TCP 5432) | Källan måste vara en applikationsvärd, som saknas. |
| F9 tillåtet kontrollfall (Webb → Applikation 80) | Applikationsvärd saknas. |
| F4 Godkända servrar → Logg (TCP 514) | Borttagen. Loggtrafiken är säkrad med TLS. |
| Loggning över TLS (TCP 6514 → `172.20.1.58`) | Beslutat mål: `172.20.1.58`. Ej testad i denna version och saknas i flödestabellen. |
| UDP-flöden (DNS, NTP, DHCP) | Skriptet testar bara TCP. |

## Sammanfattning

- Antal testfall: 33 (14 flödestest + 19 zontest)
- Körda i körning 1: 18 av 19 zontest. Flödestesten (14 st) är inte körda.
- Godkända: 17 av 18 körda
- Avvikelser: 1 (F6a)
- Ej genomförda: 15 (14 flödestest + D7a)

## Avvikelser och åtgärd

| ID | Förväntat | Faktiskt | Orsak / beslut |
|---|---|---|---|
| F6a | oppen | tyst | Mgmt (10.40.2.99) → webb (10.40.2.10) TCP 22 ger inget svar. Flödestabellen (F6) tillåter detta, och `zon.nft` tillåter det i ut-kedjan. Men `in`-kedjan på målet släpper bara in SSH från jump (172.20.1.2) och CTF (172.20.1.10), vilket är avsiktligt för labbmiljön. Flödestabellen och målens regler stämmer alltså inte överens för F6. Teamet måste bestämma vilken regel som gäller, och F6c/F6d visar att värdarna inte alla är konfigurerade likadant. | Öppen |

## Körning 1 (2026-11-30) mot tidigare testfil

Körningen gjordes mot testfilen innan uppdateringen. Raderna nedan är inte med i den aktuella testfilen.

| ID | Förväntat (gammal fil) | Faktiskt | Resultat | Kommentar |
|---|---|---|---|---|
| D5/F4a | oppen | tyst (3011 ms) | Avvikelse mot gammal förväntning | F4 borttagen, loggtrafik säkrad med TLS |
| F4b | tyst | tyst (3006 ms) | OK | Borttagen |
| F4c | tyst | tyst (3008 ms) | OK | Borttagen |
| F4d | tyst | tyst (3005 ms) | OK | Borttagen |
| F6b | oppen | tyst (3009 ms) | Avvikelse mot gammal förväntning | Applikationsvärd saknas på 10.40.2.34 |
| F10c | tyst | tyst (3006 ms) | OK | Borttagen |
| D7a (gammal, example.com) | oppen | tyst (3009 ms) | Fel förväntning i gammal fil | Rätt utfall enligt `zon.nft`, ersatt av D7a/D7c |
| D7a (körning 2, example.com) | oppen | tyst (3008 ms) | Samma som körning 1 | Gammal fil, rätt utfall för example.com |

## Körning 2 (2026-11-30, 09:34)

Körningen gjordes mot `testfall.csv` (gammal version, med F4, F6b, F10c och D7a mot example.com). Resultatet är identiskt med körning 1. `testfall_floden.csv` är inte körd ännu.

## Körning 3 (2026-11-30, 10:15) – testfall_regelverk.csv

Körningen gjordes mot `testfall_regelverk.csv` (19 testfall, enligt flödestabell vecka 4 och `zon.nft`). Resultat: 12 OK, 7 ej OK.

| ID | Förväntat | Faktiskt | ms | Resultat | Kommentar |
|---|---|---|---|---|---|
| F1-in-ok | oppen | tyst | 3007 | Ej OK | Internet → webb 443. `zon.nft` saknar regel för 443 från internet på målet. Verifiera. |
| F1-in-nek | tyst | tyst | 3009 | OK | |
| F5-in-ok | oppen | oppen | 10 | OK | |
| F5-int-nek | tyst | oppen | 10 | Ej OK | Kördes från en tillåten källa (troligen jump), inte från webbzonen. Testfelet, kör från webbvärden. |
| D2-in-ok | oppen | oppen | 14 | OK | |
| F6-int-ok | oppen | tyst | 3006 | Ej OK | Känd avvikelse. Webb svarar inte på 22. Se F6-beslut. |
| F6-int-nek | tyst | tyst | 3009 | OK | |
| F7-in-ok-kontroll | oppen | tyst | 3006 | Ej OK | Kontrollen ogiltig, samma problem som F1-in-ok. |
| F7-in-nek | tyst | tyst | 3009 | OK | |
| F8-in-ok-kontroll | oppen | tyst | 3009 | Ej OK | Kontrollen ogiltig, samma som F7. |
| F8-in-nek | tyst | oppen | 9 | Ej OK | Kördes från en tillåten källa, troligen jump eller CTF. Testfelet, kör från internet. |
| F9-int-nek | tyst | tyst | 3008 | OK (ej giltig) | Kördes inte från webbzonen. Kör från webbvärden. |
| F10-in-nek | tyst | tyst | 3011 | OK | |
| F10-int-ok-kontroll | oppen | tyst | 3008 | Ej OK | Samma webb-problem som F6-int-ok. |
| D3a | oppen | oppen | 13 | OK | |
| D3b | oppen | oppen | 13 | OK | |
| D3c | tyst | tyst | 3009 | OK | |
| D7a | oppen | oppen | 21 | OK | Rocky, uppdateringar |
| D7b | tyst | tyst | 3007 | OK | |

**Status för webbvärden (10.40.2.10):** Webben är inte i drift. Ingen kör några tjänster där. Därför är alla tester mot webb ogiltiga i denna körning, både de som förväntar `oppen` och de som förväntar `tyst`. Ett nekat test mot en värd som inte svarar ger `tyst` oavsett brandvägg, så det bevisar ingenting.

Ogiltiga rader i körning 3: F1-in-ok, F1-in-nek, F6-int-ok, F6-int-nek, F7-in-ok-kontroll, F8-in-ok-kontroll, F10-in-nek, F10-int-ok-kontroll.

**Observation i `zon.nft` (oberoende av att webben är igång):** `in`-kedjan saknar en regel för TCP 443 från internet. F1 kommer därför fortfarande att misslyckas när webben körs, om inte regeln läggs till. Det är en konfigurationsfråga, inte en fråga om värdens status.

**Testfel:** F5-int-nek och F8-in-nek kördes från en tillåten källa (troligen jump eller CTF). De måste köras om från rätt zon.

**Konflikten för F6** (flödestabell mot målens `in`-kedja) är inte bekräftad och måste verifieras när webben är igång.

## Godkännande

Testare: ______________________ Datum: __________
Granskad av (annan gruppmedlem): ______________________ Datum: __________

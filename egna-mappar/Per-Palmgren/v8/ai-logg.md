# AI-logg – milstolpe 8 (avvikelselista)

**Ansvarig:** elev-33 (Per Palmgren)
**AI-verktyg:** Claude Code (Claude Opus 5.5) i VS Code
**Datum:** 2026-11-26
**Tid:** 19:23

## Hur jag har använt AI

AI:n har använts för att skriva [avvikelselista.md](avvikelselista.md) med korrelationstabell, tidslinje och ändringsförslag. Analysen gjordes med Python-skript som bara skrev ut aggregat: ramnummer, tider, portar, flaggor och byte-mängder. IP-adresser maskades som `.117`/`.133` eller som roller (`resolver`, `värd-1514`). Varken DNS-etiketternas innehåll, nonce eller nyckelfingeravtryck skrevs ut. Base32-avkodningen gjorde jag själv i CTF U8.1. Wazuh-raden hämtade jag själv och klistrade in.

## Loggen

### 1. Första utkast utan fångst

- **Prompt:** Mina fyra hypoteser (T1046, T1110, T1078, T1048) med tider och ramnummer.
- **AI:ns svar:** Ett utkast med domskala (bevisat, indikation, ej belagt), korrelationstabell, tidslinje och ändringsförslag per lucka, där det som saknades stod som platshållare. Bara T1046 sattes som bevisat. AI:n påpekade att data som exfiltreras via DNS ligger i frågenamnen och inte i TXT-svaren, och att källporten 58270 kan kopplas direkt till en sshd-loggrad.
- **Rättelse / min kontroll:** AI:n hittade ingen fångst i repot, och den enda pcap-filen där var en annan. Därför byggde utkastet bara på mina siffror tills jag skickade CSV:en.

### 2. Maskering

- **Prompt:** "jag vill inte att du skriver ut känslig information som ip nycklar api också vidare."
- **AI:ns svar:** Listade vilka fält som behövdes per avvikelse och hur de skulle maskeras. Den förklarade att det kommandona skriver ut ser AI:n, så kommandona byggdes för att bara skriva ut de fälten.
- **Rättelse / min kontroll:** –

### 3. Analys av fångsten

- **Prompt:** "Jämför mina hypoteser med fångsten."
- **AI:ns svar:** Bekräftade T1046: exakt 220 portar, SYN/ACK från 80 och 22, halvöppen skanning, ramar 85–531. Den visade att 58270 räknas in bland de 16 SSH-sessionerna och att DNS-frågorna skickas från `.133` själv. AI:n bedömde T1110 och T1078 som "motsägs", eftersom sessionerna bara skulle innehålla banner och ingen data. Den lade också till A5 om att `.133` får RST på port 1514 var 5:e sekund och tolkade det som att loggkedjan var bruten.
- **Rättelse / min kontroll:** Jag rättade A5: det är en felkonfigurerad tjänst som anropar en port som inte längre används, inte en bruten loggkedja. Bedömningen "motsägs" för T1110 och T1078 var också fel (se punkt 5).

### 4. DNS-etiketterna

- **Prompt:** "det är base32 som redan är avkodad du behöver inte gå igenom ettiketerna", och sedan att det avkodade innehållet är fyra ord som lämnats in i CTF U8.1.
- **AI:ns svar:** Hade försökt avkoda etiketterna och kommit fram till att de inte gick att avkoda. Efter mitt besked tog AI:n bort sin analys och satte A4 till bevisat (T1048.003) utan att återge orden.
- **Rättelse / min kontroll:** Jag avbröt AI:ns avkodningsförsök, eftersom det inte behövdes. Etiketterna var redan avkodade i CTF U8.1.

### 5. Wazuh-raden och sekvensnumren

- **Prompt:** Wazuh-raden `Accepted password for student … port 58270`, med begäran att nonce skulle maskeras.
- **AI:ns svar:** Kontrollerade TCP-sekvensnumren innan den uppdaterade listan. Det visade sig att 58270 bär 2 221 / 2 621 B och de 15 andra sessionerna 175–510 B. T1078 sattes till bevisat, eftersom källporten är densamma i loggen och fångsten, och T1110 till indikation. AI:n hittade också en klockskillnad på minst 1,4 s mellan fångsten och elev-33, eftersom `Accepted` loggas efter den sista datan. Det blev lucka L6.
- **Rättelse / min kontroll:** AI:n hade bara läst `Len=0` på de rena ACK-paketen och missat att datan låg i SSH-paketen. Det felet låg bakom "motsägs" i punkt 3. Min ursprungliga iakttagelse, att 58270 är den enda sessionen med mer data än en banner, stämde.

### 6. Lokal sshd-logg

- **Prompt:** Min lokala sshd-logg från elev-33 bifogas med tid, jag har tagit bort känsligt underlag av uppenbara skäl.
- **AI:ns svar:** Loggen har inga poster mellan 10:21 och 12:25 och ser ut på ett annat sätt än Wazuh-raden (`sshd-session` mot `sshd`, olika PID-intervall, inget `nonce=`). Den har alltså inget med scenariot att göra. AI:n lade in en mening om det under A2.
- **Rättelse / min kontroll:** IP-adresser och fingeravtryck från loggen kom inte med i filen.

## Reflektion

⟨Skrivs av mig.⟩

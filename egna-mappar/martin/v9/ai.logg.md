# AI-logg – vecka 9

Ansvarig: elev-34
AI-verktyg: Claude

## Hur jag har använt AI

Utkast skrivet av Claude (AI) utifrån loggen i den här filen.

Jag använde AI den 30 november för att planera efter Peters återkoppling på den muntliga valideringen och för att rätta loggprefixen, lägga till `ct state invalid drop` och rätta testfallen. Den 2 december har AI skrivit utkast till korsningstabell, beslutslista och beslutsunderlag och fyllt i motiveringarna i regelförklaringen och platshållarna i mina filer från dokumenterat underlag. Kommandona körde jag själv på servern, och jag bestämde att utgå från regelverket som körs och att port 514 inte ska användas.

---

## Loggen

Varje dags avsnitt är ett utkast skrivet av Claude (AI) utifrån dagens chatt, som jag granskar och godkänner innan det sparas i repot.

Tiderna är svensk tid. För de rader där klockslag saknas fanns tiden inte sparad, och jag har inte gissat den. "Prompt" är vad jag frågade, "AI:ns svar" är en kort sammanfattning av svaret, och "Rättelse / min kontroll" är vad jag gjorde med svaret.

### 2026-11-30 (måndag)

Utkast skrivet av Claude (AI) utifrån dagens chatt.

Jag bollade problemen med AI steg för steg. AI gav förslag och kommandon, och jag körde dem själv på servern, skickade tillbaka utskrifterna och bestämde hur vi skulle gå vidare.

#### 1. Plan efter återkopplingen på den muntliga valideringen
- **Prompt (14:58):** Jag delade Peters återkoppling för att tillsammans planera nästa steg.
- **AI:ns svar:** En ordning: rätta regelverket, rätta testfallen, skriva egna motiveringar och lämna in i teamets repo.

#### 2. Loggprefix och `ct state invalid drop`
- **Prompt (15:00):** Jag tog fram regelverket med `sudo nft list ruleset`, så att vi kunde gå igenom det.
- **Prompt (15:02):** Jag sökte efter regelfilerna på servern.
- **Prompt (15:03):** Jag kontrollerade innehållet i `/etc/nftables/zon.nft`.
- **Prompt (15:06):** Jag körde `diff` och syntaxkontrollen efter ändringen.
- **AI:ns svar:** `zon.nft` hade rätta prefix men saknade bland annat D8 och D9 och skulle inte laddas. AI gav kommandon för säkerhetskopia, ändring av prefixen till `"ZON-IN-DROP "` och `"ZON-UT-DROP "`, `ct state invalid drop` i ut-kedjan och omladdning.
- **Min kontroll:** `diff` visade bara de tre ändringarna och `nft -c -f` gick igenom.
- **Mitt beslut:** Att utgå från regelverket som körs och lämna `zon.nft` orörd.

#### 3. Ändringen gjordes om efter en återställning
- **Prompt (15:07):** Jag visade läget efter omladdningen och ville förstå varför ändringarna skulle göras igen.
- **Prompt (15:09):** Jag kontrollerade den nya listan, frågade hur reglerna sparas efter omstart och vad nästa steg var.
- **Rättelse:** Kommandot för återställning, som bara gällde om inloggningen misslyckades, kördes i det nya fönstret. AI skrev att det borde ha stått tydligare för sig.
- **Min kontroll:** Jag gjorde om ändringarna och såg i `sudo nft list ruleset` att de gällde.

#### 4. Utgående testfall
- **Prompt (15:10):** Jag tog fram `testfall.csv` för genomgång.
- **Prompt (15:11):** Jag förklarade att loggarna ska gå över port 6514 och att 514 inte används längre.
- **Prompt (15:12):** Jag jämförde med teamets flödestabell och bad om filen som text att lägga in i nano.
- **Prompt (15:13):** Jag ville ha id utan "nek" och "till", skickade `ss -antp` och fick förslag på nästa test.
- **Prompt (15:15):** Jag körde `test.sh` och gick igenom resultatet.
- **AI:ns svar:** D5-testet var inaktuellt, D7-testet gick mot fel adress och en rad var en felstavad dubblett. AI gav en rättad fil. AI påpekade att D5 inte längre finns i flödestabellen och föreslog F10 för de raderna.
- **Min kontroll:** Jag valde att behålla id D5. Alla åtta testfall gav förväntat utfall, två körningar i rad.
- **Mitt beslut:** Att port 514 inte ska användas längre, så det var testfallet som skulle ändras och inte regeln.

#### 5. Inkommande testfall
- **Prompt (15:16):** Jag testade inkommande trafik från jump.
- **Prompt (15:17):** Jag tog fram `testfall-in.csv` för genomgång.
- **Prompt (15:19):** Jag körde testet från jump två gånger och kontrollerade den rättade filen.
- **AI:ns svar:** Filen hade fel måladress för D1, ett förväntat utfall för port 514 som saknade regel och en platshållare. AI gav en rättad fil och kommandon för test från en annan värd.
- **Min kontroll:** D1, D8 och D9 gav förväntat utfall från jump, två körningar. Att ctf släpps in är inte testat.

#### 6. F4 och F6 från management
- **Prompt (15:20):** Jag skrev att jag tror att min kollega har adressen som slutar på 98.
- **Prompt (15:21):** Jag frågade om jag kunde testa själv från jump.
- **Prompt (15:22):** Jag kontrollerade adressen på `eth2`.
- **Prompt (15:23):** Jag frågade om kollegan bara skulle köra raden i sin labbterminal.
- **AI:ns svar:** Testet måste köras från management, eftersom jump släpps in av D1 och inte säger något om F6. AI skrev ett utkast till meddelande med testkommandot.
- **Status:** F4 och F6 är inte testade ännu.

---

### 2026-12-02 (onsdag)

Utkast skrivet av Claude (AI) utifrån dagens chatt.

AI skrev utkast till veckans underlag och fyllde i platshållare från det som redan var dokumenterat. Jag läste filerna i VS Code, bestämde vad som skulle stå som beslut och körde pushen själv. Per sammanfogade pull request #61 till `main`.

#### 1. Genomgång av vad som återstod (13:02)
- **Prompt (13:02):** Jag bad AI gå igenom kurs 2 och säkerställa att vi kunde lämna in.
- **AI:ns svar:** En lista över stegen i Canvas-uppgiften och platshållare som fanns kvar i repot.
- **Min kontroll:** Jag avgränsade det till mina egna filer.

---

## Reflektion

AI gav ett återställningskommando som bara skulle köras om inloggningen misslyckades, utan att skriva att det skulle stå för sig, så jag körde det i fel fönster och gjorde om ändringen. Testfallen D5 och D7 var inaktuella och rättades mot regelverket. Utdata från servern och `diff` avgjorde vad som gällde, inte AI:ns förslag.

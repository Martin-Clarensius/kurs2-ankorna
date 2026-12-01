# AI-logg – Kurs 2, förberedelse och slutarbete (elev-29)

**Ansvarig:** elev-29 (Oliver Lundstedt)
**AI-verktyg:** Claude (Claude Opus 5.5) i Claude-appen, i ett projekt som heter "Kurs 2" med kursens nio studieguider som underlag
**Period:** 2026-11-23 – 2026-12-01
**Kursmål:** 9 (AI som arbetsverktyg, kritiskt värderat)

## Hur jag har använt AI

Jag skapade ett projekt med alla nio studieguiderna och bad AI:n agera lärare: gå igenom kursen vecka för vecka, förklara på ett enkelt sätt och förhöra mig med A/B/C-frågor innan vi gick vidare. Efter den muntliga valideringen använde jag samma projekt för att åtgärda lärarens feedback: jämföra mina nftables-regler med teamets flödestabell, bygga ett nytt testskript utifrån mallen i vecka 4 och felsöka när något inte fungerade. AI:n förde en framstegsfil i projektet, så att varje ny chatt visste var vi slutade.

Alla kommandon körde jag själv på elev-29 och jump, och jag klistrade in resultaten. AI:n hade läsåtkomst till teamets repo på min dator men inte till servrarna. Varje ändring kontrollerade jag med `nft -c`, testskriptet, `journalctl -k` eller `kontrollera` innan jag räknade den som klar.

## Loggen

### 1. Genomgång av kursen inför den muntliga valideringen (23–24/11)

- **Prompt:** "Jag vill gå genom hela kursen steg för steg, från vecka 1 till vecka 9. Skapa prov till mig med A, B, C-alternativ och säkerställ att jag kan allt innan du tar mig vidare."
- **AI:ns svar:** Valde ut det viktigaste per vecka och kursmål, förklarade det och ställde A/B/C-frågor. Frågor jag svarade fel på kom tillbaka senare. Över tre pass blev resultatet 37 av 42 rätt.
- **Rättelse / min kontroll:** Jag läste studieguiderna parallellt. Genomgången visade att jag var säker på kursmål 1, 2, 3, 5, 6 och 7, men svagare på kursmål 4, 8 och framför allt 9. AI:n såg också ett mönster: jag kan sakerna, men mina muntliga svar blev ofullständiga och jag hade svårt att förklara mina egna skript utan stöd. Det stämde med vad läraren sa på valideringen.

### 2. Lärarens feedback efter valideringen (25/11)

- **Prompt:** Lärarens bedömning (G "med tydliga brister") och listan över vad som behövde åtgärdas före inlämningen 4/12.
- **AI:ns svar:** Delade upp feedbacken i det som var bra, det som behövde bli säkrare och tre konkreta åtgärder (nytt testskript, rätta regelverket, rätta U4.1). Sparade det i framstegsfilen.
- **Rättelse / min kontroll:** Vi kom överens om att jag själv ska skriva och kunna förklara allt jag lämnar in, och att AI:n förklarar och granskar.

### 3. Git och teamets repo (30/11)

- **Prompt:** Att pusha två filer för vecka 8 och att få ner hela teamets repo till min dator.
- **AI:ns svar:** Förklarade skillnaden mellan att klona och att hämta (`git fetch`), att alla brancher redan fanns lokalt och att teamets arbete låg i `main`. Föreslog `git merge main` in i min egen branch.
- **Rättelse / min kontroll:** Jag trodde att jag behövde klona om. Det behövdes inte. Efter mergen syntes alla teamets mappar och min Vecka 8 fanns kvar. Jag kontrollerade på GitHub att pushen gick igenom.

### 4. Granskning av regelverket (30/11)

- **Prompt:** Mina aktiva regler (`sudo nft -a list ruleset`) och att jag ville ta bort regler som inte behövs längre, till exempel för CTF-uppgifter.
- **AI:ns svar:** Gick igenom varje regel mot `vecka-4/flodestabell.md`. Föreslog att ta bort F3 (5432), 514-regeln och D8, flytta loggregeln DB-IN-DROP sist och begränsa 443 till Rockys paketserver. Den bad mig köra `ss -tlnp` för att se vilka tjänster som faktiskt lyssnar.
- **Rättelse / min kontroll:** `ss -tlnp` visade att inget lyssnade på 5432, vilket bekräftade att F3 kunde tas bort. AI:n flaggade att D9 hade port 7529 hos mig men 7534 i flödestabellen. Det var inget fel: zonvaktens port är 75 + elevnummer, så 7534 är Martins port.

### 5. Vilka CTF-regler som skulle tas bort (30/11)

- **Prompt:** Att D8 och D9 inte behövdes längre, eftersom de var för specifika CTF-uppgifter.
- **AI:ns svar:** Föreslog att ta bort båda reglerna och dessutom stänga av zonvakt och httpd, med motiveringen att en tjänst som inte behövs är onödig attackyta.
- **Rättelse / min kontroll:** En klasskamrat påpekade att zonvakten (SELinux, vecka 7) fortfarande används i kursen. D9 och zonvakten fick därför vara kvar. Bara D8 togs bort och httpd stängdes av. D2 behöll jag för att kunna ta emot nya CTF-kontroller.

### 6. 443 till en enda IP-adress stoppade dnf (30/11)

- **Prompt:** Att `sudo dnf makecache` stod still på 0 %.
- **AI:ns svar:** Misstänkte att den nya D7-regeln stoppade trafiken och bad mig titta i `journalctl -k -g DB-UT-DROP`. Loggen visade att dnf försökte nå fyra andra speglar på 443. AI:n föreslog att låsa dnf till `dl.rockylinux.org` genom att stänga av `mirrorlist` och slå på `baseurl` med https.
- **Rättelse / min kontroll:** AI:ns regel var rätt mot flödestabellen, men den tog inte hänsyn till att dnf använder speglar. Jag kontrollerade med `getent ahostsv4` att både `dl.rockylinux.org` och `mirrors.rockylinux.org` pekar på 146.75.122.132. Efter ändringen fungerade `dnf makecache`. Begränsning: adressen ligger på ett CDN och kan ändras.

### 7. Nytt testskript (30/11)

- **Prompt:** Lärarens mall från vecka 4 (`test.sh` och `testfall.csv`) och feedbacken att det gamla skriptet räknade alla misslyckade anslutningar som PASS.
- **AI:ns svar:** Förklarade mallen rad för rad och byggde ut den med filtrering på kolumnen `kalla`, PASS/FAIL, räknare och en protokollfil. Förklarade att `done < <(tail ...)` behövs i stället för `tail | while`, eftersom räknarna annars försvinner i en subshell. Föreslog nek-mål som faktiskt svarar om de släpps igenom (8.8.8.8:53, 1.1.1.1:443).
- **Rättelse / min kontroll:** Jag körde skriptet på elev-29 (7 PASS) och på jump (2 PASS). Per körde TEAM-in-testet från elev-33 (rc=124, tyst). Totalt 10 PASS. Jag kontrollerade i loggen att varje `tyst` var min egen brandvägg (DB-UT-DROP och DB-IN-DROP).

### 8. En loggrad saknades (30/11)

- **Prompt:** Att TEAM-ut-nek (172.20.1.134:22) inte syntes i DB-UT-DROP, trots att testet blev tyst.
- **AI:ns svar:** Förklarade att `limit rate 10/minute burst 5 packets` hade gjort slut på sina fem loggrader på de tidigare testerna. Paketet stoppades ändå, eftersom loggregeln bara loggar och `policy drop` kastar.
- **Rättelse / min kontroll:** Jag väntade en minut och körde om testet. Då syntes raden med DST=172.20.1.134 DPT=22.

### 9. U4.1 sa att nftables inte startar vid omstart (30/11)

- **Prompt:** Resultatet från `kontrollera U4.1`, där allt var godkänt utom "nftables startar vid omstart: NEJ".
- **AI:ns svar:** Lät mig först kontrollera `is-enabled`, `is-active`, länken i `multi-user.target.wants` och firewalld. Allt såg rätt ut. Misstänkte sen att kontrollen förväntar sig mallens upplägg, där `nftables.conf` inkluderar `/etc/nftables/zon.nft`.
- **Rättelse / min kontroll:** Tjänsten startade faktiskt vid omstart. Felet var filstrukturen. Jag flyttade reglerna till `zon.nft` utan att ändra någon regel och lät `nftables.conf` bara innehålla `flush ruleset` och `include`. `kontrollera U4.1` blev sedan godkänd, och jag lämnade in flaggan igen med en rättad beskrivning.

### 10. Granskning av en klasskamrats testprotokoll (30/11)

- **Prompt:** Pers testprotokoll och hans senaste körning.
- **AI:ns svar:** Visade att hans skript inte använder kolumnen `kalla`, så alla rader kördes från elev-33. Därför gav tre olika "källor" mot samma mål exakt samma resultat. Pekade också ut nek-mål som inte bevisar något (en adress utan värd, portar som inte svarar ändå).
- **Rättelse / min kontroll:** Jag läste igenom analysen, jämförde den med hans rader och skickade feedbacken till Per med egna ändringar.

### 11. Den här AI-loggen (1/12)

- **Prompt:** Att skriva ihop en AI-logg för hela projektet.
- **AI:ns svar:** Ett utkast byggt på framstegsfilen i projektet och på chatten från 30/11–1/12.
- **Rättelse / min kontroll:** AI:n kan inte se de tidigare chattarna i detalj, bara det som sparades i framstegsfilen. Jag har läst igenom utkastet, lagt till det som saknades och skrivit om det med mina egna ord.

## Vad jag lärde mig om att använda AI

- **Den är bra som lärare men inte som facit.** Förklaringar och förhör hjälpte mig att hitta mina svaga kursmål, men det var studieguiderna och läraren som avgjorde vad som var rätt.
- **Ett förslag kan vara rätt på papperet och fel i drift.** 443-regeln följde flödestabellen men stoppade dnf (punkt 6). Jag testar efter varje ändring.
- **AI:n vet inte allt om vår miljö.** Att zonvakten fortfarande används och att porten är 75 + elevnummer fick jag veta från teamet, inte från AI:n (punkt 4–5).
- **Loggen visar vem som stoppade trafiken.** Ett testresultat ensamt räcker inte (punkt 7–8).
- **Jag måste kunna förklara allt själv.** Det var lärarens viktigaste kritik. Därför har jag gått igenom skriptet och reglerna rad för rad i stället för att bara ta emot färdiga lösningar.

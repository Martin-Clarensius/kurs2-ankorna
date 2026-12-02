# AI-logg – vecka 8

Ansvarig: elev-34
AI-verktyg: Claude

## Hur jag har använt AI

Utkast skrivet av Claude (AI) utifrån dokumenterad användning.

Veckans AI-användning till teamrepot var avvikelselistan (`avvikelselista.md`): tshark-kommandon, jämförelse mot baslinjen, ett utkast till tidslinje, ändringsförslag och en tabell med dömda AI-förslag. Jag valde Wireshark framför tshark och bestämde att min fångst skulle vara huvudfallet. Peter gav muntligt klartecken till att AI fick läsa fångsten och baslinjen, och jag körde kommandona och granskade filen själv innan den sparades i min gren.

---

## Loggen

Varje dags avsnitt är ett utkast skrivet av Claude (AI) utifrån dagens chatt, som jag granskar och godkänner innan det sparas i repot.

Tiderna är svensk tid. "Prompt" är vad jag frågade, "AI:ns svar" är en kort sammanfattning av svaret, och "Rättelse / min kontroll" är vad jag gjorde med svaret.

---

## Reflektion

AI:ns tolkning av baslinjens länktyp (SLL2) var fel, så den rapporterade först att baslinjen bara innehöll ICMP. AI rättade det själv. Det visar att jag behöver kontrollera siffror och paketnummer i Wireshark innan jag står för dem. Tidslinjens kolumner för loggpost, larm och lucka är ännu inte ifyllda med sökningar i Wazuh.

# Körschema för leveransmötet, torsdag 3 december 08.50 (Ankorna)

Ramar: 20 minuter totalt, varav **13 minuter presentation och demo** och **7 minuter frågor**. Alla i teamet presenterar en del. Visa inga lösenord eller privata meddelanden på skärmen.

| Tid (min) | Del | Vem | Innehåll | Reservplan |
|---|---|---|---|---|
| 0:00–1:30 | Överblick över leveransen | ⟨namn⟩ | Vad kunden har fått (adressplan, zonmodell, regelverk, testprotokoll, loggstrategi, detektioner och playbooks, härdningsrapport, incidentrapport, beslutsunderlag, metodbilaga) och var de finns i repot | Innehållsförteckningen i repot |
| 1:30–3:30 | Demo: trafik som stoppas | ⟨namn⟩ | Ett test som nekas av `policy drop`, med räknare eller loggrad `ZON-…-DROP ` som visar att det är regelverket som stoppar | Förinspelad utskrift eller skärmbild |
| 3:30–5:30 | Demo: försök som larmar | Martin ⟨bekräfta⟩ | Händelsen når loggservern över TLS (6514) och monitorn i Wazuh larmar | Skärmbild av larm från tidigare körning |
| 5:30–7:30 | Triage enligt playbook | Martin ⟨bekräfta⟩ | Playbookens tre frågor, fram till en åtgärd | Utskrift av playbooken |
| 7:30–10:00 | Varför vi valde så | ⟨namn⟩ | Koppling till kundens tillgångar och krav, och minst ett bortvalt alternativ (till exempel port 514 eller D7 öppet mot internet) | Beslutslistan |
| 10:00–12:00 | Det som återstår | ⟨namn⟩ | Kvarvarande risker och rekommenderat nästa steg (till exempel molnbrandväggens regel 1) | – |
| 12:00–13:00 | Avslut och övergång till frågor | ⟨namn⟩ | Kort sammanfattning | – |
| 13:00–20:00 | Frågor | alla | Var och en svarar om sina egna val. Publiken tar roller: IT-chef, driftansvarig, säkerhetsansvarig, dataskyddsombud, ekonomichef | – |

Att göra före torsdag: provköra hela schemat med klocka, och mäta tid från händelse till larm ⟨sekunder⟩.

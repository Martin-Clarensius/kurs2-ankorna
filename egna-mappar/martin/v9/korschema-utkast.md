# Körschema för demon – utkast

| Tid | Moment | Vem | Vad som visas | Reservplan |
|---|---|---|---|---|
| 0:00–1:00 | Inledning | ⟨namn⟩ | Zonerna och tillgångarna i korthet | ⟨bild⟩ |
| 1:00–3:30 | Flöde som stoppas av segmenteringen | ⟨namn⟩ | Ett test som nekas (`policy drop`), räknaren och loggraden `ZON-…-DROP ` | Förinspelad terminalutskrift |
| 3:30–6:00 | Flöde som larmar | Martin ⟨bekräfta⟩ | Händelsen når loggservern över TLS (6514) och monitorn i Wazuh larmar | Skärmbild av larmet från tidigare körning |
| 6:00–8:30 | Åtgärd enligt playbook | ⟨namn⟩ | Playbookens tre frågor och åtgärden | ⟨bild⟩ |
| 8:30–10:00 | Frågor | alla | Var och en svarar om sina egna val | – |

Att mäta före demon: tid från händelse till larm ⟨sekunder, mäts av teamet⟩.

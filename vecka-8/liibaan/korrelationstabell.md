# Vecka 8 – Liibaans korrelationstabell

**Kurs:** ITSX26 – Kurs 2  
**Datum:** 2026-11-18  
**Fångstfil:** `U8.1-scenario.pcap`  
**Tidsreferens:** UTC (PCAP-tiderna är visade i lokal tid med +0100).

## 1. Egen nätverksanalys

Målet för den undersökta SSH-trafiken är:

- Klient: `172.20.1.107`
- Server: `172.20.1.103`
- Tjänst: SSH
- Serverport: TCP 22

Flera korta SSH-sessioner med olika källportar observerades. Bland de identifierade källportarna finns 47075, 54979, 40708, 55658, 49395, 50259, 57608, 44321 och 58640.

### Korrelationstabell

| Steg | Nätverksbevis | Loggbevis | Tid (UTC) | Lucka |
|---|---|---|---|---|
| 1. Upprepade SSH-sessioner | Flera TCP-sessioner från `172.20.1.107` till `172.20.1.103:22` med olika källportar. Ramar 649–696 visar flera sessioner. Ramar 697–703 och 752, 755–756 visar sessionen med källport 58640. | Ingen matchande autentiseringslogg hittades i de genomförda Wazuh-sökningarna. | Cirka 11:15:04–11:15:25 | L1: Det saknas matchande autentiseringsloggar. Det går inte att avgöra om inloggningsförsöken lyckades eller misslyckades. |

## 2. Analys av nätverkstrafiken

PCAP-filen visar flera korta SSH-sessioner mellan samma klient och server. Sessionerna använder olika TCP-källportar och går till serverns port 22.

För sessionen med källport 58640 visar:
- Ram 697: SYN.
- Ram 698: SYN/ACK.
- Ram 699: ACK.
- Ramar 700 och 702: PSH/ACK.
- Ram 752: FIN/ACK.
- Ram 755: FIN/ACK.
- Ram 756: ACK.

Detta visar en etablerad TCP-session med data i båda riktningarna och en avslutning av anslutningen.

Mönstret med flera korta SSH-sessioner är en indikation på automatiserade SSH-försök. Eftersom SSH-trafiken är krypterad kan paketinformationen inte visa om lösenorden var korrekta.

## 3. Wazuh – loggkontroll

Index: `wazuh-archives-*`

Tidsintervall i Wazuh: 18 november 2026, 12:14–12:17 lokal tid.

Genomförda sökningar:
- `full_log:"172.20.1.107"` – inga träffar.
- `full_log:"172.20.1.103"` – inga träffar i det avgränsade tidsintervallet.
- `full_log:elev-03 AND full_log:sshd` – inga träffar.
- `full_log:"Failed password"` – inga träffar.
- `full_log:"Accepted password"` – inga träffar.
- `full_log:"58640"` – inga träffar.

Sökningen `full_log:elev-03` gav 36 träffar i samma tidsintervall. De synliga posterna innehöll bland annat brandväggshändelser. De visade inte den undersökta SSH-sessionen.

## 4. Bedömning och identifierad lucka

**L1 – Saknade autentiseringsloggar**

Nätverkstrafiken är synlig i PCAP-filen, men vi hittade inga matchande autentiseringsloggar i Wazuh med de genomförda sökningarna.

Det går därför inte att fastställa om SSH-inloggningsförsöken lyckades eller misslyckades.

Frånvaron av en matchande loggrad bevisar inte att ingen autentisering skedde.

## 5. Förbättringsförslag

- Säkerställ att SSH-loggar från servern skickas till den centrala loggservern.
- Kontrollera att både lyckade och misslyckade autentiseringar registreras.
- Kontrollera tidsynkronisering mellan server, fångstpunkt och loggserver.
- Skapa en Wazuh-regel som upptäcker många SSH-anslutningar från samma källa under kort tid.

## 6. Kvar att verifiera

- Om det finns ytterligare loggkällor för SSH-sessionerna.
- Om Wazuh-agenten samlar in rätt autentiseringsloggar från servern.
- Om sessionerna motsvarar automatiserade inloggningsförsök.


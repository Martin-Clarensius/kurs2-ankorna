# Beslutsunderlag – segmentering och loggstrategi

Underlag i repot: `vecka-2/klassificering.md`, `vecka-3/zero-trust-zonmodell.md`, `egna-mappar/martin/v4/zon.nft`, `egna-mappar/martin/regelforklaring.md`, `egna-mappar/martin/v5/loggkarta.md`, `Oliver/Vecka 8/U8_team_tidslinje_och_andringsforslag.md`.

## Tillgångar och klass (underlag för besluten)

Från `vecka-2/klassificering.md` (godkänd av teamet):

| Tillgång | Klass |
|---|---|
| Jump-servern (åtkomst) | Hög |
| Intern loggserver | Hög |
| Applikations- och databasserver (planerade roller) | Hög |
| Webbserver | Medel |
| Personlig labbserver (till exempel elev-34) | Medel (preliminär) |

Slutsats som besluten bygger på: det som styr hur strängt skyddet ska vara är klassen. Loggservern och jump-servern är Hög, så de får de smalaste reglerna och krypterad transport. Labbservrarna är Medel och får policy drop och logg, men inget extra.

---

## ADR 1 – Segmentering: neka som standard

**Status:** Beslutad av elev-34, 2026-12-02

**Bakgrund.** Jump-servern och loggservern är klassade Hög. Zero Trust (NIST SP 800-207) utgår från att inget i nätet litas på bara för att det finns där. Flödestabellen i `vecka-3/zero-trust-zonmodell.md` anger vilka flöden som behövs.

**Beslut.** Båda kedjorna (`in`, `ut`) har `policy drop`. Bara flödena i flödestabellen släpps igenom: SSH från jump (D1) och ctf (D2), webb och zonvakt från ctf (D8, D9), SSH från management via eth2 (F6), samt utgående DNS, DHCP, NTP, loggning över TLS (F4) och paketuppdateringar (D7). Ogiltiga paket kastas (`ct state invalid drop`).

**Avfärdade alternativ.**
- *Tillåt som standard och blockera det som är känt dåligt.* Avfärdat eftersom det ger rätt till allt som inte listats, och kräver att vi känner till alla hot i förväg.
- *D7 öppen mot hela internet (tcp 443 till 0.0.0.0/0, molnbrandväggens regel 1).* Avfärdat både i nftables och i molnbrandväggen. Molnbrandväggens regel 1 (tcp 443 till alla adresser) är borttagen och ersatt av den smala regel 3 mot en enda adress (146.75.122.132).

**Konsekvenser.** Bättre: tydlig yta, varje öppning har ett flödes-id och en kontroll. Sämre: varje nytt flöde kräver en regel och ett test. Risk kvar: dokumenten anger managementnätet som 10.40.0.96/28, men servrarna använder 10.40.2.96/28, så dokumenten behöver uppdateras. ctf-servern och DHCP finns inte på zonmodellens ritning. Det finns inget larm på portskanning (Ä7), bara loggning av stoppad trafik.

**Koppling till krav.**
- NIST SP 800-207: neka som standard, minsta möjliga åtkomst.
- Cybersäkerhetslagen (2025:1506) 2 kap. 3 §: lämpliga och proportionella säkerhetsåtgärder, bland annat åtkomstkontroll och tillgångsförvaltning.
- MCFFS 2026:11, 4 kap. 11 §: segmentera och tillåt bara godkända informationsflöden.

**Källa.** `v4/zon.nft`, `regelforklaring.md` §1, `vecka-3/zero-trust-zonmodell.md`.

---

## ADR 2 – Loggstrategi: krypterad central loggning

**Status:** Beslutad av elev-34, 2026-12-02

**Bakgrund.** Loggservern är klassad Hög (säkerhetsloggar behöver skydd mot obehörig läsning och ändring). Incidenten i vecka 8 visade att loggkedjan hade luckor: loggklienten på en server skickade till fel port (1514) och avvisades, så poster saknades.

**Beslut.** Loggar skickas krypterade (TLS) på tcp 6514 till 172.20.1.58 (F4). Stoppad trafik loggas med prefixen `ZON-IN-DROP ` och `ZON-UT-DROP ` (med mellanslag), begränsat till 10 per minut så att loggen inte svämmar över. Loggar läses centralt i Wazuh, där monitorer larmar på till exempel misslyckade inloggningar.

**Avfärdade alternativ.**
- *Okrypterad transport på tcp 514 (D5).* Avfärdat och regeln borttagen. Loggar ska inte kunna läsas eller ändras på vägen.
- *Logga all stoppad trafik utan gräns.* Avfärdat, eftersom loggen då kan fyllas av en skanning och dölja annat.

**Ändring ur incidentrapporten (vecka 8).** Teamets tidslinje har fem luckor (L1–L5) och sju ändringsförslag. Den ändring som motiverar denna ADR är Ä1: ändra loggklientens mål från port 1514 till 6514 (TLS) och larma när en värd inte skickat loggar på tio minuter. Ä7 (logga avvisade inkommande SYN med hastighetsbegränsning) motsvaras delvis av prefixen och begränsningen ovan, men det finns inget larm på portskanning. Delen om larm när en server slutar skicka loggar (Ä1) är inte genomförd och är en kvarvarande risk. På min server går loggarna redan till 6514 med TLS.

**Konsekvenser.** Bättre: poster från min server når loggservern krypterat. Kvar: DNS-frågor loggas inte (L4), det finns inget larm när en server slutar skicka loggar, och inget larm på portskanning (Ä7).

**Koppling till krav.** MCFFS 2026:11:
- 4 kap. 21 §: säkerhetsloggar ska skyddas mot obehörig åtkomst och sparas så länge de behövs för att utreda brister.
- 4 kap. 22 §: loggarna ska analyseras, helst centralt.
- 4 kap. 23 §: korrekt tid, som kan översättas till UTC (NTP, D4).
- 4 kap. 25 §: loggar ska krypteras vid överföring (TLS, F4).

Dessutom NIST SP 800-207 (insamling av information om nät och trafik) och cybersäkerhetslagen (2025:1506) 2 kap. 3 § (bland annat incidenthantering och kryptering).

**Källa.** `v5/loggkarta.md`, `Oliver/Vecka 8/U8_team_tidslinje_och_andringsforslag.md`, `regelforklaring.md`.

---

## ADR 3 – Härdning: SELinux-policy för zonvakt

**Status:** Beslutad av elev-34, 2026-12-02

**Beslut.** Tjänsten körs i domänen `zonvakt_t` med en egen policy som bara tillåter det den behöver.

**Avfärdade alternativ.** Reglerna `corecmd_exec_bin`, `files_manage_etc_files` och `auth_etc_filetrans_shadow` som `audit2allow` föreslog. De hade låtit tjänsten ändra filer i `/etc`, så att överträdelsen inte stoppats.

**Konsekvenser.** Försöket att skriva i `/etc` nekas i Enforcing (AVC syns lokalt och i `zonvakt.log`).

**Källa.** `regelforklaring.md` §2.

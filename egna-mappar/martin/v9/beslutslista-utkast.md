# Beslutslista – utkast (elev-34)

| Beslut | Valt alternativ | Bortvalt alternativ | Avgörande skäl | Tillgång som skyddas | Källa |
|---|---|---|---|---|---|
| Loggtransport | TLS på tcp 6514 direkt till 172.20.1.58 (F4) | Okrypterat på tcp 514 (D5), borttaget | Loggar ska inte kunna läsas eller ändras på vägen | ⟨loggservern, klass ⟩ | `v9/ai.logg.md`, `regelforklaring.md` |
| Paketuppdateringar (D7) | En enda adress, 146.75.122.132 tcp 443 | `0.0.0.0/0` tcp 443 (molnbrandväggens regel 1; beslut om borttagning ej fattat) | Minsta möjliga öppning som ändå låter `dnf` fungera | ⟨server elev-34⟩ | `regelforklaring.md` |
| SELinux för zonvakt | Egen policy `zonvakt_t` med bara det som behövs | `corecmd_exec_bin`, `files_manage_etc_files`, `auth_etc_filetrans_shadow` (förslag från `audit2allow`) | De hade låtit tjänsten ändra filer i `/etc` | ⟨zonvakt/serverns konfiguration⟩ | `regelforklaring.md` §2 |
| Standardhållning | `policy drop` i båda kedjorna | Tillåt som standard | Det som ingen regel tillåter ska stoppas | ⟨alla⟩ | `v4/zon.nft` |
| Ogiltiga paket | `ct state invalid drop` i båda kedjorna | Låta dem passera | ⟨egen motivering⟩ | ⟨…⟩ | `v4/zon.nft` |
| Loggning av stoppad trafik | `limit rate 10/minute burst 5` med prefix `ZON-IN-DROP ` / `ZON-UT-DROP ` | Logga allt | Loggen svämmar annars över; prefixen med mellanslag gör sökning på rätt rad möjlig | ⟨loggservern⟩ | `regelforklaring.md` |

Beslutsunderlaget (ADR-form) behöver dessutom minst en ändring ur incidentrapporten, kopplingen till tillgångsklassning v2 och cybersäkerhetslagen / MCFFS 2026:11 / NIST SP 800-207. Det hämtar jag först när du bekräftat att det är teamets gemensamma dokument.

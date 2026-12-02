# Beslutslista (elev-34)

| Beslut | Valt alternativ | Bortvalt alternativ | Avgörande skäl | Tillgång som skyddas | Källa |
|---|---|---|---|---|---|
| Loggtransport | TLS på tcp 6514 direkt till 172.20.1.58 (F4) | Okrypterat på tcp 514 (D5), borttaget | Loggar ska inte kunna läsas eller ändras på vägen | Loggar på loggservern (Hög) | `v9/ai.logg.md`, `regelforklaring.md` |
| Paketuppdateringar (D7) | En enda adress, 146.75.122.132 tcp 443 | `0.0.0.0/0` tcp 443 (molnbrandväggens regel 1, borttagen och ersatt av regel 3) | Minsta möjliga öppning som ändå låter `dnf` fungera | Servern elev-34 (Medel, preliminär) | `regelforklaring.md` |
| SELinux för zonvakt | Egen policy `zonvakt_t` med bara det som behövs | `corecmd_exec_bin`, `files_manage_etc_files`, `auth_etc_filetrans_shadow` (förslag från `audit2allow`) | De hade låtit tjänsten ändra filer i `/etc` | Tjänsten zonvakt och filer i `/etc` på elev-34 (Medel, preliminär) | `regelforklaring.md` §2 |
| Standardhållning | `policy drop` i båda kedjorna | Tillåt som standard | Det som ingen regel tillåter ska stoppas | Alla tillgångar, främst jump-servern och loggservern (båda Hög) | `v4/zon.nft` |
| Ogiltiga paket | `ct state invalid drop` i båda kedjorna | Låta dem passera | Paket som inte hör till någon anslutning kastas, så att bara trafik som hör hemma i ett flöde kommer fram. | Servern elev-34 (Medel, preliminär) | `v4/zon.nft` |
| Loggning av stoppad trafik | `limit rate 10/minute burst 5` med prefix `ZON-IN-DROP ` / `ZON-UT-DROP ` | Logga allt | Loggen svämmar annars över; prefixen med mellanslag gör sökning på rätt rad möjlig | Loggar på loggservern (Hög) | `regelforklaring.md` |

De sex besluten förklaras utförligare i `beslutsunderlag.md`, där varje beslut har avfärdade alternativ, konsekvenser och koppling till cybersäkerhetslagen, MCFFS 2026:11 och NIST SP 800-207.

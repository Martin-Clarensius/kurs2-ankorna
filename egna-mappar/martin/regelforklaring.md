# Regelförklaring – elev-34 (2026-11-17)

Varje regel är förklarad med vad den gör, varför den finns och hur den kontrollerades. Det som inte är testat anges som det. Brandväggsreglerna finns också i listan i `portlista.md`.

## 1. Brandväggen (nftables, `/etc/sysconfig/nftables.conf`)

Grundidén är att allt som inte uttryckligen tillåts stoppas (policy drop). Tabellen heter `inet zon` och har två kedjor: `in` (inkommande) och `ut` (utgående).

### Grundregler i kedjan `in`
| Regel | Vad den gör | Varför |
|---|---|---|
| `ct state established,related accept` | Släpper in svar på trafik som servern själv startat och trafik som hör till en redan tillåten anslutning | Annars hade inga svar kommit tillbaka |
| `ct state invalid drop` | Stoppar paket som inte hör till någon giltig anslutning | Paket som inte hör till någon anslutning kastas, så att bara trafik som hör hemma i ett flöde kommer fram. |
| `iif "lo" accept` | Tillåter trafik inne i servern själv (localhost) | Tjänster på servern pratar med varandra, och testet `nc 127.0.0.1` kräver det |
| Sista regeln: `limit rate 10/minute burst 5 log prefix "ZON-IN-DROP "` (med avslutande mellanslag) | Loggar stoppad inkommande trafik, högst 10 per minute | Skyddar loggen från att svämmas över. Därför loggas inte allt som stoppas |

### Inkommande flöden
| ID | Regel | Varför | Kontroll |
|---|---|---|---|
| D1 | SSH (tcp 22) från jump 172.20.1.2 | Så att jag kommer in på servern | Används varje gång jag loggar in via ssh jump |
| D2 | SSH (tcp 22) från ctf-servern 172.20.1.10 | ctf-servern ska kunna kontrollera uppgifterna | Ej testad separat från ctf-servern. Testfallen för D1, D8 och D9 kördes från jump. |
| D8 | tcp 80 från ctf-servern | U7.2: ctf-servern hämtar kvittot från webbservern | Uppgiften U7.2 klarades |
| D9 | tcp 7534 från ctf-servern | U7.3: ctf-servern ska nå zonvakt (port 7500 + elevnummer 34) | `echo hej \| nc -w2 127.0.0.1 7534` gav ok. Flaggan godkändes av ctf-servern |
| F6 | SSH (tcp 22) från management-zonen 10.40.2.96/28, via nätkortet eth2 | Flöde F6 i flödestabellen: management ska nå godkända servrar | Regeln syns i `nft list ruleset`. Testad 2026-11-30 av en kollega från management (10.40.2.99): port 22 öppen och port 8080 tyst, som förväntat. |

### Utgående flöden (kedjan `ut`)
| ID | Regel | Varför | Kontroll |
|---|---|---|---|
| D3 | DNS (port 53) till 185.12.64.1 och 185.12.64.2 | Servern ska kunna slå upp namn, och bara mot de två DNS-servrarna i labbmiljön | Testfallen D3-till och D3-nek gav förväntat utfall två körningar i rad (2026-11-30) |
| D6 | DHCP (udp 67) | Servern får sin adress via DHCP och behöver kunna förnya den, annars tappar den nätverket | Regeln finns i `nft list ruleset`. Ej testad separat i testfallen |
| D4 | NTP (udp 123) till 2.28.43.156 och 213.239.239.0/24 | Rätt klocka, vilket loggar och TLS-certifikat kräver. Tidsstämplar måste stämma för att loggarna ska kunna jämföras mellan servrar (MCFFS 2026:11 4 kap. 23 §) | Ej testad separat i testfallen |
| F4 | tcp 6514 till loggservern 172.20.1.58 | Loggar skickas krypterade med TLS till den centrala loggservern. Port 514 används inte längre | Loggarna kommer fram i Wazuh. U9.2 (en händelse på min server hittades på loggservern över TLS) godkändes 2026-12-01 |
| D7 | tcp 443 till 146.75.122.132 (Rockys paketserver) | Paketuppdateringar. `sepolicy generate` kräver samma utgående trafik som `dnf` | `sudo dnf makecache` fungerade efter att regeln lagts till. Före regeln gav det timeout. Då blev kommandot bara stående och laddade |
| (sista regeln) | `limit rate 10/minute ... log prefix "ZON-UT-DROP "` (med avslutande mellanslag) | Samma som i `in`: begränsad loggning av stoppad utgående trafik | |

### Molnbrandväggen hos Hetzner (`itsx26-elev-34`)
| Regel | Vad | Kommentar |
|---|---|---|
| 1 | ut, tcp 443, 0.0.0.0/0 (D7) | Borttagen. Ersatt av den smalare regel 3 |
| 2 | ut, udp 123 (D4) | NTP |
| 3 | ut, tcp 443, 146.75.122.132/32 (D7 paket från Rocky) | Den smala regeln, tillagd 2026-11-17 |

Molnbrandväggen har inga inkommande regler, och trafik på det privata nätet 172.20.1.x passerar inte den. De inkommande reglerna finns därför bara i nftables.

## 2. SELinux-policyn för zonvakt (`/home/student/pol/zonvakt.te`)

Zonvakt är en tjänst som lyssnar på port 7534. Utan egen policy körde den som `unconfined_service_t`, vilket betyder att SELinux inte stoppade något. Jag byggde därför en egen policy så att tjänsten körs i domänen `zonvakt_t` och bara får göra det den behöver.

- `sepolicy generate --init -n zonvakt /usr/local/bin/zonvakt` skapade grunden: domänen `zonvakt_t`, filtypen `zonvakt_exec_t` för programmet och `zonvakt_log_t` för loggen.
- `make -f /usr/share/selinux/devel/Makefile zonvakt.pp` bygger policyn, `semodule -i` laddar den och `restorecon` sätter rätt etiketter på filerna.
- Tillagda rader i `zonvakt.te`:

| Rad | Vad den tillåter | Varför |
|---|---|---|
| `allow zonvakt_t self:tcp_socket { accept bind create getattr listen read setopt write };` | Tjänsten får skapa, binda, lyssna på och ta emot anslutningar och läsa och skriva på dem | Utan `read` och `write` kraschade tjänsten vid första anslutningen (`PermissionError`). Det syntes inte i loggen förrän jag stängde av dolda nekanden med `semodule -DB` |
| `corenet_tcp_bind_generic_node` och `corenet_tcp_bind_generic_port` | Binda till nätadress och port | Så att tjänsten kan lyssna på 7534 |
| `corecmd_mmap_bin_files` | Läsa in program i minnet | Tjänsten behöver läsa in sin egen programfil i minnet för att starta. `audit2allow` föreslog regeln, och jag tog med den i stället för den bredare `corecmd_exec_bin`, som inte behövdes |
| `auth_read_passwd_file`, `sssd_read_public_files`, `sssd_search_lib` | Läsa användarinformation | Tjänsten slår upp användare. Reglerna kom från `audit2allow`-utdatat |

- Jag tog medvetet inte med reglerna `corecmd_exec_bin`, `files_manage_etc_files` och `auth_etc_filetrans_shadow` som `audit2allow` föreslog. De gav för stora rättigheter, bland annat att ändra filer i `/etc`. Då hade överträdelsen inte stoppats.
- Resultat i Enforcing: `hej` fungerar och `overtrad` stoppas. Överträdelsen syns lokalt som AVC `denied { write } ... name=etc ... tclass=dir permissive=0` och i `zonvakt.log` som `'overtrad' -> nekad: Permission denied`.
- Kommandon jag använde för att läsa överträdelsen: `ausearch -m avc -c zonvakt -ts recent -i`, `audit2allow -R`, `ps -eZ`, `semanage permissive -l`.

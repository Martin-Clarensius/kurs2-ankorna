| Rad-id | Riktning | Källa | Mål | Proto/port | Lager | Regelns identifierare | Loggar? | Status |
|---|---|---|---|---|---|---|---|---|
| D1 | in | 172.20.1.2 (jump) | min server | tcp/22 | värd | nft in "D1" | nej | testad från jump: tcp/22 öppen, tcp/8080 tyst |
| D2 | in | 172.20.1.10 (ctf) | min server | tcp/22 | värd | nft in "D2" | nej | implementerad, ej testad |
| D3 | ut | min server | 185.12.64.1/.2 | tcp+udp/53 | värd (molnet släpper alltid) | nft ut "D3" | nej | testad (tcp): öppen och nekad |
| D4 | ut | min server | 2.28.43.156, 213.239.239.0/24 | udp/123 | moln + värd | nft ut "D4" | nej | implementerad, ej testad (UDP) |
| D6 | ut | min server | DHCP-servrar | udp 68→67 | värd (molnet släpper alltid) | nft ut "D6" | nej | implementerad, ej testad (UDP) |
| D7 | ut | min server | 146.75.122.132 | tcp/443 | moln + värd | nft ut "D7" | nej | testad: öppen, och tcp/80 mot 1.1.1.1 tyst |
| D8 | in | 172.20.1.10 (ctf) | min server | tcp/80 | värd | nft in "D8" | nej | tillåtet ej testat; nekad från jump testad |
| D9 | in | 172.20.1.10 (ctf) | min server | tcp/7534 | värd | nft in "D9" | nej | tillåtet ej testat; nekad från jump testad |
| F4 | ut | min server | 172.20.1.58 | tcp/6514 | värd | nft ut "F4" | nej | testad: öppen |
| F6 | in | Management 10.40.2.96/28 via eth2 | min server | tcp/22 | värd | nft in "F6" | nej | testad från management (10.40.2.99): tcp/22 öppen, tcp/8080 tyst |
| F10 | in/ut | övriga | övriga | alla | värd | policy drop + loggregel | ZON-IN-DROP / ZON-UT-DROP | testad (ut och in): nekad trafik blir tyst |

Uppdaterad 2026-11-30 (utkast av AI utifrån dagens regelverk och tester).
Borttaget: D5 (ut tcp/514) och F4 in (tcp/514). Loggarna går med TLS på tcp/6514.
Tcp/514 in testad från management (10.40.2.99): tyst.

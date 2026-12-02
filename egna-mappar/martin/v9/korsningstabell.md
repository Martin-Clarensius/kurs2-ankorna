# Korsningstabell – elev-34

Kedja `in` = inkommande, kedja `ut` = utgående.

| Flöde | Från → Till | Zon (källa → mål) | Regel | Var regeln står |
|---|---|---|---|---|
| D1 | jump 172.20.1.2 → elev-34, tcp 22 | Management → Logg/övervakning | `ip saddr 172.20.1.2 tcp dport 22 accept` | nftables, kedja `in` |
| D2 | ctf 172.20.1.10 → elev-34, tcp 22 | ctf (labbmiljöns kontrollserver, utanför zonmodellen) → Logg/övervakning | `ip saddr 172.20.1.10 tcp dport 22 accept` | nftables, kedja `in` |
| D8 | ctf → elev-34, tcp 80 | ctf (labbmiljöns kontrollserver, utanför zonmodellen) → Logg/övervakning | `... tcp dport 80 accept` | nftables, kedja `in` |
| D9 | ctf → elev-34, tcp 7534 (zonvakt) | ctf (labbmiljöns kontrollserver, utanför zonmodellen) → Logg/övervakning | `... tcp dport 7534 accept` | nftables, kedja `in` |
| F6 | Management 10.40.2.96/28 → elev-34, tcp 22, via eth2 | Management → Logg/övervakning | `iifname "eth2" ip saddr 10.40.2.96/28 tcp dport 22 accept` | nftables, kedja `in` |
| D3 | elev-34 → DNS 185.12.64.1, 185.12.64.2, port 53 | Logg/övervakning → Internet | `ip daddr {…} tcp/udp dport 53 accept` | nftables, kedja `ut` |
| D6 | elev-34 → DHCP, udp 68→67 | Logg/övervakning → nätets DHCP (utanför zonmodellen) | `udp sport 68 dport 67 accept` | nftables, kedja `ut` |
| D4 | elev-34 → NTP 2.28.43.156 och 213.239.239.0/24, udp 123 | Logg/övervakning → Internet | `... udp dport 123 accept` | nftables, kedja `ut`, och molnbrandväggen (regel 2) |
| F4 | elev-34 → loggserver 172.20.1.58, tcp 6514 | Logg/övervakning → Logg | `ip daddr 172.20.1.58 tcp dport 6514 accept` | nftables, kedja `ut` |
| D7 | elev-34 → Rocky 146.75.122.132, tcp 443 | Logg/övervakning → Internet | `ip daddr 146.75.122.132 tcp dport 443 accept` | nftables, kedja `ut`, och molnbrandväggen (regel 3; regel 1 är bredare, beslut ej fattat) |
| – | allt annat | – | `policy drop` + logg `ZON-IN-DROP ` / `ZON-UT-DROP ` | nftables, sista regeln i varje kedja |

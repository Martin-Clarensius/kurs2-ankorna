# Verifiering av borttagning av F2

## Bakgrund

Gruppen beslutade att ingen applikationsserver ska finnas i den aktuella zonmodellen. Därför ska trafikflödet F2, från Webb/DMZ till Applikation på TCP-port 80, tas bort.

Den tidigare mål-IP-adressen `10.40.2.34` tillhör ingen server i teamet.

## Genomförd ändring

Följande regel togs bort från `/etc/nftables/u41.nft`:

```text
# F2: Webb/DMZ till Application TCP 80
ip saddr 10.40.2.3 ip daddr 10.40.2.34 tcp dport 80 accept
```

Den andra TCP 80-regeln från `172.20.1.10` behölls eftersom den är en separat regel.

## Verifiering

Följande kontroller genomfördes:

1. `grep` användes för att kontrollera att F2 och `10.40.2.34` inte längre fanns i konfigurationsfilen.
2. `grep` bekräftade att den separata TCP 80-regeln fanns kvar.
3. `sudo nft -c -f /etc/nftables/u41.nft` genomfördes utan felmeddelande.
4. Konfigurationen laddades med `sudo nft -f /etc/nftables/u41.nft`.
5. `sudo nft list ruleset` visade att F2-regeln inte längre fanns i den aktiva brandväggen.
6. `sudo systemctl status nftables` visade att tjänsten var enabled och active (exited).
7. `/etc/sysconfig/nftables.conf` innehöll `include "/etc/nftables/u41.nft"`.

## Kvarstående verifiering

- Kontroll efter faktisk omstart återstår.
- Paketfångst med `tcpdump` och kontroll av `ZON-UT-DROP` behöver genomföras om det ingår i testkravet.

## Slutsats

F2 har tagits bort från konfigurationsfilen och den aktiva brandväggen. Ändringen följer gruppens beslut att inte ha någon applikationsserver. Syntaxkontrollen har godkänts och den automatiska inläsningen av konfigurationsfilen är konfigurerad.
## Testresultat – 30 november 2026

### 1. Ping-test
Kommando:
`ping -c 3 10.40.2.34`

Resultat:
- 3 paket skickades.
- 0 paket mottogs.
- 100 % paketförlust.

### 2. TCP-test
Kommando:
`curl -v --connect-timeout 5 http://10.40.2.34/`

Resultat:
- Anslutningsförsök till TCP-port 80.
- Anslutningen nådde timeout efter 5 sekunder.
- Ingen anslutning upprättades.

### 3. Brandväggslogg
Kommando:
`sudo journalctl -k --since "10 minutes ago" | grep 'ZON-UT-DROP'`

Resultat:
- Tre ICMP-paket nekades och loggades.
- Tre TCP SYN-paket till port 80 nekades och loggades.
- Källa: 10.40.2.3.
- Destination: 10.40.2.34.
- TCP-destinationport: 80.
- Tidsstämplar för TCP: 09:33:11, 09:33:12 och 09:33:14.

### 4. Paketfångst
`tcpdump` avslutades med Ctrl+C.

Resultat:
- 0 packets captured.
- 4 packets received by filter.
- 0 packets dropped by kernel.

Paketfångsten gav inte tillräcklig evidens för att visa paketen. Brandväggsloggen användes därför för att verifiera att trafiken nekades.

## Slutsats efter testerna

Testerna visar att trafik från 10.40.2.3 till 10.40.2.34 på TCP-port 80 nekas och registreras i ZON-UT-DROP. Detta stämmer med gruppens beslut att inte ha någon applikationsserver och att ta bort F2.
## Verifiering efter omstart – 30 november 2026

### 1. Omstart av servern

Servern elev-03 startades om med:

`sudo reboot`

Efter omstarten anslöt vi igen via SSH och kontrollerade brandväggens aktiva regler.

Kommando:

`sudo nft list ruleset`

Resultat:
- F2-regeln var fortfarande borttagen.
- Den gamla mål-IP-adressen `10.40.2.34` fanns inte i någon aktiv tillåt-regel.
- Input-policy var `drop`.
- Output-policy var `drop`.
- Loggregeln `ZON-UT-DROP` fanns kvar.

### 2. TCP-test efter omstart

Kommando:

`curl -v --connect-timeout 5 http://10.40.2.34/`

Resultat:
- Anslutning försökte nå `10.40.2.34:80`.
- Anslutningen nådde timeout efter cirka 5 sekunder.
- Ingen anslutning upprättades.

### 3. Kontroll av brandväggsloggen

Kommando:

`sudo journalctl -k --since "15 minutes ago" | grep 'ZON-UT-DROP'`

Tre TCP SYN-paket registrerades:

| Tid | Källa | Destination |
|---|---|---|
| 09:49:13 | 10.40.2.3 | 10.40.2.34:80 |
| 09:49:14 | 10.40.2.3 | 10.40.2.34:80 |
| 09:49:16 | 10.40.2.3 | 10.40.2.34:80 |

Samtliga registrerades med `ZON-UT-DROP`.

### 4. Paketfångst med tcpdump

Kommando:

`sudo tcpdump -ni eth2 -Q out -vvv 'dst host 10.40.2.34 and tcp dst port 80'`

Resultat:

- 0 packets captured
- 0 packets received by filter
- 0 packets dropped by kernel

Paketfångsten visade inga matchande paket. Därför används brandväggsloggen som bevis för att TCP SYN-paketen nekades.

### 5. Slutsats

Efter en faktisk omstart är F2 fortfarande borttagen från den aktiva brandväggen.

TCP-trafik från `10.40.2.3` till `10.40.2.34` på port 80 nekas och registreras i `ZON-UT-DROP`.

Resultaten följer gruppens beslut att ingen applikationsserver ska finnas i den aktuella zonmodellen.

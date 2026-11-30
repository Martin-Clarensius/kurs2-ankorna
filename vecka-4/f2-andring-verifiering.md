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

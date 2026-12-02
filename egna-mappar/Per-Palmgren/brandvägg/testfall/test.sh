  GNU nano 5.6.1                                                                                                     testa.sh
#!/usr/bin/env bash
# Läser testfall.csv rad för rad, provar en TCP-anslutning med timeout och skriver faktiskt utfall.
# Allt sparas i en loggfil med datum och tid. Avbryt med Ctrl+C – sammanfattningen visas ändå.
fil="${1:-testfall.csv}"
logg="testlogg-$(date +%Y%m%d-%H%M%S).txt"
oppen=0; tyst=0; avvisad=0; pass=0; fail=0

sammanfattning() {
echo "---------------------------------" | tee -a "$logg"
echo "Slut:     $(date '+%Y-%m-%d %H:%M:%S')" | tee -a "$logg"
echo "Öppen:    $oppen" | tee -a "$logg"
echo "Tyst:     $tyst" | tee -a "$logg"
echo "Avvisad:  $avvisad" | tee -a "$logg"
echo "PASS: $pass   FAIL: $fail" | tee -a "$logg"
echo "Logg sparad i $logg"
}

trap 'echo; echo "Avbrutet med Ctrl+C" | tee -a "$logg"; sammanfattning; exit 1' INT

echo "Start: $(date '+%Y-%m-%d %H:%M:%S')" | tee "$logg"
echo "tid,id,forvantat,faktiskt,resultat" | tee -a "$logg"
while IFS=, read -r id kalla dest port proto riktn forv _; do
start=$(date +%s%N)
timeout --foreground 3 bash -c "exec 3<>/dev/tcp/$dest/$port" 2>/dev/null
rc=$?
ms=$(( ($(date +%s%N) - start) / 1000000 ))
if [ $rc -eq 0 ]; then utfall=oppen; oppen=$((oppen+1))
elif [ $rc -eq 124 ]; then utfall=tyst; tyst=$((tyst+1))  # timeout avbröt – inget svar
else utfall=avvisad; avvisad=$((avvisad+1))                # snabbt nej: RST eller ICMP-fel
fi
if [ "$utfall" = "$forv" ]; then resultat=PASS; pass=$((pass+1))
else resultat=FAIL; fail=$((fail+1))
fi
echo "$(date +%H:%M:%S),$id,$forv,$utfall ($ms ms),$resultat" | tee -a "$logg"
done < <(tail -n +2 "$fil")
sammanfattning


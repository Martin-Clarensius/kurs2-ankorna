#!/usr/bin/env bash
# test.sh – testar brandväggsflöden från testfall.csv
# Kör: ./test.sh testfall.csv
# Nytt test = ny rad i testfall.csv. Skriptet behöver inte ändras.

fil="${1:-testfall.csv}"
jag=$(hostname -s)
protokoll="testprotokoll-$jag-$(date +%Y%m%d-%H%M%S).txt"
pass=0
fail=0

echo "Testar från $jag med $fil" | tee "$protokoll"
echo "id,forvantat,faktiskt,resultat" | tee -a "$protokoll"

while IFS=, read -r id kalla dest port proto riktn forv _; do
  [ "$kalla" != "$jag" ] && continue

  start=$(date +%s%N)
  timeout 3 bash -c "exec 3<>/dev/tcp/$dest/$port" 2>/dev/null
  rc=$?
  ms=$(( ($(date +%s%N) - start) / 1000000 ))

  if [ $rc -eq 0 ]; then utfall=oppen
  elif [ $rc -eq 124 ]; then utfall=tyst
  else utfall=avvisad
  fi

  if [ "$utfall" = "$forv" ]; then
    resultat=PASS; pass=$((pass+1))
  else
    resultat=FAIL; fail=$((fail+1))
  fi

  echo "$id,$forv,$utfall ($ms ms),$resultat" | tee -a "$protokoll"
done < <(tail -n +2 "$fil")

echo "Klart: $pass PASS, $fail FAIL" | tee -a "$protokoll"

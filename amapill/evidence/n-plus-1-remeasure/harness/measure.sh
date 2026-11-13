#!/bin/zsh
# usage: measure.sh <label>  — 같은 요청 3회, 각 요청의 HTTP 스레드 SQL 수를 statement별로 집계
S=${0:a:h}; L=$1; LOG=$S/$L.app.log
for n in 1 2 3; do
  start=$(wc -l < $LOG)
  t=$(curl -s -o $S/$L.resp$n.json -w '%{http_code} %{time_total}' -H 'X-User-Id: 9001' http://localhost:18082/medications/logs)
  sleep 1
  tail -n +$((start+1)) $LOG | grep '|http-nio' | grep 'Preparing:' > $S/$L.req$n.sql
  echo "== $L req$n  http/time: $t  items: $(python3 -c "import json,sys;d=json.load(open('$S/$L.resp$n.json'));d=d.get('data',d) if isinstance(d,dict) else d;print(len(d))" 2>/dev/null)  SQL: $(wc -l < $S/$L.req$n.sql)"
  awk -F'|' '{print $3}' $S/$L.req$n.sql | sed 's/.*persistence\.//' | sort | uniq -c | sort -rn
done

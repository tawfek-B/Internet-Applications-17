set -u

TOTAL="${1:-500}"
VICTIM="${2:-laravel2}"
URL="http://localhost:8000/api/instance"

mkdir -p evidence
OUT="evidence/failover-$(date +%H%M%S).txt"

echo "== Preparing: all instances up, nginx fresh"
docker compose start "$VICTIM" >/dev/null 2>&1
docker compose restart nginx >/dev/null 2>&1
sleep 3

echo "== Sending $TOTAL requests (20 parallel); will stop $VICTIM at ~40%"
: > "$OUT"
( seq 1 "$TOTAL" | xargs -P20 -I{} sh -c 'echo "$(curl -s --max-time 15 -w " %{http_code}" '"$URL"')"' >> "$OUT" ) &
LOAD=$!

TRIGGER=$(( TOTAL * 40 / 100 ))
while [ "$(wc -l < "$OUT")" -lt "$TRIGGER" ]; do sleep 0.02; done

echo "== Stopping $VICTIM after $(wc -l < "$OUT") requests"
docker compose stop "$VICTIM" >/dev/null 2>&1
STOPPED_AT=$(wc -l < "$OUT")

wait "$LOAD"

echo
echo "== Status codes"
awk '{print $NF}' "$OUT" | sort | uniq -c

echo
echo "== Requests handled per instance (ERR(code) = failed request)"
sed -E 's/\{"instance":"([^"]+)"\} [0-9]+$/\1/; t; s/.* ([0-9]+)$/ERR(\1)/' "$OUT" | sort | uniq -c

ERRORS=$(awk '$NF != 200' "$OUT" | wc -l)
echo
echo "== Result: $ERRORS errors out of $TOTAL requests (instance stopped at request ~$STOPPED_AT)"
echo "== Raw log: $OUT"

echo
echo "== Restoring $VICTIM"
docker compose start "$VICTIM" >/dev/null 2>&1
docker compose restart nginx >/dev/null 2>&1
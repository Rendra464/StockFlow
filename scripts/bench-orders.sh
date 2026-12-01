#!/usr/bin/env bash
# Usage: bash scripts/bench-orders.sh            (warm: 1 warm-up run per scenario)
#        WARMUP=0 bash scripts/bench-orders.sh   (cold: no warm-up)
BASE="${BASE:-http://localhost:5033/api/orders}"
RUNS=10
WARMUP="${WARMUP:-1}"
FROM=$(date -d '-90 days' +%F)
TO=$(date -d '-60 days' +%F)

echo "Date range: $FROM to $TO | warm-up: $WARMUP | runs: $RUNS"
echo "| Scenario | Median (ms) | Worst (ms) |"
echo "|---|---|---|"

measure() {
  local name="$1" query="$2" times=() i out code t
  for ((i = 0; i < WARMUP; i++)); do
    curl -s -o /dev/null "$BASE?$query"
  done
  for ((i = 0; i < RUNS; i++)); do
    out=$(curl -s -o /dev/null -w "%{http_code} %{time_total}" "$BASE?$query")
    code=${out% *}; t=${out#* }
    if [ "$code" != "200" ]; then echo "| $name | ERROR $code | - |"; return; fi
    times+=("$t")
  done
  printf '%s\n' "${times[@]}" | sort -n | awk -v name="$name" '
    { v[NR] = $1 * 1000 }
    END {
      med = (NR % 2) ? v[(NR + 1) / 2] : (v[NR / 2] + v[NR / 2 + 1]) / 2
      printf "| %s | %.0f | %.0f |\n", name, med, v[NR]
    }'
}

measure "Default page"            "page=1&pageSize=25"
measure "Deep page (page 10000)"  "page=10000&pageSize=25"
measure "Sort createdAt desc"     "sort=createdAt:desc"
measure "Sort orderNumber asc"    "sort=orderNumber:asc"
measure "Sort status asc"         "sort=status:asc"
measure "Sort totalAmount desc"   "sort=totalAmount:desc"
measure "Sort customerName asc"   "sort=customerName:asc"
measure "Filter status=Completed" "status=Completed"
measure "Filter date range"       "from=$FROM&to=$TO"
measure "Filter customerId=2734"  "customerId=2734"
measure "Search order number"     "search=ORD-202606"
measure "Search customer name"    "search=Darman"
measure "Combined"                "status=Completed&from=$FROM&to=$TO&sort=totalAmount:desc&page=2"
#!/bin/bash
# Send user CRUD requests, chatbot questions and a few simulated errors through the frontend
# Usage: ./generate-traffic.sh [rounds]   (frontend must be reachable on localhost:5000)

set -uo pipefail

ROUNDS="${1:-20}"
BASE="http://localhost:5000"

questions=(
  "What is Kubernetes in one sentence?"
  "Explain what an APM agent does."
  "Give me two tips to reduce API latency."
  "What is distributed tracing?"
  "Write a haiku about monitoring."
  "What is the difference between logs and metrics?"
)
errors=(simulate-error simulate-database-error simulate-bad-request simulate-warning simulate-business-logic-error)

for i in $(seq 1 "$ROUNDS"); do
  echo "--- round $i/$ROUNDS"

  curl -s -o /dev/null -w "list users      %{http_code}\n" "$BASE/api/v1/users"

  # The create endpoint only returns a message, so look the new id up by email
  email="load$i-$RANDOM@example.com"
  curl -s -o /dev/null -w "create user     %{http_code}\n" -X POST "$BASE/api/v1/users" \
    -H "Content-Type: application/json" \
    -d "{\"firstName\":\"Load\",\"lastName\":\"Test$i\",\"email\":\"$email\"}"
  id=$(curl -s "$BASE/api/v1/users" | grep -o "\"id\":[0-9]*,[^}]*\"email\":\"$email\"" | grep -o '^"id":[0-9]*' | cut -d: -f2)
  if [[ -n "${id:-}" ]]; then
    curl -s -o /dev/null -w "get user        %{http_code}\n" "$BASE/api/v1/users/$id"
    curl -s -o /dev/null -w "delete user     %{http_code}\n" -X DELETE "$BASE/api/v1/users/$id"
  fi

  err="${errors[$((i % ${#errors[@]}))]}"
  curl -s -o /dev/null -w "$err %{http_code}\n" "$BASE/api/v1/users/$err"

  q="${questions[$((i % ${#questions[@]}))]}"
  curl -s -m 180 -o /dev/null -w "chat            %{http_code} %{time_total}s\n" -X POST "$BASE/api/chat" \
    -H "Content-Type: application/json" -d "{\"message\":\"$q\"}"

  sleep 2
done

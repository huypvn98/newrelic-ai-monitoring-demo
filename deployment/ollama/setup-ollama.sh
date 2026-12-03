#!/bin/bash
# Deploy Ollama and pull the model used by the AI chatbot
# Usage: ./setup-ollama.sh [model]

set -euo pipefail

MODEL="${1:-llama3.2:1b}"

kubectl apply -f "$(dirname "$0")/ollama.yaml"
kubectl rollout status deployment/ollama -n default --timeout=300s

echo "=== Pulling model $MODEL ==="
kubectl exec -n default deploy/ollama -- ollama pull "$MODEL"
kubectl exec -n default deploy/ollama -- ollama list

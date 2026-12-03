#!/usr/bin/env bash
# Aplica las reglas de protección a main y develop.
# Solo funciona si el repo es público o la organización tiene plan de pago
# (GitHub Free no permite rulesets en repos privados).
# Uso: bash scripts/proteger-ramas.sh [owner/repo]
set -euo pipefail
REPO="${1:-unac-team-challenges/data-league-2026-reto-2}"

regla() { # nombre, rama, métodos de merge permitidos (JSON)
  gh api -X POST "repos/$REPO/rulesets" --input - <<JSON
{
  "name": "$1",
  "target": "branch",
  "enforcement": "active",
  "conditions": { "ref_name": { "include": ["refs/heads/$2"], "exclude": [] } },
  "rules": [
    { "type": "deletion" },
    { "type": "non_fast_forward" },
    { "type": "pull_request", "parameters": {
        "required_approving_review_count": 1,
        "dismiss_stale_reviews_on_push": true,
        "require_code_owner_review": false,
        "require_last_push_approval": true,
        "required_review_thread_resolution": true,
        "allowed_merge_methods": $3 } },
    { "type": "required_status_checks", "parameters": {
        "strict_required_status_checks_policy": false,
        "required_status_checks": [ { "context": "titulo-pr" }, { "context": "envios" } ] } }
  ]
}
JSON
}

regla proteger-main main '["merge"]'
regla proteger-develop develop '["squash","merge"]'
gh api "repos/$REPO/rulesets" --jq '.[] | "\(.name): \(.enforcement)"'

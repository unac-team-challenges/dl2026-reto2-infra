#!/usr/bin/env bash
# Clona los tres repos del Reto 2 lado a lado y activa el hook de pre-push en cada uno.
# Las rutas entre repos (../backend, ../frontend) dependen de esta disposición.
# Uso: bash scripts/setup.sh [carpeta-destino]   (por defecto: la carpeta que contiene a infra)
set -euo pipefail
ORG=unac-team-challenges
DESTINO="${1:-$(cd "$(dirname "$0")/../.." && pwd)}"
cd "$DESTINO"
for par in backend:dl2026-reto2-backend frontend:dl2026-reto2-frontend infra:dl2026-reto2-infra; do
  dir="${par%%:*}"; repo="${par##*:}"
  [ -d "$dir/.git" ] || git clone "git@github.com:$ORG/$repo.git" "$dir"
  [ -d "$dir/.githooks" ] && git -C "$dir" config core.hooksPath .githooks
done
echo "Listo en $DESTINO: backend/ frontend/ infra/"

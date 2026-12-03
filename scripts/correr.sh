#!/usr/bin/env bash
# Corre un comando con límites de CPU, memoria y prioridad según el rol,
# para que el revisor y el investigador trabajen a la vez sin congelar la laptop.
# Si el proceso pasa el tope de memoria, el sistema lo mata a él, no a la laptop.
# Uso: scripts/correr.sh revisor|investigador <comando...>
set -euo pipefail
case "${1:-}" in
  revisor)      MEM=5G; CPU=1000%; HILOS=10; NICE=5 ;;
  investigador) MEM=3G; CPU=400%;  HILOS=4;  NICE=15 ;;
  *) echo "uso: $0 revisor|investigador comando..." >&2; exit 2 ;;
esac
shift
export DL_HILOS=$HILOS OMP_NUM_THREADS=$HILOS
exec systemd-run --user --scope -q -p MemoryMax=$MEM -p MemorySwapMax=0 -p CPUQuota=$CPU \
  --setenv=DL_HILOS=$HILOS --setenv=OMP_NUM_THREADS=$HILOS nice -n $NICE "$@"

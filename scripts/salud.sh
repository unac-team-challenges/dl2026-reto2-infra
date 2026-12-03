#!/usr/bin/env bash
# Estado físico de la laptop antes de lanzar trabajo pesado.
# Salida: 0 = OK (adelante) · 1 = PRECAUCIÓN (no lanzar nada nuevo) · 2 = CRÍTICO (parar lo propio)
# Uso: scripts/salud.sh            una lectura
#      until scripts/salud.sh -q; do sleep 30; done   esperar a que se enfríe
set -uo pipefail
q=${1:-}
hw() { for d in /sys/class/hwmon/hwmon*; do [ "$(cat "$d/name" 2>/dev/null)" = "$1" ] && cat "$d/temp1_input" 2>/dev/null && return; done; echo 0; }
cpu=$(( $(hw k10temp) / 1000 )); gpu=$(( $(hw amdgpu) / 1000 )); ssd=$(( $(hw nvme) / 1000 ))
ram=$(( $(awk '/MemAvailable/{print $2}' /proc/meminfo) / 1024 ))
carga=$(cut -d' ' -f1 /proc/loadavg); nucleos=$(nproc)
bat=$(cat /sys/class/power_supply/BAT0/capacity 2>/dev/null || echo 100)
est=$(cat /sys/class/power_supply/BAT0/status 2>/dev/null || echo Unknown)
nivel=0; motivo=""
alerta() { [ "$1" -gt "$nivel" ] && nivel=$1; motivo="$motivo $2;"; }
[ "$cpu" -ge 92 ] && alerta 2 "CPU ${cpu}°C" || { [ "$cpu" -ge 85 ] && alerta 1 "CPU ${cpu}°C"; }
[ "$ssd" -ge 78 ] && alerta 2 "SSD ${ssd}°C" || { [ "$ssd" -ge 70 ] && alerta 1 "SSD ${ssd}°C"; }
[ "$ram" -lt 1024 ] && alerta 2 "RAM libre ${ram} MB" || { [ "$ram" -lt 2048 ] && alerta 1 "RAM libre ${ram} MB"; }
[ "$est" = Discharging ] && [ "$bat" -lt 20 ] && alerta 2 "batería ${bat}% sin cargador"
[ "$est" = Discharging ] && [ "$bat" -lt 40 ] && alerta 1 "batería ${bat}% sin cargador"
estado=(OK PRECAUCIÓN CRÍTICO)
[ "$q" = -q ] || echo "${estado[$nivel]} | CPU ${cpu}°C GPU ${gpu}°C SSD ${ssd}°C | RAM libre ${ram} MB | carga ${carga}/${nucleos} | batería ${bat}% ${est} |${motivo:- sin alertas}"
exit $nivel

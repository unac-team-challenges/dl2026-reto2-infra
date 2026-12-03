# Cuidado del equipo físico

Objetivo: usar la laptop al máximo **seguro**. Congelarla o recalentarla cuesta más tiempo del que ahorra.

## Equipo

CPU AMD de 16 hilos, 13 GB de RAM, SSD NVMe. Sensores: `k10temp` (CPU), `amdgpu` (GPU), `nvme` (disco), batería `BAT0`.

## Antes de cada trabajo pesado

```bash
scripts/salud.sh          # 0 = OK · 1 = PRECAUCIÓN · 2 = CRÍTICO
```

| Estado | Umbral | Qué hacer |
|---|---|---|
| OK | CPU < 85 °C, SSD < 70 °C, RAM libre ≥ 2 GB | Lanzar el trabajo con `scripts/correr.sh <rol> …` |
| PRECAUCIÓN | CPU 85–91 °C, SSD 70–77 °C, RAM libre 1–2 GB, batería < 40 % sin cargador | No lanzar nada nuevo. Esperar: `until scripts/salud.sh -q; do sleep 30; done` |
| CRÍTICO | CPU ≥ 92 °C, SSD ≥ 78 °C, RAM libre < 1 GB, batería < 20 % sin cargador | Pausar los procesos **propios** (`kill -STOP <pid>`) y avisar al humano. Reanudar con `kill -CONT <pid>` cuando vuelva a OK |

## Límites por rol

`scripts/correr.sh` pone a cada proceso tope de memoria, de CPU y de prioridad. Si un proceso pasa su tope de memoria, el sistema lo mata a él y no congela la laptop.

| Rol | Hilos | Memoria | Prioridad (`nice`) |
|---|---|---|---|
| Revisor | 10 | 5 GB | 5 |
| Investigador | 4 | 3 GB | 15 |

Referencia medida: `pipeline.py enviar` usa 665 MB como máximo y tarda 19 s con 6 hilos.

- **Un solo trabajo pesado a la vez por rol.**
- Nada de `local[*]` ni de `n_jobs=-1`: siempre `DL_HILOS`.

## Procesos que se pueden cerrar

| Se puede | No se puede, nunca |
|---|---|
| Procesos lanzados por el propio agente en esta sesión | El navegador, el editor, la terminal del otro rol |
| Procesos huérfanos de este repo: Python con ruta `/home/josue/dataleague` que ningún rol esté usando, tras comprobarlo con `ps -o pid,etime,cmd` | Procesos de otros proyectos, servicios del sistema, `podman` |
| Corridas propias repetidas o colgadas | Cualquier cosa que no se pueda identificar |

Antes de cerrar un proceso que no sea propio: anotar PID, comando y motivo en el chat y pedir el OK del humano.

## Para el humano

- Corridas largas: laptop con cargador y sobre una superficie dura y ventilada.
- Si la laptop se pone lenta: `scripts/salud.sh` y `htop`, y avisar al agente.

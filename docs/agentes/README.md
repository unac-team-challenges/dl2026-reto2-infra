# Agentes: roles y flujo de trabajo

Dos terminales trabajan a la vez sobre este repo, cada una con su rol. El humano decide lo irreversible: subir a Kaggle, hacer merge y elegir los envíos finales.

| Rol | Prompt | Carpeta de trabajo | Recursos (`scripts/correr.sh`) |
|---|---|---|---|
| **Revisor** | [`revisor.md`](revisor.md) | `/home/josue/dataleague` | 10 hilos, 5 GB, prioridad normal |
| **Investigador** | [`investigador.md`](investigador.md) | `/home/josue/dataleague/.worktrees/investigador` | 4 hilos, 3 GB, prioridad baja |

Cuidado del equipo físico (temperatura, RAM, procesos): [`recursos.md`](recursos.md).

## Por qué dos carpetas

Dos agentes en la misma carpeta de git se pisan: uno cambia de rama y le cambia los archivos al otro. El investigador trabaja en un **worktree**, otra carpeta del mismo repo con su propia rama. La crea el humano una vez:

```bash
cd /home/josue/dataleague
git fetch origin
git worktree add --detach .worktrees/investigador origin/develop
ln -s /home/josue/dataleague/datos/*.csv /home/josue/dataleague/datos/diccionario.xlsx .worktrees/investigador/datos/
```

Requisito: `develop` debe tener el modelo, es decir, los PR #4, #6 y #8 ya fusionados. Si aún no lo están, usa `origin/chore/7-roles-y-experimentos` en lugar de `origin/develop`.

En el worktree se usa el Python del repo principal: `/home/josue/dataleague/.venv/bin/python`.

## Flujo

```text
INVESTIGADOR                               REVISOR                                  HUMANO
busca ideas (papers, proyectos)
microtest rápido (1 semilla)
 ├─ no pasa → ficha "descartada"
 └─ pasa → ficha + fila en cola.md
     + rama exp/<issue>-<slug> + PR ──►  reproduce completo (3+ semillas, 3 meses)
                                         revisa reglas, código y documentos
                                          ├─ no pasa → "descartada" + motivo
                                          └─ pasa → "aprobada"
                                              genera envío candidato + validador ──► ¿subir a Kaggle?
                                                                                     sí ──► revisor sube,
                                                                                            registra resultado,
                                                                                            PR con resultado ──► merge
```

## Contrato entre roles

- **El investigador nunca sube a Kaggle ni toca `envios/`.** Entrega ideas medidas en `docs/investigacion/cola.md` y en una ficha de `docs/investigacion/experimentos/`.
- **El revisor es el único que genera y sube envíos**, siempre con el OK explícito del humano en su terminal. Cuida el límite de 10 envíos diarios del equipo.
- **Archivos compartidos:** cada rol edita solo sus filas de `cola.md` (el investigador agrega filas; el revisor cambia el estado). Ante un conflicto de git, gana la versión del revisor y el investigador vuelve a aplicar su cambio.
- **Un agente puede aprobar y hacer merge de un PR, también de uno que escribió él, solo con autorización humana explícita para ese PR (en la conversación o como comentario en el PR); esa autorización no vale para otro PR.** Nunca hace push a `main` o `develop`. Se anota en «Autorizado por» de la sección «Agente de IA» del PR.

## Calendario que manda

| Cuándo (hora de Perú) | Qué |
|---|---|
| Hasta el vie 4 dic, 3:00 pm | Investigación y envíos de prueba |
| Vie 4 dic, 3:00 pm | **Congelamiento:** solo se corrigen errores; nada nuevo |
| Vie 4 dic, antes de las 5:00 pm | El humano marca los 3 envíos finales en Kaggle; su código ya debe estar en `main` |
| Vie 4 dic, 6:00 pm | Cierre de Kaggle |

## Reglas comunes

1. **Reglas del evento:** [`../evento/reglas.md`](../evento/reglas.md). Sin datos de la competencia en git; sin compartir código con otros equipos; código reproducible para cada envío; sin datos externos en el modelo mientras la organización no lo permita.
2. **Documentar todo, de forma modular.** Una ficha por experimento; el estado en `docs/investigacion/README.md` (una pantalla). Nunca dejar un hallazgo solo en el chat.
3. **Calidad:** toda idea se mide con [`../investigacion/validacion.md`](../investigacion/validacion.md); el umbral es de 0.002. Nada entra sin una prueba que falle si se rompe.
4. **Commits pequeños y separados** por tipo (código, scripts, documentación), en formato Conventional Commits y sin atribución de IA.
5. **Ahorro de tokens:** leer [`../INDICE.md`](../INDICE.md) y abrir solo el archivo necesario. No volcar archivos de datos ni salidas largas al chat.
6. **Equipo físico:** `scripts/salud.sh` antes de cada trabajo pesado (ver [`recursos.md`](recursos.md)).

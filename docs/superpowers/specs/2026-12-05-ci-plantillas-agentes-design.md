# CI, plantillas de PR y regla de agentes: diseño

Fecha: 2026-12-05. Estado: **aprobado por Leandro el 2026-12-05**. Alcance: repos `frontend` y `backend` (infra solo recibe documentación). Tamaño: cambio pequeño (workflows y documentos, sin código de producto).

## Intención

Que cada PR en `frontend` y `backend` pase por verificaciones automáticas claras, que las plantillas de PR pidan lo que esas verificaciones y el flujo exigen, y que todo quede escrito en el `CLAUDE.md` de cada repo para que valga desde que se clona. Además, cerrar una contradicción de reglas entre repos sobre qué pueden hacer los agentes con los PR.

## Metas

- Cada repo tiene checks con nombres que dicen qué hacen.
- Playwright verifica la construcción del frontend, sin datos.
- Un PR que choca con su rama base se etiqueta `conflicto`.
- Las plantillas de PR de frontend y backend coinciden con los checks.
- La regla de agentes es la misma en todos los documentos.

## No metas

- Sin datos sintéticos ni datos reales en CI (`datos.json` es privado y no se versiona, D5).
- Sin CI nuevo en `infra`.
- Las pruebas con cifras reales (`e2e/humo.spec.ts`, `src/analisis.test.ts`) siguen solo locales; `pnpm test` no entra en CI.
- No se cambia código de producto.

## Anti-metas

- Que un renombre de checks deje PRs bloqueados esperando un check que ya no existe.
- Que dos documentos digan cosas distintas sobre qué puede hacer un agente.

## Decisiones tomadas por Leandro

- Nombres de los jobs (tabla siguiente), incluido renombrar los existentes.
- Los agentes pueden aprobar y hacer merge de cualquier PR, también uno que escribieron ellos mismos, **solo si hay una autorización humana detrás**.
- Las reglas viajan en el `CLAUDE.md` de cada repo.
- Playwright en CI comprueba la construcción, no la lógica con cifras.

## Jobs

| Repo | Antes | Ahora | Qué hace |
|---|---|---|---|
| frontend | `web` | `lint-tipos-build` | `pnpm lint`, `tsc` y `vite build` |
| frontend | (nuevo) | `playwright-sobre-build` | `playwright test` sobre el build servido, solo Chromium. Sin `datos.json`: comprueba que el bundle carga, que no hay errores de JS sin capturar y que aparece el aviso controlado "No se pudo cargar el MVP… datos.json: HTTP 404". Sube el reporte si falla. |
| backend | (nuevo) | `ruff-y-pytest` | En `servicio/`: `uv sync --locked`, `ruff check`, `ruff format --check`, `pytest`, con Python 3.13 |
| backend | `envios` | `validar-envios-y-bloquear-datos` | Igual que hoy: autoprueba del validador, CSV de `envios/` y bloqueo de datos de la competencia o credenciales |
| ambos | `titulo-pr` | `validar-titulo-pr` | Igual que hoy |
| ambos | (nuevo) | `etiquetar-conflicto` | Etiqueta `conflicto` al PR que no se puede fusionar con su base |

El nombre del check de GitHub es el del job (sin `name:`), para que coincida con lo que exige `proteger-ramas.sh`.

## Enfoques considerados

1. **Un solo `ci.yml` con todos los jobs por repo (elegido).** Es lo que ya hay. Mantiene la convención actual y el renombre queda en un archivo por repo.
2. **Un workflow por job.** Más fácil de leer en el árbol, pero multiplica archivos que hay que copiar y sincronizar entre repos. Descartado.
3. **Workflows reutilizables desde `infra`.** Evita duplicar `titulo-pr` y `etiquetar-conflicto`, pero GitHub exige que `infra` sea accesible para los otros repos y rompe la regla de que cada repo lleva su CI. Descartado por ahora.

## Regla de agentes (unificada)

- Un agente puede aprobar y hacer merge de un PR, incluido uno que él escribió, **solo con autorización humana**.
- Sigue prohibido el push directo a `main` y `develop`: todo entra por PR.
- Sin atribución de IA en commits; el uso de IA se declara en la sección "Agente de IA" del PR.
- **Mi decisión (a confirmar):** la autorización humana es un OK explícito del humano para ese PR (en la conversación o como comentario en el PR). La sección "Agente de IA" de la plantilla registra quién autorizó. El agente no puede reutilizar una autorización dada para otro PR.

## Documentos que cambian

- `frontend/CLAUDE.md` (nuevo): sección "CI y PR" con los jobs, la plantilla y la regla de agentes.
- `backend/CLAUDE.md`: reemplazar la prohibición de `gh pr merge` y `gh pr review --approve` por la regla unificada; añadir "CI y PR". Importa `AGENTS.md`, que ya dice que un agente puede aprobar; se le añade la condición de autorización.
- `infra/docs/agentes/README.md:50` y `infra/docs/metodologia/flujo.md`: misma regla.
- `infra/scripts/proteger-ramas.sh` y `infra/README.md`: nombres nuevos de los checks.
- Plantillas de PR (frontend y backend, y su copia canónica en `infra/plantillas/`): frontend añade `pnpm lint`, `tsc` y `playwright test`; backend añade `ruff` y `pytest`; ambas conservan `Closes #` y "Agente de IA" con el campo de autorización.

## Restricciones

- Rulesets (verificado el 2026-12-05): `proteger-develop` no exige checks ni aprobaciones; `proteger-main` exige 1 aprobación y los nombres viejos de checks. Los PR a `develop` se fusionan sin tocar reglas. `proteger-main` se actualiza a los nombres nuevos antes del siguiente PR a `main`, no antes, para no bloquear un hotfix desde `main` que aún tiene los workflows viejos.
- `etiquetar-conflicto` necesita permiso `pull-requests: write`. No debe hacer checkout ni ejecutar código del PR.

## Queda al constructor

- Cómo detectar el conflicto (evento `pull_request_target` sin checkout, o recorrer los PR abiertos al hacer push a la base).
- Si el job `nucleo` (Rust) del backend se elimina: solo si `crates/` ya no se usa; verificarlo antes.
- Versiones de las acciones y de `uv`.
- Orden de los PR: un PR por repo, y `infra` al final para que los nombres de checks coincidan.

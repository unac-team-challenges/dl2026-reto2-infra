# CI, plantillas de PR y regla de agentes: plan de implementación

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Renombrar y ampliar los checks de `frontend` y `backend`, añadir Playwright de construcción y etiquetado de conflictos, ajustar plantillas de PR y unificar la regla de agentes en los `CLAUDE.md` y en infra.

**Architecture:** Un PR por repo (frontend, backend, infra), cada uno con su issue y su rama `ci/<issue>-<slug>` desde `develop`. Cada repo conserva un solo `ci.yml`; el nombre del check de GitHub es el id del job (sin `name:`). Infra va al final y guarda las copias canónicas.

**Tech Stack:** GitHub Actions, pnpm 12.26.0 + Node 24, Playwright 1.65.2 (Chromium), uv + ruff + pytest (Python 3.13), `gh` CLI, `actions/github-script`.

**Spec:** `infra/docs/superpowers/specs/2026-12-05-ci-plantillas-agentes-design.md`. Leerlo antes de empezar.

## Global Constraints

- Nombres de jobs (exactos): `lint-tipos-build`, `playwright-sobre-build` (frontend); `ruff-y-pytest`, `validar-envios-y-bloquear-datos` (backend); `validar-titulo-pr` y `etiquetar-conflicto` (ambos).
- Sin datos de la competencia ni `datos.json` en CI, ni reales ni sintéticos (D5). `pnpm test` y `e2e/humo.spec.ts` no entran en CI.
- Sin CI nuevo en infra. Sin cambios de código de producto.
- Regla de agentes, texto único: «Un agente puede aprobar y hacer merge de un PR, también de uno que escribió él, solo con autorización humana explícita para ese PR (en la conversación o como comentario en el PR); esa autorización no vale para otro PR. Nunca hace `git push` a `main` ni a `develop`.»
- Sin `Co-Authored-By` ni «Generated with Claude Code» en commits ni PRs: las reglas de los repos mandan sobre la atribución por defecto de la herramienta. El uso de IA se declara en la sección «Agente de IA» del PR.
- Flujo de cada repo: issue (plantilla *Tarea*, con criterio de aceptación) → rama `ci/<issue>-<slug>` desde `develop` (`gh issue develop N --base develop --name ci/N-slug`) → PR contra `develop` con `Closes #N` y título `ci(alcance): descripción en minúscula`. Nunca push a `main` ni `develop`.
- Trabajar en `git worktree` desde `origin/develop` (en `/tmp/claude-1000/s/667136391444/scratchpad/wt/`): `backend` está en `feat/11-servicio-fastapi` y `frontend` en `docs/19-quitar-rust`, con trabajo ajeno; no tocarlos.
- **Crear los PR, no hacer merge.** El merge y el cambio de reglas en GitHub los autoriza el humano (Task 4).
- Mensajes de commit y texto de PR en español.

## Review Focus

1. Con `public/datos.json` presente en local, el test de construcción debe pasar igual: intercepta `datos.json` y devuelve 404. (Task 1)
2. `vite preview` responde `index.html` con 200 a rutas inexistentes; sin interceptar, el aviso diría «Unexpected token <» y no «HTTP 404». (Task 1)
3. Al renombrar checks, `proteger-main` (en los 3 repos) sigue exigiendo los nombres viejos y el próximo PR `develop → main` o `fix/*` → `main` quedaría bloqueado. `proteger-develop` no exige checks ni aprobaciones (verificado el 2026-12-05), así que los PR a `develop` no se bloquean. (Task 4)
4. `etiquetar-conflicto` debe quitar la etiqueta cuando el conflicto se resuelve, y no debe hacer checkout ni ejecutar código del PR. (Task 1)
5. `ruff-y-pytest` no debe depender de Ollama ni de `datos.json`: si `pytest` los necesita, el job falla en CI aunque pase en local. (Task 2)

## Estructura de archivos

| Repo | Crea | Modifica |
|---|---|---|
| frontend | `.github/workflows/etiquetar-conflicto.yml`, `e2e/construccion.spec.ts`, `CLAUDE.md` | `.github/workflows/ci.yml`, `.github/workflows/titulo-pr.yml`, `.github/pull_request_template.md` |
| backend | `.github/workflows/etiquetar-conflicto.yml` (copia idéntica) | `.github/workflows/ci.yml`, `.github/workflows/titulo-pr.yml`, `.github/pull_request_template.md`, `CLAUDE.md`, `AGENTS.md` (líneas 10 y 44), `README.md` (línea 72) |
| infra | `plantillas/workflows/etiquetar-conflicto.yml`, spec y plan (ya escritos, sin commit) | `plantillas/workflows/titulo-pr.yml`, `.github/workflows/titulo-pr.yml`, `plantillas/pull_request_template.md`, `scripts/proteger-ramas.sh`, `README.md`, `docs/agentes/README.md:50`, `docs/metodologia/flujo.md:50,54` |

---

### Task 1: Frontend

**Files:** los de la tabla.

**Interfaces:**
- Produces: `etiquetar-conflicto.yml` (se copia byte a byte en Tasks 2 y 3), la plantilla de PR del frontend y el texto de la sección «CI y PR».

- [ ] **Step 1: Issue y rama.** `gh issue create -R unac-team-challenges/dl2026-reto2-frontend` con la plantilla *Tarea*: título «ci: renombrar checks, Playwright de construcción y etiqueta de conflicto»; criterio de aceptación: «`lint-tipos-build` y `playwright-sobre-build` en verde en un PR de prueba; `etiquetar-conflicto` etiqueta un PR con conflicto». Luego `gh issue develop N --base develop --name ci/N-ci-frontend`, y `git worktree add <scratchpad>/wt/frontend origin/ci/N-ci-frontend` (rama local con el mismo nombre).

- [ ] **Step 2: Escribir el test que falla, `e2e/construccion.spec.ts`.**

```ts
import { expect, test } from "@playwright/test";

test("construcción: el bundle arranca y avisa que falta datos.json", async ({ page }) => {
  const errores: string[] = [];
  const fallos: string[] = [];
  page.on("pageerror", (e) => errores.push(e.message));
  page.on("requestfailed", (r) => fallos.push(r.url()));
  await page.route("**/datos.json", (r) => r.fulfill({ status: 404, body: "" }));
  await page.goto("/");
  await expect(page.getByRole("alert")).toContainText("datos.json: HTTP 404");
  expect(errores).toEqual([]);
  expect(fallos).toEqual([]);
});
```

- [ ] **Step 3: Ejecutarlo.** `pnpm install --frozen-lockfile && pnpm build && pnpm exec playwright install chromium && pnpm exec playwright test construccion` (en local puede usarse `NAVEGADOR=/usr/bin/brave`). Esperado: 1 passed, con y sin `public/datos.json` presente (Review Focus 1). Para ver que el test detecta fallos, cambiar `404` por `500` en la aserción: debe fallar; revertir.

- [ ] **Step 4: Editar `.github/workflows/ci.yml`.** Renombrar el job `web` a `lint-tipos-build` (mismos pasos). Añadir el job `playwright-sobre-build` con los mismos pasos de checkout, pnpm y Node, y luego: `pnpm install --frozen-lockfile`, `pnpm build`, `pnpm exec playwright install --with-deps chromium`, `pnpm exec playwright test construccion --reporter=line,html`, y `actions/upload-artifact` de `frontend/playwright-report` con `if: failure()`. Usar la última versión mayor de `upload-artifact`.

- [ ] **Step 5: Renombrar en `titulo-pr.yml`** el job `titulo-pr` a `validar-titulo-pr` (el cuerpo no cambia).

- [ ] **Step 6: Crear `.github/workflows/etiquetar-conflicto.yml`.** Disparadores: `pull_request_target` (`opened`, `reopened`, `synchronize`) y `push` a `develop` y `main`. Permisos: `contents: read`, `pull-requests: write`, `issues: write`. Un solo job `etiquetar-conflicto` con `actions/github-script` y **sin checkout**: lista los PR abiertos afectados (el del evento, o los de base = rama del push), espera hasta 5 intentos de 3 s a que `mergeable` deje de ser `null`, añade la etiqueta `conflicto` si `mergeable === false` o la quita si es `true`, y la crea con color `d73a4a` si no existe.

- [ ] **Step 7: Plantilla de PR** `.github/pull_request_template.md`: sustituir la línea de «Cómo se probó» por `- [ ] \`pnpm lint\`, \`pnpm exec tsc --noEmit\` y \`pnpm exec playwright test construccion\` en verde`; conservar las demás. En «Agente de IA» añadir una línea: `Autorizado por: <persona y dónde lo dijo>`, para cuando un agente aprueba o fusiona.

- [ ] **Step 8: Crear `CLAUDE.md`** con: «Responde en español.», «No agregues `Co-Authored-By` ni "Generated with Claude Code" en commits o PRs.», y la sección «CI y PR»: los cuatro checks con una línea cada uno, los comandos locales previos al PR (`pnpm lint`, `pnpm exec tsc --noEmit`, `pnpm build`, `pnpm exec playwright test construccion`), que `pnpm test` y `pnpm e2e` necesitan `public/datos.json` y no entran en CI (D5), la plantilla de PR, y la regla de agentes (texto de Global Constraints).

- [ ] **Step 9: Verificar y abrir el PR.** `pnpm lint` y `pnpm exec tsc --noEmit` en verde; `git commit` por tipo (`ci(frontend): ...`, `docs(frontend): ...`), `git push -u origin ci/N-ci-frontend`, `gh pr create` contra `develop` con título `ci(frontend): renombra checks, añade playwright de construcción y etiqueta de conflicto` y `Closes #N`. Esperar los checks: `gh pr checks`. Esperado: `lint-tipos-build`, `playwright-sobre-build` y `validar-titulo-pr` en verde; los jobs de reglas aparecerán «esperando» por los nombres viejos hasta la Task 4.

- [ ] **Step 10: Probar `etiquetar-conflicto`** con un PR de prueba: dos ramas desde `develop` que editan la misma línea de `README.md`, PR de la segunda contra la primera (o contra `develop` tras fusionar la primera en una rama temporal). Esperado: etiqueta `conflicto` al abrir, y desaparece al resolverlo. Cerrar el PR de prueba y borrar sus ramas. Nota: el workflow con `pull_request_target` usa el archivo de la rama base, así que solo funciona cuando el PR de la Task 1 esté fusionado; hasta entonces probar solo el disparador `push` y dejar la prueba completa pendiente, y decirlo en el reporte.

---

### Task 2: Backend

**Files:** los de la tabla.

**Interfaces:**
- Consumes: `etiquetar-conflicto.yml` de Task 1, copiado sin cambios.
- Produces: la plantilla de PR del backend y la sección «CI y PR».

- [ ] **Step 1: Issue y rama** como en Task 1, en `dl2026-reto2-backend`: título «ci: renombrar checks, etiqueta de conflicto y job de ruff y pytest»; rama `ci/N-ci-backend`; worktree en `<scratchpad>/wt/backend`.

- [ ] **Step 2: Renombrar jobs.** En `ci.yml`, `envios` → `validar-envios-y-bloquear-datos` (pasos intactos). En `titulo-pr.yml`, `titulo-pr` → `validar-titulo-pr`. Copiar `etiquetar-conflicto.yml` de Task 1.

- [ ] **Step 3: Job `ruff-y-pytest`: decidir si entra.** `servicio/` vive solo en la rama `feat/11-servicio-fastapi` (no está en `develop` al escribir este plan). Comprobar con `git ls-tree origin/develop servicio/`. Si no está, **no añadir el job**: dejarlo para un segundo PR cuando #11 se fusione, y decirlo en el reporte. Si está, seguir con el Step 4.

- [ ] **Step 4 (solo si `servicio/` está en `develop`): verificar y añadir el job.** En `servicio/`, sin Ollama ni `datos.json`: `uv sync --locked && uv run ruff check . && uv run ruff format --check . && uv run pytest`. Esperado: todo en verde (Review Focus 5); si `pytest` necesita Ollama o datos, parar y preguntar. Añadir el job `ruff-y-pytest` a `ci.yml`: checkout, `astral-sh/setup-uv` (última versión mayor), esos cuatro comandos con `working-directory: servicio`, Python 3.13 vía `uv`.

- [ ] **Step 5: Plantilla de PR.** En «Cómo se probó» conservar `validar_envio.py --prueba` y añadir `- [ ] \`uv run ruff check .\` y \`uv run pytest\` en \`servicio/\` en verde` (esta línea solo si el job entró). Añadir `Autorizado por:` en «Agente de IA», igual que en frontend.

- [ ] **Step 6: Documentos.** `CLAUDE.md`: reemplazar la línea 4 por la regla de agentes (texto de Global Constraints) y añadir la sección «CI y PR» con los checks, los comandos locales y la plantilla. `AGENTS.md` líneas 10 y 44: añadir «solo con autorización humana para ese PR». `README.md` línea 72: describir los jobs reales (`validar-envios-y-bloquear-datos`, `validar-titulo-pr`, `etiquetar-conflicto`, y `ruff-y-pytest` si entró) y quitar «compilación del workspace y pruebas unitarias del núcleo».

- [ ] **Step 7: Verificar y abrir el PR.** Mismo procedimiento que Task 1 Step 9 (`ci(backend): ...`, `Closes #N`). Esperado: `validar-envios-y-bloquear-datos` y `validar-titulo-pr` en verde (más `ruff-y-pytest` si entró).

---

### Task 3: Infra

**Files:** los de la tabla.

**Interfaces:**
- Consumes: los archivos finales de Tasks 1 y 2 (copias canónicas).

- [ ] **Step 1: Issue y rama** en `dl2026-reto2-infra`: «ci: sincronizar plantillas, nombres de checks y regla de agentes»; rama `ci/N-ci-infra`; worktree en `<scratchpad>/wt/infra`. Incluir en la rama el spec y este plan (hoy sin commit en `infra/docs/superpowers/`).

- [ ] **Step 2: Copias canónicas.** Copiar a `plantillas/workflows/`: `etiquetar-conflicto.yml` y `titulo-pr.yml` (ya renombrado). Aplicar el mismo renombre a `.github/workflows/titulo-pr.yml` de infra. `plantillas/pull_request_template.md` queda como copia de la plantilla del **backend** (así lo era hasta hoy); comprobar con `diff` que coincide con la del backend.

- [ ] **Step 3: `scripts/proteger-ramas.sh` y `README.md`.** Cambiar los ejemplos y la línea de checks requeridos: backend `validar-titulo-pr` y `validar-envios-y-bloquear-datos`; frontend `validar-titulo-pr` y `lint-tipos-build`; infra `validar-titulo-pr`. `docs/metodologia/flujo.md:50`: `titulo-pr` → `validar-titulo-pr`.

- [ ] **Step 4: Regla de agentes.** `docs/agentes/README.md:50`: sustituir «Ningún agente aprueba ni hace merge…» por la regla (texto de Global Constraints). `docs/metodologia/flujo.md:54`: añadir «solo con autorización humana para ese PR» y arreglar el enlace roto `../../AGENTS.md` (infra no tiene `AGENTS.md`; apuntar a `docs/agentes/README.md`).

- [ ] **Step 5: Verificar y abrir el PR.** `bash -n scripts/proteger-ramas.sh`; `grep -rn "titulo-pr\b\|envios\b.*web" README.md scripts docs` no debe dejar nombres viejos (salvo `titulo-pr.yml` como nombre de archivo). Commit, push y `gh pr create` (`ci(infra): ...`, `Closes #N`). Esperado: `validar-titulo-pr` en verde.

---

### Task 4: Reglas de GitHub (requiere confirmación del humano)

**Files:** ninguno; cambia solo `proteger-main` de backend (28823988), frontend (28824000) e infra (28824008). `proteger-develop` no exige checks y no se toca.

- [ ] **Step 1: Leer** cada ruleset con `gh api repos/<repo>/rulesets/<id>` y anotar los contextos exigidos.
- [ ] **Step 2: Pedir confirmación** al humano, mostrándole el cambio exacto por ruleset (`titulo-pr` → `validar-titulo-pr`, `envios` → `validar-envios-y-bloquear-datos`, `web` → `lint-tipos-build`). **No ejecutar sin su sí**: es un cambio de reglas de repos compartidos. Hacerlo cuando los tres PR estén fusionados en `develop` y justo antes del siguiente PR a `main`; si se hace antes, un hotfix `fix/*` desde `main` (que aún tiene los workflows viejos) quedaría bloqueado.
- [ ] **Step 3: Aplicar** con `gh api -X PUT repos/<repo>/rulesets/<id> --input -` solo cuando el humano diga cuándo (antes del siguiente PR a `main`), cambiando únicamente los nombres de los contextos. Los jobs nuevos (`playwright-sobre-build`, `ruff-y-pytest`, `etiquetar-conflicto`) **no** se exigen en esta tanda.
- [ ] **Step 4: Verificar.** `gh pr checks` en cada PR: los checks exigidos aparecen resueltos y el PR queda fusionable. Reportar cada ruleset cambiado.

---

## Autorrevisión

- **Cobertura del spec:** jobs y nombres (Tasks 1-2), Playwright sin datos (Task 1), etiqueta de conflicto (Tasks 1-2), plantillas (Tasks 1-3), `CLAUDE.md` de cada repo (Tasks 1-2), regla de agentes en los cuatro documentos (Tasks 1-3), `proteger-ramas.sh` y README de infra (Task 3), riesgo de rulesets (Task 4).
- **Desviaciones del spec, a decir al humano:** (a) se renombra también `titulo-pr` en el `.github` de infra y su plantilla, para que no se desincronicen; (b) `ruff-y-pytest` puede quedar para un segundo PR si `servicio/` aún no está en `develop`; (c) el job `nucleo` del backend ya no existe en `develop`, no hay nada que eliminar.
- **Consistencia de nombres:** los seis ids de job son los mismos en la tabla de Global Constraints, en cada Task y en `proteger-ramas.sh`.

# dl2026-reto2-infra

Flujo de trabajo, roles de los agentes, plantillas y scripts compartidos del **Reto 2** de [Data League 2026](https://data-league-2026.web.app/).

Es la **infraestructura** de un proyecto en tres repos:

| Repo | Qué contiene |
|---|---|
| [dl2026-reto2-backend](https://github.com//) | Modelo, envíos, núcleo en Rust y exportador de `datos.json` |
| [dl2026-reto2-frontend](https://github.com//) | MVP: web React + three.js y app de escritorio Tauri |
| **dl2026-reto2-infra** (este) | Flujo, plantillas, scripts y protección de ramas |

## Empezar

Clona este repo y deja los tres lado a lado:

```bash
git clone git@github.com:/.git infra
bash infra/scripts/setup.sh        # clona backend/ y frontend/ junto a infra/ y activa el hook de pre-push
```

Resultado:

```text
carpeta/
├─ backend/
├─ frontend/
└─ infra/
```

## Qué hay aquí

```text
scripts/setup.sh           clona los tres repos lado a lado
scripts/salud.sh           temperatura, RAM y batería (0 ok · 1 precaución · 2 crítico)
scripts/correr.sh          límites de CPU y memoria por rol: correr.sh <revisor|investigador> <comando>
scripts/proteger-ramas.sh  reglas de protección de main y develop: proteger-ramas.sh owner/repo
.githooks/pre-push         bloquea push directo a main y develop
plantillas/                PR, issues y titulo-pr.yml: copias canónicas para cada repo
docs/metodologia/          flujo de ramas y PR, registro de envíos
docs/agentes/              roles (revisor, investigador) y cuidado del equipo físico
```

## Flujo en una línea

Issue → rama `<tipo>/<issue>-<slug>` desde `develop` → PR con título `tipo(alcance): descripción` → 1 aprobación → squash. Versiones: PR `develop → main` titulado `release: vX.Y.Z`. Detalle: [`docs/metodologia/flujo.md`](docs/metodologia/flujo.md).

## CI y despliegue

- **Cada repo lleva su propio CI**, porque GitHub Actions corre desde el repo que dispara el evento: backend valida envíos y compila el núcleo; frontend compila y hace lint.
- `plantillas/workflows/titulo-pr.yml` y las plantillas de PR e issues se **copian** en cada repo. Si cambias una aquí, cópiala a `backend` y `frontend`.
- `proteger-ramas.sh` exige que el repo sea público o que la organización tenga plan de pago (GitHub Free no permite rulesets en repos privados). Los checks requeridos son `titulo-pr` y `envios`: en `frontend` hay que ajustarlos a `titulo-pr` y `web`.
- **Pendiente** (depende de la decisión D5, qué datos se publican): despliegue de la web en Vercel y descargables de Tauri y de la CLI en GitHub Releases. Notas en el repo frontend: `docs/mvp/08-despliegue.md` y `docs/mvp/09-decisiones.md` (N5, N6).

## Secretos

- `frontend` necesita el secreto `BACKEND_READ_TOKEN` (token con lectura sobre backend) para compilar el núcleo en CI.
- Nunca subas `kaggle.json` ni tokens.

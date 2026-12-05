# Flujo de trabajo: ramas, PRs y versiones

Mismo esquema que los otros repos de la organización (`develop` + `main`, todo por PR), recortado para una competencia de 4 días.

## Ramas

| Rama | Para qué | Quién escribe |
|---|---|---|
| `main` | Código final y reproducible: lo que generó los envíos elegidos en Kaggle y lo que se presenta el sábado. | Solo PR desde `develop` (versión) o desde `fix/*` (arreglo urgente). |
| `develop` | Integración diaria. Rama por defecto. | Solo PR desde ramas de trabajo. |
| `<tipo>/<issue>-<slug>` | Una tarea o un experimento. Ejemplo: `exp/7-lightgbm-calibrado`. | Quien toma el issue. Se borra al hacer merge. |

Tipos de rama y de commit: `feat`, `fix`, `docs`, `chore`, `refactor`, `test`, `perf`, `ci`, `build`, `revert` y `exp` (experimento de modelado).

## Pasos de una tarea

1. Crear un issue con la plantilla *Tarea* o *Experimento*.
2. Crear la rama desde `develop`:
   ```bash
   gh issue develop 7 --base develop --name exp/7-lightgbm-calibrado --checkout
   ```
3. Commits en formato Conventional Commits: `exp(modelo): calibra con isotonic por mes`.
4. Abrir PR contra `develop` con título `tipo(alcance): descripción en minúscula` y `Closes #7` en el cuerpo. La CI valida el título y los CSV de `envios/`.
5. Una persona distinta del autor revisa y aprueba. Merge con **Squash and merge**.

## Versión (develop → main)

1. PR de `develop` a `main` titulado `release: vX.Y.Z`.
2. Merge con **Create a merge commit** (nunca squash, para conservar el historial).
3. Tag en `main`:
   ```bash
   git switch main && git pull
   git tag -a v1.0.0 -m "release: v1.0.0" && git push origin v1.0.0
   ```

Versión mínima obligatoria: **antes del vie 4 dic, 5:00 pm**, `main` debe contener el código de los 3 envíos elegidos.

## Arreglo urgente (hotfix)

Rama `fix/<slug>` desde `main`, PR a `main` con título `fix(alcance): ...`, y luego PR de `main` a `develop` para no perder el arreglo.

## Protección de ramas

GitHub Free no permite reglas de protección en repos privados. Mientras el repo sea privado, la protección es por acuerdo del equipo y por el hook local:

```bash
git config core.hooksPath .githooks   # una vez por clon: bloquea push directo a main y develop
```

Cuando el repo pase a público (después del cierre de Kaggle, si el equipo lo decide), aplicar las reglas con [`../../scripts/proteger-ramas.sh`](../../scripts/proteger-ramas.sh). Activa en `main` y `develop`: PR obligatorio, 1 aprobación, conversaciones resueltas, check `validar-titulo-pr` y sin push forzado ni borrado.

## Agentes de IA

Ver [`../agentes/README.md`](../agentes/README.md) y el `AGENTS.md` de cada repo. Resumen: nunca push a `main` ni a `develop`; pueden aprobar y hacer merge de PRs, también de uno propio, solo con autorización humana explícita para ese PR; sin atribución de IA en commits; el uso de IA se declara en el PR.

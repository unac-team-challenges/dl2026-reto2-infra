# Cómo registrar un envío a Kaggle

Las bases exigen que los envíos elegidos tengan código reproducible. Para poder demostrarlo, **cada envío queda atado a un commit**.

## Pasos

1. Generar el CSV desde código que esté en git (sin cambios sin commitear):
   ```bash
   git status --short   # debe salir vacío
   ```
2. Guardar el CSV como `envios/envio-NN.csv` (NN = número correlativo: 01, 02...). `pipeline.py enviar` deja al lado
   `envios/envio-NN.json` con el comando, el md5 del CSV, el commit, el sha256 de los datos y las versiones: se
   commitea junto al CSV. Si `"sin_commitear": true`, el CSV no sale de código en git: volver al paso 1.
3. Validar formato y sentido (con el nivel del comando) y comprobar que se reproduce:
   ```bash
   python3 scripts/validar_envio.py envios/envio-NN.csv --nivel <nivel> --contra envios/<anterior>.csv
   scripts/correr.sh revisor .venv/bin/python modelo/pipeline.py regenerar envios/envio-NN.json   # REPRODUCIDO
   ```
4. Subirlo a Kaggle con una descripción que incluya el número y el commit corto:
   ```bash
   kaggle competitions submit -c data-league-2026-reto-2-perfiles-con-mayor-demanda \
     -f envios/envio-NN.csv -m "envio-NN $(git rev-parse --short HEAD)"
   ```
5. Etiquetar el commit y anotar el envío en [`../../envios/registro.md`](../../envios/registro.md):
   ```bash
   git tag envio-NN && git push origin envio-NN
   ```
6. Commitear el CSV y el registro en la misma rama, por PR como siempre.

## Límites

- 10 envíos por día por equipo (cuentan los de todo el equipo).
- Elegir como máximo 3 envíos finales antes del vie 4 dic, 6:00 pm.
- El ranking público usa solo 6 perfiles: no elegir por ese número solamente. Comparar con el MAE de la validación local.
- LightGBM da el mismo resultado con cualquier número de hilos (ficha 300, fila 340): el CSV se reproduce igual con
  `scripts/correr.sh revisor` o `investigador`.
- Para los envíos 01–05 (anteriores a la fila 341), el `.json` se crea regenerándolos con los comandos de la ficha
  [500](../investigacion/experimentos/500-codigo-y-pitch.md): el CSV sale con el mismo md5 (comprobado el 3 dic) y `enviar`
  escribe el `.json` al lado.

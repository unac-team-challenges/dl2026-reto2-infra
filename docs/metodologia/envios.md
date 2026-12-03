# Cómo registrar un envío a Kaggle

Las bases exigen que los envíos elegidos tengan código reproducible. Para poder demostrarlo, **cada envío queda atado a un commit**.

## Pasos

1. Generar el CSV desde código que esté en git (sin cambios sin commitear):
   ```bash
   git status --short   # debe salir vacío
   ```
2. Guardar el CSV como `envios/envio-NN.csv` (NN = número correlativo: 01, 02...).
3. Validar:
   ```bash
   python3 scripts/validar_envio.py envios/envio-NN.csv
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

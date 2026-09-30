# Economia y auditoria

Herramientas para comprobar la economia del juego y los datos. Solo usan la libreria estandar de Python.

| Archivo | Que hace | Como se ejecuta |
|---|---|---|
| `audit_boards.py` | Valida los tableros (solucion, pistas, duplicados) y que `pubspec.yaml` los declare | `python tools/economy/audit_boards.py` |
| `audit_economy.py` | Lee el codigo Dart real y comprueba reglas de balance; FALLA = no coincide con el diseno | `python tools/economy/audit_economy.py` |
| `economy_model.py` | Modelo del diseno propuesto: ingresos, precios, ruleta, curva | `python tools/economy/economy_model.py` |
| `test_economy_model.py` | Tests del modelo propuesto | `python -m unittest tools/economy/test_economy_model.py` |

Los tests de Dart estan en `flutter_app/test/` y se ejecutan con `flutter test`.

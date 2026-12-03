# 🪙 Tanda Doloreña con TDD

**Actividad 2. Tanda** · Desarrollo de Aplicaciones Móviles · UTNG
Prof. Anastacio Rodríguez García · Alumno: Cristopher Gerardo Villanueva Ramírez

Una tanda digital para un grupo de vecinos de Dolores Hidalgo: cada ronda todos aportan la misma cantidad y **una sola persona**, según el orden acordado, recibe la bolsa completa. La app lleva el control de quién ya aportó, decide cuándo se puede cerrar la ronda y anima la entrega del turno. Toda la lógica es Dart puro y se construyó con el ciclo **🔴 Rojo → 🟢 Verde → 🔵 Refactor**.

## Reglas de negocio protegidas con pruebas

- Cada participante aporta como máximo **una vez por ronda**.
- Solo aporta quien **pertenece** a la tanda.
- La ronda se cierra solo cuando **todos** ya aportaron.
- El turno se entrega según el **orden acordado** y se avanza al siguiente.
- Cuando todos recibieron su turno, la tanda **termina** y ya no acepta aportaciones.

## Cómo ejecutar

```bash
flutter pub get
flutter test -r expanded   # todas las pruebas
flutter run                # la app en el emulador
```

## Estructura

```
lib/
  modelos/       participante · tanda · cierre_ronda
  logica/        resultado_aportacion · resultado_cierre · servicio_tanda
  presentation/  tanda_screen (progreso animado, turno actual resaltado, revelación del beneficiario)
  main.dart
test/            aportacion_test · ronda_test · tanda_completa_test
integration_test/capturas_test.dart   una tanda completa en el emulador con capturas
```

---

## Pruebas por fase (ejecutadas en el cmd)

Cada fase se ejecutó en la terminal de Windows con `flutter test -r expanded`. En la fase **roja** la prueba se corre con `servicio_tanda.dart` vacío (`// TODO: falta implementar`) y falla; en la **verde** se corre con el servicio implementado y pasa.

### Fase 1. Aportaciones (`test/aportacion_test.dart`)

Rondas 1 a 3: registrar una aportación válida, rechazar la repetida y rechazar a quien no es participante.

**🔴 Fase roja**

![Fase 1 roja](capturas/fases/fase_01_roja.png)

**🟢 Fase verde**

![Fase 1 verde](capturas/fases/fase_01_verde.png)

### Fase 2. Cierre de ronda y fin de la tanda (`test/ronda_test.dart`)

Rondas 4 a 7: saber cuándo todos aportaron, entregar el turno al beneficiario correcto, no cerrar si falta alguien y detectar el fin de la tanda. Ronda 8: refactor de `registrarAportacion` con condiciones nombradas como reglas de negocio.

**🔴 Fase roja**

![Fase 2 roja](capturas/fases/fase_02_roja.png)

**🟢 Fase verde**

![Fase 2 verde](capturas/fases/fase_02_verde.png)

### Fase 3. Prueba de integración: una tanda de principio a fin (`test/tanda_completa_test.dart`)

Tres vecinas completan la tanda; el orden de beneficiarios es exactamente `p1, p2, p3` aunque aporten en otro orden.

**🔴 Fase roja**

![Fase 3 roja](capturas/fases/fase_03_roja.png)

**🟢 Fase verde**

![Fase 3 verde](capturas/fases/fase_03_verde.png)

### Fase 4. Todas las pruebas juntas

![Todas las pruebas](capturas/fases/fase_04_verde.png)

---

## App corriendo en el emulador

<!-- APP_INICIO -->
Capturas tomadas en el emulador de Android con `flutter drive` (prueba de integraci&oacute;n `integration_test/capturas_test.dart`, que recorre la app y toma una foto de cada pantalla).

**La app abierta en el emulador**

<img src="capturas/app/00_emulador.png" width="380">

| | | |
|:-:|:-:|:-:|
| <img src="capturas/app/01_inicio_de_la_tanda.png" width="230"><br>Inicio de la tanda | <img src="capturas/app/02_faltan_vecinos_por_aportar.png" width="230"><br>Faltan vecinos por aportar | <img src="capturas/app/03_todos_aportaron.png" width="230"><br>Todos aportaron |
| <img src="capturas/app/04_turno_entregado_a_ana.png" width="230"><br>Turno entregado a ana | <img src="capturas/app/05_ronda_2_turno_de_beto.png" width="230"><br>Ronda 2 turno de beto | <img src="capturas/app/06_tanda_terminada.png" width="230"><br>Tanda terminada |

**La prueba de integraci&oacute;n ejecutada desde el cmd**

![Prueba de integraci&oacute;n en el cmd](capturas/app/prueba_integracion_cmd.png)

<!-- APP_FIN -->

---

## Checklist del proyecto TDD

- [x] Cada regla de negocio (aportación única, participante válido, cierre solo con todos) tiene su propia prueba
- [x] El orden de turnos se respeta tal como se definió, no por quién aportó primero
- [x] Hay una prueba que confirma que la tanda rechaza aportaciones después de terminar
- [x] `TandaScreen` no decide quién recibe el turno: se lo pregunta a `ServicioTanda`
- [x] La prueba de integración recorre una tanda completa y verifica el orden final de beneficiarios

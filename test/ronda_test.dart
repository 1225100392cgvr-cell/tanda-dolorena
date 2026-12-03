import 'package:flutter_test/flutter_test.dart';
import 'package:tanda_dolorena/logica/resultado_aportacion.dart';
import 'package:tanda_dolorena/logica/resultado_cierre.dart';
import 'package:tanda_dolorena/logica/servicio_tanda.dart';

import 'comun.dart';

void aportanTodos(ServicioTanda s) {
  s.registrarAportacion('p1');
  s.registrarAportacion('p2');
  s.registrarAportacion('p3');
}

void main() {
  group('Ronda 4: detectar cuando todos ya aportaron', () {
    test('puedeCerrarRonda es falso si falta algun participante por aportar', () {
      final servicio = ServicioTanda(crearTandaDePrueba());
      servicio.registrarAportacion('p1');
      servicio.registrarAportacion('p2');
      expect(servicio.puedeCerrarRonda(), false);
    });
    test('puedeCerrarRonda es verdadero cuando todos ya aportaron', () {
      final servicio = ServicioTanda(crearTandaDePrueba());
      aportanTodos(servicio);
      expect(servicio.puedeCerrarRonda(), true);
    });
  });

  test('Ronda 5: cerrar la ronda entrega el turno al beneficiario y avanza', () {
    final tanda = crearTandaDePrueba(); // orden: p1, p2, p3
    final servicio = ServicioTanda(tanda);
    aportanTodos(servicio);
    final cierre = servicio.cerrarRondaYAvanzar();
    expect(cierre.resultado, ResultadoCierre.rondaCerrada);
    expect(cierre.beneficiario!.id, 'p1');
    expect(tanda.participantes.firstWhere((p) => p.id == 'p1').yaRecibioTurno, true);
    expect(tanda.turnoActual, 1);
    expect(tanda.aportacionesRondaActual.isEmpty, true);
  });

  test('Ronda 6: no se puede cerrar la ronda si algun participante no ha aportado', () {
    final tanda = crearTandaDePrueba();
    final servicio = ServicioTanda(tanda);
    servicio.registrarAportacion('p1');
    servicio.registrarAportacion('p2'); // p3 no aporta
    final cierre = servicio.cerrarRondaYAvanzar();
    expect(cierre.resultado, ResultadoCierre.faltanAportaciones);
    expect(cierre.beneficiario, isNull);
    expect(tanda.turnoActual, 0); // no debio avanzar
  });

  group('Ronda 7: fin de la tanda', () {
    test('haTerminado es falso mientras queden turnos pendientes', () {
      expect(ServicioTanda(crearTandaDePrueba()).haTerminado(), false);
    });
    test('haTerminado es verdadero cuando todos ya recibieron su turno', () {
      final servicio = ServicioTanda(crearTandaDePrueba());
      for (var i = 0; i < 3; i++) {
        aportanTodos(servicio);
        servicio.cerrarRondaYAvanzar();
      }
      expect(servicio.haTerminado(), true);
    });
    test('no se puede aportar una vez que la tanda ha terminado', () {
      final servicio = ServicioTanda(crearTandaDePrueba());
      for (var i = 0; i < 3; i++) {
        aportanTodos(servicio);
        servicio.cerrarRondaYAvanzar();
      }
      expect(servicio.registrarAportacion('p1'), ResultadoAportacion.tandaTerminada);
      expect(servicio.cerrarRondaYAvanzar().resultado, ResultadoCierre.tandaYaTermino);
    });
  });
}

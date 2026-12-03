import 'package:flutter_test/flutter_test.dart';
import 'package:tanda_dolorena/logica/resultado_aportacion.dart';
import 'package:tanda_dolorena/logica/servicio_tanda.dart';

import 'comun.dart';

void main() {
  test('Ronda 1: registrar una aportacion valida la agrega a la ronda actual', () {
    final tanda = crearTandaDePrueba();
    final servicio = ServicioTanda(tanda);
    expect(servicio.registrarAportacion('p1'), ResultadoAportacion.registrada);
    expect(tanda.aportacionesRondaActual.contains('p1'), true);
  });

  test('Ronda 2: un participante no puede aportar dos veces en la misma ronda', () {
    final servicio = ServicioTanda(crearTandaDePrueba());
    servicio.registrarAportacion('p1');
    expect(servicio.registrarAportacion('p1'), ResultadoAportacion.yaAporto);
  });

  test('Ronda 3: alguien que no pertenece a la tanda no puede aportar', () {
    final tanda = crearTandaDePrueba();
    final servicio = ServicioTanda(tanda);
    expect(servicio.registrarAportacion('desconocido'), ResultadoAportacion.participanteInvalido);
    expect(tanda.aportacionesRondaActual, isEmpty);
  });
}

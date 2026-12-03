import 'package:flutter_test/flutter_test.dart';
import 'package:tanda_dolorena/logica/resultado_aportacion.dart';
import 'package:tanda_dolorena/logica/servicio_tanda.dart';

import 'comun.dart';

void main() {
  test('simulacion completa: 3 vecinas completan una tanda de principio a fin', () {
    final tanda = crearTandaDePrueba();
    final servicio = ServicioTanda(tanda);
    final beneficiarios = <String>[];
    while (!servicio.haTerminado()) {
      for (final p in tanda.participantes.reversed) {
        servicio.registrarAportacion(p.id); // aportan en otro orden: no importa
      }
      final cierre = servicio.cerrarRondaYAvanzar();
      beneficiarios.add(cierre.beneficiario!.id);
    }
    expect(beneficiarios, ['p1', 'p2', 'p3']);
    expect(tanda.participantes.every((p) => p.yaRecibioTurno), true);
    expect(servicio.registrarAportacion('p1'), ResultadoAportacion.tandaTerminada);
    expect(tanda.bolsaPorRonda, 600);
  });
}

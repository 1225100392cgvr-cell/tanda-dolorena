import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:tanda_dolorena/main.dart';

/// Recorre la Tanda Doloreña en el emulador y toma una captura de cada momento.
/// Se corre con: flutter drive --driver=test_driver/integration_test.dart --target=integration_test/capturas_test.dart
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('una tanda completa con capturas', (tester) async {
    Future<void> foto(String nombre) async {
      await tester.pumpAndSettle();
      await binding.takeScreenshot(nombre);
    }

    Future<void> tocar(Finder f) async {
      await tester.ensureVisible(f.first);
      await tester.pumpAndSettle();
      await tester.tap(f.first);
      await tester.pumpAndSettle();
    }

    Future<void> aportan(List<String> ids) async {
      for (final id in ids) {
        await tocar(find.byKey(Key('aportar_$id')));
      }
    }

    final cerrar = find.text('Cerrar ronda y entregar turno');

    await tester.pumpWidget(const TandaApp());
    await tester.pumpAndSettle();
    await binding.convertFlutterSurfaceToImage();
    await foto('01_inicio_de_la_tanda');

    await aportan(['p1', 'p3']);
    await tocar(cerrar);
    await foto('02_faltan_vecinos_por_aportar');
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await aportan(['p2', 'p4']);
    await foto('03_todos_aportaron');

    await tocar(cerrar);
    await foto('04_turno_entregado_a_ana');
    await tocar(find.text('Cerrar'));
    await foto('05_ronda_2_turno_de_beto');

    for (var i = 0; i < 3; i++) {
      await aportan(['p1', 'p2', 'p3', 'p4']);
      await tocar(cerrar);
      await tocar(find.text('Cerrar'));
    }
    await foto('06_tanda_terminada');
  });
}

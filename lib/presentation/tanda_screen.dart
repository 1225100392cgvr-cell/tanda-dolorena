import 'package:flutter/material.dart';

import '../logica/resultado_cierre.dart';
import '../logica/servicio_tanda.dart';
import '../modelos/participante.dart';
import '../modelos/tanda.dart';

Tanda tandaDeVecinos() => Tanda(
      participantes: [
        Participante(id: 'p1', nombre: 'Ana'),
        Participante(id: 'p2', nombre: 'Beto'),
        Participante(id: 'p3', nombre: 'Carla'),
        Participante(id: 'p4', nombre: 'Diego'),
      ],
      ordenTurnos: ['p1', 'p2', 'p3', 'p4'],
      montoAportacion: 200,
    );

/// La pantalla no decide quién recibe el turno: se lo pregunta a ServicioTanda.
class TandaScreen extends StatefulWidget {
  const TandaScreen({super.key});

  @override
  State<TandaScreen> createState() => _TandaScreenState();
}

class _TandaScreenState extends State<TandaScreen> {
  late Tanda _tanda;
  late ServicioTanda _servicio;

  @override
  void initState() {
    super.initState();
    _reiniciar();
  }

  void _reiniciar() {
    _tanda = tandaDeVecinos();
    _servicio = ServicioTanda(_tanda);
  }

  String _pesos(double v) => '\$${v.toStringAsFixed(0)}';

  void _aportar(String idParticipante) {
    setState(() => _servicio.registrarAportacion(idParticipante));
  }

  void _cerrarRonda() {
    final cierre = _servicio.cerrarRondaYAvanzar();
    if (cierre.resultado == ResultadoCierre.faltanAportaciones) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Todavía faltan vecinos por aportar.')),
      );
      return;
    }
    if (cierre.resultado == ResultadoCierre.tandaYaTermino) return;
    setState(() {});
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'beneficiario',
      transitionDuration: const Duration(milliseconds: 450),
      pageBuilder: (context, anim1, anim2) => const SizedBox.shrink(),
      transitionBuilder: (context, anim1, anim2, child) {
        return ScaleTransition(
          scale: CurvedAnimation(parent: anim1, curve: Curves.elasticOut),
          child: FadeTransition(
            opacity: anim1,
            child: AlertDialog(
              icon: const Icon(Icons.emoji_events, color: Colors.amber, size: 48),
              title: const Text('Turno entregado'),
              content: Text('¡Le tocó a ${cierre.beneficiario!.nombre} esta ronda!\n'
                  'Recibe ${_pesos(_tanda.bolsaPorRonda)}.'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cerrar')),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalAportado = _tanda.aportacionesRondaActual.length;
    final totalParticipantes = _tanda.participantes.length;
    final terminada = _servicio.haTerminado();
    return Scaffold(
      appBar: AppBar(title: const Text('Tanda Doloreña'), backgroundColor: Colors.indigo.shade100),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: Colors.indigo.shade50,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                'Aportación por ronda: ${_pesos(_tanda.montoAportacion)} · '
                'Bolsa: ${_pesos(_tanda.bolsaPorRonda)}',
                style: const TextStyle(fontSize: 15),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            terminada
                ? '¡Tanda terminada! Todos recibieron su turno.'
                : 'Ronda actual: ${_tanda.turnoActual + 1} de ${_tanda.ordenTurnos.length}',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: terminada ? 1 : totalAportado / totalParticipantes),
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOutCubic,
            builder: (context, valor, _) => ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(value: valor, minHeight: 10),
            ),
          ),
          const SizedBox(height: 4),
          Text('$totalAportado de $totalParticipantes vecinos ya aportaron'),
          const SizedBox(height: 20),
          ..._tanda.participantes.map((participante) {
            final esTurnoActual = !terminada && _tanda.ordenTurnos[_tanda.turnoActual] == participante.id;
            final yaAporto = _tanda.aportacionesRondaActual.contains(participante.id);
            return AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              margin: const EdgeInsets.symmetric(vertical: 6),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: esTurnoActual ? Colors.amber.shade100 : Colors.grey.shade100,
                border: Border.all(
                  color: esTurnoActual ? Colors.amber : Colors.grey.shade300,
                  width: esTurnoActual ? 2 : 1,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    participante.yaRecibioTurno ? Icons.check_circle : Icons.person,
                    color: participante.yaRecibioTurno ? Colors.green : Colors.indigo,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                      child: Text(participante.nombre, style: const TextStyle(fontWeight: FontWeight.w600))),
                  if (esTurnoActual)
                    const Padding(
                      padding: EdgeInsets.only(right: 8),
                      child: Text('Turno actual', style: TextStyle(color: Colors.deepOrange, fontSize: 12)),
                    ),
                  OutlinedButton(
                    key: Key('aportar_${participante.id}'),
                    onPressed: (yaAporto || terminada) ? null : () => _aportar(participante.id),
                    child: Text(yaAporto ? 'Aportó' : 'Aportar'),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 20),
          if (!terminada)
            ElevatedButton.icon(
              onPressed: _cerrarRonda,
              icon: const Icon(Icons.emoji_events),
              label: const Text('Cerrar ronda y entregar turno'),
            )
          else
            FilledButton.icon(
              onPressed: () => setState(_reiniciar),
              icon: const Icon(Icons.refresh),
              label: const Text('Empezar una tanda nueva'),
            ),
        ],
      ),
    );
  }
}

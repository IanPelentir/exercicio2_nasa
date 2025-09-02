import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_application_1/controllers/lookup_controller.dart';

class LookupDetailsPage extends StatefulWidget {
  final String asteroidId;
  const LookupDetailsPage({super.key, required this.asteroidId});
  @override
  State<LookupDetailsPage> createState() => _LookupDetailsPageState();
}

class _LookupDetailsPageState extends State<LookupDetailsPage> {
  @override
  void initState() {
    super.initState();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<LookupController>().lookup(widget.asteroidId);
    });
  }

  static String _fmtDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    // Usa `watch` para reagir às mudanças no controller (carregando, erro, item)
    final controller = context.watch<LookupController>();

    return Scaffold(
      appBar: AppBar(title: Text('Detalhes ${widget.asteroidId}')),
      body: controller.loading
          ? const LinearProgressIndicator()
          : controller.error != null
              ? Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text('Erro: ${controller.error}',
                      style: const TextStyle(color: Colors.red)),
                )
              : controller.result == null
                  ? const Center(child: Text('Sem dados.'))
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${controller.result!.name} (${controller.result!.id})',
                              style: t.titleLarge),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 12,
                            runSpacing: 8,
                            children: [
                              _chip('Perigoso', controller.result!.hazardous ? 'Sim' : 'Não'),
                              _chip('Aproximação', controller.result!.closeApproachDate != null ? _fmtDate(controller.result!.closeApproachDate!) : '—'),
                              _chip('Vel. (km/s)', controller.result!.velocityKmS?.toStringAsFixed(2) ?? '—'),
                              _chip('Dist. (km)', controller.result!.missDistanceKm?.toStringAsFixed(0) ?? '—'),
                              _chip('Mag. Abs (H)', controller.result!.absMagnitudeH?.toStringAsFixed(2) ?? '—'),
                              _chip('Diâm. min (m)', controller.result!.estDiameterMinM?.toStringAsFixed(1) ?? '—'),
                              _chip('Diâm. máx (m)', controller.result!.estDiameterMaxM?.toStringAsFixed(1) ?? '—'),
                            ],
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Observação: valores aproximados; consulte a documentação da NASA para detalhes.',
                          ),
                        ],
                      ),
                    ),
    );
  }

  Widget _chip(String label, String value) {
    return Chip(label: Text('$label: $value'));
  }
}
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_application_1/controllers/lookup_controller.dart';

class LookupTab extends StatefulWidget {
  const LookupTab({super.key});
  @override
  State<LookupTab> createState() => _LookupTabState();
}

class _LookupTabState extends State<LookupTab> {
  final TextEditingController idCtrl = TextEditingController(text: '3542519');

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<LookupController>();
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: idCtrl,
                  decoration: const InputDecoration(
                    labelText: 'ID do asteroide',
                    hintText: 'ex.: 3542519',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 8),
              FilledButton.icon(
                onPressed: controller.loading ? null : () => controller.lookup(idCtrl.text.trim()),
                icon: const Icon(Icons.search),
                label: const Text('Consultar'),
              ),
            ],
          ),
          if (controller.loading) const LinearProgressIndicator(),
          if (controller.error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text('Erro: ${controller.error}',
                  style: const TextStyle(color: Colors.red)),
            ),
          const SizedBox(height: 12),
          if (controller.result != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${controller.result!.name}  (${controller.result!.id})',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Text(
                      'Aproximação mais relevante: '
                      '${controller.result!.closeApproachDate != null ? _fmtDate(controller.result!.closeApproachDate!) : '—'}',
                    ),
                    Text('Perigoso? ${controller.result!.hazardous ? 'Sim' : 'Não'}'),
                    Text('Velocidade: ${controller.result!.velocityKmS?.toStringAsFixed(2) ?? '—'} km/s'),
                    Text('Distância mínima: ${controller.result!.missDistanceKm?.toStringAsFixed(0) ?? '—'} km'),
                    Text('Magnitude Absoluta (H): ${controller.result!.absMagnitudeH?.toStringAsFixed(2) ?? '—'}'),
                    Text('Diâmetro estimado: '
                         '${controller.result!.estDiameterMinM?.toStringAsFixed(1) ?? '—'}m'
                         ' ~ '
                         '${controller.result!.estDiameterMaxM?.toStringAsFixed(1) ?? '—'}m'),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
  static String _fmtDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
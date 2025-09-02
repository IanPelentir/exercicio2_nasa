import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_application_1/controllers/feed_controller.dart';
import 'package:flutter_application_1/views/lookup_details_page.dart';
import 'package:flutter_application_1/controllers/lookup_controller.dart';

class FeedTab extends StatelessWidget {
  const FeedTab({super.key});

  static String _fmtDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<FeedController>();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: Text('Data inicial: ${_fmtDate(controller.selectedDate)} (busca 7 dias)'),
              ),
              TextButton.icon(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: controller.selectedDate,
                    firstDate: DateTime(2024, 1, 1),
                    lastDate: DateTime(2025, 12, 31),
                    helpText: 'Selecione uma data (2024 ou 2025)',
                  );
                  if (picked != null) {
                    controller.selectedDate = picked;
                  }
                },
                icon: const Icon(Icons.date_range),
                label: const Text('Escolher data'),
              ),
              const SizedBox(width: 8),
              FilledButton.icon(
                onPressed: controller.loading ? null : controller.fetchFeed,
                icon: const Icon(Icons.download),
                label: const Text('Buscar'),
              ),
            ],
          ),
        ),
        if (controller.loading) const LinearProgressIndicator(),
        if (controller.error != null)
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text('Erro: ${controller.error}', style: const TextStyle(color: Colors.red)),
          ),
        Expanded(
          child: controller.items.isEmpty && !controller.loading && controller.error == null
              ? const Center(child: Text('Nenhum resultado. Escolha uma data e busque.'))
              : ListView.separated(
                  itemCount: controller.items.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, i) {
                    final it = controller.items[i];
                    final dateStr = it.closeApproachDate != null ? _fmtDate(it.closeApproachDate!) : '—';
                    return ListTile(
                      title: Text('${it.name} (${it.id})'),
                      subtitle: Text(
                        'Aproximação: $dateStr\n'
                        'Perigoso? ${it.hazardous ? 'Sim' : 'Não'} • '
                        'Vel.: ${it.velocityKmS?.toStringAsFixed(2) ?? '—'} km/s • '
                        'Dist.: ${it.missDistanceKm?.toStringAsFixed(0) ?? '—'} km',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ChangeNotifierProvider( // <-- Mudança aqui!
                              create: (_) => LookupController(),
                              child: LookupDetailsPage(asteroidId: it.id),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }
}
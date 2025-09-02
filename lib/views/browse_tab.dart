import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_application_1/controllers/browse_controller.dart';
import 'package:flutter_application_1/controllers/lookup_controller.dart';
import 'package:flutter_application_1/views/lookup_details_page.dart';

class BrowseTab extends StatefulWidget {
  const BrowseTab({super.key});
  @override
  State<BrowseTab> createState() => _BrowseTabState();
}

class _BrowseTabState extends State<BrowseTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BrowseController>().fetchBrowse(goTo: 0);
    });
  }

  static String _fmtDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<BrowseController>();
    return Column(
      children: [
        if (controller.loading) const LinearProgressIndicator(),
        if (controller.error != null)
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text('Erro: ${controller.error}',
                style: const TextStyle(color: Colors.red)),
          ),
        Expanded(
          child: ListView.separated(
            itemCount: controller.items.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final it = controller.items[i];
              final dateStr = it.closeApproachDate != null
                  ? _fmtDate(it.closeApproachDate!)
                  : '—';
              return ListTile(
                title: Text('${it.name}  (${it.id})'),
                subtitle: Text(
                  'Aprox.: $dateStr • Perigoso? ${it.hazardous ? 'Sim' : 'Não'}',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => Provider(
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
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              OutlinedButton.icon(
                onPressed: controller.page > 0 && !controller.loading
                    ? () => controller.fetchBrowse(goTo: controller.page - 1)
                    : null,
                icon: const Icon(Icons.chevron_left),
                label: const Text('Anterior'),
              ),
              Text('Página ${controller.page + 1}${controller.totalPages != null ? ' / ${controller.totalPages}' : ''}'),
              OutlinedButton.icon(
                onPressed: (controller.totalPages == null || controller.page + 1 < controller.totalPages!) && !controller.loading
                    ? () => controller.fetchBrowse(goTo: controller.page + 1)
                    : null,
                icon: const Icon(Icons.chevron_right),
                label: const Text('Próxima'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_application_1/models/neo_item.dart';

// 👉 Use sua chave aqui
const String kNasaApiKey = 'cU3P6hHt4LGyiaN2GWoQXRZdNllJy5MKHfWYDpyu';

class NeoService {
  Future<List<NEOItem>> fetchFeed(DateTime start) async {
    final end = start.add(const Duration(days: 6));
    final uri = Uri.parse(
      'https://api.nasa.gov/neo/rest/v1/feed'
      '?start_date=${_fmtDate(start)}'
      '&end_date=${_fmtDate(end)}'
      '&api_key=$kNasaApiKey',
    );
    final res = await http.get(uri);
    if (res.statusCode != 200) {
      throw Exception('Erro HTTP ${res.statusCode}: ${res.body}');
    }

    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final neo = data['near_earth_objects'] as Map<String, dynamic>?;
    final list = <NEOItem>[];

    if (neo != null) {
      for (final entry in neo.entries) {
        final dateStr = entry.key;
        final arr = entry.value as List<dynamic>;
        for (final raw in arr) {
          list.add(_fromFeedMap(raw as Map<String, dynamic>, dateKey: dateStr));
        }
      }
    }

    list.sort((a, b) {
      final ad = a.closeApproachDate?.millisecondsSinceEpoch ?? 0;
      final bd = b.closeApproachDate?.millisecondsSinceEpoch ?? 0;
      return ad.compareTo(bd);
    });

    return list;
  }

  Future<NEOItem> lookup(String id) async {
    final uri = Uri.parse(
        'https://api.nasa.gov/neo/rest/v1/neo/$id?api_key=$kNasaApiKey');
    final res = await http.get(uri);
    if (res.statusCode != 200) {
      throw Exception('Erro HTTP ${res.statusCode}: ${res.body}');
    }
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    return _fromLookupMap(data);
  }

  Future<Map<String, dynamic>> browse(int page, int size) async {
    final uri = Uri.parse(
      'https://api.nasa.gov/neo/rest/v1/neo/browse?page=$page&size=$size&api_key=$kNasaApiKey'
    );
    final res = await http.get(uri);
    if (res.statusCode != 200) {
      throw Exception('Erro HTTP ${res.statusCode}: ${res.body}');
    }
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final neos = (data['near_earth_objects'] as List?) ?? [];
    final list = <NEOItem>[];
    for (final raw in neos) {
      list.add(_fromLookupMap(raw as Map<String, dynamic>));
    }
    return {
      'items': list,
      'totalPages': (data['page'] as Map<String, dynamic>?)?['total_pages'],
    };
  }

  static String _fmtDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  
  // Métodos de parsing (extraídos e reutilizados)
  NEOItem _fromFeedMap(Map<String, dynamic> m, {String? dateKey}) {
    // ... lógica de parsing
    DateTime? cadDate;
    double? vel, missKm;
    String? cadDateStr;

    final List<dynamic> cad = (m['close_approach_data'] as List?) ?? [];
    Map<String, dynamic>? chosen;

    if (dateKey != null) {
      chosen = cad.cast<Map<String, dynamic>?>().firstWhere(
            (x) =>
                x?['close_approach_date'] == dateKey &&
                (x?['orbiting_body'] == 'Earth'),
            orElse: () => null,
          );
    }
    chosen ??= cad.cast<Map<String, dynamic>?>().firstWhere(
          (x) => x?['orbiting_body'] == 'Earth',
          orElse: () => null,
        );

    if (chosen != null) {
      cadDateStr = chosen['close_approach_date'] as String?;
      if (cadDateStr != null) {
        cadDate = DateTime.tryParse(cadDateStr);
      }
      final rv = chosen['relative_velocity'] as Map<String, dynamic>?;
      if (rv != null) {
        vel = double.tryParse('${rv['kilometers_per_second']}');
      }
      final md = chosen['miss_distance'] as Map<String, dynamic>?;
      if (md != null) {
        missKm = double.tryParse('${md['kilometers']}');
      }
    }

    final diam = (m['estimated_diameter'] as Map<String, dynamic>?)?['meters']
        as Map<String, dynamic>?;
    final minM = diam != null ? (diam['estimated_diameter_min'] as num?) : null;
    final maxM = diam != null ? (diam['estimated_diameter_max'] as num?) : null;

    return NEOItem(
      id: '${m['id']}',
      name: '${m['name']}',
      closeApproachDate: cadDate,
      hazardous: (m['is_potentially_hazardous_asteroid'] == true),
      velocityKmS: vel,
      missDistanceKm: missKm,
      absMagnitudeH:
          m['absolute_magnitude_h'] is num ? (m['absolute_magnitude_h'] as num).toDouble() : null,
      estDiameterMinM: minM?.toDouble(),
      estDiameterMaxM: maxM?.toDouble(),
    );
  }

  NEOItem _fromLookupMap(Map<String, dynamic> m) {
    // ... lógica de parsing
    DateTime? cadDate;
    double? vel, missKm;

    final cad = (m['close_approach_data'] as List?) ?? [];
    Map<String, dynamic>? chosen = cad.cast<Map<String, dynamic>?>().firstWhere(
          (x) => x?['orbiting_body'] == 'Earth',
          orElse: () => null,
        );
    chosen ??= cad.isNotEmpty ? cad.first as Map<String, dynamic> : null;

    if (chosen != null) {
      final cadDateStr = chosen['close_approach_date'] as String?;
      if (cadDateStr != null) {
        cadDate = DateTime.tryParse(cadDateStr);
      }
      final rv = chosen['relative_velocity'] as Map<String, dynamic>?;
      if (rv != null) {
        vel = double.tryParse('${rv['kilometers_per_second']}');
      }
      final md = chosen['miss_distance'] as Map<String, dynamic>?;
      if (md != null) {
        missKm = double.tryParse('${md['kilometers']}');
      }
    }

    final diam = (m['estimated_diameter'] as Map<String, dynamic>?)?['meters']
        as Map<String, dynamic>?;
    final minM = diam != null ? (diam['estimated_diameter_min'] as num?) : null;
    final maxM = diam != null ? (diam['estimated_diameter_max'] as num?) : null;

    return NEOItem(
      id: '${m['id']}',
      name: '${m['name']}',
      closeApproachDate: cadDate,
      hazardous: (m['is_potentially_hazardous_asteroid'] == true),
      velocityKmS: vel,
      missDistanceKm: missKm,
      absMagnitudeH:
          m['absolute_magnitude_h'] is num ? (m['absolute_magnitude_h'] as num).toDouble() : null,
      estDiameterMinM: minM?.toDouble(),
      estDiameterMaxM: maxM?.toDouble(),
    );
  }
}
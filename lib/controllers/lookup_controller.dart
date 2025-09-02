import 'package:flutter/material.dart';
import 'package:flutter_application_1/models/neo_item.dart';
import 'package:flutter_application_1/services/neo_service.dart';

class LookupController extends ChangeNotifier {
  final NeoService _neoService = NeoService();

  NEOItem? _result;
  bool _loading = false;
  String? _error;

  NEOItem? get result => _result;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> lookup(String id) async {
    _loading = true;
    _error = null;
    _result = null;
    notifyListeners();

    try {
      _result = await _neoService.lookup(id);
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
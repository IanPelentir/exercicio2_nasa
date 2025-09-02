import 'package:flutter/material.dart';
import 'package:flutter_application_1/models/neo_item.dart';
import 'package:flutter_application_1/services/neo_service.dart';

class BrowseController extends ChangeNotifier {
  final NeoService _neoService = NeoService();

  List<NEOItem> _items = [];
  bool _loading = false;
  String? _error;
  int _page = 0;
  final int _size = 20;
  int? _totalPages;

  List<NEOItem> get items => _items;
  bool get loading => _loading;
  String? get error => _error;
  int get page => _page;
  int get size => _size;
  int? get totalPages => _totalPages;

  Future<void> fetchBrowse({int? goTo}) async {
    final targetPage = goTo ?? _page;
    _loading = true;
    _error = null;
    if (goTo != null) _items = [];
    notifyListeners();

    try {
      final result = await _neoService.browse(targetPage, _size);
      _items = result['items'];
      _totalPages = result['totalPages'];
      _page = targetPage;
    } catch (e) {
      _error = e.toString();
      _items = [];
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
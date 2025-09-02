import 'package:flutter/material.dart';
import 'package:flutter_application_1/models/neo_item.dart';
import 'package:flutter_application_1/services/neo_service.dart';

class FeedController extends ChangeNotifier {
  final NeoService _neoService = NeoService();

  List<NEOItem> _items = [];
  bool _loading = false;
  String? _error;
  DateTime _selectedDate = DateTime(2024, 1, 1);

  List<NEOItem> get items => _items;
  bool get loading => _loading;
  String? get error => _error;
  DateTime get selectedDate => _selectedDate;

  set selectedDate(DateTime date) {
    _selectedDate = date;
    notifyListeners();
  }

  Future<void> fetchFeed() async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      _items = await _neoService.fetchFeed(_selectedDate);
    } catch (e) {
      _error = e.toString();
      _items = [];
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
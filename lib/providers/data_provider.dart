import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/item_model.dart';

enum DataState { loading, loaded, error }

class DataProvider extends ChangeNotifier {
  List<ItemModel> _items = [];
  DataState _state = DataState.loading;
  String _errorMessage = '';

  List<ItemModel> get items => _items;
  DataState get state => _state;
  String get errorMessage => _errorMessage;

  Future<void> loadData() async {
    _state = DataState.loading;
    notifyListeners();

    try {
      await Future.delayed(const Duration(milliseconds: 100));
      final String response = await rootBundle.loadString('assets/data.json');
      final List<dynamic> data = json.decode(response);
      _items = data.map((json) => ItemModel.fromJson(json)).toList();
      _state = DataState.loaded;
    } catch (e) {
      _state = DataState.error;
      _errorMessage = 'Failed to load data: $e';
    }

    notifyListeners();
  }

  Future<void> refreshData() async {
    await loadData();
  }

  void updateItem(ItemModel updatedItem) {
    final index = _items.indexWhere((item) => item.id == updatedItem.id);
    if (index != -1) {
      _items[index] = updatedItem;
      notifyListeners();
    }
  }
}

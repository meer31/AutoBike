import 'package:flutter/material.dart';
import '../models/bike_stock.dart';
import '../core/services/supabase_service.dart';
import 'base_viewmodel.dart';

class StockViewModel extends BaseViewModel {
  final SupabaseService _supabaseService = SupabaseService();
  List<BikeStock> _stocks = [];

  List<BikeStock> get stocks => _stocks;

  Future<void> loadStocks() async {
    await runBusyFuture(
      _loadStocksData(),
      busyMessage: 'Loading stocks...',
      errorMessage: 'Failed to load stocks',
    );
  }

  Future<void> _loadStocksData() async {
    try {
      _stocks = await _supabaseService.getAllStock();
    } catch (e) {
      debugPrint('Error loading stocks: $e');
      rethrow;
    }
  }

  Future<int> addStock(BikeStock stock) async {
    try {
      final response = await _supabaseService.insertStock(stock);
      await loadStocks();
      return response['id'] as int;
    } catch (e) {
      debugPrint('Error adding stock: $e');
      rethrow;
    }
  }

  /// Finds the most recent existing stock record for [bikeModel] that
  /// belongs to the current user and adds [additionalQty] to its quantity.
  /// The purchase rate is also updated to the new rate provided.
  /// This means it shows as ONE card with the combined quantity.
  Future<void> addMoreStock({
    required String bikeModel,
    required int additionalQty,
    required double newPurchaseRate,
  }) async {
    try {
      // Find the latest existing stock entry for this bike model
      final existing = _stocks.firstWhere(
        (s) => s.bikeModel == bikeModel,
        orElse: () => throw Exception(
            'No existing stock found for $bikeModel. Use Add Stock instead.'),
      );

      // Build updated stock: add quantity, keep latest purchase rate
      final updated = existing.copyWith(
        quantity: existing.quantity + additionalQty,
        purchaseRate: newPurchaseRate,
        arrivalDate: DateTime.now(),
      );

      await _supabaseService.updateStock(updated);
      await loadStocks();
    } catch (e) {
      debugPrint('Error adding more stock: $e');
      rethrow;
    }
  }

  Future<void> updateStock(BikeStock stock) async {
    await runBusyFuture(
      _supabaseService.updateStock(stock),
      successMessage: 'Stock updated successfully',
      errorMessage: 'Failed to update stock',
    );
    await loadStocks();
  }

  Future<int> getAvailableStock(String bikeModel) async {
    try {
      return await _supabaseService.getAvailableQuantity(bikeModel);
    } catch (e) {
      debugPrint('Error getting available stock: $e');
      return 0;
    }
  }

  Future<double> getAveragePurchaseRate(String bikeModel) async {
    try {
      return await _supabaseService.getAveragePurchaseRate(bikeModel);
    } catch (e) {
      debugPrint('Error getting average purchase rate: $e');
      return 0.0;
    }
  }

  Future<void> deleteStock(int id) async {
    await runBusyFuture(
      _supabaseService.deleteStock(id),
      successMessage: 'Stock deleted successfully',
      errorMessage: 'Failed to delete stock',
    );
    await loadStocks();
  }

  void listenToStockUpdates() {
    _supabaseService.getStockStream().listen((stocks) {
      _stocks = stocks;
      notifyListeners();
    });
  }
}

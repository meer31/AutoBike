import 'package:flutter/material.dart';
import 'package:showroom_sales_app/core/Services/supabase_service.dart';
import 'package:showroom_sales_app/core/constants/app_constants.dart';
import '../models/sale.dart';
import '../models/payment.dart';
import 'base_viewmodel.dart';

class SalesViewModel extends BaseViewModel {
  List<Sale> _sales = [];
  Map<int, double> _saleTotalPayments = {};
  List<MonthlySummary> _monthlySummaries = [];
  List<Sale> _filteredSales = [];

  List<Sale> get sales => _sales;
  List<MonthlySummary> get monthlySummaries => _monthlySummaries;
  List<Sale> get filteredSales => _filteredSales;

  final SupabaseService _supabaseService = SupabaseService();

  double getTotalPaidForSale(int saleId) {
    return _saleTotalPayments[saleId] ?? 0.0;
  }

  bool isSalePaid(int saleId) {
    final sale = _sales.firstWhere(
      (s) => s.id == saleId,
      orElse: () => Sale(
        customerName: '',
        bikeModel: '',
        quantity: 0,
        purchaseRate: 0,
        sellingRate: 0,
        paidAmount: 0,
        paymentType: 'Cash',
        saleDate: DateTime.now(),
      ),
    );
    final totalPaid = getTotalPaidForSale(saleId);
    return totalPaid >= sale.total;
  }

  Future<void> loadSales() async {
    try {
      if (!_supabaseService.isInitialized) {
        await _supabaseService.initialize();
      }
      await runBusyFuture(
        _loadSalesData(),
        successMessage: 'Sales loaded successfully',
        errorMessage: 'Failed to load sales data',
      );
    } catch (e) {
      debugPrint('loadSales error: $e');
    }
  }

  Future<void> _loadSalesData() async {
    try {
      _sales = await _supabaseService.getAllSales();
      for (var sale in _sales) {
        if (sale.id != null) {
          final totalPaid =
              await _supabaseService.getTotalPaidAmount(sale.id!);
          _saleTotalPayments[sale.id!] = totalPaid;
        }
      }
    } catch (e) {
      debugPrint('Error loading sales: $e');
      rethrow;
    }
  }

  Future<int> addSale(Sale sale) async {
    try {
      final availableStock =
          await _supabaseService.getAvailableQuantity(sale.bikeModel);
      if (availableStock < sale.quantity) {
        throw Exception(
          '${AppConstants.insufficientStock}. Available: $availableStock',
        );
      }
      await _supabaseService.reduceStock(sale.bikeModel, sale.quantity);
      final response = await _supabaseService.insertSale(sale);
      await loadSales();
      return response['id'] as int;
    } catch (e) {
      debugPrint('Error adding sale: $e');
      rethrow;
    }
  }

  /// Finds the most recent existing sale for [customerName] + [bikeModel]
  /// and updates it in-place:
  ///   • quantity  += additionalQty
  ///   • paidAmount += newPaidAmount
  ///   • sellingRate is updated to [newSellingRate] (or kept if unchanged)
  /// This ensures it stays as ONE card in the list.
  Future<void> addMoreSale({
    required String customerName,
    required String bikeModel,
    required int additionalQty,
    required double newSellingRate,
    required double newPaidAmount,
    required double purchaseRate,
    required String paymentType,
  }) async {
    try {
      // Check stock availability first
      final availableStock =
          await _supabaseService.getAvailableQuantity(bikeModel);
      if (availableStock < additionalQty) {
        throw Exception(
            '${AppConstants.insufficientStock}. Available: $availableStock');
      }

      // Find the latest sale for this customer + bike model
      final existing = _sales.firstWhere(
        (s) =>
            s.customerName.toLowerCase() == customerName.toLowerCase() &&
            s.bikeModel == bikeModel,
        orElse: () => throw Exception(
            'No existing sale found for $customerName / $bikeModel. Use Add Sale instead.'),
      );

      // Reduce stock for the additional bikes
      await _supabaseService.reduceStock(bikeModel, additionalQty);

      // Compute updated totals
      final updatedSale = existing.copyWith(
        quantity: existing.quantity + additionalQty,
        paidAmount: existing.paidAmount + newPaidAmount,
        sellingRate: newSellingRate,
        purchaseRate: purchaseRate,
        paymentType: paymentType,
      );

      await _supabaseService.updateSale(updatedSale);
      await loadSales();
    } catch (e) {
      debugPrint('Error adding more sale: $e');
      rethrow;
    }
  }

  Future<Sale?> getSaleById(int id) async {
    try {
      return await _supabaseService.getSaleById(id);
    } catch (e) {
      debugPrint('Error getting sale by ID: $e');
      return null;
    }
  }

  Future<void> updateSale(Sale sale) async {
    await runBusyFuture(
      _supabaseService.updateSale(sale),
      successMessage: 'Sale updated successfully',
      errorMessage: 'Failed to update sale',
    );
    await loadSales();
  }

  Future<void> deleteSale(int id) async {
    await runBusyFuture(
      _supabaseService.deleteSale(id),
      successMessage: 'Sale deleted successfully',
      errorMessage: 'Failed to delete sale',
    );
    await loadSales();
  }

  Future<List<Payment>> getPaymentsBySaleId(int saleId) async {
    try {
      return await _supabaseService.getPaymentsBySaleId(saleId);
    } catch (e) {
      debugPrint('Error getting payments: $e');
      return [];
    }
  }

  Future<int> addPayment(Payment payment) async {
    try {
      final response = await _supabaseService.insertPayment(payment);
      await loadSales();
      return response['id'] as int;
    } catch (e) {
      debugPrint('Error adding payment: $e');
      rethrow;
    }
  }

  Future<void> loadMonthlySummaries() async {
    await runBusyFuture(_loadMonthlySummariesData());
  }

  Future<void> _loadMonthlySummariesData() async {
    try {
      _monthlySummaries =
          await _supabaseService.getMonthlySalesSummary();
    } catch (e) {
      debugPrint('Error loading monthly summaries: $e');
      rethrow;
    }
  }

  Future<void> filterSales({
    DateTime? startDate,
    DateTime? endDate,
    String? bikeModel,
    double? minProfit,
    double? maxProfit,
  }) async {
    await runBusyFuture(
      _filterSalesData(
        startDate: startDate,
        endDate: endDate,
        bikeModel: bikeModel,
        minProfit: minProfit,
        maxProfit: maxProfit,
      ),
    );
  }

  Future<void> _filterSalesData({
    DateTime? startDate,
    DateTime? endDate,
    String? bikeModel,
    double? minProfit,
    double? maxProfit,
  }) async {
    try {
      _filteredSales = await _supabaseService.getFilteredSales(
        startDate: startDate,
        endDate: endDate,
        bikeModel: bikeModel,
        minProfit: minProfit,
        maxProfit: maxProfit,
      );
    } catch (e) {
      debugPrint('Error filtering sales: $e');
      rethrow;
    }
  }

  Future<double> getFilteredTotalProfit({
    DateTime? startDate,
    DateTime? endDate,
    String? bikeModel,
  }) async {
    try {
      return await _supabaseService.getTotalProfit(
        startDate: startDate,
        endDate: endDate,
        bikeModel: bikeModel,
      );
    } catch (e) {
      return 0.0;
    }
  }

  Future<double> getFilteredTotalSales({
    DateTime? startDate,
    DateTime? endDate,
    String? bikeModel,
  }) async {
    try {
      return await _supabaseService.getTotalSales(
        startDate: startDate,
        endDate: endDate,
        bikeModel: bikeModel,
      );
    } catch (e) {
      return 0.0;
    }
  }

  void listenToSalesUpdates() {
    _supabaseService.getSalesStream().listen((sales) {
      _sales = sales;
      notifyListeners();
    });
  }

  /// Returns all sales for a given customer name (case-insensitive),
  /// sorted newest-first. Used by SaleDetailScreen to show full history.
  List<Sale> getSalesByCustomer(String customerName) {
    return _sales
        .where((s) => s.customerName.toLowerCase() == customerName.toLowerCase())
        .toList()
      ..sort((a, b) => b.saleDate.compareTo(a.saleDate));
  }
}

import 'package:flutter/material.dart';
import '../core/services/supabase_service.dart';
import 'base_viewmodel.dart';

class DashboardViewModel extends BaseViewModel {
  final SupabaseService _supabaseService = SupabaseService();
  Map<String, dynamic> _stats = {};

  Map<String, dynamic> get stats => _stats;

  Future<void> loadStats() async {
    await runBusyFuture(
      _loadStatsData(),
      busyMessage: 'Loading dashboard...',
      errorMessage: 'Failed to load dashboard',
    );
  }

  Future<void> _loadStatsData() async {
    try {
      _stats = await _supabaseService.getDashboardStats();
    } catch (e) {
      debugPrint('Error loading dashboard stats: $e');
      rethrow;
    }
  }

  // Getters for individual stats
  double get totalSales => _stats['totalSales'] ?? 0.0;
  double get totalReceived => _stats['totalReceived'] ?? 0.0;
  double get totalRemaining => _stats['totalRemaining'] ?? 0.0;
  double get totalProfit => _stats['totalProfit'] ?? 0.0;
  int get totalStock => _stats['totalStock'] ?? 0;
  int get totalCustomers => _stats['totalCustomers'] ?? 0;
}

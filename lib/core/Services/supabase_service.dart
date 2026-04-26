import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../../models/bike_stock.dart';
import '../../models/sale.dart';
import '../../models/payment.dart';
import '../constants/app_constants.dart';

class SupabaseService {
  static final SupabaseService _instance = SupabaseService._internal();

  SupabaseClient? _supabase;
  static bool _initialized = false;
  bool _isInitializing = false;

  SupabaseService._internal();
  factory SupabaseService() => _instance;

  Future<void> initialize() async {
    if (_initialized || _isInitializing) return;

    _isInitializing = true;

    try {
      await dotenv.load(fileName: '.env');
      final url = dotenv.env['SUPABASE_URL'] ?? '';
      final anonKey = dotenv.env['SUPABASE_ANON_KEY'] ?? '';

      if (url.isEmpty || anonKey.isEmpty) {
        throw Exception('Supabase credentials not found in .env file');
      }

      debugPrint("🚀 Supabase initialize() started");
      await Supabase.initialize(url: url, anonKey: anonKey);
      _supabase = Supabase.instance.client;
      _initialized = true;
      debugPrint("✅ Supabase initialized successfully");
    } catch (e) {
      debugPrint("❌ Failed to initialize Supabase: $e");
      rethrow;
    } finally {
      _isInitializing = false;
    }
  }

  // FIXED: Safe client getter
  SupabaseClient get client {
    if (!_initialized || _supabase == null) {
      throw Exception(
        'SupabaseService not initialized. Call initialize() first.',
      );
    }
    return _supabase!;
  }

  // FIXED: Safer method to get client with null check
  SupabaseClient? get safeClient {
    if (!_initialized) {
      debugPrint('⚠️ Supabase not initialized yet');
      return null;
    }
    return _supabase;
  }

  // FIXED: Safer currentUserId getter
  String? get currentUserIdOrNull {
    return _supabase?.auth.currentUser?.id;
  }

  String get currentUserId {
    final id = currentUserIdOrNull;
    if (id == null) throw Exception("User not logged in");
    return id;
  }

  bool get isInitialized => _initialized;
  User? get currentUser => _supabase?.auth.currentUser;
  Stream<AuthState> get authStateChanges =>
      _supabase?.auth.onAuthStateChange ?? const Stream.empty();

  // ==================== AUTH OPERATIONS ====================
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String fullName,
    required String phone,
  }) async {
    return await client.auth.signUp(
      email: email,
      password: password,
      data: {'full_name': fullName, 'phone': phone, 'role': 'showroom_manager'},
    );
  }

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    final response = await client.auth.signInWithPassword(
      email: email,
      password: password,
    );

    // Supabase returns a 200 with a null session when email is unconfirmed.
    // No exception is thrown, so we must check manually.
    if (response.session == null) {
      throw AuthException(
        'Your email address is not confirmed yet. '
        'Please check your inbox and click the confirmation link, '
        'or contact the administrator.',
      );
    }

    return response;
  }

  Future<void> signOut() async => await client.auth.signOut();

  // ==================== STOCK OPERATIONS ====================
  Future<Map<String, dynamic>> insertStock(BikeStock stock) async {
    return await client
            .from('stock')
            .insert({
              'bike_model': stock.bikeModel,
              'color': stock.color,
              'quantity': stock.quantity,
              'purchase_rate': stock.purchaseRate,
              'arrival_date': stock.arrivalDate.toIso8601String(),
              'user_id': currentUserId,
            })
            .select()
            .maybeSingle() ??
        {};
  }

  Future<List<BikeStock>> getAllStock() async {
    final client = safeClient;
    final userId = client?.auth.currentUser?.id;

    if (client == null || userId == null) {
      debugPrint(
        "⚠️ getAllStock: Supabase not initialized or no user logged in",
      );
      return [];
    }

    try {
      final response = await client
          .from('stock')
          .select()
          .eq('user_id', userId)
          .order('arrival_date', ascending: false);

      return (response as List? ?? [])
          .map((map) => BikeStock.fromMap(Map<String, dynamic>.from(map)))
          .toList();
    } catch (e) {
      debugPrint('Error in getAllStock: $e');
      return [];
    }
  }

  Future<int> getAvailableQuantity(String bikeModel) async {
    try {
      final response = await client
          .from('stock')
          .select('quantity')
          .eq('bike_model', bikeModel)
          .eq('user_id', currentUserId)
          .gt('quantity', 0);

      int total = 0;
      for (var item in response ?? []) {
        total += (item['quantity'] as int?) ?? 0;
      }
      return total;
    } catch (e) {
      debugPrint('Error in getAvailableQuantity: $e');
      return 0;
    }
  }

  Future<double> getAveragePurchaseRate(String bikeModel) async {
    try {
      final response = await client
          .from('stock')
          .select('purchase_rate, quantity')
          .eq('bike_model', bikeModel)
          .eq('user_id', currentUserId)
          .gt('quantity', 0);

      if (response == null || response.isEmpty) return 0.0;

      double totalValue = 0;
      int totalQuantity = 0;

      for (var item in response) {
        final rate = (item['purchase_rate'] as num?)?.toDouble() ?? 0.0;
        final quantity = item['quantity'] as int? ?? 0;
        totalValue += rate * quantity;
        totalQuantity += quantity;
      }

      return totalQuantity > 0 ? totalValue / totalQuantity : 0.0;
    } catch (e) {
      debugPrint('Error in getAveragePurchaseRate: $e');
      return 0.0;
    }
  }

  Future<void> reduceStock(String bikeModel, int quantity) async {
    int remainingToReduce = quantity;

    try {
      final response = await client
          .from('stock')
          .select()
          .eq('bike_model', bikeModel)
          .eq('user_id', currentUserId)
          .gt('quantity', 0)
          .order('arrival_date', ascending: true);

      for (var stockMap in response ?? []) {
        if (remainingToReduce <= 0) break;

        final stock = BikeStock.fromMap(Map<String, dynamic>.from(stockMap));
        final reduceAmount = remainingToReduce > stock.quantity
            ? stock.quantity
            : remainingToReduce;

        await client
            .from('stock')
            .update({'quantity': stock.quantity - reduceAmount})
            .eq('id', stock.id as Object);
        remainingToReduce -= reduceAmount;
      }
    } catch (e) {
      debugPrint('Error in reduceStock: $e');
      rethrow;
    }
  }

  Future<void> updateStock(BikeStock stock) async {
    if (stock.id == null) return;

    try {
      await client
          .from('stock')
          .update(stock.toMap())
          .eq('id', stock.id as Object);
    } catch (e) {
      debugPrint('Error in updateStock: $e');
      rethrow;
    }
  }

  Future<void> deleteStock(int id) async {
    try {
      await client.from('stock').delete().eq('id', id);
    } catch (e) {
      debugPrint('Error in deleteStock: $e');
      rethrow;
    }
  }

  Stream<List<BikeStock>> getStockStream() {
    final client = safeClient;
    final userId = client?.auth.currentUser?.id;

    if (client == null || userId == null) return const Stream.empty();

    return client
        .from('stock')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .map(
          (event) => (event as List? ?? [])
              .map((map) => BikeStock.fromMap(Map<String, dynamic>.from(map)))
              .toList(),
        );
  }

  // ==================== SALES OPERATIONS ====================
  Future<Map<String, dynamic>> insertSale(Sale sale) async {
    try {
      final response = await client
          .from('sales')
          .insert({
            'customer_name': sale.customerName,
            'bike_model': sale.bikeModel,
            'quantity': sale.quantity,
            'purchase_rate': sale.purchaseRate,
            'selling_rate': sale.sellingRate,
            'paid_amount': sale.paidAmount,
            'payment_type': sale.paymentType,
            'sale_date': sale.saleDate.toIso8601String(),
            'user_id': currentUserId,
          })
          .select()
          .maybeSingle();
      return response ?? {};
    } catch (e) {
      debugPrint('Error in insertSale: $e');
      rethrow;
    }
  }

  // FIXED: getAllSales method
  Future<List<Sale>> getAllSales() async {
    final client = safeClient;
    final userId = client?.auth.currentUser?.id;

    if (client == null || userId == null) {
      debugPrint(
        "⚠️ getAllSales: Supabase not initialized or no user logged in",
      );
      return [];
    }

    try {
      debugPrint("🔍 Fetching sales for user: $userId");

      final response = await client
          .from('sales')
          .select()
          .eq('user_id', userId)
          .order('sale_date', ascending: false);

      final sales = (response as List? ?? [])
          .map((map) => Sale.fromMap(Map<String, dynamic>.from(map)))
          .toList();

      debugPrint("✅ Found ${sales.length} sales");
      return sales;
    } catch (e) {
      debugPrint('❌ Error in getAllSales: $e');
      return [];
    }
  }

  Future<Sale?> getSaleById(int id) async {
    try {
      final response = await client
          .from('sales')
          .select()
          .eq('id', id)
          .eq('user_id', currentUserId)
          .maybeSingle();

      if (response == null) return null;
      return Sale.fromMap(Map<String, dynamic>.from(response));
    } catch (e) {
      debugPrint('Error in getSaleById: $e');
      return null;
    }
  }

  Future<void> updateSale(Sale sale) async {
    if (sale.id == null) return;

    try {
      await client
          .from('sales')
          .update(sale.toMap())
          .eq('id', sale.id as Object);
    } catch (e) {
      debugPrint('Error in updateSale: $e');
      rethrow;
    }
  }

  Future<void> deleteSale(int id) async {
    try {
      await client.from('sales').delete().eq('id', id);
    } catch (e) {
      debugPrint('Error in deleteSale: $e');
      rethrow;
    }
  }

  Stream<List<Sale>> getSalesStream() {
    final client = safeClient;
    final userId = client?.auth.currentUser?.id;

    if (client == null || userId == null) return const Stream.empty();

    return client
        .from('sales')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .map(
          (event) => (event as List? ?? [])
              .map((map) => Sale.fromMap(Map<String, dynamic>.from(map)))
              .toList(),
        );
  }

  Future<List<Sale>> getFilteredSales({
    DateTime? startDate,
    DateTime? endDate,
    String? bikeModel,
    double? minProfit,
    double? maxProfit,
  }) async {
    final client = safeClient;
    final userId = client?.auth.currentUser?.id;

    if (client == null || userId == null) return [];

    try {
      var query = client.from('sales').select().eq('user_id', userId);

      if (startDate != null)
        query = query.gte('sale_date', startDate.toIso8601String());
      if (endDate != null)
        query = query.lte('sale_date', endDate.toIso8601String());
      if (bikeModel != null && bikeModel.isNotEmpty)
        query = query.eq('bike_model', bikeModel);

      final response = await query.order('sale_date', ascending: false);

      List<Sale> sales = (response as List? ?? [])
          .map((map) => Sale.fromMap(Map<String, dynamic>.from(map)))
          .toList();

      if (minProfit != null)
        sales = sales.where((s) => s.profit >= minProfit).toList();
      if (maxProfit != null)
        sales = sales.where((s) => s.profit <= maxProfit).toList();

      return sales;
    } catch (e) {
      debugPrint('Error in getFilteredSales: $e');
      return [];
    }
  }

  Future<double> getTotalProfit({
    DateTime? startDate,
    DateTime? endDate,
    String? bikeModel,
  }) async {
    try {
      final sales = await getFilteredSales(
        startDate: startDate,
        endDate: endDate,
        bikeModel: bikeModel,
      );

      double totalProfit = 0.0;
      for (var s in sales) {
        totalProfit += s.profit;
      }
      return totalProfit;
    } catch (e) {
      debugPrint('Error in getTotalProfit: $e');
      return 0.0;
    }
  }

  Future<double> getTotalSales({
    DateTime? startDate,
    DateTime? endDate,
    String? bikeModel,
  }) async {
    try {
      final sales = await getFilteredSales(
        startDate: startDate,
        endDate: endDate,
        bikeModel: bikeModel,
      );

      double totalSales = 0.0;
      for (var s in sales) {
        totalSales += s.total;
      }
      return totalSales;
    } catch (e) {
      debugPrint('Error in getTotalSales: $e');
      return 0.0;
    }
  }

  // ==================== PAYMENT OPERATIONS ====================
  Future<Map<String, dynamic>> insertPayment(Payment payment) async {
    try {
      final response = await client
          .from('payments')
          .insert({
            'sale_id': payment.saleId,
            'amount': payment.amount,
            'payment_type': payment.paymentType,
            'payment_date': payment.paymentDate.toIso8601String(),
            'user_id': currentUserId,
          })
          .select()
          .maybeSingle();

      return response ?? {};
    } catch (e) {
      debugPrint('Error in insertPayment: $e');
      rethrow;
    }
  }

  Future<List<Payment>> getPaymentsBySaleId(int saleId) async {
    try {
      final response = await client
          .from('payments')
          .select()
          .eq('sale_id', saleId)
          .eq('user_id', currentUserId)
          .order('payment_date', ascending: false);

      return (response as List? ?? [])
          .map((map) => Payment.fromMap(Map<String, dynamic>.from(map)))
          .toList();
    } catch (e) {
      debugPrint('Error in getPaymentsBySaleId: $e');
      return [];
    }
  }

  Future<double> getTotalPaidAmount(int saleId) async {
    try {
      double total = 0.0;

      final saleResponse = await client
          .from('sales')
          .select('paid_amount')
          .eq('id', saleId)
          .eq('user_id', currentUserId)
          .maybeSingle();

      total += (saleResponse?['paid_amount'] as num?)?.toDouble() ?? 0.0;

      final paymentResponse = await client
          .from('payments')
          .select('amount')
          .eq('sale_id', saleId)
          .eq('user_id', currentUserId);

      for (var payment in paymentResponse ?? []) {
        total += (payment['amount'] as num?)?.toDouble() ?? 0.0;
      }

      return total;
    } catch (e) {
      debugPrint('Error in getTotalPaidAmount: $e');
      return 0.0;
    }
  }

  // ==================== DASHBOARD STATISTICS ====================
  Future<Map<String, dynamic>> getDashboardStats() async {
    try {
      double totalSales = 0, totalProfit = 0, totalReceived = 0;
      int totalStock = 0, totalCustomers = 0;

      final salesResponse = await client
          .from('sales')
          .select('quantity, selling_rate, purchase_rate, paid_amount')
          .eq('user_id', currentUserId);

      for (var sale in salesResponse ?? []) {
        final quantity = (sale['quantity'] as int?) ?? 0;
        final sellingRate = (sale['selling_rate'] as num?)?.toDouble() ?? 0;
        final purchaseRate = (sale['purchase_rate'] as num?)?.toDouble() ?? 0;
        final paidAmount = (sale['paid_amount'] as num?)?.toDouble() ?? 0;

        totalSales += quantity * sellingRate;
        totalProfit += quantity * (sellingRate - purchaseRate);
        totalReceived += paidAmount;
        totalCustomers++;
      }

      final payments = await client
          .from('payments')
          .select('amount')
          .eq('user_id', currentUserId);
      for (var p in payments ?? [])
        totalReceived += (p['amount'] as num?)?.toDouble() ?? 0;

      final stockResponse = await client
          .from('stock')
          .select('quantity')
          .eq('user_id', currentUserId);
      for (var s in stockResponse ?? [])
        totalStock += (s['quantity'] as int?) ?? 0;

      return {
        'totalSales': totalSales,
        'totalReceived': totalReceived,
        'totalRemaining': totalSales - totalReceived,
        'totalProfit': totalProfit,
        'totalStock': totalStock,
        'totalCustomers': totalCustomers,
      };
    } catch (e) {
      debugPrint('Error in getDashboardStats: $e');
      return {
        'totalSales': 0.0,
        'totalReceived': 0.0,
        'totalRemaining': 0.0,
        'totalProfit': 0.0,
        'totalStock': 0,
        'totalCustomers': 0,
      };
    }
  }

  // ==================== MONTHLY REPORT ====================
  Future<List<MonthlySummary>> getMonthlySalesSummary() async {
    try {
      final response = await client
          .from('sales')
          .select('sale_date, selling_rate, purchase_rate, quantity')
          .eq('user_id', currentUserId)
          .order('sale_date', ascending: false);

      final Map<String, MonthlySummary> monthlyData = {};

      for (var sale in response ?? []) {
        final saleDateStr = sale['sale_date'] as String?;
        if (saleDateStr == null) continue;

        final saleDate = DateTime.tryParse(saleDateStr);
        if (saleDate == null) continue;

        final monthYear =
            '${saleDate.year}-${saleDate.month.toString().padLeft(2, '0')}';
        final sellingRate = (sale['selling_rate'] as num?)?.toDouble() ?? 0;
        final purchaseRate = (sale['purchase_rate'] as num?)?.toDouble() ?? 0;
        final quantity = (sale['quantity'] as int?) ?? 0;

        final saleAmount = sellingRate * quantity;
        final profit = (sellingRate - purchaseRate) * quantity;

        if (monthlyData.containsKey(monthYear)) {
          final existing = monthlyData[monthYear]!;
          monthlyData[monthYear] = MonthlySummary(
            monthYear: monthYear,
            year: saleDate.year,
            month: saleDate.month,
            totalSales: existing.totalSales + saleAmount,
            totalProfit: existing.totalProfit + profit,
            totalSalesCount: existing.totalSalesCount + 1,
          );
        } else {
          monthlyData[monthYear] = MonthlySummary(
            monthYear: monthYear,
            year: saleDate.year,
            month: saleDate.month,
            totalSales: saleAmount,
            totalProfit: profit,
            totalSalesCount: 1,
          );
        }
      }

      return monthlyData.values.toList()..sort((a, b) {
        if (a.year != b.year) return b.year.compareTo(a.year);
        return b.month.compareTo(a.month);
      });
    } catch (e) {
      debugPrint('Error in getMonthlySalesSummary: $e');
      return [];
    }
  }
}

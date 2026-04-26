// import 'package:flutter/foundation.dart';

// import '../../models/bike_stock.dart';
// import '../../models/sale.dart';
// import '../../models/payment.dart';
// import '../constants/app_constants.dart';

// class DatabaseHelper {
//   static final DatabaseHelper _instance = DatabaseHelper._internal();
//   Database? _database;

//   DatabaseHelper._internal();

//   factory DatabaseHelper() => _instance;

//   Future<Database> get database async {
//     if (_database != null) return _database!;
//     _database = await _initDatabase();
//     return _database!;
//   }

//   Future<Database> _initDatabase() async {
//     final dbPath = await getDatabasesPath();
//     final path = join(dbPath, AppConstants.dbName);

//     return await openDatabase(path, version: 1, onCreate: _onCreate);
//   }

//   Future<void> _onCreate(Database db, int version) async {
//     // Stock table
//     await db.execute('''
//       CREATE TABLE IF NOT EXISTS stock_table (
//         id INTEGER PRIMARY KEY AUTOINCREMENT,
//         bike_model TEXT NOT NULL,
//         color TEXT NOT NULL,
//         quantity INTEGER NOT NULL,
//         purchase_rate REAL NOT NULL,
//         arrival_date TEXT NOT NULL
//       )
//     ''');

//     // Sales table
//     await db.execute('''
//       CREATE TABLE IF NOT EXISTS sale_table (
//         id INTEGER PRIMARY KEY AUTOINCREMENT,
//         customer_name TEXT NOT NULL,
//         bike_model TEXT NOT NULL,
//         quantity INTEGER NOT NULL,
//         purchase_rate REAL NOT NULL,
//         selling_rate REAL NOT NULL,
//         paid_amount REAL NOT NULL,
//         payment_type TEXT NOT NULL,
//         sale_date TEXT NOT NULL
//       )
//     ''');

//     // Payments table
//     await db.execute('''
//       CREATE TABLE IF NOT EXISTS payment_table (
//         id INTEGER PRIMARY KEY AUTOINCREMENT,
//         sale_id INTEGER NOT NULL,
//         amount REAL NOT NULL,
//         payment_type TEXT NOT NULL,
//         payment_date TEXT NOT NULL
//       )
//     ''');
//   }

//   // ==================== STOCK OPERATIONS ====================
//   Future<int> insertStock(BikeStock stock) async {
//     final db = await database;
//     return await db.insert('stock_table', stock.toMap());
//   }

//   Future<List<BikeStock>> getAllStock() async {
//     final db = await database;
//     final List<Map<String, dynamic>> maps = await db.query('stock_table');
//     return List.generate(maps.length, (i) => BikeStock.fromMap(maps[i]));
//   }

//   Future<int> getAvailableQuantity(String bikeModel) async {
//     final db = await database;
//     final result = await db.rawQuery(
//       'SELECT SUM(quantity) as total FROM stock_table WHERE bike_model = ?',
//       [bikeModel],
//     );
//     return (result.first['total'] as int?) ?? 0;
//   }

//   Future<bool> reduceStock(String bikeModel, int quantity) async {
//     final db = await database;

//     final stocks = await db.query(
//       'stock_table',
//       where: 'bike_model = ? AND quantity > 0',
//       whereArgs: [bikeModel],
//       orderBy: 'arrival_date ASC',
//     );

//     int remainingToReduce = quantity;

//     for (var stockMap in stocks) {
//       if (remainingToReduce <= 0) break;

//       final stock = BikeStock.fromMap(stockMap);
//       final int reduceAmount = remainingToReduce > stock.quantity
//           ? stock.quantity
//           : remainingToReduce;

//       final newQuantity = stock.quantity - reduceAmount;

//       await db.update(
//         'stock_table',
//         {'quantity': newQuantity},
//         where: 'id = ?',
//         whereArgs: [stock.id],
//       );

//       remainingToReduce -= reduceAmount;
//     }

//     return remainingToReduce == 0;
//   }

//   Future<int> deleteStock(int id) async {
//     final db = await database;
//     return await db.delete('stock_table', where: 'id = ?', whereArgs: [id]);
//   }

//   // ==================== SALES OPERATIONS ====================
//   Future<int> insertSale(Sale sale) async {
//     final db = await database;
//     return await db.insert('sale_table', sale.toMap());
//   }

//   Future<List<Sale>> getAllSales() async {
//     final db = await database;
//     final List<Map<String, dynamic>> maps = await db.query(
//       'sale_table',
//       orderBy: 'sale_date DESC',
//     );
//     return List.generate(maps.length, (i) => Sale.fromMap(maps[i]));
//   }

//   Future<Sale?> getSaleById(int id) async {
//     final db = await database;
//     final List<Map<String, dynamic>> maps = await db.query(
//       'sale_table',
//       where: 'id = ?',
//       whereArgs: [id],
//     );
//     if (maps.isEmpty) return null;
//     return Sale.fromMap(maps.first);
//   }

//   Future<int> deleteSale(int id) async {
//     final db = await database;
//     // Delete associated payments first
//     await db.delete('payment_table', where: 'sale_id = ?', whereArgs: [id]);
//     // Delete sale
//     return await db.delete('sale_table', where: 'id = ?', whereArgs: [id]);
//   }

//   // ==================== PAYMENT OPERATIONS ====================
//   Future<int> insertPayment(Payment payment) async {
//     final db = await database;
//     return await db.insert('payment_table', payment.toMap());
//   }

//   Future<List<Payment>> getPaymentsBySaleId(int saleId) async {
//     final db = await database;
//     final List<Map<String, dynamic>> maps = await db.query(
//       'payment_table',
//       where: 'sale_id = ?',
//       whereArgs: [saleId],
//       orderBy: 'payment_date DESC',
//     );
//     return List.generate(maps.length, (i) => Payment.fromMap(maps[i]));
//   }

//   Future<double> getTotalPaidAmount(int saleId) async {
//     final db = await database;

//     // Get initial paid amount from sale
//     final saleResult = await db.query(
//       'sale_table',
//       columns: ['paid_amount'],
//       where: 'id = ?',
//       whereArgs: [saleId],
//     );

//     double initialPaid = 0;
//     if (saleResult.isNotEmpty) {
//       initialPaid = saleResult.first['paid_amount'] as double;
//     }

//     // Get additional payments
//     final paymentResult = await db.rawQuery(
//       'SELECT SUM(amount) as total FROM payment_table WHERE sale_id = ?',
//       [saleId],
//     );

//     double additionalPaid = (paymentResult.first['total'] as double?) ?? 0;

//     return initialPaid + additionalPaid;
//   }

//   // ==================== DASHBOARD STATISTICS ====================
//   Future<Map<String, dynamic>> getDashboardStats() async {
//     final db = await database;

//     // Total sales amount
//     final totalSalesResult = await db.rawQuery(
//       'SELECT SUM(quantity * selling_rate) as total FROM sale_table',
//     );
//     final totalSales = (totalSalesResult.first['total'] as double?) ?? 0;

//     // Total received (initial payments + additional payments)
//     final initialPaidResult = await db.rawQuery(
//       'SELECT SUM(paid_amount) as total FROM sale_table',
//     );
//     final initialPaid = (initialPaidResult.first['total'] as double?) ?? 0;

//     final additionalPaidResult = await db.rawQuery(
//       'SELECT SUM(amount) as total FROM payment_table',
//     );
//     final additionalPaid =
//         (additionalPaidResult.first['total'] as double?) ?? 0;

//     final totalReceived = initialPaid + additionalPaid;
//     final totalRemaining = totalSales - totalReceived;

//     // Total profit
//     final profitResult = await db.rawQuery(
//       'SELECT SUM((selling_rate - purchase_rate) * quantity) as total FROM sale_table',
//     );
//     final totalProfit = (profitResult.first['total'] as double?) ?? 0;

//     // Total bikes in stock
//     final stockResult = await db.rawQuery(
//       'SELECT SUM(quantity) as total FROM stock_table',
//     );
//     final totalStock = (stockResult.first['total'] as int?) ?? 0;

//     return {
//       'totalSales': totalSales,
//       'totalReceived': totalReceived,
//       'totalRemaining': totalRemaining,
//       'totalProfit': totalProfit,
//       'totalStock': totalStock,
//     };
//   }

//   // Get average purchase rate for a bike model
//   Future<double> getAveragePurchaseRate(String bikeModel) async {
//     try {
//       final db = await database;
//       final result = await db.rawQuery(
//         '''
//         SELECT AVG(purchase_rate) as avg_rate 
//         FROM stock_table 
//         WHERE bike_model = ? AND quantity > 0
//         ''',
//         [bikeModel],
//       );
//       return (result.first['avg_rate'] as double?) ?? 0.0;
//     } catch (e) {
//       debugPrint('Error getting average purchase rate: $e');
//       return 0.0;
//     }
//   }

//   // Update stock
//   Future<int> updateStock(BikeStock stock) async {
//     try {
//       final db = await database;
//       return await db.update(
//         'stock_table',
//         stock.toMap(),
//         where: 'id = ?',
//         whereArgs: [stock.id],
//       );
//     } catch (e) {
//       debugPrint('Error updating stock: $e');
//       rethrow;
//     }
//   }

//   // Update sale
//   Future<int> updateSale(Sale sale) async {
//     try {
//       final db = await database;
//       return await db.update(
//         'sale_table',
//         sale.toMap(),
//         where: 'id = ?',
//         whereArgs: [sale.id],
//       );
//     } catch (e) {
//       debugPrint('Error updating sale: $e');
//       rethrow;
//     }
//   }
// }

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:showroom_sales_app/core/constants/app_constants.dart';
import 'package:showroom_sales_app/view/widgets/custom_btn.dart';
import 'package:showroom_sales_app/view_models/sales_viewmodel.dart';
import '../models/sale.dart';
import '../models/payment.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/responsive.dart';
import 'add_sale_screen.dart';

class SaleDetailScreen extends StatefulWidget {
  /// The sale that was tapped. Used as the "anchor" to identify the customer.
  final Sale sale;
  const SaleDetailScreen({Key? key, required this.sale}) : super(key: key);

  @override
  State<SaleDetailScreen> createState() => _SaleDetailScreenState();
}

class _SaleDetailScreenState extends State<SaleDetailScreen> {
  final TextEditingController _paymentAmountController = TextEditingController();
  final TextEditingController _paymentTypeController = TextEditingController();

  // Payments keyed by saleId so we load once for each sale in the history
  final Map<int, List<Payment>> _paymentsBySale = {};
  final Map<int, double> _totalPaidBySale = {};

  bool _isAddingPayment = false;

  @override
  void initState() {
    super.initState();
    _loadAllPayments();
  }

  Future<void> _loadAllPayments() async {
    final salesViewModel = Provider.of<SalesViewModel>(context, listen: false);
    final allSales = salesViewModel.getSalesByCustomer(widget.sale.customerName);

    for (final sale in allSales) {
      if (sale.id == null) continue;
      final payments = await salesViewModel.getPaymentsBySaleId(sale.id!);
      final totalPaid = await salesViewModel.getTotalPaidForSale(sale.id!);
      _paymentsBySale[sale.id!] = payments;
      _totalPaidBySale[sale.id!] = totalPaid;
    }
    if (mounted) setState(() {});
  }

  Future<void> _addPayment(Sale sale) async {
    if (_paymentAmountController.text.isEmpty) return;
    if (_isAddingPayment) return;
    setState(() => _isAddingPayment = true);

    final salesViewModel = Provider.of<SalesViewModel>(context, listen: false);
    try {
      final payment = Payment(
        saleId: sale.id!,
        amount: double.parse(_paymentAmountController.text),
        paymentType: _paymentTypeController.text.isEmpty
            ? sale.paymentType
            : _paymentTypeController.text,
        paymentDate: DateTime.now(),
      );
      await salesViewModel.addPayment(payment);
      _paymentAmountController.clear();
      _paymentTypeController.clear();
      await _loadAllPayments();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Payment added successfully'),
          backgroundColor: AppTheme.success,
        ));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: AppTheme.error),
        );
      }
    } finally {
      if (mounted) setState(() => _isAddingPayment = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = Responsive.of(context);
    final salesViewModel = Provider.of<SalesViewModel>(context);

    // All sales for this customer — full history
    final allSales = salesViewModel.getSalesByCustomer(widget.sale.customerName);

    // Aggregate totals across all their sales
    double grandTotal = 0;
    double grandPaid = 0;
    int totalBikes = 0;
    for (final s in allSales) {
      grandTotal += s.total;
      grandPaid += _totalPaidBySale[s.id ?? -1] ?? s.paidAmount;
      totalBikes += s.quantity;
    }
    final grandRemaining = grandTotal - grandPaid;
    final isFullyPaid = grandPaid >= grandTotal;
    final progress = grandTotal > 0 ? (grandPaid / grandTotal).clamp(0.0, 1.0) : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.sale.customerName),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          // Add another sale (different bike) for this customer
          IconButton(
            icon: const Icon(Icons.add_shopping_cart_rounded),
            tooltip: 'Add new bike for this customer',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AddSaleScreen(prefillCustomerName: widget.sale.customerName),
              ),
            ).then((_) => _loadAllPayments()),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(r.screenPadding, r.spacing(16), r.screenPadding, r.spacing(24)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Customer Summary Header ──────────────────────────
            Container(
              padding: EdgeInsets.all(r.spacing(18)),
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: r.spacing(48),
                        height: r.spacing(48),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Text(
                            widget.sale.customerName.isNotEmpty
                                ? widget.sale.customerName[0].toUpperCase()
                                : 'C',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: r.fontSize(20)),
                          ),
                        ),
                      ),
                      SizedBox(width: r.spacing(12)),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(widget.sale.customerName,
                                style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: r.fontSize(16))),
                            SizedBox(height: 3),
                            Text(
                              '$totalBikes bike${totalBikes != 1 ? 's' : ''} · ${allSales.length} transaction${allSales.length != 1 ? 's' : ''}',
                              style: TextStyle(
                                  color: Colors.white70, fontSize: r.fontSize(12)),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: r.spacing(10), vertical: r.spacing(5)),
                        decoration: BoxDecoration(
                          color: isFullyPaid ? AppTheme.success : AppTheme.warning,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          isFullyPaid ? 'Paid' : 'Pending',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: r.fontSize(11)),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: r.spacing(16)),
                  // Grand total progress
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progress,
                      backgroundColor: Colors.white.withOpacity(0.2),
                      valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                      minHeight: 6,
                    ),
                  ),
                  SizedBox(height: r.spacing(8)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${(progress * 100).toStringAsFixed(0)}% paid',
                          style: TextStyle(color: Colors.white70, fontSize: r.fontSize(11))),
                      Text(
                        'Rs${grandPaid.toStringAsFixed(0)} / Rs${grandTotal.toStringAsFixed(0)}',
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: r.fontSize(11)),
                      ),
                    ],
                  ),
                  SizedBox(height: r.spacing(12)),
                  // Grand totals row
                  Row(
                    children: [
                      _headerStat(context, 'Total', 'Rs${grandTotal.toStringAsFixed(0)}'),
                      _headerStat(context, 'Paid', 'Rs${grandPaid.toStringAsFixed(0)}'),
                      _headerStat(context, 'Due',
                          'Rs${grandRemaining.toStringAsFixed(0)}',
                          valueColor: grandRemaining > 0
                              ? const Color(0xFFFDE68A)
                              : const Color(0xFF6EE7B7)),
                    ],
                  ),
                ],
              ),
            ),

            SizedBox(height: r.spacing(22)),

            // ── Full Purchase History ────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Purchase History',
                    style: TextStyle(
                        fontSize: r.fontSize(16),
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textDark)),
                Container(
                  padding: EdgeInsets.symmetric(
                      horizontal: r.spacing(8), vertical: r.spacing(4)),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryBlue.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text('${allSales.length} bike type${allSales.length != 1 ? 's' : ''}',
                      style: TextStyle(
                          color: AppTheme.primaryBlue,
                          fontSize: r.fontSize(11),
                          fontWeight: FontWeight.w600)),
                ),
              ],
            ),
            SizedBox(height: r.spacing(12)),

            // One card per sale (one per bike model purchase)
            ...allSales.map((sale) {
              final saleId = sale.id ?? -1;
              final totalPaid = _totalPaidBySale[saleId] ?? sale.paidAmount;
              final payments = _paymentsBySale[saleId] ?? [];
              final saleRemaining = sale.total - totalPaid;
              final salePaid = totalPaid >= sale.total;
              final saleProgress = sale.total > 0 ? (totalPaid / sale.total).clamp(0.0, 1.0) : 0.0;

              return Padding(
                padding: EdgeInsets.only(bottom: r.spacing(14)),
                child: Container(
                  decoration: AppTheme.cardDecoration(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Bike header ───────────────────────
                      Container(
                        padding: EdgeInsets.all(r.spacing(14)),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryBlue.withOpacity(0.04),
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                          border: Border(
                              bottom: BorderSide(color: Colors.grey.shade100)),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: r.spacing(36),
                              height: r.spacing(36),
                              decoration: BoxDecoration(
                                gradient: AppTheme.primaryGradient,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(Icons.directions_bike_rounded,
                                  color: Colors.white, size: r.iconSize(18)),
                            ),
                            SizedBox(width: r.spacing(10)),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(sale.bikeModel,
                                      style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: r.fontSize(14),
                                          color: AppTheme.textDark)),
                                  Text(
                                    '${sale.saleDate.day}/${sale.saleDate.month}/${sale.saleDate.year}  ·  Qty: ${sale.quantity}',
                                    style: TextStyle(
                                        color: AppTheme.textGrey,
                                        fontSize: r.fontSize(11)),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: r.spacing(8), vertical: r.spacing(4)),
                              decoration: BoxDecoration(
                                color: salePaid
                                    ? AppTheme.success.withOpacity(0.1)
                                    : AppTheme.warning.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                salePaid ? 'Paid' : 'Pending',
                                style: TextStyle(
                                    color: salePaid ? AppTheme.success : AppTheme.warning,
                                    fontWeight: FontWeight.w700,
                                    fontSize: r.fontSize(10)),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // ── Financial details ─────────────────
                      Padding(
                        padding: EdgeInsets.all(r.spacing(14)),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Expanded(child: _detailBox(context, 'Selling Rate', 'Rs${sale.sellingRate.toStringAsFixed(0)}', AppTheme.primaryBlue)),
                                SizedBox(width: r.spacing(8)),
                                Expanded(child: _detailBox(context, 'Purchase Rate', 'Rs${sale.purchaseRate.toStringAsFixed(0)}', AppTheme.textGrey)),
                                SizedBox(width: r.spacing(8)),
                                Expanded(child: _detailBox(context, 'Profit', 'Rs${sale.profit.toStringAsFixed(0)}', AppTheme.success)),
                              ],
                            ),
                            SizedBox(height: r.spacing(12)),
                            // Progress for this bike
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: saleProgress,
                                backgroundColor: const Color(0xFFE2E8F0),
                                valueColor: AlwaysStoppedAnimation<Color>(
                                    salePaid ? AppTheme.success : AppTheme.primaryBlue),
                                minHeight: 5,
                              ),
                            ),
                            SizedBox(height: r.spacing(6)),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Paid: Rs${totalPaid.toStringAsFixed(0)} / Rs${sale.total.toStringAsFixed(0)}',
                                    style: TextStyle(color: AppTheme.textGrey, fontSize: r.fontSize(11))),
                                Text(
                                  saleRemaining > 0
                                      ? 'Due: Rs${saleRemaining.toStringAsFixed(0)}'
                                      : 'Fully Paid',
                                  style: TextStyle(
                                    color: saleRemaining > 0 ? AppTheme.warning : AppTheme.success,
                                    fontWeight: FontWeight.w600,
                                    fontSize: r.fontSize(11),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // ── Payment entries for this bike ─────
                      if (payments.isNotEmpty) ...[
                        Divider(color: Colors.grey.shade100, height: 1),
                        Padding(
                          padding: EdgeInsets.fromLTRB(r.spacing(14), r.spacing(10), r.spacing(14), r.spacing(10)),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Payments',
                                  style: TextStyle(
                                      color: AppTheme.textGrey,
                                      fontSize: r.fontSize(11),
                                      fontWeight: FontWeight.w600)),
                              SizedBox(height: r.spacing(6)),
                              ...payments.map((p) => Padding(
                                    padding: EdgeInsets.only(bottom: r.spacing(6)),
                                    child: _paymentRow(context, p),
                                  )),
                            ],
                          ),
                        ),
                      ],

                      // ── Add payment for THIS bike ─────────
                      if (saleRemaining > 0) ...[
                        Divider(color: Colors.grey.shade100, height: 1),
                        Padding(
                          padding: EdgeInsets.all(r.spacing(14)),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Add Payment  ·  Due Rs${saleRemaining.toStringAsFixed(0)}',
                                style: TextStyle(
                                    color: AppTheme.warning,
                                    fontSize: r.fontSize(12),
                                    fontWeight: FontWeight.w600),
                              ),
                              SizedBox(height: r.spacing(10)),
                              Row(
                                children: [
                                  Expanded(
                                    child: TextFormField(
                                      controller: _paymentAmountController,
                                      decoration: InputDecoration(
                                        hintText: 'Amount (Rs)',
                                        prefixIcon: Icon(Icons.payments_outlined, size: r.iconSize(18)),
                                        contentPadding: EdgeInsets.symmetric(vertical: r.spacing(12), horizontal: r.spacing(12)),
                                      ),
                                      keyboardType: TextInputType.number,
                                    ),
                                  ),
                                  SizedBox(width: r.spacing(8)),
                                  SizedBox(
                                    height: r.spacing(48),
                                    child: ElevatedButton(
                                      onPressed: _isAddingPayment ? null : () => _addPayment(sale),
                                      style: ElevatedButton.styleFrom(
                                        padding: EdgeInsets.symmetric(horizontal: r.spacing(14)),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                      ),
                                      child: _isAddingPayment
                                          ? SizedBox(
                                              width: 18,
                                              height: 18,
                                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                            )
                                          : Icon(Icons.add_rounded, size: r.iconSize(20)),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }).toList(),

            // ── Grand Summary Footer ─────────────────────────────
            Container(
              padding: EdgeInsets.all(r.spacing(16)),
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Grand Summary',
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: r.fontSize(14))),
                  SizedBox(height: r.spacing(12)),
                  _grandRow(context, 'Total Bikes Purchased', '$totalBikes'),
                  SizedBox(height: r.spacing(6)),
                  _grandRow(context, 'Grand Total', 'Rs${grandTotal.toStringAsFixed(0)}'),
                  SizedBox(height: r.spacing(6)),
                  _grandRow(context, 'Total Paid', 'Rs${grandPaid.toStringAsFixed(0)}',
                      valueColor: const Color(0xFF6EE7B7)),
                  SizedBox(height: r.spacing(6)),
                  _grandRow(context, 'Total Remaining', 'Rs${grandRemaining.toStringAsFixed(0)}',
                      valueColor: grandRemaining > 0
                          ? const Color(0xFFFDE68A)
                          : const Color(0xFF6EE7B7)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _headerStat(BuildContext context, String label, String value,
      {Color valueColor = Colors.white}) {
    final r = Responsive.of(context);
    return Expanded(
      child: Column(
        children: [
          Text(value,
              style: TextStyle(
                  color: valueColor, fontWeight: FontWeight.w800, fontSize: r.fontSize(13))),
          Text(label, style: TextStyle(color: Colors.white60, fontSize: r.fontSize(10))),
        ],
      ),
    );
  }

  Widget _detailBox(BuildContext context, String label, String value, Color color) {
    final r = Responsive.of(context);
    return Container(
      padding: EdgeInsets.all(r.spacing(8)),
      decoration: BoxDecoration(
        color: color.withOpacity(0.06),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: AppTheme.textGrey, fontSize: r.fontSize(10))),
          SizedBox(height: 2),
          Text(value,
              style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: r.fontSize(12)),
              overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }

  Widget _paymentRow(BuildContext context, Payment payment) {
    final r = Responsive.of(context);
    return Row(
      children: [
        Icon(Icons.check_circle_rounded, color: AppTheme.success, size: r.iconSize(14)),
        SizedBox(width: r.spacing(6)),
        Expanded(
          child: Text(
            '${payment.paymentType}  ·  ${payment.paymentDate.day}/${payment.paymentDate.month}/${payment.paymentDate.year}',
            style: TextStyle(color: AppTheme.textGrey, fontSize: r.fontSize(11)),
          ),
        ),
        Text('Rs${payment.amount.toStringAsFixed(0)}',
            style: TextStyle(
                color: AppTheme.success, fontWeight: FontWeight.w700, fontSize: r.fontSize(12))),
      ],
    );
  }

  Widget _grandRow(BuildContext context, String label, String value,
      {Color valueColor = Colors.white}) {
    final r = Responsive.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: Colors.white70, fontSize: r.fontSize(13))),
        Text(value,
            style: TextStyle(
                color: valueColor, fontWeight: FontWeight.w700, fontSize: r.fontSize(13))),
      ],
    );
  }

  @override
  void dispose() {
    _paymentAmountController.dispose();
    _paymentTypeController.dispose();
    super.dispose();
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:showroom_sales_app/core/utils/validator.dart';
import 'package:showroom_sales_app/view/widgets/custom_btn.dart';
import 'package:showroom_sales_app/view_models/sales_viewmodel.dart';
import 'package:showroom_sales_app/view_models/stock_viewmodel.dart';
import '../models/sale.dart';
import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/responsive.dart';

class AddSaleScreen extends StatefulWidget {
  final Sale? saleToEdit;
  final String? prefillCustomerName;

  const AddSaleScreen({Key? key, this.saleToEdit, this.prefillCustomerName})
      : super(key: key);

  @override
  State<AddSaleScreen> createState() => _AddSaleScreenState();
}

class _AddSaleScreenState extends State<AddSaleScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _customerNameController = TextEditingController();
  final TextEditingController _bikeModelController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _sellingRateController = TextEditingController();
  final TextEditingController _paidAmountController = TextEditingController();
  String _selectedPaymentType = 'Cash';
  DateTime _saleDate = DateTime.now();
  int _availableStock = 0;
  double _averagePurchaseRate = 0.0;

  // ── Double-submit guard ─────────────────────────────────────────
  bool _isSubmitting = false;

  bool get _isEdit => widget.saleToEdit != null;
  bool get _isAddMore => widget.prefillCustomerName != null && !_isEdit;

  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      _customerNameController.text = widget.saleToEdit!.customerName;
      _bikeModelController.text = widget.saleToEdit!.bikeModel;
      _quantityController.text = widget.saleToEdit!.quantity.toString();
      _sellingRateController.text = widget.saleToEdit!.sellingRate.toStringAsFixed(2);
      _paidAmountController.text = widget.saleToEdit!.paidAmount.toStringAsFixed(2);
      _selectedPaymentType = widget.saleToEdit!.paymentType;
      _saleDate = widget.saleToEdit!.saleDate;
      _averagePurchaseRate = widget.saleToEdit!.purchaseRate;
    } else if (_isAddMore) {
      _customerNameController.text = widget.prefillCustomerName!;
    }
  }

  Future<void> _checkStock(String bikeModel) async {
    if (bikeModel.isEmpty) return;
    final stockViewModel = Provider.of<StockViewModel>(context, listen: false);
    final available = await stockViewModel.getAvailableStock(bikeModel);
    final avgRate = await stockViewModel.getAveragePurchaseRate(bikeModel);
    setState(() {
      _availableStock = available;
      _averagePurchaseRate = avgRate;
    });
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _saleDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(primary: AppTheme.primaryBlue)),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _saleDate = picked);
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;
    // ── Guard: ignore taps while already submitting ─────────────
    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);

    final qty = int.parse(_quantityController.text);
    final salesViewModel = Provider.of<SalesViewModel>(context, listen: false);

    try {
      if (_isEdit) {
        final sale = Sale(
          id: widget.saleToEdit!.id,
          customerName: _customerNameController.text.trim(),
          bikeModel: _bikeModelController.text,
          quantity: qty,
          purchaseRate: _averagePurchaseRate,
          sellingRate: double.parse(_sellingRateController.text),
          paidAmount: double.parse(_paidAmountController.text),
          paymentType: _selectedPaymentType,
          saleDate: _saleDate,
        );
        await salesViewModel.updateSale(sale);
      } else if (_isAddMore) {
        await salesViewModel.addMoreSale(
          customerName: _customerNameController.text.trim(),
          bikeModel: _bikeModelController.text,
          additionalQty: qty,
          newSellingRate: double.parse(_sellingRateController.text),
          newPaidAmount: double.parse(_paidAmountController.text),
          purchaseRate: _averagePurchaseRate,
          paymentType: _selectedPaymentType,
        );
      } else {
        if (qty > _availableStock) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('${AppConstants.insufficientStock}. Available: $_availableStock'),
            backgroundColor: AppTheme.error,
          ));
          setState(() => _isSubmitting = false);
          return;
        }
        final sale = Sale(
          customerName: _customerNameController.text.trim(),
          bikeModel: _bikeModelController.text,
          quantity: qty,
          purchaseRate: _averagePurchaseRate,
          sellingRate: double.parse(_sellingRateController.text),
          paidAmount: double.parse(_paidAmountController.text),
          paymentType: _selectedPaymentType,
          saleDate: _saleDate,
        );
        await salesViewModel.addSale(sale);
      }
      await salesViewModel.loadSales();
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: AppTheme.error),
        );
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = Responsive.of(context);

    double estimatedProfit = 0, totalAmount = 0, remaining = 0;
    try {
      if (_sellingRateController.text.isNotEmpty && _quantityController.text.isNotEmpty) {
        final rate = double.parse(_sellingRateController.text);
        final qty = int.parse(_quantityController.text);
        final paid = double.tryParse(_paidAmountController.text) ?? 0;
        totalAmount = rate * qty;
        estimatedProfit = (rate - _averagePurchaseRate) * qty;
        remaining = totalAmount - paid;
      }
    } catch (_) {}

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit
            ? 'Update Sale'
            : _isAddMore
                ? 'Add More Bikes — ${widget.prefillCustomerName}'
                : 'Add Sale'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(r.screenPadding, r.spacing(16), r.screenPadding, r.spacing(24)),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Banner
              Container(
                padding: EdgeInsets.all(r.spacing(14)),
                decoration: BoxDecoration(
                  color: _isAddMore ? AppTheme.success.withOpacity(0.06) : AppTheme.info.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: _isAddMore ? AppTheme.success.withOpacity(0.2) : AppTheme.info.withOpacity(0.15)),
                ),
                child: Row(
                  children: [
                    Icon(
                      _isAddMore ? Icons.merge_rounded : Icons.auto_awesome_outlined,
                      color: _isAddMore ? AppTheme.success : AppTheme.info,
                      size: r.iconSize(16),
                    ),
                    SizedBox(width: r.spacing(8)),
                    Expanded(
                      child: Text(
                        _isAddMore
                            ? 'Quantity & payment will be ADDED to ${widget.prefillCustomerName}\'s existing sale — stays one record.'
                            : 'Purchase rate auto-calculated from stock average',
                        style: TextStyle(
                          color: _isAddMore ? AppTheme.success : AppTheme.info,
                          fontSize: r.fontSize(12),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: r.spacing(20)),

              _buildLabel(context, 'Customer Name'),
              SizedBox(height: r.spacing(6)),
              TextFormField(
                controller: _customerNameController,
                readOnly: _isAddMore,
                decoration: InputDecoration(
                  hintText: 'Enter customer name',
                  prefixIcon: Icon(Icons.person_outline, size: r.iconSize(20)),
                  suffixIcon: _isAddMore
                      ? Icon(Icons.lock_outline_rounded, color: AppTheme.textLight, size: r.iconSize(16))
                      : null,
                ),
                validator: (value) => Validators.validateRequired(value, 'Customer Name'),
              ),
              SizedBox(height: r.spacing(16)),

              _buildLabel(context, 'Bike Model'),
              SizedBox(height: r.spacing(6)),
              DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  hintText: 'Select bike model',
                  prefixIcon: Icon(Icons.directions_bike_outlined, size: r.iconSize(20)),
                ),
                value: _bikeModelController.text.isEmpty ? null : _bikeModelController.text,
                items: AppConstants.bikeModels
                    .map((m) => DropdownMenuItem(
                        value: m, child: Text(m, style: TextStyle(fontSize: r.fontSize(14)))))
                    .toList(),
                onChanged: (value) {
                  setState(() => _bikeModelController.text = value ?? '');
                  _checkStock(value ?? '');
                },
                validator: (value) =>
                    (value == null || value.isEmpty) ? 'Please select a bike model' : null,
              ),

              if (_availableStock > 0)
                Padding(
                  padding: EdgeInsets.only(top: r.spacing(8)),
                  child: Row(
                    children: [
                      _chip(context, 'Stock: $_availableStock', Icons.inventory_2_outlined, AppTheme.success),
                      SizedBox(width: r.spacing(8)),
                      _chip(context, 'Avg: Rs${_averagePurchaseRate.toStringAsFixed(0)}',
                          Icons.price_change_outlined, AppTheme.textGrey),
                    ],
                  ),
                ),
              SizedBox(height: r.spacing(16)),

              _buildLabel(context, _isAddMore ? 'Additional Bikes to Add' : 'Quantity'),
              SizedBox(height: r.spacing(6)),
              TextFormField(
                controller: _quantityController,
                decoration: InputDecoration(
                  hintText: _isAddMore ? 'How many more bikes?' : 'Enter quantity',
                  prefixIcon: Icon(Icons.numbers_rounded, size: r.iconSize(20)),
                ),
                keyboardType: TextInputType.number,
                validator: Validators.validateQuantity,
                onChanged: (_) => setState(() {}),
              ),
              SizedBox(height: r.spacing(16)),

              _buildLabel(context, 'Selling Rate (Rs)'),
              SizedBox(height: r.spacing(6)),
              TextFormField(
                controller: _sellingRateController,
                decoration: InputDecoration(
                  hintText: 'Enter selling rate',
                  prefixIcon: Icon(Icons.payments_outlined, size: r.iconSize(20)),
                ),
                keyboardType: TextInputType.number,
                validator: (value) => Validators.validateNumber(value, 'Selling Rate'),
                onChanged: (_) => setState(() {}),
              ),
              SizedBox(height: r.spacing(16)),

              _buildLabel(context, _isAddMore ? 'Additional Amount Paid Now' : 'Paid Amount (Rs)'),
              SizedBox(height: r.spacing(6)),
              TextFormField(
                controller: _paidAmountController,
                decoration: InputDecoration(
                  hintText: _isAddMore ? 'Amount paid for this batch' : 'Enter paid amount',
                  prefixIcon: Icon(Icons.account_balance_wallet_outlined, size: r.iconSize(20)),
                ),
                keyboardType: TextInputType.number,
                validator: (value) => Validators.validateNumber(value, 'Paid Amount'),
                onChanged: (_) => setState(() {}),
              ),
              SizedBox(height: r.spacing(16)),

              _buildLabel(context, 'Payment Type'),
              SizedBox(height: r.spacing(6)),
              DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  hintText: 'Select payment type',
                  prefixIcon: Icon(Icons.credit_card_outlined, size: r.iconSize(20)),
                ),
                value: _selectedPaymentType,
                items: AppConstants.paymentTypes
                    .map((t) => DropdownMenuItem(
                        value: t, child: Text(t, style: TextStyle(fontSize: r.fontSize(14)))))
                    .toList(),
                onChanged: (value) => setState(() => _selectedPaymentType = value ?? 'Cash'),
              ),

              if (!_isAddMore) ...[
                SizedBox(height: r.spacing(16)),
                _buildLabel(context, 'Sale Date'),
                SizedBox(height: r.spacing(6)),
                GestureDetector(
                  onTap: () => _selectDate(context),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: r.spacing(16), vertical: r.spacing(16)),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      border: Border.all(color: Colors.grey.shade200),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.calendar_today_outlined, color: AppTheme.primaryBlue, size: r.iconSize(18)),
                        SizedBox(width: r.spacing(10)),
                        Text('${_saleDate.day}/${_saleDate.month}/${_saleDate.year}',
                            style: TextStyle(fontSize: r.fontSize(14), color: AppTheme.textDark, fontWeight: FontWeight.w500)),
                        const Spacer(),
                        Icon(Icons.keyboard_arrow_down_rounded, color: AppTheme.textGrey, size: r.iconSize(20)),
                      ],
                    ),
                  ),
                ),
              ],

              if (totalAmount > 0) ...[
                SizedBox(height: r.spacing(20)),
                Container(
                  padding: EdgeInsets.all(r.spacing(16)),
                  decoration: BoxDecoration(gradient: AppTheme.primaryGradient, borderRadius: BorderRadius.circular(14)),
                  child: Column(
                    children: [
                      _summaryRow(context, 'Total (this batch)', 'Rs${totalAmount.toStringAsFixed(0)}', Colors.white, Colors.white70),
                      SizedBox(height: r.spacing(8)),
                      _summaryRow(context, 'Est. Profit', 'Rs${estimatedProfit.toStringAsFixed(0)}',
                          estimatedProfit > 0 ? const Color(0xFF6EE7B7) : const Color(0xFFFCA5A5), Colors.white70),
                      SizedBox(height: r.spacing(8)),
                      _summaryRow(context, 'Remaining', 'Rs${remaining.toStringAsFixed(0)}',
                          remaining > 0 ? const Color(0xFFFDE68A) : const Color(0xFF6EE7B7), Colors.white70),
                    ],
                  ),
                ),
              ],

              SizedBox(height: r.spacing(24)),
              // ── Button shows spinner while submitting ───────
              CustomButton(
                text: _isEdit ? 'Update Sale' : _isAddMore ? 'Add to Existing Sale' : 'Add Sale',
                onPressed: _submitForm,
                isLoading: _isSubmitting,
                icon: _isAddMore ? Icons.add_circle_outline_rounded : _isEdit ? Icons.edit_rounded : Icons.shopping_cart_rounded,
                isFullWidth: true,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(BuildContext context, String text) {
    final r = Responsive.of(context);
    return Text(text, style: TextStyle(color: AppTheme.textDark, fontWeight: FontWeight.w600, fontSize: r.fontSize(13)));
  }

  Widget _chip(BuildContext context, String text, IconData icon, Color color) {
    final r = Responsive.of(context);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: r.spacing(10), vertical: r.spacing(5)),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, color: color, size: r.iconSize(13)),
        SizedBox(width: 4),
        Text(text, style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: r.fontSize(12))),
      ]),
    );
  }

  Widget _summaryRow(BuildContext context, String label, String value, Color valueColor, Color labelColor) {
    final r = Responsive.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: labelColor, fontSize: r.fontSize(13))),
        Text(value, style: TextStyle(color: valueColor, fontWeight: FontWeight.w700, fontSize: r.fontSize(14))),
      ],
    );
  }

  @override
  void dispose() {
    _customerNameController.dispose();
    _bikeModelController.dispose();
    _quantityController.dispose();
    _sellingRateController.dispose();
    _paidAmountController.dispose();
    super.dispose();
  }
}

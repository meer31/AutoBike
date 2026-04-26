import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:showroom_sales_app/core/utils/validator.dart';
import 'package:showroom_sales_app/view/widgets/custom_btn.dart';
import 'package:showroom_sales_app/view_models/stock_viewmodel.dart';
import '../models/bike_stock.dart';
import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/responsive.dart';

class AddStockScreen extends StatefulWidget {
  final BikeStock? stockToEdit;
  final String? prefillBikeModel;

  const AddStockScreen({Key? key, this.stockToEdit, this.prefillBikeModel})
      : super(key: key);

  @override
  State<AddStockScreen> createState() => _AddStockScreenState();
}

class _AddStockScreenState extends State<AddStockScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _bikeModelController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _purchaseRateController = TextEditingController();
  DateTime _arrivalDate = DateTime.now();

  // ── Double-submit guard ─────────────────────────────────────────
  bool _isSubmitting = false;

  bool get _isEdit => widget.stockToEdit != null;
  bool get _isAddMore => widget.prefillBikeModel != null && !_isEdit;

  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      _bikeModelController.text = widget.stockToEdit!.bikeModel;
      _quantityController.text = widget.stockToEdit!.quantity.toString();
      _purchaseRateController.text =
          widget.stockToEdit!.purchaseRate.toStringAsFixed(2);
      _arrivalDate = widget.stockToEdit!.arrivalDate;
    } else if (_isAddMore) {
      _bikeModelController.text = widget.prefillBikeModel!;
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _arrivalDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(primary: AppTheme.primaryBlue)),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _arrivalDate = picked);
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;
    // ── Guard: ignore taps while already submitting ─────────────
    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);

    final stockViewModel = Provider.of<StockViewModel>(context, listen: false);
    try {
      if (_isEdit) {
        final stock = BikeStock(
          id: widget.stockToEdit!.id,
          bikeModel: _bikeModelController.text,
          color: 'Standard',
          quantity: int.parse(_quantityController.text),
          purchaseRate: double.parse(_purchaseRateController.text),
          arrivalDate: _arrivalDate,
        );
        await stockViewModel.updateStock(stock);
      } else if (_isAddMore) {
        await stockViewModel.addMoreStock(
          bikeModel: _bikeModelController.text,
          additionalQty: int.parse(_quantityController.text),
          newPurchaseRate: double.parse(_purchaseRateController.text),
        );
      } else {
        final stock = BikeStock(
          bikeModel: _bikeModelController.text,
          color: 'Standard',
          quantity: int.parse(_quantityController.text),
          purchaseRate: double.parse(_purchaseRateController.text),
          arrivalDate: _arrivalDate,
        );
        await stockViewModel.addStock(stock);
      }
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

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Update Stock' : _isAddMore ? 'Add More Stock' : 'Add Stock'),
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
              // Info Banner
              Container(
                padding: EdgeInsets.all(r.spacing(14)),
                decoration: BoxDecoration(
                  color: _isAddMore
                      ? AppTheme.success.withOpacity(0.06)
                      : AppTheme.primaryBlue.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: _isAddMore
                          ? AppTheme.success.withOpacity(0.2)
                          : AppTheme.primaryBlue.withOpacity(0.15)),
                ),
                child: Row(
                  children: [
                    Icon(
                      _isAddMore ? Icons.merge_rounded : Icons.info_outline_rounded,
                      color: _isAddMore ? AppTheme.success : AppTheme.primaryBlue,
                      size: r.iconSize(18),
                    ),
                    SizedBox(width: r.spacing(10)),
                    Expanded(
                      child: Text(
                        _isAddMore
                            ? 'Quantity will be ADDED to existing ${widget.prefillBikeModel} stock — shows as one combined total.'
                            : _isEdit
                                ? 'Update existing stock information'
                                : 'Add new bike stock to your inventory',
                        style: TextStyle(
                          color: _isAddMore ? AppTheme.success : AppTheme.primaryBlue,
                          fontSize: r.fontSize(12),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: r.spacing(22)),

              _buildLabel(context, 'Bike Model'),
              SizedBox(height: r.spacing(6)),
              DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  hintText: 'Select bike model',
                  prefixIcon: Icon(Icons.directions_bike_outlined, size: r.iconSize(20)),
                ),
                value: _bikeModelController.text.isEmpty ? null : _bikeModelController.text,
                onChanged: _isAddMore
                    ? null
                    : (value) => setState(() => _bikeModelController.text = value ?? ''),
                items: AppConstants.bikeModels
                    .map((m) => DropdownMenuItem(
                        value: m, child: Text(m, style: TextStyle(fontSize: r.fontSize(14)))))
                    .toList(),
                validator: (value) =>
                    (value == null || value.isEmpty) ? 'Please select a bike model' : null,
              ),
              SizedBox(height: r.spacing(16)),

              _buildLabel(context, _isAddMore ? 'Additional Quantity to Add' : 'Quantity'),
              SizedBox(height: r.spacing(6)),
              TextFormField(
                controller: _quantityController,
                decoration: InputDecoration(
                  hintText: _isAddMore ? 'How many more units?' : 'Enter quantity',
                  prefixIcon: Icon(Icons.numbers_rounded, size: r.iconSize(20)),
                ),
                keyboardType: TextInputType.number,
                validator: Validators.validateQuantity,
              ),
              SizedBox(height: r.spacing(16)),

              _buildLabel(context, 'Purchase Rate (Rs)'),
              SizedBox(height: r.spacing(6)),
              TextFormField(
                controller: _purchaseRateController,
                decoration: InputDecoration(
                  hintText: 'Enter purchase rate',
                  prefixIcon: Icon(Icons.payments_outlined, size: r.iconSize(20)),
                ),
                keyboardType: TextInputType.number,
                validator: (value) => Validators.validateNumber(value, 'Purchase Rate'),
              ),

              if (!_isAddMore) ...[
                SizedBox(height: r.spacing(16)),
                _buildLabel(context, 'Arrival Date'),
                SizedBox(height: r.spacing(6)),
                GestureDetector(
                  onTap: () => _selectDate(context),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                        horizontal: r.spacing(16), vertical: r.spacing(16)),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      border: Border.all(color: Colors.grey.shade200),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.calendar_today_outlined,
                            color: AppTheme.primaryBlue, size: r.iconSize(18)),
                        SizedBox(width: r.spacing(10)),
                        Text(
                          '${_arrivalDate.day}/${_arrivalDate.month}/${_arrivalDate.year}',
                          style: TextStyle(fontSize: r.fontSize(14), color: AppTheme.textDark, fontWeight: FontWeight.w500),
                        ),
                        const Spacer(),
                        Icon(Icons.keyboard_arrow_down_rounded,
                            color: AppTheme.textGrey, size: r.iconSize(20)),
                      ],
                    ),
                  ),
                ),
              ],

              SizedBox(height: r.spacing(28)),
              // ── Button shows spinner while submitting ───────
              CustomButton(
                text: _isEdit ? 'Update Stock' : _isAddMore ? 'Add to Existing Stock' : 'Add Stock',
                onPressed: _submitForm,
                isLoading: _isSubmitting,
                icon: _isAddMore ? Icons.add_circle_outline_rounded : _isEdit ? Icons.edit_rounded : Icons.save_rounded,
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
    return Text(text,
        style: TextStyle(color: AppTheme.textDark, fontWeight: FontWeight.w600, fontSize: r.fontSize(13)));
  }

  @override
  void dispose() {
    _bikeModelController.dispose();
    _quantityController.dispose();
    _purchaseRateController.dispose();
    super.dispose();
  }
}

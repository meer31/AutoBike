import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:showroom_sales_app/view/reports/filtered_result_screen.dart';
import 'package:showroom_sales_app/view_models/sales_viewmodel.dart';
import 'package:showroom_sales_app/view_models/stock_viewmodel.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../../core/constants/app_constants.dart';

class FilterSalesScreen extends StatefulWidget {
  const FilterSalesScreen({Key? key}) : super(key: key);

  @override
  State<FilterSalesScreen> createState() => _FilterSalesScreenState();
}

class _FilterSalesScreenState extends State<FilterSalesScreen> {
  DateTime? _startDate;
  DateTime? _endDate;
  String? _selectedBikeModel;
  double? _minProfit;
  double? _maxProfit;
  final TextEditingController _minProfitController = TextEditingController();
  final TextEditingController _maxProfitController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Set default date range (current month)
    final now = DateTime.now();
    _startDate = DateTime(now.year, now.month, 1);
    _endDate = now;
  }

  Future<void> _selectStartDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != _startDate) {
      setState(() => _startDate = picked);
    }
  }

  Future<void> _selectEndDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _endDate ?? DateTime.now(),
      firstDate: _startDate ?? DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != _endDate) {
      setState(() => _endDate = picked);
    }
  }

  Future<void> _applyFilters() async {
    final salesViewModel = Provider.of<SalesViewModel>(context, listen: false);

    await salesViewModel.filterSales(
      startDate: _startDate,
      endDate: _endDate,
      bikeModel: _selectedBikeModel,
      minProfit: _minProfit,
      maxProfit: _maxProfit,
    );

    // Navigate to filtered results
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const FilteredResultsScreen()),
    );
  }

  void _clearFilters() {
    setState(() {
      _startDate = null;
      _endDate = null;
      _selectedBikeModel = null;
      _minProfit = null;
      _maxProfit = null;
      _minProfitController.clear();
      _maxProfitController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final stockViewModel = Provider.of<StockViewModel>(context);
    final bikeModels =
        stockViewModel.stocks.map((stock) => stock.bikeModel).toSet().toList()
          ..sort();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Filter Sales'),
        actions: [
          IconButton(
            icon: const Icon(Icons.clear_all),
            onPressed: _clearFilters,
            tooltip: 'Clear All Filters',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Filter Sales Records',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Apply filters to analyze sales data',
                      style: TextStyle(color: AppTheme.textGrey),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Date Range Filter
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Date Range',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'From Date',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textGrey,
                                ),
                              ),
                              const SizedBox(height: 4),
                              ElevatedButton(
                                onPressed: () => _selectStartDate(context),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: AppTheme.textDark,
                                  side: BorderSide(color: Colors.grey.shade300),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      _startDate != null
                                          ? DateFormat(
                                              'dd/MM/yyyy',
                                            ).format(_startDate!)
                                          : 'Select Start Date',
                                    ),
                                    const Icon(Icons.calendar_today, size: 18),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'To Date',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textGrey,
                                ),
                              ),
                              const SizedBox(height: 4),
                              ElevatedButton(
                                onPressed: () => _selectEndDate(context),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: AppTheme.textDark,
                                  side: BorderSide(color: Colors.grey.shade300),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      _endDate != null
                                          ? DateFormat(
                                              'dd/MM/yyyy',
                                            ).format(_endDate!)
                                          : 'Select End Date',
                                    ),
                                    const Icon(Icons.calendar_today, size: 18),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Bike Model Filter
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Bike Model',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Filter by specific bike model',
                      style: TextStyle(fontSize: 12, color: AppTheme.textGrey),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      decoration: InputDecoration(
                        hintText: 'All Bike Models',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 0,
                        ),
                      ),
                      value: _selectedBikeModel,
                      items: [
                        const DropdownMenuItem(
                          value: null,
                          child: Text('All Models'),
                        ),
                        ...bikeModels.map(
                          (model) => DropdownMenuItem(
                            value: model,
                            child: Text(model),
                          ),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() => _selectedBikeModel = value);
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Profit Range Filter
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Profit Range (Rs)',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Filter sales by profit amount',
                      style: TextStyle(fontSize: 12, color: AppTheme.textGrey),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _minProfitController,
                            decoration: const InputDecoration(
                              labelText: 'Min Profit',
                              prefixText: 'Rs',
                              border: OutlineInputBorder(),
                            ),
                            keyboardType: TextInputType.number,
                            onChanged: (value) {
                              _minProfit = double.tryParse(value);
                            },
                          ),
                        ),
                        const SizedBox(width: 16),
                        const Text(
                          'to',
                          style: TextStyle(color: AppTheme.textGrey),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextFormField(
                            controller: _maxProfitController,
                            decoration: const InputDecoration(
                              labelText: 'Max Profit',
                              prefixText: 'Rs',
                              border: OutlineInputBorder(),
                            ),
                            keyboardType: TextInputType.number,
                            onChanged: (value) {
                              _maxProfit = double.tryParse(value);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Leave empty for no limit',
                      style: TextStyle(fontSize: 11, color: AppTheme.textGrey),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Apply Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _applyFilters,
                icon: const Icon(Icons.filter_alt),
                label: const Text('Apply Filters'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),

            // Quick Filter Buttons
            const SizedBox(height: 20),
            const Text(
              'Quick Filters',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilterChip(
                  label: const Text('This Month'),
                  selected: false,
                  onSelected: (_) {
                    final now = DateTime.now();
                    setState(() {
                      _startDate = DateTime(now.year, now.month, 1);
                      _endDate = now;
                    });
                  },
                ),
                FilterChip(
                  label: const Text('Last Month'),
                  selected: false,
                  onSelected: (_) {
                    final now = DateTime.now();
                    final lastMonth = DateTime(now.year, now.month - 1, 1);
                    setState(() {
                      _startDate = lastMonth;
                      _endDate = DateTime(now.year, now.month, 0);
                    });
                  },
                ),
                FilterChip(
                  label: const Text('High Profit (>₹10,000)'),
                  selected: false,
                  onSelected: (_) {
                    setState(() {
                      _minProfit = 10000;
                      _minProfitController.text = '10000';
                    });
                  },
                ),
                FilterChip(
                  label: const Text('All Time'),
                  selected: false,
                  onSelected: (_) {
                    setState(() {
                      _startDate = null;
                      _endDate = null;
                    });
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

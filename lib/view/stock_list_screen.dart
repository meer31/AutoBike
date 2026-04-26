import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:showroom_sales_app/view_models/stock_viewmodel.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/responsive.dart';
import 'add_stock_screen.dart';

class StockListScreen extends StatefulWidget {
  const StockListScreen({Key? key}) : super(key: key);

  @override
  State<StockListScreen> createState() => _StockListScreenState();
}

class _StockListScreenState extends State<StockListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<StockViewModel>(context, listen: false).loadStocks();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showDeleteDialog(BuildContext context, int stockId, String bikeModel) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Stock'),
        content: Text('Are you sure you want to delete $bikeModel stock?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await Provider.of<StockViewModel>(context, listen: false)
                  .deleteStock(stockId);
            },
            child: const Text('Delete', style: TextStyle(color: AppTheme.error)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = Responsive.of(context);
    final stockViewModel = Provider.of<StockViewModel>(context);
    final allStocks = stockViewModel.stocks;

    // Filter by bike model name
    final filteredStocks = _searchQuery.isEmpty
        ? allStocks
        : allStocks
            .where((s) => s.bikeModel
                .toLowerCase()
                .contains(_searchQuery.toLowerCase()))
            .toList();

    return Scaffold(
      body: Column(
        children: [
          // ── Search Bar ──────────────────────────────────────
          Container(
            color: AppTheme.white,
            padding: EdgeInsets.fromLTRB(
              r.screenPadding,
              r.spacing(10),
              r.screenPadding,
              r.spacing(10),
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _searchQuery = value),
              decoration: InputDecoration(
                hintText: 'Search by bike name...',
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: AppTheme.textGrey,
                  size: r.iconSize(20),
                ),
                suffixIcon: _searchQuery.isNotEmpty
                    ? GestureDetector(
                        onTap: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                        child: Icon(Icons.close_rounded,
                            color: AppTheme.textGrey, size: r.iconSize(18)),
                      )
                    : null,
                contentPadding: EdgeInsets.symmetric(
                  vertical: r.spacing(12),
                  horizontal: r.spacing(16),
                ),
                filled: true,
                fillColor: AppTheme.lightGrey,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide:
                      const BorderSide(color: AppTheme.primaryBlue, width: 1.5),
                ),
              ),
            ),
          ),

          // ── Search results count ────────────────────────────
          if (_searchQuery.isNotEmpty)
            Container(
              color: AppTheme.white,
              padding: EdgeInsets.only(
                left: r.screenPadding,
                right: r.screenPadding,
                bottom: r.spacing(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.filter_list_rounded,
                      size: r.iconSize(14), color: AppTheme.primaryBlue),
                  SizedBox(width: r.spacing(4)),
                  Text(
                    '${filteredStocks.length} result${filteredStocks.length != 1 ? 's' : ''} for "$_searchQuery"',
                    style: TextStyle(
                      color: AppTheme.primaryBlue,
                      fontSize: r.fontSize(12),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),

          // ── Stock List ──────────────────────────────────────
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => stockViewModel.loadStocks(),
              color: AppTheme.primaryBlue,
              child: stockViewModel.isBusy
                  ? const Center(child: CircularProgressIndicator())
                  : stockViewModel.hasError
                      ? _buildError(context, stockViewModel)
                      : allStocks.isEmpty
                          ? _buildEmpty(context)
                          : filteredStocks.isEmpty
                              ? _buildNoResults(context)
                              : ListView.builder(
                                  padding: EdgeInsets.fromLTRB(
                                    r.screenPadding,
                                    r.spacing(10),
                                    r.screenPadding,
                                    r.spacing(80),
                                  ),
                                  itemCount: filteredStocks.length,
                                  itemBuilder: (context, index) {
                                    final stock = filteredStocks[index];
                                    return Padding(
                                      padding: EdgeInsets.only(
                                          bottom: r.spacing(12)),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          // ── Stock Card ──────
                                          Container(
                                            decoration: BoxDecoration(
                                              color: AppTheme.cardWhite,
                                              borderRadius:
                                                  BorderRadius.circular(14),
                                              border: Border.all(
                                                  color: Colors.grey.shade100),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black
                                                      .withOpacity(0.04),
                                                  blurRadius: 8,
                                                  offset: const Offset(0, 2),
                                                ),
                                              ],
                                            ),
                                            child: Padding(
                                              padding:
                                                  EdgeInsets.all(r.spacing(14)),
                                              child: Row(
                                                children: [
                                                  // Bike icon
                                                  Container(
                                                    width: r.spacing(46),
                                                    height: r.spacing(46),
                                                    decoration: BoxDecoration(
                                                      gradient:
                                                          AppTheme.primaryGradient,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              12),
                                                    ),
                                                    child: Icon(
                                                      Icons
                                                          .directions_bike_rounded,
                                                      color: Colors.white,
                                                      size: r.iconSize(22),
                                                    ),
                                                  ),
                                                  SizedBox(width: r.spacing(12)),

                                                  // Details
                                                  Expanded(
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Text(
                                                          stock.bikeModel,
                                                          style: TextStyle(
                                                            fontWeight:
                                                                FontWeight.w700,
                                                            fontSize:
                                                                r.fontSize(14),
                                                            color:
                                                                AppTheme.textDark,
                                                          ),
                                                        ),
                                                        SizedBox(
                                                            height: r.spacing(4)),
                                                        Row(
                                                          children: [
                                                            _buildChip(
                                                                context,
                                                                'Qty: ${stock.quantity}',
                                                                AppTheme
                                                                    .primaryBlue),
                                                            SizedBox(
                                                                width:
                                                                    r.spacing(6)),
                                                            _buildChip(
                                                                context,
                                                                'Rs${stock.purchaseRate.toStringAsFixed(0)}',
                                                                AppTheme.success),
                                                          ],
                                                        ),
                                                        SizedBox(
                                                            height: r.spacing(4)),
                                                        Row(
                                                          children: [
                                                            Icon(
                                                              Icons
                                                                  .calendar_today_outlined,
                                                              size: 11,
                                                              color: AppTheme
                                                                  .textLight,
                                                            ),
                                                            const SizedBox(
                                                                width: 3),
                                                            Text(
                                                              '${stock.arrivalDate.day}/${stock.arrivalDate.month}/${stock.arrivalDate.year}',
                                                              style: TextStyle(
                                                                color: AppTheme
                                                                    .textLight,
                                                                fontSize:
                                                                    r.fontSize(11),
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ],
                                                    ),
                                                  ),

                                                  // Edit / Delete buttons
                                                  Column(
                                                    children: [
                                                      _buildActionBtn(
                                                        context,
                                                        Icons.edit_outlined,
                                                        AppTheme.primaryBlue,
                                                        () => Navigator.push(
                                                          context,
                                                          MaterialPageRoute(
                                                            builder: (_) =>
                                                                AddStockScreen(
                                                                    stockToEdit:
                                                                        stock),
                                                          ),
                                                        ),
                                                      ),
                                                      SizedBox(
                                                          height: r.spacing(6)),
                                                      _buildActionBtn(
                                                        context,
                                                        Icons.delete_outline,
                                                        AppTheme.error,
                                                        () => _showDeleteDialog(
                                                            context,
                                                            stock.id!,
                                                            stock.bikeModel),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),

                                          // ── Add More Stock button ──
                                          // Opens a fresh Add Stock form pre-filled
                                          // with this bike model — saved as a NEW
                                          // separate stock entry (no merging).
                                          SizedBox(height: r.spacing(4)),
                                          GestureDetector(
                                            onTap: () => Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) => AddStockScreen(
                                                  prefillBikeModel:
                                                      stock.bikeModel,
                                                ),
                                              ),
                                            ).then((_) =>
                                                stockViewModel.loadStocks()),
                                            child: Container(
                                              padding: EdgeInsets.symmetric(
                                                vertical: r.spacing(8),
                                                horizontal: r.spacing(12),
                                              ),
                                              decoration: BoxDecoration(
                                                color: AppTheme.success
                                                    .withOpacity(0.05),
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                                border: Border.all(
                                                  color: AppTheme.success
                                                      .withOpacity(0.25),
                                                ),
                                              ),
                                              child: Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  Icon(
                                                    Icons.add_box_rounded,
                                                    color: AppTheme.success,
                                                    size: r.iconSize(15),
                                                  ),
                                                  SizedBox(width: r.spacing(6)),
                                                  Flexible(
                                                    child: Text(
                                                      'Add More ${stock.bikeModel} Stock',
                                                      style: TextStyle(
                                                        color: AppTheme.success,
                                                        fontSize: r.fontSize(12),
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChip(BuildContext context, String text, Color color) {
    final r = Responsive.of(context);
    return Container(
      padding: EdgeInsets.symmetric(
          horizontal: r.spacing(7), vertical: r.spacing(3)),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: r.fontSize(11),
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildActionBtn(
      BuildContext context, IconData icon, Color color, VoidCallback onTap) {
    final r = Responsive.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: r.spacing(30),
        height: r.spacing(30),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: color, size: r.iconSize(15)),
      ),
    );
  }

  Widget _buildNoResults(BuildContext context) {
    final r = Responsive.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: r.spacing(72),
            height: r.spacing(72),
            decoration: BoxDecoration(
              color: AppTheme.textGrey.withOpacity(0.08),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(Icons.search_off_rounded,
                size: r.iconSize(34),
                color: AppTheme.textGrey.withOpacity(0.5)),
          ),
          SizedBox(height: r.spacing(16)),
          Text('No results found',
              style: TextStyle(
                  fontSize: r.fontSize(16),
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textDark)),
          SizedBox(height: r.spacing(6)),
          Text('No bikes match "$_searchQuery"',
              style:
                  TextStyle(color: AppTheme.textGrey, fontSize: r.fontSize(13))),
          SizedBox(height: r.spacing(16)),
          TextButton.icon(
            onPressed: () {
              _searchController.clear();
              setState(() => _searchQuery = '');
            },
            icon: const Icon(Icons.close_rounded, size: 16),
            label: const Text('Clear search'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty(BuildContext context) {
    final r = Responsive.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: r.spacing(80),
            height: r.spacing(80),
            decoration: BoxDecoration(
              color: AppTheme.primaryBlue.withOpacity(0.08),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(Icons.inventory_2_outlined,
                size: r.iconSize(36),
                color: AppTheme.primaryBlue.withOpacity(0.5)),
          ),
          SizedBox(height: r.spacing(16)),
          Text('No Stock Available',
              style: TextStyle(
                  fontSize: r.fontSize(17),
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textDark)),
          SizedBox(height: r.spacing(6)),
          Text('Add your first stock item',
              style:
                  TextStyle(color: AppTheme.textGrey, fontSize: r.fontSize(13))),
          SizedBox(height: r.spacing(24)),
          ElevatedButton.icon(
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const AddStockScreen())),
            icon: Icon(Icons.add, size: r.iconSize(18)),
            label: const Text('Add Stock'),
          ),
        ],
      ),
    );
  }

  Widget _buildError(BuildContext context, StockViewModel vm) {
    final r = Responsive.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: r.iconSize(48), color: AppTheme.error),
          SizedBox(height: r.spacing(12)),
          Text(vm.errorMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppTheme.error)),
          SizedBox(height: r.spacing(16)),
          ElevatedButton(
              onPressed: vm.loadStocks, child: const Text('Retry')),
        ],
      ),
    );
  }
}

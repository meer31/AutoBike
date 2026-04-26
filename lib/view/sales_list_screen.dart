import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:showroom_sales_app/view_models/sales_viewmodel.dart';
import 'widgets/sale_card.dart';
import 'sale_detail_screen.dart';
import 'add_sale_screen.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/responsive.dart';

class SalesListScreen extends StatefulWidget {
  const SalesListScreen({Key? key}) : super(key: key);

  @override
  State<SalesListScreen> createState() => _SalesListScreenState();
}

class _SalesListScreenState extends State<SalesListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<SalesViewModel>(context, listen: false).loadSales();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showDeleteDialog(BuildContext context, int saleId, String customerName) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Sale'),
        content: Text('Are you sure you want to delete sale for $customerName?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await Provider.of<SalesViewModel>(context, listen: false)
                  .deleteSale(saleId);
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
    final salesViewModel = Provider.of<SalesViewModel>(context);
    final allSales = salesViewModel.sales;

    // Filter by search query (customer name)
    final filteredSales = _searchQuery.isEmpty
        ? allSales
        : allSales
            .where((s) => s.customerName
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
                hintText: 'Search by customer name...',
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
                    '${filteredSales.length} result${filteredSales.length != 1 ? 's' : ''} for "$_searchQuery"',
                    style: TextStyle(
                      color: AppTheme.primaryBlue,
                      fontSize: r.fontSize(12),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),

          // ── Sales List ──────────────────────────────────────
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => salesViewModel.loadSales(),
              color: AppTheme.primaryBlue,
              child: salesViewModel.isBusy
                  ? const Center(child: CircularProgressIndicator())
                  : salesViewModel.hasError
                      ? _buildError(context, salesViewModel)
                      : allSales.isEmpty
                          ? _buildEmpty(context)
                          : filteredSales.isEmpty
                              ? _buildNoResults(context)
                              : ListView.builder(
                                  padding: EdgeInsets.fromLTRB(
                                    r.screenPadding,
                                    r.spacing(10),
                                    r.screenPadding,
                                    r.spacing(80),
                                  ),
                                  itemCount: filteredSales.length,
                                  itemBuilder: (context, index) {
                                    final sale = filteredSales[index];
                                    final totalPaid = sale.id != null
                                        ? salesViewModel
                                            .getTotalPaidForSale(sale.id!)
                                        : sale.paidAmount;

                                    return Padding(
                                      padding: EdgeInsets.only(
                                          bottom: r.spacing(12)),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          // Sale Card
                                          SaleCard(
                                            sale: sale,
                                            totalPaid: totalPaid,
                                            onTap: () => Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                  builder: (_) =>
                                                      SaleDetailScreen(
                                                          sale: sale)),
                                            ).then((_) =>
                                                salesViewModel.loadSales()),
                                            onEdit: () => Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                  builder: (_) => AddSaleScreen(
                                                      saleToEdit: sale)),
                                            ),
                                            onDelete: () => _showDeleteDialog(
                                                context,
                                                sale.id!,
                                                sale.customerName),
                                          ),

                                          // ── Add Another Sale button ──
                                          // Creates a brand-new separate sale record
                                          // for the same customer — does NOT merge.
                                          SizedBox(height: r.spacing(4)),
                                          GestureDetector(
                                            onTap: () => Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) => AddSaleScreen(
                                                  prefillCustomerName:
                                                      sale.customerName,
                                                ),
                                              ),
                                            ).then(
                                                (_) => salesViewModel.loadSales()),
                                            child: Container(
                                              padding: EdgeInsets.symmetric(
                                                vertical: r.spacing(8),
                                                horizontal: r.spacing(12),
                                              ),
                                              decoration: BoxDecoration(
                                                color: AppTheme.primaryBlue
                                                    .withOpacity(0.05),
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                                border: Border.all(
                                                  color: AppTheme.primaryBlue
                                                      .withOpacity(0.2),
                                                ),
                                              ),
                                              child: Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  Icon(
                                                    Icons
                                                        .add_shopping_cart_rounded,
                                                    color: AppTheme.primaryBlue,
                                                    size: r.iconSize(15),
                                                  ),
                                                  SizedBox(width: r.spacing(6)),
                                                  Flexible(
                                                    child: Text(
                                                      'Add Another Sale for ${sale.customerName}',
                                                      style: TextStyle(
                                                        color:
                                                            AppTheme.primaryBlue,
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
          Text('No sales match "$_searchQuery"',
              style: TextStyle(
                  color: AppTheme.textGrey, fontSize: r.fontSize(13))),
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
            child: Icon(Icons.shopping_cart_outlined,
                size: r.iconSize(36),
                color: AppTheme.primaryBlue.withOpacity(0.5)),
          ),
          SizedBox(height: r.spacing(16)),
          Text('No Sales Yet',
              style: TextStyle(
                  fontSize: r.fontSize(17),
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textDark)),
          SizedBox(height: r.spacing(6)),
          Text('Add your first sale to get started',
              style:
                  TextStyle(color: AppTheme.textGrey, fontSize: r.fontSize(13))),
          SizedBox(height: r.spacing(24)),
          ElevatedButton.icon(
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const AddSaleScreen())),
            icon: Icon(Icons.add_shopping_cart, size: r.iconSize(18)),
            label: const Text('Add Sale'),
          ),
        ],
      ),
    );
  }

  Widget _buildError(BuildContext context, SalesViewModel vm) {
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
          ElevatedButton(onPressed: vm.loadSales, child: const Text('Retry')),
        ],
      ),
    );
  }
}

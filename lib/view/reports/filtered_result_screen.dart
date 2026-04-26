import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:showroom_sales_app/view_models/sales_viewmodel.dart';

import '../widgets/sale_card.dart';
import '../sale_detail_screen.dart';
import '../../core/theme/app_theme.dart';

class FilteredResultsScreen extends StatelessWidget {
  const FilteredResultsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final salesViewModel = Provider.of<SalesViewModel>(context);
    final filteredSales = salesViewModel.filteredSales;

    // Calculate summary
    final totalSales = filteredSales.fold<double>(
      0,
      (sum, sale) => sum + sale.total,
    );
    final totalProfit = filteredSales.fold<double>(
      0,
      (sum, sale) => sum + sale.profit,
    );
    final totalPaid = filteredSales.fold<double>(
      0,
      (sum, sale) => sum + sale.paidAmount,
    );
    final avgProfitPerSale = filteredSales.isNotEmpty
        ? totalProfit / filteredSales.length
        : 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Filtered Results'),
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: () {
              // TODO: Implement export
            },
            tooltip: 'Export Results',
          ),
        ],
      ),
      body: salesViewModel.isBusy
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Summary Card
                Card(
                  margin: const EdgeInsets.all(16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Filter Summary',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryBlue.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Text(
                                '${filteredSales.length} Sales',
                                style: const TextStyle(
                                  color: AppTheme.primaryBlue,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        GridView.count(
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 2,
                          children: [
                            _buildStatItem(
                              'Total Sales',
                              'Rs${totalSales.toStringAsFixed(0)}',
                            ),
                            _buildStatItem(
                              'Total Profit',
                              'Rs${totalProfit.toStringAsFixed(0)}',
                            ),
                            _buildStatItem(
                              'Total Received',
                              'Rs${totalPaid.toStringAsFixed(0)}',
                            ),
                            _buildStatItem(
                              'Avg Profit/Sale',
                              'Rs${avgProfitPerSale.toStringAsFixed(0)}',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // Results List
                Expanded(
                  child: filteredSales.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.search_off,
                                size: 64,
                                color: AppTheme.textGrey.withOpacity(0.5),
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                'No Matching Sales',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.textDark,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Try adjusting your filters',
                                style: TextStyle(color: AppTheme.textGrey),
                              ),
                              const SizedBox(height: 24),
                              ElevatedButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('Back to Filters'),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                          itemCount: filteredSales.length,
                          itemBuilder: (context, index) {
                            final sale = filteredSales[index];
                            final totalPaid = sale
                                .paidAmount; // Simplified - you might want to get actual total paid

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: SaleCard(
                                sale: sale,
                                totalPaid: totalPaid,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          SaleDetailScreen(sale: sale),
                                    ),
                                  );
                                },
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.lightGrey,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 11, color: AppTheme.textGrey)),
          const SizedBox(height: 4),
          Text(
            "\n$value",
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppTheme.textDark,
            ),
          ),
        ],
      ),
    );
  }
}

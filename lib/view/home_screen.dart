import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:showroom_sales_app/view/widgets/custom_btn.dart';
import 'package:showroom_sales_app/view_models/dashboard_viewmodel.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/responsive.dart';
import 'widgets/stat_card.dart';
import 'add_stock_screen.dart';
import 'add_sale_screen.dart';
import 'sales_list_screen.dart';
import 'stock_list_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final r = Responsive.of(context);
    final dashboardViewModel = Provider.of<DashboardViewModel>(context);
    final stats = dashboardViewModel.stats;

    return RefreshIndicator(
      onRefresh: () => dashboardViewModel.loadStats(),
      color: AppTheme.primaryBlue,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          r.screenPadding,
          r.spacing(16),
          r.screenPadding,
          r.spacing(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Welcome Banner ──────────────────────────────────
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(r.spacing(18)),
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryDark.withOpacity(0.25),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(r.spacing(8)),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.waving_hand_rounded,
                          color: Colors.white,
                          size: r.iconSize(20),
                        ),
                      ),
                      SizedBox(width: r.spacing(10)),
                      Text(
                        'Welcome Back!',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: r.fontSize(18),
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: r.spacing(6)),
                  Text(
                    'Manage your bike showroom efficiently',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.75),
                      fontSize: r.fontSize(12),
                    ),
                  ),
                  SizedBox(height: r.spacing(16)),

                  // Quick Action Buttons
                  Row(
                    children: [
                      Expanded(
                        child: _buildQuickBtn(
                          context,
                          'Add Stock',
                          Icons.add_box_outlined,
                          Colors.white,
                          Colors.white.withOpacity(0.2),
                          () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const AddStockScreen(),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: r.spacing(10)),
                      Expanded(
                        child: _buildQuickBtn(
                          context,
                          'Add Sale',
                          Icons.add_shopping_cart_outlined,
                          AppTheme.primaryBlue,
                          Colors.white,
                          () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const AddSaleScreen(),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            SizedBox(height: r.spacing(24)),

            // ── Overview Title ──────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Overview',
                  style: TextStyle(
                    fontSize: r.fontSize(17),
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textDark,
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: r.spacing(10),
                    vertical: r.spacing(4),
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryBlue.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Today',
                    style: TextStyle(
                      color: AppTheme.primaryBlue,
                      fontSize: r.fontSize(11),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: r.spacing(14)),

            // ── Stats Grid ──────────────────────────────────────
            if (dashboardViewModel.isBusy)
              Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: r.spacing(40)),
                  child: Column(
                    children: [
                      const CircularProgressIndicator(),
                      SizedBox(height: r.spacing(12)),
                      Text(
                        'Loading...',
                        style: TextStyle(
                          color: AppTheme.textGrey,
                          fontSize: r.fontSize(13),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else if (dashboardViewModel.hasError)
              _buildErrorState(context, dashboardViewModel)
            else
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: r.spacing(12),
                crossAxisSpacing: r.spacing(12),
                childAspectRatio: r.statCardAspectRatio,
                children: [
                  StatCard(
                    title: 'Total Sales',
                    value: 'Rs${_formatNumber(stats['totalSales'] ?? 0)}',
                    color: AppTheme.primaryBlue,
                    icon: Icons.attach_money_rounded,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const SalesListScreen(),
                      ),
                    ),
                  ),
                  StatCard(
                    title: 'Total Received',
                    value: 'Rs${_formatNumber(stats['totalReceived'] ?? 0)}',
                    color: AppTheme.success,
                    icon: Icons.account_balance_wallet_rounded,
                  ),
                  StatCard(
                    title: 'Remaining',
                    value: 'Rs${_formatNumber(stats['totalRemaining'] ?? 0)}',
                    color: AppTheme.warning,
                    icon: Icons.pending_actions_rounded,
                  ),
                  StatCard(
                    title: 'Total Profit',
                    value: 'Rs${_formatNumber(stats['totalProfit'] ?? 0)}',
                    color: const Color(0xFF059669),
                    icon: Icons.trending_up_rounded,
                  ),
                  StatCard(
                    title: 'Total Stock',
                    value: '${stats['totalStock'] ?? 0}',
                    color: AppTheme.electricBlue,
                    icon: Icons.inventory_2_rounded,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const StockListScreen(),
                      ),
                    ),
                  ),
                  StatCard(
                    title: 'Customers',
                    value: '${stats['totalCustomers'] ?? 0}',
                    color: const Color(0xFF8B5CF6),
                    icon: Icons.people_alt_rounded,
                  ),
                ],
              ),

            SizedBox(height: r.spacing(16)),
          ],
        ),
      ),
    );
  }

  String _formatNumber(dynamic value) {
    final num = (value is double ? value : (value).toDouble());
    if (num >= 100000) return '${(num / 100000).toStringAsFixed(1)}L';
    if (num >= 1000) return '${(num / 1000).toStringAsFixed(1)}K';
    return num.toStringAsFixed(0);
  }

  Widget _buildQuickBtn(
    BuildContext context,
    String label,
    IconData icon,
    Color textColor,
    Color bgColor,
    VoidCallback onTap,
  ) {
    final r = Responsive.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          vertical: r.spacing(10),
          horizontal: r.spacing(12),
        ),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: textColor, size: r.iconSize(18)),
            SizedBox(width: r.spacing(6)),
            Text(
              label,
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.w700,
                fontSize: r.fontSize(13),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, DashboardViewModel vm) {
    final r = Responsive.of(context);
    return Center(
      child: Column(
        children: [
          SizedBox(height: r.spacing(20)),
          Icon(
            Icons.error_outline,
            size: r.iconSize(48),
            color: AppTheme.error,
          ),
          SizedBox(height: r.spacing(12)),
          Text(
            vm.errorMessage,
            style: const TextStyle(color: AppTheme.error),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: r.spacing(16)),
          ElevatedButton(onPressed: vm.loadStats, child: const Text('Retry')),
        ],
      ),
    );
  }
}

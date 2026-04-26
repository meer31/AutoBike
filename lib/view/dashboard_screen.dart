import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:showroom_sales_app/view/reports/monthly_report_screen.dart';
import 'package:showroom_sales_app/view_models/auth_viewmodel.dart';
import 'package:showroom_sales_app/view_models/dashboard_viewmodel.dart';
import 'package:showroom_sales_app/view_models/sales_viewmodel.dart';
import 'package:showroom_sales_app/view_models/stock_viewmodel.dart';
import 'home_screen.dart';
import 'stock_list_screen.dart';
import 'sales_list_screen.dart';
import 'profile_screen.dart';
import 'add_stock_screen.dart';
import 'add_sale_screen.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/responsive.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = const [
    HomeScreen(),
    StockListScreen(),
    SalesListScreen(),
    MonthlyReportScreen(),
    ProfileScreen(),
  ];

  final List<String> _appBarTitles = [
    'Dashboard',
    'Stock',
    'Sales',
    'Reports',
    'Profile',
  ];

  void _onRefresh() {
    Provider.of<DashboardViewModel>(context, listen: false).loadStats();
    Provider.of<StockViewModel>(context, listen: false).loadStocks();
    Provider.of<SalesViewModel>(context, listen: false).loadSales();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.check_circle_outline, color: Colors.white, size: 16),
            SizedBox(width: 8),
            Text('Data refreshed'),
          ],
        ),
        backgroundColor: AppTheme.success,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = Responsive.of(context);
    final authViewModel = Provider.of<AuthViewModel>(context);
    final user = authViewModel.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: Text(_appBarTitles[_selectedIndex]),
        actions: [
          if (_selectedIndex != 4)
            IconButton(
              icon: const Icon(Icons.refresh_rounded),
              onPressed: _onRefresh,
              tooltip: 'Refresh',
            ),
          if (user != null)
            Padding(
              padding: EdgeInsets.only(right: r.spacing(12)),
              child: GestureDetector(
                onTap: () => setState(() => _selectedIndex = 4),
                child: Container(
                  width: r.spacing(34),
                  height: r.spacing(34),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.white.withOpacity(0.4)),
                  ),
                  child: Center(
                    child: Text(
                      user.email![0].toUpperCase(),
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: r.fontSize(14),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      body: _screens[_selectedIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppTheme.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: r.spacing(8),
              vertical: r.spacing(6),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(context, 0, Icons.dashboard_rounded, Icons.dashboard_outlined, 'Home'),
                _buildNavItem(context, 1, Icons.inventory_2_rounded, Icons.inventory_2_outlined, 'Stock'),
                _buildNavItem(context, 2, Icons.shopping_cart_rounded, Icons.shopping_cart_outlined, 'Sales'),
                _buildNavItem(context, 3, Icons.bar_chart_rounded, Icons.bar_chart_outlined, 'Reports'),
                _buildNavItem(context, 4, Icons.person_rounded, Icons.person_outline, 'Profile'),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: _selectedIndex == 1
          ? FloatingActionButton(
              backgroundColor: AppTheme.primaryBlue,
              elevation: 4,
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddStockScreen()),
              ),
              child: const Icon(Icons.add, color: Colors.white),
            )
          : _selectedIndex == 2
              ? FloatingActionButton(
                  backgroundColor: AppTheme.primaryBlue,
                  elevation: 4,
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AddSaleScreen()),
                  ),
                  child: const Icon(Icons.add_shopping_cart, color: Colors.white),
                )
              : null,
    );
  }

  Widget _buildNavItem(BuildContext context, int index, IconData activeIcon,
      IconData inactiveIcon, String label) {
    final r = Responsive.of(context);
    final isSelected = _selectedIndex == index;

    return GestureDetector(
      onTap: () => setState(() => _selectedIndex = index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(
          horizontal: r.spacing(isSelected ? 14 : 12),
          vertical: r.spacing(6),
        ),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryBlue.withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSelected ? activeIcon : inactiveIcon,
              color: isSelected ? AppTheme.primaryBlue : AppTheme.textGrey,
              size: r.iconSize(22),
            ),
            if (isSelected) ...[
              SizedBox(width: r.spacing(5)),
              Text(
                label,
                style: TextStyle(
                  color: AppTheme.primaryBlue,
                  fontWeight: FontWeight.w700,
                  fontSize: r.fontSize(11),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

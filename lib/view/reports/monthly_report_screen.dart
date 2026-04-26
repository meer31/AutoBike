import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:showroom_sales_app/models/sale.dart';
import 'package:showroom_sales_app/view_models/sales_viewmodel.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/responsive.dart';

class MonthlyReportScreen extends StatefulWidget {
  const MonthlyReportScreen({Key? key}) : super(key: key);

  @override
  State<MonthlyReportScreen> createState() => _MonthlyReportScreenState();
}

class _MonthlyReportScreenState extends State<MonthlyReportScreen> {
  int _selectedYear = DateTime.now().year;
  List<int> _availableYears = [];
  bool _showChart = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  Future<void> _loadData() async {
    final salesViewModel = Provider.of<SalesViewModel>(context, listen: false);
    await salesViewModel.loadMonthlySummaries();
    final summaries = salesViewModel.monthlySummaries;
    final years = summaries.map((s) => s.year).toSet().toList();
    years.sort((a, b) => b.compareTo(a));
    setState(() {
      _availableYears = years;
      if (_availableYears.isNotEmpty && !_availableYears.contains(_selectedYear)) {
        _selectedYear = _availableYears.first;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final r = Responsive.of(context);
    final salesViewModel = Provider.of<SalesViewModel>(context);
    final monthlySummaries = salesViewModel.monthlySummaries;
    final filteredSummaries = monthlySummaries.where((s) => s.year == _selectedYear).toList();

    final totalSales = filteredSummaries.fold<double>(0, (sum, item) => sum + item.totalSales);
    final totalProfit = filteredSummaries.fold<double>(0, (sum, item) => sum + item.totalProfit);
    final totalTransactions = filteredSummaries.fold<int>(0, (sum, item) => sum + item.totalSalesCount);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Monthly Reports'),
        actions: [
          IconButton(
            icon: Icon(_showChart ? Icons.list_rounded : Icons.bar_chart_rounded),
            onPressed: () => setState(() => _showChart = !_showChart),
          ),
          IconButton(
            icon: const Icon(Icons.tune_rounded),
            onPressed: _showFilterDialog,
          ),
        ],
      ),
      body: salesViewModel.isBusy
          ? const Center(child: CircularProgressIndicator())
          : monthlySummaries.isEmpty
              ? _buildEmpty(context)
              : RefreshIndicator(
                  onRefresh: _loadData,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(r.screenPadding, r.spacing(16), r.screenPadding, r.spacing(24)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Year selector
                        GestureDetector(
                          onTap: _showFilterDialog,
                          child: Container(
                            padding: EdgeInsets.all(r.spacing(14)),
                            decoration: AppTheme.cardDecoration(),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Icon(Icons.calendar_month_rounded, color: AppTheme.primaryBlue, size: r.iconSize(18)),
                                    SizedBox(width: r.spacing(8)),
                                    Text('Year: $_selectedYear', style: TextStyle(fontWeight: FontWeight.w700, fontSize: r.fontSize(14), color: AppTheme.textDark)),
                                  ],
                                ),
                                Container(
                                  padding: EdgeInsets.symmetric(horizontal: r.spacing(10), vertical: r.spacing(5)),
                                  decoration: BoxDecoration(color: AppTheme.primaryBlue.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text('Change', style: TextStyle(color: AppTheme.primaryBlue, fontSize: r.fontSize(12), fontWeight: FontWeight.w600)),
                                      Icon(Icons.keyboard_arrow_down_rounded, color: AppTheme.primaryBlue, size: r.iconSize(16)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(height: r.spacing(16)),

                        // Summary grid
                        GridView.count(
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          mainAxisSpacing: r.spacing(10),
                          crossAxisSpacing: r.spacing(10),
                          childAspectRatio: r.statCardAspectRatio,
                          children: [
                            _buildSummaryCard(context, 'Total Sales', 'Rs${_formatNum(totalSales)}', Icons.attach_money_rounded, AppTheme.primaryBlue),
                            _buildSummaryCard(context, 'Total Profit', 'Rs${_formatNum(totalProfit)}', Icons.trending_up_rounded, AppTheme.success),
                            _buildSummaryCard(context, 'Transactions', '$totalTransactions', Icons.receipt_long_rounded, AppTheme.warning),
                            _buildSummaryCard(context, 'Avg Monthly', 'Rs${_formatNum(filteredSummaries.isNotEmpty ? totalProfit / filteredSummaries.length : 0)}', Icons.av_timer_rounded, AppTheme.accentBlue),
                          ],
                        ),
                        SizedBox(height: r.spacing(20)),

                        // Chart or List
                        _showChart ? _buildChartView(context, filteredSummaries) : _buildListView(context, filteredSummaries),

                        if (filteredSummaries.isNotEmpty) ...[
                          SizedBox(height: r.spacing(20)),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: _exportReport,
                              icon: Icon(Icons.download_rounded, size: r.iconSize(18)),
                              label: const Text('Export Report'),
                              style: ElevatedButton.styleFrom(padding: EdgeInsets.symmetric(vertical: r.spacing(14))),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
    );
  }

  String _formatNum(double val) {
    if (val >= 100000) return '${(val / 100000).toStringAsFixed(1)}L';
    if (val >= 1000) return '${(val / 1000).toStringAsFixed(1)}K';
    return val.toStringAsFixed(0);
  }

  Widget _buildSummaryCard(BuildContext context, String title, String value, IconData icon, Color color) {
    final r = Responsive.of(context);
    return Container(
      padding: EdgeInsets.all(r.spacing(14)),
      decoration: BoxDecoration(
        color: AppTheme.cardWhite,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [BoxShadow(color: color.withOpacity(0.06), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: EdgeInsets.all(r.spacing(8)),
            decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(9)),
            child: Icon(icon, color: color, size: r.iconSize(18)),
          ),
          SizedBox(height: r.spacing(8)),
          Text(value, style: TextStyle(fontSize: r.fontSize(16), fontWeight: FontWeight.w800, color: AppTheme.textDark), overflow: TextOverflow.ellipsis),
          SizedBox(height: r.spacing(2)),
          Text(title, style: TextStyle(color: AppTheme.textGrey, fontSize: r.fontSize(11))),
        ],
      ),
    );
  }

  Widget _buildChartView(BuildContext context, List<MonthlySummary> summaries) {
    final r = Responsive.of(context);
    if (summaries.isEmpty) return const SizedBox.shrink();

    final barGroups = summaries.asMap().entries.map((e) => BarChartGroupData(
      x: e.key,
      barRods: [BarChartRodData(
        toY: e.value.totalSales,
        gradient: const LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [AppTheme.primaryBlue, AppTheme.electricBlue],
        ),
        width: r.isSmallPhone ? 10 : 14,
        borderRadius: BorderRadius.circular(4),
      )],
    )).toList();

    final lineSpots = summaries.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value.totalProfit)).toList();
    final maxVal = summaries.map((s) => s.totalSales > s.totalProfit ? s.totalSales : s.totalProfit).reduce((a, b) => a > b ? a : b);

    return Container(
      padding: EdgeInsets.all(r.spacing(16)),
      decoration: AppTheme.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Monthly Performance', style: TextStyle(fontSize: r.fontSize(15), fontWeight: FontWeight.w700, color: AppTheme.textDark)),
          SizedBox(height: r.spacing(2)),
          Text('Sales vs Profit', style: TextStyle(color: AppTheme.textGrey, fontSize: r.fontSize(12))),
          SizedBox(height: r.spacing(16)),
          SizedBox(
            height: r.isSmallPhone ? 200 : 260,
            child: Stack(
              children: [
                BarChart(BarChartData(
                  barGroups: barGroups,
                  borderData: FlBorderData(show: false),
                  gridData: FlGridData(show: true, drawVerticalLine: false,
                    getDrawingHorizontalLine: (_) => FlLine(color: Colors.grey.shade100, strokeWidth: 1)),
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        if (value.toInt() < summaries.length) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(summaries[value.toInt()].monthName.substring(0, 3),
                                style: TextStyle(fontSize: r.fontSize(10), color: AppTheme.textGrey, fontWeight: FontWeight.w500)),
                          );
                        }
                        return const Text('');
                      },
                    )),
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  barTouchData: BarTouchData(
                    touchTooltipData: BarTouchTooltipData(
                      tooltipBgColor: AppTheme.primaryDark,
                      getTooltipItem: (group, gi, rod, ri) {
                        final s = summaries[group.x.toInt()];
                        return BarTooltipItem('${s.monthName}\n', const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                          children: [
                            TextSpan(text: 'Sales: Rs${s.totalSales.toStringAsFixed(0)}\n', style: const TextStyle(color: Colors.white70, fontSize: 11)),
                            TextSpan(text: 'Profit: Rs${s.totalProfit.toStringAsFixed(0)}', style: TextStyle(color: s.totalProfit >= 0 ? AppTheme.success : AppTheme.error, fontSize: 11)),
                          ]);
                      },
                    ),
                  ),
                  minY: 0,
                  maxY: maxVal * 1.1,
                )),
                Positioned.fill(child: LineChart(LineChartData(
                  lineTouchData: const LineTouchData(enabled: false),
                  lineBarsData: [LineChartBarData(
                    spots: lineSpots,
                    isCurved: true,
                    color: AppTheme.success,
                    barWidth: 2.5,
                    isStrokeCapRound: true,
                    dotData: FlDotData(getDotPainter: (spot, percent, bar, index) => FlDotCirclePainter(radius: 3, color: AppTheme.success, strokeWidth: 1.5, strokeColor: Colors.white)),
                    belowBarData: BarAreaData(show: true, gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [AppTheme.success.withOpacity(0.15), Colors.transparent])),
                  )],
                  titlesData: const FlTitlesData(show: false),
                  borderData: FlBorderData(show: false),
                  gridData: const FlGridData(show: false),
                  minX: 0,
                  maxX: (summaries.length - 1).toDouble(),
                  minY: 0,
                  maxY: maxVal * 1.1,
                ))),
              ],
            ),
          ),
          SizedBox(height: r.spacing(12)),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildLegend(context, 'Sales', AppTheme.primaryBlue, isBar: true),
              SizedBox(width: r.spacing(20)),
              _buildLegend(context, 'Profit', AppTheme.success),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLegend(BuildContext context, String text, Color color, {bool isBar = false}) {
    final r = Responsive.of(context);
    return Row(
      children: [
        Container(
          width: isBar ? 16 : 24,
          height: isBar ? 16 : 3,
          decoration: BoxDecoration(
            color: isBar ? color : null,
            gradient: !isBar ? LinearGradient(colors: [color, color]) : null,
            borderRadius: BorderRadius.circular(isBar ? 4 : 2),
          ),
        ),
        SizedBox(width: 6),
        Text(text, style: TextStyle(fontSize: r.fontSize(12), color: AppTheme.textGrey, fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _buildListView(BuildContext context, List<MonthlySummary> summaries) {
    final r = Responsive.of(context);
    return Container(
      padding: EdgeInsets.all(r.spacing(16)),
      decoration: AppTheme.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Monthly Breakdown', style: TextStyle(fontSize: r.fontSize(15), fontWeight: FontWeight.w700, color: AppTheme.textDark)),
          SizedBox(height: r.spacing(2)),
          Text('Detailed month-wise analysis', style: TextStyle(color: AppTheme.textGrey, fontSize: r.fontSize(12))),
          SizedBox(height: r.spacing(14)),
          ...summaries.map((summary) {
            final profitPct = summary.totalSales > 0 ? (summary.totalProfit / summary.totalSales * 100) : 0.0;
            return Padding(
              padding: EdgeInsets.only(bottom: r.spacing(10)),
              child: Container(
                padding: EdgeInsets.all(r.spacing(12)),
                decoration: BoxDecoration(
                  color: AppTheme.lightGrey,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Container(
                      width: r.spacing(50),
                      height: r.spacing(50),
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(summary.monthName.substring(0, 3), style: TextStyle(fontWeight: FontWeight.w800, fontSize: r.fontSize(12), color: Colors.white)),
                            Text('${summary.year}', style: TextStyle(fontSize: r.fontSize(9), color: Colors.white70)),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(width: r.spacing(10)),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Rs${_formatNum(summary.totalSales)}', style: TextStyle(fontWeight: FontWeight.w700, fontSize: r.fontSize(13), color: AppTheme.textDark)),
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: r.spacing(7), vertical: r.spacing(3)),
                                decoration: BoxDecoration(
                                  color: summary.totalProfit >= 0 ? AppTheme.success.withOpacity(0.1) : AppTheme.error.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  'Rs${_formatNum(summary.totalProfit)}',
                                  style: TextStyle(fontSize: r.fontSize(11), fontWeight: FontWeight.w700, color: summary.totalProfit >= 0 ? AppTheme.success : AppTheme.error),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: r.spacing(3)),
                          Text('${summary.totalSalesCount} transactions', style: TextStyle(color: AppTheme.textGrey, fontSize: r.fontSize(11))),
                          SizedBox(height: r.spacing(6)),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(3),
                            child: LinearProgressIndicator(
                              value: (profitPct / 100).clamp(0.0, 1.0),
                              backgroundColor: Colors.grey.shade200,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                profitPct >= 20 ? AppTheme.success : profitPct >= 10 ? AppTheme.warning : AppTheme.error,
                              ),
                              minHeight: 5,
                            ),
                          ),
                          SizedBox(height: r.spacing(3)),
                          Text('${profitPct.toStringAsFixed(0)}% margin', style: TextStyle(fontSize: r.fontSize(10), color: AppTheme.textGrey)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Select Year'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: _availableYears.length,
            itemBuilder: (context, index) {
              final year = _availableYears[index];
              return RadioListTile<int>(
                title: Text(year.toString()),
                value: year,
                groupValue: _selectedYear,
                activeColor: AppTheme.primaryBlue,
                onChanged: (value) {
                  setState(() => _selectedYear = value!);
                  Navigator.pop(context);
                },
              );
            },
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel'))],
      ),
    );
  }

  Future<void> _exportReport() async {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text('Export feature coming soon'),
      backgroundColor: AppTheme.primaryBlue,
    ));
  }

  Widget _buildEmpty(BuildContext context) {
    final r = Responsive.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.analytics_outlined, size: r.iconSize(64), color: AppTheme.textGrey.withOpacity(0.4)),
          SizedBox(height: r.spacing(16)),
          Text('No Sales Data', style: TextStyle(fontSize: r.fontSize(17), fontWeight: FontWeight.w700, color: AppTheme.textDark)),
          SizedBox(height: r.spacing(6)),
          Text('Sales data will appear here', style: TextStyle(color: AppTheme.textGrey, fontSize: r.fontSize(13))),
        ],
      ),
    );
  }
}

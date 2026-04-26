import 'package:flutter/material.dart';
import '../../models/sale.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';

class SaleCard extends StatelessWidget {
  final Sale sale;
  final double totalPaid;
  final VoidCallback onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const SaleCard({
    Key? key,
    required this.sale,
    required this.totalPaid,
    required this.onTap,
    this.onEdit,
    this.onDelete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final r = Responsive.of(context);
    final remaining = sale.total - totalPaid;
    final isPaid = totalPaid >= sale.total;
    final progress = sale.total > 0 ? (totalPaid / sale.total).clamp(0.0, 1.0) : 0.0;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.cardWhite,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade100),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.all(r.spacing(14)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header ───────────────────────────────────────
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Avatar
                  Container(
                    width: r.spacing(40),
                    height: r.spacing(40),
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child: Text(
                        sale.customerName.isNotEmpty
                            ? sale.customerName[0].toUpperCase()
                            : 'C',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: r.fontSize(16),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: r.spacing(10)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          sale.customerName,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: r.fontSize(14),
                            color: AppTheme.textDark,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 2),
                        Row(
                          children: [
                            Icon(
                              Icons.directions_bike,
                              size: r.iconSize(12),
                              color: AppTheme.textGrey,
                            ),
                            SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                sale.bikeModel,
                                style: TextStyle(
                                  color: AppTheme.textGrey,
                                  fontSize: r.fontSize(12),
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 8),
                  // Status badge
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: r.spacing(8),
                      vertical: r.spacing(4),
                    ),
                    decoration: BoxDecoration(
                      color: isPaid
                          ? AppTheme.success.withOpacity(0.1)
                          : AppTheme.warning.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      isPaid ? 'Paid' : 'Pending',
                      style: TextStyle(
                        color: isPaid ? AppTheme.success : AppTheme.warning,
                        fontWeight: FontWeight.w700,
                        fontSize: r.fontSize(11),
                      ),
                    ),
                  ),
                ],
              ),

              SizedBox(height: r.spacing(12)),
              Divider(color: Colors.grey.shade100, height: 1),
              SizedBox(height: r.spacing(12)),

              // ── Details Row ───────────────────────────────────
              Row(
                children: [
                  _buildDetailChip(context, 'Qty', '${sale.quantity}',
                      AppTheme.primaryBlue),
                  SizedBox(width: r.spacing(8)),
                  _buildDetailChip(context, 'Rate',
                      'Rs${sale.sellingRate.toStringAsFixed(0)}', AppTheme.accentBlue),
                  SizedBox(width: r.spacing(8)),
                  _buildDetailChip(context, 'Total',
                      'Rs${sale.total.toStringAsFixed(0)}', AppTheme.electricBlue),
                ],
              ),

              SizedBox(height: r.spacing(12)),

              // ── Progress ─────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Paid: Rs${totalPaid.toStringAsFixed(0)}',
                    style: TextStyle(
                      color: AppTheme.textGrey,
                      fontSize: r.fontSize(11),
                    ),
                  ),
                  Text(
                    '${(progress * 100).toStringAsFixed(0)}%',
                    style: TextStyle(
                      color: isPaid ? AppTheme.success : AppTheme.primaryBlue,
                      fontSize: r.fontSize(11),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              SizedBox(height: r.spacing(6)),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progress,
                  backgroundColor: const Color(0xFFE2E8F0),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    isPaid ? AppTheme.success : AppTheme.primaryBlue,
                  ),
                  minHeight: 6,
                ),
              ),
              SizedBox(height: r.spacing(8)),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        remaining > 0 ? Icons.pending_outlined : Icons.check_circle_outline,
                        size: r.iconSize(13),
                        color: remaining > 0 ? AppTheme.warning : AppTheme.success,
                      ),
                      SizedBox(width: 4),
                      Text(
                        remaining > 0
                            ? 'Due: Rs${remaining.toStringAsFixed(0)}'
                            : 'Fully Paid',
                        style: TextStyle(
                          color: remaining > 0 ? AppTheme.warning : AppTheme.success,
                          fontWeight: FontWeight.w600,
                          fontSize: r.fontSize(12),
                        ),
                      ),
                    ],
                  ),
                  // Action buttons
                  if (onEdit != null || onDelete != null)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (onEdit != null)
                          _buildActionBtn(
                            context,
                            Icons.edit_outlined,
                            AppTheme.primaryBlue,
                            onEdit!,
                          ),
                        if (onDelete != null)
                          _buildActionBtn(
                            context,
                            Icons.delete_outline,
                            AppTheme.error,
                            onDelete!,
                          ),
                      ],
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailChip(
      BuildContext context, String label, String value, Color color) {
    final r = Responsive.of(context);
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: r.spacing(8),
          vertical: r.spacing(6),
        ),
        decoration: BoxDecoration(
          color: color.withOpacity(0.06),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.12)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                color: AppTheme.textGrey,
                fontSize: r.fontSize(10),
              ),
            ),
            SizedBox(height: 2),
            Text(
              value,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w700,
                fontSize: r.fontSize(12),
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ],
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
        width: r.spacing(32),
        height: r.spacing(32),
        margin: const EdgeInsets.only(left: 6),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: color, size: r.iconSize(15)),
      ),
    );
  }
}

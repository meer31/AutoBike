import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:showroom_sales_app/view_models/auth_viewmodel.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/responsive.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final r = Responsive.of(context);
    final authViewModel = Provider.of<AuthViewModel>(context);
    final user = authViewModel.currentUser;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ── Profile Header ──────────────────────────────
            Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(r.screenPadding, r.spacing(32), r.screenPadding, r.spacing(28)),
              decoration: const BoxDecoration(
                gradient: AppTheme.primaryGradient,
              ),
              child: Column(
                children: [
                  // Avatar
                  Container(
                    width: r.spacing(80),
                    height: r.spacing(80),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white.withOpacity(0.4), width: 2),
                    ),
                    child: Icon(Icons.person_rounded, size: r.iconSize(38), color: Colors.white),
                  ),
                  SizedBox(height: r.spacing(12)),
                  Text(
                    user?.email?.split('@').first ?? 'User',
                    style: TextStyle(color: Colors.white, fontSize: r.fontSize(20), fontWeight: FontWeight.w800),
                  ),
                  SizedBox(height: r.spacing(4)),
                  Text(
                    user?.email ?? 'No email',
                    style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: r.fontSize(13)),
                  ),
                  SizedBox(height: r.spacing(10)),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: r.spacing(14), vertical: r.spacing(6)),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white.withOpacity(0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.verified_rounded, color: Colors.white, size: r.iconSize(14)),
                        SizedBox(width: 5),
                        Text('Showroom Manager', style: TextStyle(color: Colors.white, fontSize: r.fontSize(12), fontWeight: FontWeight.w500)),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ── Content ─────────────────────────────────────
            Padding(
              padding: EdgeInsets.all(r.screenPadding),
              child: Column(
                children: [
                  // Account Info
                  _buildSection(
                    context,
                    title: 'Account Information',
                    icon: Icons.person_outline_rounded,
                    children: [
                      _buildInfoRow(context, Icons.email_outlined, 'Email', user?.email ?? 'Not available', AppTheme.primaryBlue),
                      _buildDivider(),
                      _buildInfoRow(context, Icons.fingerprint_rounded, 'User ID', _truncateId(user?.id ?? 'N/A'), AppTheme.accentBlue),
                      _buildDivider(),
                      _buildInfoRow(context, Icons.work_outline_rounded, 'Role', 'Showroom Manager', AppTheme.success),
                    ],
                  ),
                  SizedBox(height: r.spacing(14)),

                  // App Info
                  _buildSection(
                    context,
                    title: 'Application Details',
                    icon: Icons.info_outline_rounded,
                    children: [
                      _buildInfoRow(context, Icons.apps_rounded, 'App Version', '1.0.0', AppTheme.textGrey),
                      _buildDivider(),
                      _buildInfoRow(context, Icons.storage_rounded, 'Database', 'Supabase Cloud', AppTheme.textGrey),
                      _buildDivider(),
                      _buildInfoRow(context, Icons.security_rounded, 'Security', 'Secure Login', AppTheme.textGrey),
                      _buildDivider(),
                      _buildInfoRow(context, Icons.code_rounded, 'Powered by', 'Qodex Software', AppTheme.primaryBlue),
                    ],
                  ),
                  SizedBox(height: r.spacing(14)),

                  // Quick Actions
                  Row(
                    children: [
                      Expanded(child: _buildActionBtn(context, Icons.settings_outlined, 'Settings', AppTheme.primaryBlue)),
                      SizedBox(width: r.spacing(10)),
                      Expanded(child: _buildActionBtn(context, Icons.help_outline_rounded, 'Help', AppTheme.success)),
                      SizedBox(width: r.spacing(10)),
                      Expanded(child: _buildActionBtn(context, Icons.share_outlined, 'Share', AppTheme.warning)),
                    ],
                  ),
                  SizedBox(height: r.spacing(20)),

                  // Logout Button
                  GestureDetector(
                    onTap: () async {
                      final confirmed = await showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          title: const Text('Logout'),
                          content: const Text('Are you sure you want to logout?'),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                            TextButton(
                              onPressed: () => Navigator.pop(context, true),
                              child: const Text('Logout', style: TextStyle(color: AppTheme.error)),
                            ),
                          ],
                        ),
                      );
                      if (confirmed == true) await authViewModel.logout();
                    },
                    child: Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(vertical: r.spacing(14)),
                      decoration: BoxDecoration(
                        color: AppTheme.error.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.error.withOpacity(0.2)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.logout_rounded, color: AppTheme.error, size: r.iconSize(20)),
                          SizedBox(width: r.spacing(8)),
                          Text('Sign Out', style: TextStyle(color: AppTheme.error, fontWeight: FontWeight.w700, fontSize: r.fontSize(15))),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: r.spacing(16)),
                  Text('Version 1.0.0 • Qodex Software', style: TextStyle(color: AppTheme.textLight, fontSize: r.fontSize(11))),
                  SizedBox(height: r.spacing(8)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(BuildContext context, {required String title, required IconData icon, required List<Widget> children}) {
    final r = Responsive.of(context);
    return Container(
      decoration: AppTheme.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.all(r.spacing(14)),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(r.spacing(7)),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryBlue.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: AppTheme.primaryBlue, size: r.iconSize(16)),
                ),
                SizedBox(width: r.spacing(10)),
                Text(title, style: TextStyle(fontWeight: FontWeight.w700, fontSize: r.fontSize(14), color: AppTheme.textDark)),
              ],
            ),
          ),
          Divider(color: Colors.grey.shade100, height: 1),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, IconData icon, String label, String value, Color color) {
    final r = Responsive.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: r.spacing(14), vertical: r.spacing(12)),
      child: Row(
        children: [
          Container(
            width: r.spacing(32),
            height: r.spacing(32),
            decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
            child: Icon(icon, size: r.iconSize(16), color: color),
          ),
          SizedBox(width: r.spacing(10)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(fontSize: r.fontSize(11), color: AppTheme.textGrey)),
                Text(value, style: TextStyle(fontSize: r.fontSize(13), fontWeight: FontWeight.w600, color: AppTheme.textDark), overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Divider(color: Colors.grey.shade100, height: 1, indent: 56);
  }

  Widget _buildActionBtn(BuildContext context, IconData icon, String label, Color color) {
    final r = Responsive.of(context);
    return Container(
      padding: EdgeInsets.symmetric(vertical: r.spacing(12)),
      decoration: BoxDecoration(
        color: AppTheme.cardWhite,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 6, offset: const Offset(0, 2))],
      ),
      child: Column(
        children: [
          Container(
            width: r.spacing(36),
            height: r.spacing(36),
            decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
            child: Icon(icon, size: r.iconSize(18), color: color),
          ),
          SizedBox(height: r.spacing(6)),
          Text(label, style: TextStyle(fontSize: r.fontSize(11), fontWeight: FontWeight.w600, color: AppTheme.textDark)),
        ],
      ),
    );
  }

  String _truncateId(String id) {
    if (id.length > 15) return '${id.substring(0, 15)}...';
    return id;
  }
}

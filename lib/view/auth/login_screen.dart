import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:showroom_sales_app/core/utils/validator.dart';
import 'package:showroom_sales_app/view/auth/register_screen.dart';
import 'package:showroom_sales_app/view/widgets/custom_btn.dart';
import 'package:showroom_sales_app/view_models/auth_viewmodel.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';

class LoginScreen extends StatefulWidget {
  final VoidCallback? onLoginSuccess;
  const LoginScreen({Key? key, this.onLoginSuccess}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    final authViewModel = Provider.of<AuthViewModel>(context, listen: false);
    try {
      await authViewModel.login(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      if (widget.onLoginSuccess != null) widget.onLoginSuccess!();
    } catch (e) {}
  }

  @override
  Widget build(BuildContext context) {
    final r = Responsive.of(context);
    final authViewModel = Provider.of<AuthViewModel>(context);

    return Scaffold(
      backgroundColor: AppTheme.lightGrey,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // ── Hero Header ─────────────────────────────────
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(
                  horizontal: r.screenPadding,
                  vertical: r.spacing(40),
                ),
                decoration: const BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(32),
                    bottomRight: Radius.circular(32),
                  ),
                ),
                child: Column(
                  children: [
                    // Logo container
                    Container(
                      width: r.spacing(80),
                      height: r.spacing(80),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.3),
                          width: 1.5,
                        ),
                      ),
                      child: Icon(
                        Icons.directions_bike,
                        size: r.iconSize(40),
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: r.spacing(16)),
                    Text(
                      'Bike Showroom',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: r.fontSize(24),
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                    SizedBox(height: r.spacing(4)),
                    Text(
                      'Management System',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.75),
                        fontSize: r.fontSize(14),
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    SizedBox(height: r.spacing(6)),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: r.spacing(12),
                        vertical: r.spacing(5),
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Powered by Qodex Software',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: r.fontSize(11),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // ── Login Form ──────────────────────────────────
              Padding(
                padding: EdgeInsets.all(r.screenPadding),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(height: r.spacing(8)),
                      Text(
                        'Welcome Back',
                        style: TextStyle(
                          fontSize: r.fontSize(22),
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textDark,
                        ),
                      ),
                      SizedBox(height: r.spacing(4)),
                      Text(
                        'Sign in to your account to continue',
                        style: TextStyle(
                          color: AppTheme.textGrey,
                          fontSize: r.fontSize(13),
                        ),
                      ),
                      SizedBox(height: r.spacing(24)),

                      // Email
                      _buildLabel(context, 'Email Address'),
                      SizedBox(height: r.spacing(6)),
                      TextFormField(
                        controller: _emailController,
                        decoration: const InputDecoration(
                          hintText: 'Enter your email',
                          prefixIcon: Icon(Icons.email_outlined),
                        ),
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        validator: Validators.validateEmail,
                      ),
                      SizedBox(height: r.spacing(16)),

                      // Password
                      _buildLabel(context, 'Password'),
                      SizedBox(height: r.spacing(6)),
                      TextFormField(
                        controller: _passwordController,
                        decoration: InputDecoration(
                          hintText: 'Enter your password',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              color: AppTheme.textGrey,
                            ),
                            onPressed: () => setState(
                                () => _obscurePassword = !_obscurePassword),
                          ),
                        ),
                        obscureText: _obscurePassword,
                        textInputAction: TextInputAction.done,
                        validator: Validators.validatePassword,
                        onFieldSubmitted: (_) => _login(),
                      ),

                      // Forgot password
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () {},
                          child: Text(
                            'Forgot Password?',
                            style: TextStyle(fontSize: r.fontSize(13)),
                          ),
                        ),
                      ),

                      // Error
                      if (authViewModel.hasError) ...[
                        Container(
                          padding: EdgeInsets.all(r.spacing(12)),
                          decoration: BoxDecoration(
                            color: AppTheme.error.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                                color: AppTheme.error.withOpacity(0.25)),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.error_outline,
                                  color: AppTheme.error, size: 18),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  authViewModel.errorMessage,
                                  style: TextStyle(
                                    color: AppTheme.error,
                                    fontSize: r.fontSize(13),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: r.spacing(16)),
                      ],

                      SizedBox(height: r.spacing(4)),

                      // Sign In Button
                      CustomButton(
                        text: 'Sign In',
                        onPressed: _login,
                        isLoading: authViewModel.isBusy,
                        icon: Icons.login_rounded,
                        isFullWidth: true,
                      ),

                      SizedBox(height: r.spacing(20)),

                      // Divider
                      Row(
                        children: [
                          Expanded(child: Divider(color: Colors.grey.shade300)),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: r.spacing(12)),
                            child: Text(
                              'OR',
                              style: TextStyle(
                                color: AppTheme.textGrey,
                                fontSize: r.fontSize(12),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          Expanded(child: Divider(color: Colors.grey.shade300)),
                        ],
                      ),

                      SizedBox(height: r.spacing(20)),

                      // Register button
                      OutlinedButton.icon(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const RegisterScreen()),
                        ),
                        icon: Icon(Icons.person_add_outlined, size: r.iconSize(18)),
                        label: Text(
                          'Create New Account',
                          style: TextStyle(fontSize: r.fontSize(14)),
                        ),
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: r.spacing(14)),
                        ),
                      ),

                      SizedBox(height: r.spacing(24)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(BuildContext context, String text) {
    final r = Responsive.of(context);
    return Text(
      text,
      style: TextStyle(
        color: AppTheme.textDark,
        fontWeight: FontWeight.w600,
        fontSize: r.fontSize(13),
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}

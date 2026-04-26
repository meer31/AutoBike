class AppConstants {
  // App Info
  static const String appName = 'Bike Showroom Management';

  // Bike Models
  static const List<String> bikeModels = [
    "Cd 70",
    "Cd darem",
    "Pridor 100",
    "CG125",
    "Cg125 s chrome",
    "Cg125 s gold",
    "Cg150",
    "CB125f",
    "CB150f",
    "Ev",
  ];

  // Payment Types
  static const List<String> paymentTypes = ['Cash', 'Cheque', 'Online', 'Card'];

  // Error Messages
  static const String insufficientStock = 'Insufficient stock';
  static const String somethingWentWrong = 'Something went wrong';
  static const String pleaseWait = 'Please wait...';
  static const String noInternet = 'No internet connection';

  // Validation Messages
  static const String emailRequired = 'Email is required';
  static const String validEmail = 'Please enter a valid email';
  static const String passwordRequired = 'Password is required';
  static const String passwordLength = 'Password must be at least 6 characters';
  static const String nameRequired = 'Name is required';
  static const String phoneRequired = 'Phone number is required';

  // Success Messages
  static const String loginSuccess = 'Login successful';
  static const String registerSuccess = 'Registration successful';
  static const String stockAdded = 'Stock added successfully';
  static const String saleAdded = 'Sale added successfully';
  static const String paymentAdded = 'Payment added successfully';
}

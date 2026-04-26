import 'package:flutter/foundation.dart';

enum ViewState { idle, busy, error, success }

class BaseViewModel extends ChangeNotifier {
  ViewState _state = ViewState.idle;
  String _errorMessage = '';
  String _successMessage = '';

  ViewState get state => _state;
  String get errorMessage => _errorMessage;
  String get successMessage => _successMessage;
  bool get isBusy => _state == ViewState.busy;
  bool get hasError => _state == ViewState.error;
  bool get hasSuccess => _state == ViewState.success;

  void setState(ViewState newState) {
    _state = newState;
    notifyListeners();
  }

  void setError(String message) {
    _errorMessage = message;
    _state = ViewState.error;
    notifyListeners();
  }

  void setSuccess(String message) {
    _successMessage = message;
    _state = ViewState.success;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = '';
    if (_state == ViewState.error) {
      _state = ViewState.idle;
    }
    notifyListeners();
  }

  void setBusy(bool busy) {
    _state = busy ? ViewState.busy : ViewState.idle;
    notifyListeners();
  }

  void clearSuccess() {
    _successMessage = '';
    if (_state == ViewState.success) {
      _state = ViewState.idle;
    }
    notifyListeners();
  }

  Future<void> runBusyFuture<T>(
    Future<T> busyFuture, {
    String? busyMessage,
    String? successMessage,
    String? errorMessage,
  }) async {
    setState(ViewState.busy);
    try {
      await busyFuture;
      setState(ViewState.idle);
      if (successMessage != null) {
        setSuccess(successMessage);
      }
    } catch (e) {
      setState(ViewState.idle);
      setError(errorMessage ?? e.toString());
      rethrow;
    }
  }
}

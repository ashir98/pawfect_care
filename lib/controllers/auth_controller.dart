import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart';
import 'package:pawfect_care/models/user_model.dart';
import 'package:pawfect_care/services/auth_service.dart';


class AuthController extends ChangeNotifier {
  AuthController() {
    _initializeUser();
  }

  // instances
  final AuthService _authService = AuthService();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // state variables
  UserModel? _user; // to hold the current user data
  bool _isRegisterLoading = false; // to handle loading state on register page
  bool _isLoginLoading = false; // to handle loading state on register page
  bool _isLogoutLoading = false; // to handle loading state on register page
  bool _isResetPasswordLoading = false;
  String? _errorMessage; // to show errors
  bool _isInitializing = false;

  // getters
  UserModel? get getUser => _user;
  bool get isRegisterLoading => _isRegisterLoading;
  bool get isLoginLoading => _isLoginLoading;
  bool get isLogoutLoading =>_isLogoutLoading;
  bool get isInitializing => _isInitializing;
  String? get getErrorMessage => _errorMessage;
  bool get isResetPasswordLoading => _isResetPasswordLoading;

  // methods
  void _initializeUser() async {
    _isInitializing = true;
    _auth.authStateChanges().listen((userData) async {
      if (userData == null) {
        _user = null;
        notifyListeners();
      } else {
        _user = await _authService.getUserData();
        _errorMessage = null;
        notifyListeners();
      }

      _isInitializing = false;
      notifyListeners();
    });
  }

  Future<void> userRegister(
    String name,
    String email,
    String phone,
    String password,
    String role,
  ) async {
    try {
      _isRegisterLoading = true;
      notifyListeners();
      await _authService.register(name, email,phone ,password, role);
      await _auth.signOut();
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isRegisterLoading = false;
      notifyListeners();
    }
  }

  Future<void> userLogin(String email, String password) async {
    try {
      _isLoginLoading = true;
      notifyListeners();
      _user = await _authService.login(email, password);
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoginLoading = false;
      notifyListeners();
    }
  }



  Future<void> resetPassword(String email) async {
  try {
    _isResetPasswordLoading = true;
    _errorMessage = null;
    notifyListeners();
    
    await _authService.resetPassword(email);
    _errorMessage = null;
  } catch (e) {
    _errorMessage = e.toString();
  } finally {
    _isResetPasswordLoading = false;
    notifyListeners();
  }
}





  // controllers/auth_controller.dart - Update the userLogout method
Future<void> userLogout() async {
  try {
    _isLogoutLoading = true;
    notifyListeners();
    
    await _authService.logout();
    
    // Clear the current user data
    _user = null;
    _errorMessage = null;
    
    notifyListeners();
  } catch (e) {
    _errorMessage = e.toString();
  } finally {
    _isLogoutLoading = false;
    notifyListeners();
  }
}
}

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class LoginViewModel extends ChangeNotifier {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();

  // Local dev IP. MUST run FastAPI with: uvicorn app.main:app --host 0.0.0.0 --port 8000
  final String apiUrl = "http://192.168.0.100:8000/api/v1/auth";

  bool _isSignUpMode = false;
  bool get isSignUpMode => _isSignUpMode;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool _isPasswordVisible = false;
  bool get isPasswordVisible => _isPasswordVisible;

  bool _rememberMe = false;
  bool get rememberMe => _rememberMe;

  bool _agreeToTerms = false;
  bool get agreeToTerms => _agreeToTerms;

  void toggleMode(bool isSignUp) {
    if (_isSignUpMode != isSignUp) {
      _isSignUpMode = isSignUp;
      _errorMessage = null;
      notifyListeners();
    }
  }

  void togglePasswordVisibility() {
    _isPasswordVisible = !_isPasswordVisible;
    notifyListeners();
  }

  void toggleRememberMe(bool? value) {
    _rememberMe = value ?? false;
    notifyListeners();
  }

  void toggleTerms(bool? value) {
    _agreeToTerms = value ?? false;
    notifyListeners();
  }

  Future<bool> submit(BuildContext context) async {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();
    final name = nameController.text.trim();
    final phone = phoneController.text.trim();
    final confirmPassword = confirmPasswordController.text.trim();

    if (_isSignUpMode) {
      debugPrint("Starting Signup flow for: $email");
      if (name.isEmpty || phone.isEmpty || email.isEmpty || password.isEmpty || confirmPassword.isEmpty) {
        debugPrint("Signup Failed: Missing fields.");
        _errorMessage = "Please fill in all fields.";
        notifyListeners();
        return false;
      }
      if (password != confirmPassword) {
        debugPrint("Signup Failed: Passwords do not match.");
        _errorMessage = "Passwords do not match.";
        notifyListeners();
        return false;
      }
      if (!_agreeToTerms) {
        debugPrint("Signup Failed: Terms not agreed.");
        _errorMessage = "You must agree to the Terms & Conditions and Privacy Policy.";
        notifyListeners();
        return false;
      }
    } else {
      debugPrint("Starting Login flow for: $email");
      if (email.isEmpty || password.isEmpty) {
        debugPrint("Login Failed: Missing email or password.");
        _errorMessage = "Please enter both email and password.";
        notifyListeners();
        return false;
      }
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (_isSignUpMode) {
        debugPrint("Sending POST request to $apiUrl/signup");
        // Signup API call
        final response = await http.post(
          Uri.parse('$apiUrl/signup'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'email': email,
            'password': password,
            'full_name': name,
            'phone_number': phone,
            'role': 'driver', // Defaulting to driver for mobile signup
            'is_active': true
          }),
        );

        debugPrint("Signup Response Status: ${response.statusCode}");
        debugPrint("Signup Response Body: ${response.body}");

        if (response.statusCode == 201) {
          debugPrint("Signup Successful. Proceeding to auto-login.");
          // Successfully signed up, now we should login to get token
          return await _loginApiCall(email, password);
        } else {
          final err = jsonDecode(response.body);
          debugPrint("Signup Error: ${err['detail']}");
          _errorMessage = err['detail'] ?? "Signup failed.";
        }
      } else {
        // Login API call
        return await _loginApiCall(email, password);
      }
    } catch (e) {
      debugPrint("Network Error Exception: $e");
      _errorMessage = "Network error occurred. Please try again.";
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return false; // Default return if we drop out of the try block
  }

  Future<bool> _loginApiCall(String username, String password) async {
    debugPrint("Sending POST request to $apiUrl/login");
    final response = await http.post(
      Uri.parse('$apiUrl/login'),
      headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      body: {
        'username': username,
        'password': password,
      },
    ).timeout(const Duration(seconds: 5));

    debugPrint("Login Response Status: ${response.statusCode}");
    
    if (response.statusCode == 200) {
      debugPrint("Login Successful. Parsing token...");
      final data = jsonDecode(response.body);
      final token = data['access_token'];
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('jwt_token', token);
      debugPrint("JWT Token securely saved in SharedPreferences.");
      
      
      // Navigate on successful auth based on role
      _errorMessage = null;
      return true;
    } else if (response.statusCode == 401) {
      debugPrint("Login Error: Invalid credentials.");
      _errorMessage = "Invalid credentials.";
      return false;
    } else {
      debugPrint("Login Error: Server returned ${response.statusCode}");
      _errorMessage = "Server error. Is FastAPI running on --host 0.0.0.0?";
      return false;
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }
}

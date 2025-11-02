import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'main_screen.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  bool isLogin = true;
  bool _obscurePassword = true;
  final _formKey = GlobalKey<FormState>();

  static const String HOST = "http://ANAND.local:5000"; // Change if needed

  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  void togglePasswordVisibility() {
    setState(() => _obscurePassword = !_obscurePassword);
  }

  // ---------------- VALIDATORS ----------------
  String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) return 'Name is required';
    if (value.trim().length < 3) return 'Name must be at least 3 characters';
    return null;
  }

  String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty)
      return 'Phone number is required';
    if (!RegExp(r'^\d{10}$').hasMatch(value)) return 'Enter valid 10 digits';
    return null;
  }

  String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email required';
    String? validateEmail(String? value) {
      if (value == null || value.trim().isEmpty) return 'Email required';

      // ✅ Correct RegExp pattern for emails
      final emailRegex = RegExp(r'^[\w\.-]+@([\w-]+\.)+[\w-]{2,4}$');

      if (!emailRegex.hasMatch(value.trim())) {
        return 'Invalid email format';
      }
      return null;
    }

    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Password required';
    if (value.length < 8) return 'Min 8 characters';
    return null;
  }

  String? validateConfirmPassword(String? value) {
    if (value != passwordController.text) return 'Passwords do not match';
    return null;
  }

  // ---------------- SUBMIT HANDLER ----------------
  Future<void> submit() async {
    if (!_formKey.currentState!.validate()) return;

    final url = Uri.parse('$HOST/api/auth/${isLogin ? 'login' : 'register'}');
    final body = isLogin
        ? {
            'email': emailController.text.trim(),
            'password': passwordController.text.trim(),
          }
        : {
            'name': nameController.text.trim(),
            'phone': phoneController.text.trim(),
            'email': emailController.text.trim(),
            'password': passwordController.text.trim(),
          };

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      final data = jsonDecode(response.body);
      debugPrint('Auth Response: $data');

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (isLogin) {
          // ✅ Successful Login: Navigate to MainScreen with user info
          final currentUser = {
            '_id': data['_id'],
            'name': data['name'],
            'email': data['email'],
            'phone': data['phone'],
          };

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => MainScreen(currentUser: currentUser),
            ),
          );
        } else {
          // ✅ Successful Registration
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Account created successfully!')),
          );
          setState(() => isLogin = true);
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data['message'] ?? 'Error occurred')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  // ---------------- PASSWORD FIELD ----------------
  Widget _buildPasswordField({
    required TextEditingController controller,
    required String label,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: _obscurePassword,
      decoration: InputDecoration(
        labelText: '$label *',
        prefixIcon: const Icon(Icons.lock_outline),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        suffixIcon: IconButton(
          icon: Icon(
            _obscurePassword ? Icons.visibility_off : Icons.visibility,
          ),
          onPressed: togglePasswordVisibility,
        ),
      ),
      validator: label == "Confirm Password"
          ? validateConfirmPassword
          : validatePassword,
    );
  }

  // ---------------- BUILD ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.only(
            left: 32,
            right: 32,
            top: 60,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Icon(
                  Icons.menu_book_outlined,
                  size: 72,
                  color: Colors.black,
                ),
                const SizedBox(height: 8),
                const Text(
                  'KindleNest',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'Share books with your community',
                  style: TextStyle(color: Colors.grey[600]),
                ),
                const SizedBox(height: 32),

                ToggleButtons(
                  borderRadius: BorderRadius.circular(8),
                  fillColor: Colors.black,
                  borderColor: Colors.grey[400],
                  selectedBorderColor: Colors.black,
                  selectedColor: Colors.white,
                  color: Colors.grey[600],
                  constraints: const BoxConstraints(
                    minWidth: 120,
                    minHeight: 40,
                  ),
                  isSelected: [isLogin, !isLogin],
                  onPressed: (index) => setState(() => isLogin = index == 0),
                  children: const [Text('Login'), Text('Sign Up')],
                ),
                const SizedBox(height: 24),

                if (!isLogin)
                  Column(
                    children: [
                      TextFormField(
                        controller: nameController,
                        decoration: const InputDecoration(
                          labelText: 'Name *',
                          prefixIcon: Icon(Icons.person_outline),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(12)),
                          ),
                        ),
                        validator: validateName,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'Contact Number *',
                          prefixIcon: Icon(Icons.phone_outlined),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(12)),
                          ),
                        ),
                        validator: validatePhone,
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),

                TextFormField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email *',
                    prefixIcon: Icon(Icons.email_outlined),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                    ),
                  ),
                  validator: validateEmail,
                ),
                const SizedBox(height: 16),
                _buildPasswordField(
                  controller: passwordController,
                  label: "Password",
                ),
                const SizedBox(height: 16),

                if (!isLogin)
                  _buildPasswordField(
                    controller: confirmPasswordController,
                    label: "Confirm Password",
                  ),
                if (!isLogin) const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      isLogin ? 'Sign In' : 'Sign Up',
                      style: const TextStyle(fontSize: 18),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

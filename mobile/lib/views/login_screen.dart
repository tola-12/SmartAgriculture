import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../viewmodels/auth_viewmodel.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoginMode = true; // true = Login, false = Register
  String _selectedRole = 'farmer'; // 'farmer' ឬ 'admin'

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final authVM = context.read<AuthViewModel>();
    bool success;

    if (_isLoginMode) {
      success = await authVM.login(
        _emailController.text.trim(),
        _passwordController.text,
      );
    } else {
      success = await authVM.register(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
        role: _selectedRole,
      );
    }

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isLoginMode ? 'ចូលប្រើប្រាស់បានជោគជ័យ!' : 'ចុះឈ្មោះគណនីបានជោគជ័យ!',
          ),
          backgroundColor: Colors.green,
        ),
      );
      context.go('/'); // ត្រឡប់ទៅអេក្រង់ដើម
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(authVM.errorMessage ?? 'មានបញ្ហាក្នុងការចូលប្រើប្រាស់'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthViewModel>().isLoading;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isLoginMode ? 'ចូលប្រើប្រាស់ (Login)' : 'ចុះឈ្មោះគណនីថ្មី'),
        backgroundColor: Colors.blue.shade800,
        foregroundColor: Colors.white,
        
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(Icons.agriculture, size: 72, color: Colors.green.shade700),
              const SizedBox(height: 16),
              Text(
                _isLoginMode ? 'ស្វាគមន៍មកកាន់ Smart Agri' : 'បង្កើតគណនីថ្មី',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),

              // បង្ហាញប្រអប់ឈ្មោះ និងតួនាទី តែពេល Register ប៉ុណ្ណោះ
              if (!_isLoginMode) ...[
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'ឈ្មោះពេញ *',
                    prefixIcon: Icon(Icons.person),
                    border: OutlineInputBorder(),
                  ),
                  validator: (val) =>
                      val == null || val.trim().isEmpty ? 'សូមបញ្ចូលឈ្មោះ' : null,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _selectedRole,
                  decoration: const InputDecoration(
                    labelText: 'តួនាទី (Role)',
                    prefixIcon: Icon(Icons.badge),
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'farmer', child: Text('កសិករ (Farmer)')),
                    DropdownMenuItem(value: 'admin', child: Text('អ្នកគ្រប់គ្រង (Admin)')),
                  ],
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedRole = val);
                  },
                ),
                const SizedBox(height: 16),
              ],

              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'អ៊ីមែល (Email) *',
                  prefixIcon: Icon(Icons.email),
                  border: OutlineInputBorder(),
                ),
                validator: (val) =>
                    val == null || !val.contains('@') ? 'សូមបញ្ចូលអ៊ីមែលឱ្យបានត្រឹមត្រូវ' : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'ពាក្យសម្ងាត់ (Password) *',
                  prefixIcon: Icon(Icons.lock),
                  border: OutlineInputBorder(),
                ),
                validator: (val) =>
                    val == null || val.length < 6 ? 'ពាក្យសម្ងាត់ត្រូវមានយ៉ាងតិច ៦ តួអក្សរ' : null,
              ),
              const SizedBox(height: 24),

              SizedBox(
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade800,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: isLoading ? null : _submit,
                  child: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                          _isLoginMode ? 'ចូលប្រើប្រាស់' : 'ចុះឈ្មោះ',
                          style: const TextStyle(fontSize: 16),
                        ),
                ),
              ),
              const SizedBox(height: 12),

              TextButton(
                onPressed: () {
                  setState(() => _isLoginMode = !_isLoginMode);
                },
                child: Text(
                  _isLoginMode
                      ? 'មិនទាន់មានគណនីមែនទេ? ចុះឈ្មោះនៅទីនេះ'
                      : 'មានគណនីរួចហើយ? ចូលប្រើប្រាស់នៅទីនេះ',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
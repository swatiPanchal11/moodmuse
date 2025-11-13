import 'package:flutter/material.dart';
import '../services/auth_services.dart';
import 'package:moodmuse/home_dashboard.dart'; // Make sure this file exists and exports HomeDashboard widget

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});
  @override
  _SignInScreenState createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();

  final AuthService _authService = AuthService();

  String message = '';
  String? _verificationId;
  bool isLogin = true;
  bool _isLoading = false;

  Future<void> _signInWithPhone() async {
    setState(() {
      message = '';
      _isLoading = true;
    });
    final phone = _phoneController.text.trim();
    if (phone.isEmpty) {
      setState(() {
        message = 'Enter phone number';
        _isLoading = false;
      });
      return;
    }
    await _authService.signInWithPhone(phone, (verificationId) {
      setState(() {
        _verificationId = verificationId;
        _isLoading = false;
      });
      _showSmsCodeDialog();
    });
  }

  void _showSmsCodeDialog() {
    final smsController = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Enter OTP'),
        content: TextField(
          controller: smsController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(labelText: 'OTP'),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              final smsCode = smsController.text.trim();
              if (smsCode.isEmpty || _verificationId == null) return;
              setState(() => _isLoading = true);
              final user = await _authService.verifySmsCode(_verificationId!, smsCode);
              Navigator.of(context).pop();
              setState(() => _isLoading = false);
              if (user != null) {
                Navigator.pushReplacement(context,
                    MaterialPageRoute(builder: (_) => HomeDashboard()));
              } else {
                setState(() => message = 'Invalid OTP.');
              }
            },
            child: Text('Verify'),
          ),
        ],
      ),
    );
  }

  Future<void> _handleEmailAuth() async {
    setState(() {
      message = '';
      _isLoading = true;
    });
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      setState(() {
        message = 'Enter email and password';
        _isLoading = false;
      });
      return;
    }

    final user = isLogin
        ? await _authService.signInWithEmail(email, password)
        : await _authService.registerWithEmail(email, password);

    setState(() => _isLoading = false);

    if (user != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => HomeDashboard()),
      );
    } else {
      setState(() => message = 'Authentication failed');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('MoodMuse Authentication')),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            children: [
              SwitchListTile(
                title: Text(isLogin ? 'Login' : 'Register'),
                value: isLogin,
                onChanged: (val) {
                  setState(() {
                    isLogin = val;
                    message = '';
                  });
                },
              ),
              TextField(
                controller: _emailController,
                decoration: InputDecoration(labelText: 'Email'),
              ),
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: InputDecoration(labelText: 'Password'),
              ),
              SizedBox(height: 10),
              ElevatedButton(
                onPressed: _isLoading ? null : _handleEmailAuth,
                child: Text(isLogin ? 'Login with Email' : 'Register'),
              ),
              Divider(),
              TextField(
                controller: _phoneController,
                decoration: InputDecoration(
                  labelText: 'Phone (+91...)',
                  hintText: '+919876543210',
                ),
                keyboardType: TextInputType.phone,
              ),
              SizedBox(height: 10),
              ElevatedButton(
                onPressed: _isLoading ? null : _signInWithPhone,
                child: Text('Login with Phone'),
              ),
              SizedBox(height: 20),
              if (message.isNotEmpty)
                Text(
                  message,
                  style: TextStyle(color: Colors.red),
                ),
              if (_isLoading) CircularProgressIndicator(),
            ],
          ),
        ),
      ),
    );
  }
}

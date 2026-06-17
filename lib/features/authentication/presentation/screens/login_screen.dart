import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

const Map<String, String> universityIdpUrls = {
  'st.amu.edu.pl': 'https://login.amu.edu.pl/oauth2/authorize',
  'student.put.poznan.pl': 'https://oauth.put.poznan.pl/authorize',
  'put.edu.pl': 'https://oauth.put.poznan.pl/authorize',
  'student.poznan.merito.pl': 'https://login.merito.pl/oauth2/authorize',
};

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  Future<void> _launchOAuth() async {
    if (!_formKey.currentState!.validate()) return;

    final email = _emailController.text.trim();
    final parts = email.split('@');
    final domain = parts.length > 1 ? parts[1] : '';

    final idpUrl = universityIdpUrls[domain];
    if (idpUrl == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Unrecognized university domain. Please use a supported university email.',
            ),
          ),
        );
      }
      return;
    }

    final mockCode =
        'mock_auth_code_${email}_${DateTime.now().millisecondsSinceEpoch}';
    final mockCallbackUri = Uri.parse('unitask://auth-callback?code=$mockCode');

    // Attempt to launch the deep link to simulate OAuth redirect back to the app
    try {
      if (await canLaunchUrl(mockCallbackUri)) {
        await launchUrl(mockCallbackUri);
      } else {
        // Fallback for Web / environments where custom scheme is not registered
        ref.read(authProvider.notifier).loginWithOAuthCode(mockCode);
      }
    } catch (e) {
      ref.read(authProvider.notifier).loginWithOAuthCode(mockCode);
    }
  }

  Future<void> _quickLogin(String role) async {
    // Generate deterministic mock codes for demo accounts
    final mockCode = 'mock_auth_code_$role';
    ref.read(authProvider.notifier).loginWithOAuthCode(mockCode);
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'UniTask',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0056D2),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Login to your university account',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 32),
                Form(
                  key: _formKey,
                  child: TextFormField(
                    controller: _emailController,
                    decoration: const InputDecoration(
                      labelText: 'University Email',
                    ),
                    validator: (v) => v!.isEmpty ? 'Required' : null,
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: const Color(0xFF0056D2),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: authState.isLoading ? null : _launchOAuth,
                  icon: authState.isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.school),
                  label: const Text(
                    'Login with University Account',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: () => context.go('/register'),
                  child: const Text('Don\'t have an account? Register'),
                ),
                const SizedBox(height: 24),
                const Row(
                  children: [
                    Expanded(child: Divider()),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8.0),
                      child: Text(
                        'Demo Accounts',
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                    ),
                    Expanded(child: Divider()),
                  ],
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: authState.isLoading
                      ? null
                      : () => _quickLogin('admin'),
                  icon: const Icon(Icons.admin_panel_settings, size: 18),
                  label: const Text('Login as System Admin'),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: authState.isLoading
                      ? null
                      : () => _quickLogin('requester'),
                  icon: const Icon(Icons.business, size: 18),
                  label: const Text('Login as Job Requester'),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: authState.isLoading
                      ? null
                      : () => _quickLogin('provider'),
                  icon: const Icon(Icons.work, size: 18),
                  label: const Text('Login as Job Provider'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

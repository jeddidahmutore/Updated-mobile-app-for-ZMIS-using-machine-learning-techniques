import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/common/custom_text_field.dart';
import '../../constants/app_colors.dart';
import '../../utils/validators.dart';
import '../../config/routes.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../widgets/futuristic/glass.dart';
import '../../widgets/futuristic/holo_emblem.dart';

/// Login Screen
/// User authentication via email/username and password
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);

      final success = await authProvider.login(
        usernameOrEmail: _usernameController.text.trim(),
        password: _passwordController.text,
      );

      if (!mounted) return;

      if (success) {
        // Navigate to role-specific dashboard
        final user = authProvider.user;
        if (user != null) {
          final route = AppRoutes.getDashboardRoute(user.role);
          Navigator.pushReplacementNamed(context, route);
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(authProvider.errorMessage ?? 'Login failed'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _navigateToRegister() {
    Navigator.pushReplacementNamed(context, AppRoutes.register);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Holographic emblem and title
                    const Center(child: HoloEmblem(size: 150)),
                    const SizedBox(height: 18),
                    Center(
                      child: NeonText(
                        'ZMIS',
                        style: GoogleFonts.orbitron(fontSize: 42, fontWeight: FontWeight.w900, letterSpacing: 10),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'ZAMBIA MINING INTELLIGENCE SYSTEM',
                      style: GoogleFonts.spaceGrotesk(fontSize: 11.5, color: AppColors.textSecondary, letterSpacing: 2.6, fontWeight: FontWeight.w600),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 28),
                    GlassPanel(
                      padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                    Row(children: [
                      const HudLabel('Secure access'),
                      const Spacer(),
                      Icon(Icons.verified_user_outlined, size: 16, color: AppColors.success.withAlpha(200)),
                    ]),
                    const SizedBox(height: 6),
                    Text(
                      'Welcome Back',
                      style: GoogleFonts.orbitron(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white),
                    ),
                    const SizedBox(height: 20),

                    // Username/Email Field
                    CustomTextField(
                      controller: _usernameController,
                      label: 'Email or Username',
                      hint: 'Enter your email or username',
                      prefixIcon: Icons.person_outline,
                      keyboardType: TextInputType.emailAddress,
                      textCapitalization: TextCapitalization.none,
                      validator: Validators.required,
                    ),
                    const SizedBox(height: 20),

                    // Password Field
                    CustomTextField(
                      controller: _passwordController,
                      label: 'Password',
                      hint: 'Enter your password',
                      prefixIcon: Icons.lock_outline,
                      obscureText: true,
                      validator: Validators.required,
                      onSubmitted: (_) => _handleLogin(),
                    ),
                    const SizedBox(height: 12),

                    // Forgot Password Link
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('Password Reset'),
                              content: const Text(
                                'To reset your password, please contact your system administrator.\n\n'
                                'Administrators can reset user passwords through the User Management panel.',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text('OK'),
                                ),
                              ],
                            ),
                          );
                        },
                        child: Text(
                          'Forgot Password?',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Login Button
                    Consumer<AuthProvider>(
                      builder: (context, authProvider, _) {
                        return CustomButton(
                          text: 'Login',
                          onPressed: _handleLogin,
                          isLoading: authProvider.isLoading,
                          icon: Icons.login,
                        );
                      },
                    ),
                    const SizedBox(height: 16),

                        ],
                      ),
                    ),
                    const SizedBox(height: 4),

                    // Divider
                    Row(
                      children: [
                        Expanded(child: Divider(color: AppColors.border)),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            'OR',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Expanded(child: Divider(color: AppColors.border)),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Register Link
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          "Don't have an account? ",
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                        TextButton(
                          onPressed: _navigateToRegister,
                          child: Text(
                            'Register',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 14,
                      runSpacing: 8,
                      children: const [
                        _StatusDot('Encrypted session', AppColors.success),
                        _StatusDot('AI fraud engine online', AppColors.accent),
                        _StatusDot('Live data link', AppColors.accentViolet),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusDot extends StatelessWidget {
  const _StatusDot(this.text, this.color);
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 6, height: 6, decoration: BoxDecoration(color: color, shape: BoxShape.circle, boxShadow: [BoxShadow(color: color, blurRadius: 6)])),
        const SizedBox(width: 6),
        Text(text, style: TextStyle(color: AppColors.textSecondary, fontSize: 11, letterSpacing: 0.6)),
      ]);
}

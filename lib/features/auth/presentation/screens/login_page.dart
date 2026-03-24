import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:level_up/features/auth/presentation/screens/sign_up_page.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../home/presentation/pages/home_page.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({Key? key}) : super(key: key);

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> with TickerProviderStateMixin {
  final _emailController    = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey            = GlobalKey<FormState>();
  bool _obscurePassword     = true;
  Map<String, String> _fieldErrors = {};

  late AnimationController _fadeController;
  late Animation<double>    _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController  = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800));
    _fadeAnimation   = CurvedAnimation(
        parent: _fadeController, curve: Curves.easeOut);
    _fadeController.forward();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthValidationError) {
            setState(() => _fieldErrors = state.errors);
          } else if (state is AuthError) {
            setState(() => _fieldErrors = {});
            ScaffoldMessenger.of(context).showSnackBar(
              _errorSnackBar(state.message),
            );
          } else if (state is AuthAuthenticated) {
            setState(() => _fieldErrors = {});
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (_) => HomePage(
                  firebaseService: context.read<AuthBloc>().firebaseService,
                ),
              ),
            );
          }
        },
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 30),

                    // Logo
                    Center(
                      child: Column(
                        children: [
                          _buildLogo(),
                          const SizedBox(height: 20),
                          ShaderMask(
                            shaderCallback: (b) => const LinearGradient(
                              colors: [AppColors.neon, AppColors.neon2],
                            ).createShader(b),
                            child: Text(
                              'LEVEL UP',
                              style: GoogleFonts.orbitron(
                                fontSize: 30,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Your journey continues here',
                            style: GoogleFonts.rajdhani(
                              fontSize: 15,
                              color: AppColors.muted,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 52),

                    Text(
                      'WELCOME BACK',
                      style: GoogleFonts.orbitron(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.neon,
                        letterSpacing: 3,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Log in to your account',
                      style: GoogleFonts.rajdhani(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 28),

                    // Email Field
                    _buildLabel('Email Address'),
                    _buildField(
                      controller: _emailController,
                      hint: 'you@email.com',
                      icon: Icons.email_outlined,
                      errorKey: 'email',
                      keyboardType: TextInputType.emailAddress,
                      onChanged: (_) =>
                          setState(() => _fieldErrors.remove('email')),
                    ),
                    const SizedBox(height: 18),

                    // Password Field
                    _buildLabel('Password'),
                    _buildField(
                      controller: _passwordController,
                      hint: 'Your password',
                      icon: Icons.lock_outline,
                      errorKey: 'password',
                      obscureText: _obscurePassword,
                      onChanged: (_) =>
                          setState(() => _fieldErrors.remove('password')),
                      suffix: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: AppColors.muted,
                          size: 20,
                        ),
                        onPressed: () =>
                            setState(() => _obscurePassword = !_obscurePassword),
                      ),
                    ),
                    const SizedBox(height: 34),

                    // Login Button
                    BlocBuilder<AuthBloc, AuthState>(
                      builder: (context, state) {
                        return state is AuthLoading
                            ? _buildLoadingButton()
                            : _buildLoginButton(context);
                      },
                    ),

                    const SizedBox(height: 26),

                    // Sign up link
                    Center(
                      child: GestureDetector(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const SignUpPage()),
                        ),
                        child: RichText(
                          text: TextSpan(
                            style: GoogleFonts.rajdhani(
                              fontSize: 14,
                              color: AppColors.muted,
                            ),
                            children: const [
                              TextSpan(text: "New player? "),
                              TextSpan(
                                text: 'Create Account',
                                style: TextStyle(
                                  color: AppColors.neon,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.neon, AppColors.neon2],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: AppColors.neon.withOpacity(0.35),
            blurRadius: 24,
            spreadRadius: 2,
          ),
        ],
      ),
      child: const Icon(
        Icons.rocket_launch_rounded,
        color: Colors.black,
        size: 38,
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text.toUpperCase(),
        style: GoogleFonts.rajdhani(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: AppColors.neon,
          letterSpacing: 2.5,
        ),
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required String errorKey,
    bool obscureText = false,
    Widget? suffix,
    TextInputType? keyboardType,
    void Function(String)? onChanged,
  }) {
    final hasError = _fieldErrors.containsKey(errorKey);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: hasError
                ? [BoxShadow(color: AppColors.danger.withOpacity(0.2), blurRadius: 8)]
                : [],
          ),
          child: TextField(
            controller: controller,
            obscureText: obscureText,
            keyboardType: keyboardType,
            onChanged: onChanged,
            style: GoogleFonts.rajdhani(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: AppColors.text,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: GoogleFonts.rajdhani(
                fontSize: 15,
                color: AppColors.muted,
              ),
              prefixIcon: Icon(
                icon,
                color: hasError ? AppColors.danger : AppColors.muted,
                size: 20,
              ),
              suffixIcon: suffix,
              filled: true,
              fillColor: AppColors.card,
              contentPadding:
              const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(
                  color: hasError
                      ? AppColors.danger.withOpacity(0.6)
                      : AppColors.neon.withOpacity(0.12),
                  width: 1,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(
                  color: hasError
                      ? AppColors.danger
                      : AppColors.neon.withOpacity(0.5),
                  width: 1.5,
                ),
              ),
            ),
          ),
        ),
        if (hasError)
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 4),
            child: Row(
              children: [
                const Icon(Icons.error_outline_rounded,
                    color: AppColors.danger, size: 13),
                const SizedBox(width: 4),
                Text(
                  _fieldErrors[errorKey]!,
                  style: GoogleFonts.rajdhani(
                    fontSize: 12,
                    color: AppColors.danger,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildLoginButton(BuildContext context) {
    return GestureDetector(
      onTap: () {
        context.read<AuthBloc>().add(
          AuthLoginRequested(
            email: _emailController.text,
            password: _passwordController.text,
          ),
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.neon, AppColors.neon2],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: AppColors.neon.withOpacity(0.35),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Text(
          'LOG IN',
          textAlign: TextAlign.center,
          style: GoogleFonts.orbitron(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: Colors.black,
            letterSpacing: 3,
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingButton() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.neon.withOpacity(0.3)),
      ),
      child: const Center(
        child: SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(
            color: AppColors.neon,
            strokeWidth: 2,
          ),
        ),
      ),
    );
  }

  SnackBar _errorSnackBar(String message) {
    return SnackBar(
      content: Row(
        children: [
          const Icon(Icons.warning_amber_rounded,
              color: AppColors.danger, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: GoogleFonts.rajdhani(fontSize: 14, color: AppColors.text),
            ),
          ),
        ],
      ),
      backgroundColor: AppColors.card,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: AppColors.danger.withOpacity(0.4)),
      ),
    );
  }
}

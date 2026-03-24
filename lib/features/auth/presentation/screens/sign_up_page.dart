import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../home/presentation/pages/home_page.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({Key? key}) : super(key: key);

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _nameController     = TextEditingController();
  final _emailController    = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController  = TextEditingController();
  bool _obscurePassword     = true;
  bool _obscureConfirm      = true;
  Map<String, String> _fieldErrors = {};

  int get _passwordStrength {
    final p = _passwordController.text;
    if (p.isEmpty) return 0;
    int score = 0;
    if (p.length >= 6)                              score++;
    if (p.length >= 10)                             score++;
    if (RegExp(r'[A-Z]').hasMatch(p))               score++;
    if (RegExp(r'[0-9]').hasMatch(p))               score++;
    if (RegExp(r'[!@#\$&*~]').hasMatch(p))          score++;
    return score;
  }

  Color get _strengthColor {
    switch (_passwordStrength) {
      case 0:
      case 1: return AppColors.danger;
      case 2:
      case 3: return const Color(0xFFFF9F43);
      default: return AppColors.neon;
    }
  }

  String get _strengthLabel {
    switch (_passwordStrength) {
      case 0:
      case 1: return 'Weak';
      case 2:
      case 3: return 'Fair';
      default: return 'Strong';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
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
              SnackBar(
                content: Text(
                  state.message,
                  style: GoogleFonts.rajdhani(fontSize: 14, color: AppColors.text),
                ),
                backgroundColor: AppColors.card,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: AppColors.danger.withOpacity(0.4)),
                ),
              ),
            );
          }
          else if (state is AuthAuthenticated) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (_) => HomePage(
                  firebaseService: context.read<AuthBloc>().firebaseService,
                ),
              ),
            );          }
        },
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Back Button
                GestureDetector(
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: AppColors.neon.withOpacity(0.15), width: 1),
                    ),
                    child: const Icon(Icons.arrow_back_ios_new_rounded,
                        color: AppColors.text, size: 16),
                  ),
                ),
                const SizedBox(height: 28),

                // Header
                Text(
                  'BEGIN YOUR',
                  style: GoogleFonts.orbitron(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.neon,
                    letterSpacing: 3,
                  ),
                ),
                const SizedBox(height: 4),
                ShaderMask(
                  shaderCallback: (b) => const LinearGradient(
                    colors: [AppColors.neon, AppColors.neon2],
                  ).createShader(b),
                  child: Text(
                    'JOURNEY',
                    style: GoogleFonts.orbitron(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Create your free account',
                  style: GoogleFonts.rajdhani(
                    fontSize: 16,
                    color: AppColors.muted,
                  ),
                ),
                const SizedBox(height: 34),

                // Name
                _buildLabel('Your Name'),
                _buildField(
                  controller: _nameController,
                  hint: 'Your hero name',
                  icon: Icons.person_outline_rounded,
                  errorKey: 'name',
                  onChanged: (_) => setState(() => _fieldErrors.remove('name')),
                ),
                const SizedBox(height: 16),

                // Email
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
                const SizedBox(height: 16),

                // Password
                _buildLabel('Password'),
                _buildField(
                  controller: _passwordController,
                  hint: 'Min 6 chars, 1 uppercase, 1 number',
                  icon: Icons.lock_outline,
                  errorKey: 'password',
                  obscureText: _obscurePassword,
                  onChanged: (_) {
                    setState(() => _fieldErrors.remove('password'));
                  },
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

                // Password strength
                if (_passwordController.text.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: List.generate(5, (i) => Expanded(
                            child: Container(
                              height: 4,
                              margin: EdgeInsets.only(right: i < 4 ? 4 : 0),
                              decoration: BoxDecoration(
                                color: i < _passwordStrength
                                    ? _strengthColor
                                    : AppColors.neon.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          )),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _strengthLabel,
                          style: GoogleFonts.rajdhani(
                            fontSize: 11,
                            color: _strengthColor,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 16),

                // Confirm Password
                _buildLabel('Confirm Password'),
                _buildField(
                  controller: _confirmController,
                  hint: 'Repeat your password',
                  icon: Icons.lock_outline,
                  errorKey: 'confirm',
                  obscureText: _obscureConfirm,
                  onChanged: (_) =>
                      setState(() => _fieldErrors.remove('confirm')),
                  suffix: IconButton(
                    icon: Icon(
                      _obscureConfirm
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: AppColors.muted,
                      size: 20,
                    ),
                    onPressed: () =>
                        setState(() => _obscureConfirm = !_obscureConfirm),
                  ),
                ),
                const SizedBox(height: 36),

                // Sign Up Button
                BlocBuilder<AuthBloc, AuthState>(
                  builder: (context, state) {
                    return state is AuthLoading
                        ? _buildLoadingButton()
                        : _buildSignUpButton(context);
                  },
                ),

                const SizedBox(height: 24),

                Center(
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: RichText(
                      text: TextSpan(
                        style: GoogleFonts.rajdhani(
                          fontSize: 14,
                          color: AppColors.muted,
                        ),
                        children: const [
                          TextSpan(text: 'Already a player? '),
                          TextSpan(
                            text: 'Log In',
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
        TextField(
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
            hintStyle: GoogleFonts.rajdhani(fontSize: 15, color: AppColors.muted),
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
                color: hasError ? AppColors.danger : AppColors.neon.withOpacity(0.5),
                width: 1.5,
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
                Expanded(
                  child: Text(
                    _fieldErrors[errorKey]!,
                    style: GoogleFonts.rajdhani(
                      fontSize: 12,
                      color: AppColors.danger,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildSignUpButton(BuildContext context) {
    return GestureDetector(
      onTap: () {
        context.read<AuthBloc>().add(
          AuthSignUpRequested(
            name: _nameController.text,
            email: _emailController.text,
            password: _passwordController.text,
            confirmPassword: _confirmController.text,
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
          'CREATE ACCOUNT',
          textAlign: TextAlign.center,
          style: GoogleFonts.orbitron(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: Colors.black,
            letterSpacing: 2,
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
}

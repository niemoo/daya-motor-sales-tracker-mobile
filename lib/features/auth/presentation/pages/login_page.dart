import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/core/widgets/app_modal.dart';
import 'package:mobile/features/auth/presentation/cubit/login/login_cubit.dart';
import 'package:mobile/features/auth/presentation/cubit/login/login_state.dart';
import 'package:mobile/injection_container.dart';
import 'package:mobile/presentation/pages/home_page.dart';
import 'package:mobile/presentation/widgets/input_field_label.dart';
import 'package:mobile/presentation/widgets/input_text_field_widget.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<LoginCubit>(),
      child: const _LoginView(),
    );
  }
}

class _LoginView extends StatefulWidget {
  const _LoginView();

  @override
  State<_LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<_LoginView>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _emailFocused = false;
  bool _passwordFocused = false;

  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  // ============================
  // Initialization
  // ============================
  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnim = CurvedAnimation(
      parent: _animController,
      curve: const Interval(0.0, 0.7, curve: Curves.easeOut),
    );
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.05), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _animController,
            curve: const Interval(0.0, 0.8, curve: Curves.easeOutCubic),
          ),
        );
    _animController.forward();
  }

  // ============================
  // Cleanup
  // ============================
  @override
  void dispose() {
    _animController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ============================
  // Build Method Widget
  // ============================
  @override
  Widget build(BuildContext context) {
    return BlocListener<LoginCubit, LoginState>(
      listener: (context, state) {
        if (state is LoginSuccess) {
          Navigator.of(
            context,
          ).pushReplacement(MaterialPageRoute(builder: (_) => HomePage()));
        } else if (state is LoginFailure) {
          AppModal.show(
            context,
            type: ModalType.error,
            title: 'Login Gagal',
            message: state.message,
            confirmLabel: 'Coba Lagi',
          );
          // _showErrorModal(context, state.message);
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F6FA),
        body: Stack(
          children: [
            _buildTopDecoration(),
            SafeArea(
              child: FadeTransition(
                opacity: _fadeAnim,
                child: SlideTransition(
                  position: _slideAnim,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 52),
                        _buildHeader(),
                        const SizedBox(height: 36),
                        _buildCard(),
                        const SizedBox(height: 16),
                        // _buildForgotPassword(),
                        const SizedBox(height: 24),
                        _buildLoginButton(),
                        // const SizedBox(height: 36),
                        // _buildSignUpRow(),
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================
  // Top Decoration Widget
  // ============================
  Widget _buildTopDecoration() {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Container(
        height: 270,
        decoration: const BoxDecoration(
          color: Color(0xFF1A6BFF),
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(40),
            bottomRight: Radius.circular(40),
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: -40,
              right: -40,
              child: Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.06),
                ),
              ),
            ),
            Positioned(
              bottom: 10,
              left: -50,
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.05),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================
  // Header Widget
  // ============================
  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(13),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.fingerprint_rounded,
                color: Color(0xFF1A6BFF),
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            const Text(
              '',
              style: TextStyle(
                color: Colors.white,
                fontSize: 19,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.4,
              ),
            ),
          ],
        ),
        const SizedBox(height: 26),
        const Text(
          'OptiPart',
          style: TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.6,
          ),
        ),
        // const SizedBox(height: 6),
        // Text(
        //   'Sign in to track your attendance',
        //   style: TextStyle(
        //     color: Colors.white.withOpacity(0.72),
        //     fontSize: 14,
        //     height: 1.4,
        //   ),
        // ),
      ],
    );
  }

  // ============================
  // Input Card Widget
  // ============================
  Widget _buildCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1A6BFF).withOpacity(0.07),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InputFieldLabel(label: 'Email Address'),
            const SizedBox(height: 8),
            InputTextFieldWidget(
              controller: _emailController,
              hint: 'Enter your work email',
              icon: Icons.alternate_email_rounded,
              keyboardType: TextInputType.emailAddress,
              isFocused: _emailFocused,
              onFocusChange: (v) => setState(() => _emailFocused = v),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Email is required';
                if (!RegExp(r'^[\w-.]+@([\w-]+\.)+[\w-]{2,}$').hasMatch(v)) {
                  return 'Enter a valid email';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            InputFieldLabel(label: 'Password'),
            const SizedBox(height: 8),
            InputTextFieldWidget(
              controller: _passwordController,
              hint: 'Enter your password',
              icon: Icons.lock_outline_rounded,
              obscureText: _obscurePassword,
              isFocused: _passwordFocused,
              onFocusChange: (v) => setState(() => _passwordFocused = v),
              suffixWidget: GestureDetector(
                onTap: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
                child: Icon(
                  _obscurePassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: const Color(0xFFADB5BD),
                  size: 20,
                ),
              ),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Password is required';
                if (v.length < 6) return 'At least 6 characters';
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  // ============================
  // Login Button Widget
  // ============================
  Widget _buildLoginButton() {
    return BlocBuilder<LoginCubit, LoginState>(
      builder: (context, state) {
        final isLoading = state is LoginLoading;
        return GestureDetector(
          onTap: isLoading ? null : _onSubmit,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            height: 52,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: isLoading
                  ? const Color(0xFF1A6BFF).withOpacity(0.6)
                  : const Color(0xFF1A6BFF),
              boxShadow: isLoading
                  ? []
                  : [
                      BoxShadow(
                        color: const Color(0xFF1A6BFF).withOpacity(0.32),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
            ),
            child: Center(
              child: isLoading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        valueColor: AlwaysStoppedAnimation(Colors.white),
                      ),
                    )
                  : const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Sign In',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.2,
                          ),
                        ),
                        SizedBox(width: 8),
                        Icon(
                          Icons.arrow_forward_rounded,
                          color: Colors.white,
                          size: 17,
                        ),
                      ],
                    ),
            ),
          ),
        );
      },
    );
  }

  // ============================
  // Error Modal Widget
  // ============================
  // void _showErrorModal(BuildContext context, String message) {
  //   HapticFeedback.mediumImpact();
  //   showGeneralDialog(
  //     context: context,
  //     barrierDismissible: true,
  //     barrierLabel: 'Error Modal',
  //     barrierColor: Colors.black.withOpacity(0.45),
  //     transitionDuration: const Duration(milliseconds: 300),
  //     pageBuilder: (_, __, ___) => const SizedBox.shrink(),
  //     transitionBuilder: (ctx, anim, __, child) {
  //       final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutBack);
  //       return FadeTransition(
  //         opacity: CurvedAnimation(parent: anim, curve: Curves.easeOut),
  //         child: ScaleTransition(
  //           scale: Tween<double>(begin: 0.88, end: 1.0).animate(curved),
  //           child: ErrorModal(message: message),
  //         ),
  //       );
  //     },
  //   );
  // }

  // ============================
  // Submit Handler
  // ============================
  void _onSubmit() {
    if (_formKey.currentState?.validate() ?? false) {
      print('Email: ${_emailController.text.trim()}');
      print('Password: ${_passwordController.text}');
      print('Submitting login form...');
      context.read<LoginCubit>().login(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
    }
  }
}

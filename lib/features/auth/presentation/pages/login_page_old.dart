// import 'dart:ui';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:mobile/features/auth/presentation/cubit/login_cubit.dart';
// import 'package:mobile/features/auth/presentation/cubit/login_state.dart';
// import 'package:mobile/injection_container.dart';
// import 'package:mobile/presentation/pages/home_page.dart';

// class LoginPageOld extends StatelessWidget {
//   const LoginPageOld({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return BlocProvider(
//       create: (_) => sl<LoginCubit>(),
//       child: const _LoginView(),
//     );
//   }
// }

// class _LoginView extends StatefulWidget {
//   const _LoginView();

//   @override
//   State<_LoginView> createState() => __LoginViewState();
// }

// class __LoginViewState extends State<_LoginView>
//     with SingleTickerProviderStateMixin {
//   final _formKey = GlobalKey<FormState>();
//   final _emailController = TextEditingController();
//   final _passwordController = TextEditingController();
//   bool _obscurePassword = true;
//   bool _emailFocused = false;
//   bool _passwordFocused = false;

//   late AnimationController _animController;
//   late Animation<double> _fadeAnim;
//   late Animation<Offset> _slideAnim;

//   @override
//   void initState() {
//     super.initState();
//     _animController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 900),
//     );
//     _fadeAnim = CurvedAnimation(
//       parent: _animController,
//       curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
//     );
//     _slideAnim = Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero)
//         .animate(
//           CurvedAnimation(
//             parent: _animController,
//             curve: const Interval(0.0, 0.7, curve: Curves.easeOutCubic),
//           ),
//         );
//     _animController.forward();
//   }

//   @override
//   void dispose() {
//     _animController.dispose();
//     _emailController.dispose();
//     _passwordController.dispose();
//     super.dispose();
//   }

//   void _onLogin() {
//     if (_formKey.currentState?.validate() ?? false) {
//       HapticFeedback.lightImpact();
//       context.read<LoginCubit>().login(
//         email: _emailController.text.trim(),
//         password: _passwordController.text,
//       );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return BlocListener<LoginCubit, LoginState>(
//       listener: (context, state) {
//         if (state is LoginSuccess) {
//           Navigator.pushReplacement(
//             context,
//             MaterialPageRoute(
//               builder: (_) => BlocProvider.value(
//                 value: context.read<LoginCubit>(),
//                 child: HomePage(),
//               ),
//             ),
//           );
//         } else if (state is LoginFailure) {
//           _showErrorModal(context, state.message);
//         }
//       },
//       child: Scaffold(
//         backgroundColor: const Color(0xFF0A0A0F),
//         body: Stack(
//           children: [
//             // Ambient background blobs
//             _buildBackground(),
//             SafeArea(
//               child: FadeTransition(
//                 opacity: _fadeAnim,
//                 child: SlideTransition(
//                   position: _slideAnim,
//                   child: SingleChildScrollView(
//                     padding: const EdgeInsets.symmetric(horizontal: 28),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         const SizedBox(height: 64),
//                         _buildHeader(),
//                         const SizedBox(height: 52),
//                         _buildForm(),
//                         const SizedBox(height: 12),
//                         _buildForgotPassword(),
//                         const SizedBox(height: 32),
//                         _buildLoginButton(),
//                         const SizedBox(height: 40),
//                         _buildDivider(),
//                         const SizedBox(height: 28),
//                         _buildSocialButtons(),
//                         const SizedBox(height: 40),
//                         _buildSignUpRow(),
//                         const SizedBox(height: 32),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildBackground() {
//     return Stack(
//       children: [
//         Positioned(
//           top: -120,
//           right: -80,
//           child: Container(
//             width: 320,
//             height: 320,
//             decoration: BoxDecoration(
//               shape: BoxShape.circle,
//               gradient: RadialGradient(
//                 colors: [
//                   const Color(0xFF6C63FF).withOpacity(0.35),
//                   Colors.transparent,
//                 ],
//               ),
//             ),
//           ),
//         ),
//         Positioned(
//           bottom: 60,
//           left: -100,
//           child: Container(
//             width: 280,
//             height: 280,
//             decoration: BoxDecoration(
//               shape: BoxShape.circle,
//               gradient: RadialGradient(
//                 colors: [
//                   const Color(0xFF00D4AA).withOpacity(0.2),
//                   Colors.transparent,
//                 ],
//               ),
//             ),
//           ),
//         ),
//         Positioned(
//           top: 300,
//           left: 80,
//           child: Container(
//             width: 160,
//             height: 160,
//             decoration: BoxDecoration(
//               shape: BoxShape.circle,
//               gradient: RadialGradient(
//                 colors: [
//                   const Color(0xFFFF6B9D).withOpacity(0.15),
//                   Colors.transparent,
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildHeader() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         // Logo mark
//         Container(
//           width: 48,
//           height: 48,
//           decoration: BoxDecoration(
//             borderRadius: BorderRadius.circular(14),
//             gradient: const LinearGradient(
//               colors: [Color(0xFF6C63FF), Color(0xFF00D4AA)],
//               begin: Alignment.topLeft,
//               end: Alignment.bottomRight,
//             ),
//           ),
//           child: const Icon(Icons.bolt_rounded, color: Colors.white, size: 28),
//         ),
//         const SizedBox(height: 32),
//         const Text(
//           'Welcome\nback.',
//           style: TextStyle(
//             fontFamily: 'Georgia',
//             fontSize: 42,
//             fontWeight: FontWeight.w700,
//             color: Colors.white,
//             height: 1.1,
//             letterSpacing: -1.5,
//           ),
//         ),
//         const SizedBox(height: 12),
//         Text(
//           'Sign in to continue your journey',
//           style: TextStyle(
//             fontSize: 15,
//             color: Colors.white.withOpacity(0.45),
//             letterSpacing: 0.1,
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildForm() {
//     return Form(
//       key: _formKey,
//       child: Column(
//         children: [
//           _buildTextField(
//             controller: _emailController,
//             label: 'Email address',
//             hint: 'you@example.com',
//             icon: Icons.alternate_email_rounded,
//             keyboardType: TextInputType.emailAddress,
//             isFocused: _emailFocused,
//             onFocusChange: (v) => setState(() => _emailFocused = v),
//             validator: (v) {
//               if (v == null || v.isEmpty) return 'Email is required';
//               if (!RegExp(r'^[\w-.]+@([\w-]+\.)+[\w-]{2,}$').hasMatch(v)) {
//                 return 'Enter a valid email';
//               }
//               return null;
//             },
//           ),
//           const SizedBox(height: 16),
//           _buildTextField(
//             controller: _passwordController,
//             label: 'Password',
//             hint: '••••••••',
//             icon: Icons.lock_outline_rounded,
//             obscureText: _obscurePassword,
//             isFocused: _passwordFocused,
//             onFocusChange: (v) => setState(() => _passwordFocused = v),
//             suffixWidget: GestureDetector(
//               onTap: () => setState(() => _obscurePassword = !_obscurePassword),
//               child: Icon(
//                 _obscurePassword
//                     ? Icons.visibility_off_outlined
//                     : Icons.visibility_outlined,
//                 color: Colors.white.withOpacity(0.4),
//                 size: 20,
//               ),
//             ),
//             validator: (v) {
//               if (v == null || v.isEmpty) return 'Password is required';
//               if (v.length < 6) return 'At least 6 characters';
//               return null;
//             },
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildTextField({
//     required TextEditingController controller,
//     required String label,
//     required String hint,
//     required IconData icon,
//     required bool isFocused,
//     required Function(bool) onFocusChange,
//     TextInputType? keyboardType,
//     bool obscureText = false,
//     Widget? suffixWidget,
//     String? Function(String?)? validator,
//   }) {
//     return Focus(
//       onFocusChange: onFocusChange,
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 200),
//         decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(16),
//           border: Border.all(
//             color: isFocused
//                 ? const Color(0xFF6C63FF).withOpacity(0.8)
//                 : Colors.white.withOpacity(0.08),
//             width: isFocused ? 1.5 : 1,
//           ),
//           color: isFocused
//               ? const Color(0xFF6C63FF).withOpacity(0.06)
//               : Colors.white.withOpacity(0.04),
//         ),
//         child: TextFormField(
//           controller: controller,
//           keyboardType: keyboardType,
//           obscureText: obscureText,
//           validator: validator,
//           style: const TextStyle(
//             color: Colors.white,
//             fontSize: 15,
//             letterSpacing: 0.2,
//           ),
//           decoration: InputDecoration(
//             labelText: label,
//             labelStyle: TextStyle(
//               color: isFocused
//                   ? const Color(0xFF6C63FF)
//                   : Colors.white.withOpacity(0.4),
//               fontSize: 13,
//               fontWeight: FontWeight.w500,
//             ),
//             hintText: hint,
//             hintStyle: TextStyle(
//               color: Colors.white.withOpacity(0.2),
//               fontSize: 14,
//             ),
//             prefixIcon: Icon(
//               icon,
//               color: isFocused
//                   ? const Color(0xFF6C63FF)
//                   : Colors.white.withOpacity(0.35),
//               size: 20,
//             ),
//             suffixIcon: suffixWidget != null
//                 ? Padding(
//                     padding: const EdgeInsets.only(right: 12),
//                     child: suffixWidget,
//                   )
//                 : null,
//             border: InputBorder.none,
//             contentPadding: const EdgeInsets.symmetric(
//               horizontal: 16,
//               vertical: 18,
//             ),
//             errorStyle: const TextStyle(color: Color(0xFFFF6B9D), fontSize: 12),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildForgotPassword() {
//     return Align(
//       alignment: Alignment.centerRight,
//       child: TextButton(
//         onPressed: () {},
//         style: TextButton.styleFrom(
//           padding: EdgeInsets.zero,
//           minimumSize: Size.zero,
//           tapTargetSize: MaterialTapTargetSize.shrinkWrap,
//         ),
//         child: Text(
//           'Forgot password?',
//           style: TextStyle(
//             color: const Color(0xFF6C63FF).withOpacity(0.85),
//             fontSize: 13,
//             fontWeight: FontWeight.w500,
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildLoginButton() {
//     return BlocBuilder<LoginCubit, LoginState>(
//       builder: (context, state) {
//         final isLoading = state is LoginLoading;
//         return GestureDetector(
//           onTap: isLoading ? null : _onLogin,
//           child: AnimatedContainer(
//             duration: const Duration(milliseconds: 200),
//             height: 58,
//             decoration: BoxDecoration(
//               borderRadius: BorderRadius.circular(16),
//               gradient: isLoading
//                   ? LinearGradient(
//                       colors: [
//                         const Color(0xFF6C63FF).withOpacity(0.5),
//                         const Color(0xFF00D4AA).withOpacity(0.5),
//                       ],
//                     )
//                   : const LinearGradient(
//                       colors: [Color(0xFF6C63FF), Color(0xFF00D4AA)],
//                       begin: Alignment.centerLeft,
//                       end: Alignment.centerRight,
//                     ),
//               boxShadow: isLoading
//                   ? []
//                   : [
//                       BoxShadow(
//                         color: const Color(0xFF6C63FF).withOpacity(0.4),
//                         blurRadius: 24,
//                         offset: const Offset(0, 8),
//                       ),
//                     ],
//             ),
//             child: Center(
//               child: isLoading
//                   ? const SizedBox(
//                       width: 24,
//                       height: 24,
//                       child: CircularProgressIndicator(
//                         strokeWidth: 2.5,
//                         valueColor: AlwaysStoppedAnimation(Colors.white),
//                       ),
//                     )
//                   : const Row(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Text(
//                           'Sign In',
//                           style: TextStyle(
//                             color: Colors.white,
//                             fontSize: 16,
//                             fontWeight: FontWeight.w600,
//                             letterSpacing: 0.3,
//                           ),
//                         ),
//                         SizedBox(width: 8),
//                         Icon(
//                           Icons.arrow_forward_rounded,
//                           color: Colors.white,
//                           size: 18,
//                         ),
//                       ],
//                     ),
//             ),
//           ),
//         );
//       },
//     );
//   }

//   Widget _buildDivider() {
//     return Row(
//       children: [
//         Expanded(
//           child: Divider(color: Colors.white.withOpacity(0.1), thickness: 1),
//         ),
//         Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 16),
//           child: Text(
//             'or continue with',
//             style: TextStyle(
//               color: Colors.white.withOpacity(0.3),
//               fontSize: 12,
//               letterSpacing: 0.5,
//             ),
//           ),
//         ),
//         Expanded(
//           child: Divider(color: Colors.white.withOpacity(0.1), thickness: 1),
//         ),
//       ],
//     );
//   }

//   Widget _buildSocialButtons() {
//     return Row(
//       children: [
//         Expanded(child: _buildSocialBtn('Google', 'G')),
//         const SizedBox(width: 12),
//         Expanded(child: _buildSocialBtn('Apple', '')),
//       ],
//     );
//   }

//   Widget _buildSocialBtn(String label, String iconLabel) {
//     return GestureDetector(
//       onTap: () => HapticFeedback.selectionClick(),
//       child: Container(
//         height: 52,
//         decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(14),
//           border: Border.all(color: Colors.white.withOpacity(0.1)),
//           color: Colors.white.withOpacity(0.04),
//         ),
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             if (label == 'Apple')
//               Icon(Icons.apple, color: Colors.white.withOpacity(0.8), size: 20)
//             else
//               Text(
//                 iconLabel,
//                 style: TextStyle(
//                   color: Colors.white.withOpacity(0.8),
//                   fontSize: 18,
//                   fontWeight: FontWeight.w700,
//                 ),
//               ),
//             const SizedBox(width: 8),
//             Text(
//               label,
//               style: TextStyle(
//                 color: Colors.white.withOpacity(0.7),
//                 fontSize: 14,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildSignUpRow() {
//     return Center(
//       child: RichText(
//         text: TextSpan(
//           text: "Don't have an account? ",
//           style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 14),
//           children: [
//             WidgetSpan(
//               child: GestureDetector(
//                 onTap: () {},
//                 child: const Text(
//                   'Create one',
//                   style: TextStyle(
//                     color: Color(0xFF6C63FF),
//                     fontSize: 14,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// // ─── Error Modal ─────────────────────────────────────────────────────────────

// void _showErrorModal(BuildContext context, String message) {
//   HapticFeedback.mediumImpact();
//   showGeneralDialog(
//     context: context,
//     barrierDismissible: true,
//     barrierLabel: 'Error Modal',
//     barrierColor: Colors.black.withOpacity(0.6),
//     transitionDuration: const Duration(milliseconds: 350),
//     pageBuilder: (_, __, ___) => const SizedBox.shrink(),
//     transitionBuilder: (ctx, anim, __, child) {
//       final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutBack);
//       return FadeTransition(
//         opacity: CurvedAnimation(parent: anim, curve: Curves.easeOut),
//         child: ScaleTransition(
//           scale: Tween<double>(begin: 0.85, end: 1.0).animate(curved),
//           child: _ErrorModal(message: message),
//         ),
//       );
//     },
//   );
// }

// class _ErrorModal extends StatelessWidget {
//   final String message;
//   const _ErrorModal({required this.message});

//   @override
//   Widget build(BuildContext context) {
//     return Dialog(
//       backgroundColor: Colors.transparent,
//       insetPadding: const EdgeInsets.symmetric(horizontal: 28),
//       child: ClipRRect(
//         borderRadius: BorderRadius.circular(28),
//         child: BackdropFilter(
//           filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
//           child: Container(
//             padding: const EdgeInsets.all(28),
//             decoration: BoxDecoration(
//               color: const Color(0xFF1A1A2E).withOpacity(0.92),
//               borderRadius: BorderRadius.circular(28),
//               border: Border.all(
//                 color: const Color(0xFFFF6B9D).withOpacity(0.3),
//                 width: 1,
//               ),
//             ),
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 // Icon
//                 Container(
//                   width: 64,
//                   height: 64,
//                   decoration: BoxDecoration(
//                     shape: BoxShape.circle,
//                     color: const Color(0xFFFF6B9D).withOpacity(0.12),
//                     border: Border.all(
//                       color: const Color(0xFFFF6B9D).withOpacity(0.3),
//                       width: 1.5,
//                     ),
//                   ),
//                   child: const Icon(
//                     Icons.error_outline_rounded,
//                     color: Color(0xFFFF6B9D),
//                     size: 30,
//                   ),
//                 ),
//                 const SizedBox(height: 20),
//                 const Text(
//                   'Authentication Failed',
//                   style: TextStyle(
//                     color: Colors.white,
//                     fontSize: 19,
//                     fontWeight: FontWeight.w700,
//                     letterSpacing: -0.3,
//                   ),
//                 ),
//                 const SizedBox(height: 10),
//                 Text(
//                   message,
//                   textAlign: TextAlign.center,
//                   style: TextStyle(
//                     color: Colors.white.withOpacity(0.55),
//                     fontSize: 14,
//                     height: 1.5,
//                   ),
//                 ),
//                 const SizedBox(height: 28),
//                 Row(
//                   children: [
//                     Expanded(
//                       child: GestureDetector(
//                         onTap: () => Navigator.of(context).pop(),
//                         child: Container(
//                           height: 46,
//                           decoration: BoxDecoration(
//                             borderRadius: BorderRadius.circular(12),
//                             color: const Color(0xFFF5F6FA),
//                             border: Border.all(color: const Color(0xFFE2E8F0)),
//                           ),
//                           child: const Center(
//                             child: Text(
//                               'Dismiss',
//                               style: TextStyle(
//                                 color: Color(0xFF718096),
//                                 fontWeight: FontWeight.w600,
//                                 fontSize: 14,
//                               ),
//                             ),
//                           ),
//                         ),
//                       ),
//                     ),
//                     const SizedBox(width: 10),
//                     Expanded(
//                       child: GestureDetector(
//                         onTap: () => Navigator.of(context).pop(),
//                         child: Container(
//                           height: 50,
//                           decoration: BoxDecoration(
//                             borderRadius: BorderRadius.circular(14),
//                             gradient: const LinearGradient(
//                               colors: [Color(0xFFFF6B9D), Color(0xFFFF8E53)],
//                               begin: Alignment.centerLeft,
//                               end: Alignment.centerRight,
//                             ),
//                             boxShadow: [
//                               BoxShadow(
//                                 color: const Color(
//                                   0xFFFF6B9D,
//                                 ).withOpacity(0.35),
//                                 blurRadius: 16,
//                                 offset: const Offset(0, 6),
//                               ),
//                             ],
//                           ),
//                           child: const Center(
//                             child: Text(
//                               'Try Again',
//                               style: TextStyle(
//                                 color: Colors.white,
//                                 fontWeight: FontWeight.w600,
//                                 fontSize: 15,
//                               ),
//                             ),
//                           ),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

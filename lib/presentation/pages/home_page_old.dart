// import 'dart:ui';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:mobile/features/auth/domain/entities/login_entity.dart';
// import 'package:mobile/features/auth/presentation/cubit/login_cubit.dart';
// import 'package:mobile/features/auth/presentation/pages/login_page.dart';
// import 'package:mobile/features/auth/presentation/pages/login_page_old.dart';

// // ─── Replace these imports with your actual paths ───────────────────────────
// // import 'package:your_app/features/auth/presentation/cubit/login_cubit.dart';
// // import 'package:your_app/features/auth/presentation/cubit/login_state.dart';
// // import 'package:your_app/features/auth/domain/entities/user_entity.dart';
// // ────────────────────────────────────────────────────────────────────────────

// class HomePageOld extends StatefulWidget {
//   final UserEntity user;

//   const HomePageOld({super.key, required this.user});

//   @override
//   State<HomePageOld> createState() => _HomePageOldState();
// }

// class _HomePageOldState extends State<HomePageOld>
//     with SingleTickerProviderStateMixin {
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
//       curve: const Interval(0.0, 0.65, curve: Curves.easeOut),
//     );
//     _slideAnim = Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero)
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
//     super.dispose();
//   }

//   void _onLogout() {
//     HapticFeedback.mediumImpact();
//     _showLogoutConfirmModal(context);
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFF0A0A0F),
//       body: Stack(
//         children: [
//           _buildBackground(),
//           SafeArea(
//             child: FadeTransition(
//               opacity: _fadeAnim,
//               child: SlideTransition(
//                 position: _slideAnim,
//                 child: Column(
//                   children: [
//                     _buildTopBar(context),
//                     Expanded(
//                       child: SingleChildScrollView(
//                         padding: const EdgeInsets.symmetric(horizontal: 24),
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             const SizedBox(height: 12),
//                             _buildWelcomeCard(),
//                             const SizedBox(height: 28),
//                             _buildSectionLabel('Overview'),
//                             const SizedBox(height: 14),
//                             _buildStatsRow(),
//                             const SizedBox(height: 28),
//                             _buildSectionLabel('Account Details'),
//                             const SizedBox(height: 14),
//                             _buildAccountCard(),
//                             const SizedBox(height: 28),
//                             _buildSectionLabel('Quick Actions'),
//                             const SizedBox(height: 14),
//                             _buildQuickActions(),
//                             const SizedBox(height: 40),
//                             _buildLogoutButton(),
//                             const SizedBox(height: 36),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ─── Background ──────────────────────────────────────────────────────────

//   Widget _buildBackground() {
//     return Stack(
//       children: [
//         Positioned(
//           top: -80,
//           left: -60,
//           child: Container(
//             width: 280,
//             height: 280,
//             decoration: BoxDecoration(
//               shape: BoxShape.circle,
//               gradient: RadialGradient(
//                 colors: [
//                   const Color(0xFF00D4AA).withOpacity(0.25),
//                   Colors.transparent,
//                 ],
//               ),
//             ),
//           ),
//         ),
//         Positioned(
//           top: 220,
//           right: -80,
//           child: Container(
//             width: 260,
//             height: 260,
//             decoration: BoxDecoration(
//               shape: BoxShape.circle,
//               gradient: RadialGradient(
//                 colors: [
//                   const Color(0xFF6C63FF).withOpacity(0.22),
//                   Colors.transparent,
//                 ],
//               ),
//             ),
//           ),
//         ),
//         Positioned(
//           bottom: 100,
//           left: 40,
//           child: Container(
//             width: 180,
//             height: 180,
//             decoration: BoxDecoration(
//               shape: BoxShape.circle,
//               gradient: RadialGradient(
//                 colors: [
//                   const Color(0xFFFF6B9D).withOpacity(0.12),
//                   Colors.transparent,
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   // ─── Top Bar ─────────────────────────────────────────────────────────────

//   Widget _buildTopBar(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           // Logo
//           Row(
//             children: [
//               Container(
//                 width: 36,
//                 height: 36,
//                 decoration: BoxDecoration(
//                   borderRadius: BorderRadius.circular(10),
//                   gradient: const LinearGradient(
//                     colors: [Color(0xFF6C63FF), Color(0xFF00D4AA)],
//                     begin: Alignment.topLeft,
//                     end: Alignment.bottomRight,
//                   ),
//                 ),
//                 child: const Icon(
//                   Icons.bolt_rounded,
//                   color: Colors.white,
//                   size: 20,
//                 ),
//               ),
//               const SizedBox(width: 10),
//               Text(
//                 'Dashboard',
//                 style: TextStyle(
//                   color: Colors.white.withOpacity(0.9),
//                   fontSize: 17,
//                   fontWeight: FontWeight.w600,
//                   letterSpacing: -0.3,
//                 ),
//               ),
//             ],
//           ),
//           // Notification bell
//           GestureDetector(
//             onTap: () => HapticFeedback.selectionClick(),
//             child: Container(
//               width: 40,
//               height: 40,
//               decoration: BoxDecoration(
//                 shape: BoxShape.circle,
//                 color: Colors.white.withOpacity(0.06),
//                 border: Border.all(color: Colors.white.withOpacity(0.08)),
//               ),
//               child: Stack(
//                 alignment: Alignment.center,
//                 children: [
//                   Icon(
//                     Icons.notifications_outlined,
//                     color: Colors.white.withOpacity(0.7),
//                     size: 20,
//                   ),
//                   Positioned(
//                     top: 8,
//                     right: 8,
//                     child: Container(
//                       width: 7,
//                       height: 7,
//                       decoration: const BoxDecoration(
//                         shape: BoxShape.circle,
//                         color: Color(0xFFFF6B9D),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ─── Welcome Card ─────────────────────────────────────────────────────────

//   Widget _buildWelcomeCard() {
//     final emailName = widget.user.email.split('@').first;
//     final displayName = emailName[0].toUpperCase() + emailName.substring(1);

//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(24),
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(24),
//         gradient: LinearGradient(
//           colors: [
//             const Color(0xFF6C63FF).withOpacity(0.25),
//             const Color(0xFF00D4AA).withOpacity(0.15),
//           ],
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//         ),
//         border: Border.all(
//           color: const Color(0xFF6C63FF).withOpacity(0.25),
//           width: 1,
//         ),
//       ),
//       child: Row(
//         children: [
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   'Good to see you,',
//                   style: TextStyle(
//                     color: Colors.white.withOpacity(0.5),
//                     fontSize: 13,
//                     letterSpacing: 0.2,
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//                 Text(
//                   displayName,
//                   style: const TextStyle(
//                     fontFamily: 'Georgia',
//                     color: Colors.white,
//                     fontSize: 26,
//                     fontWeight: FontWeight.w700,
//                     letterSpacing: -0.8,
//                   ),
//                 ),
//                 const SizedBox(height: 12),
//                 Container(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 10,
//                     vertical: 5,
//                   ),
//                   decoration: BoxDecoration(
//                     borderRadius: BorderRadius.circular(20),
//                     color: const Color(0xFF00D4AA).withOpacity(0.15),
//                     border: Border.all(
//                       color: const Color(0xFF00D4AA).withOpacity(0.35),
//                       width: 1,
//                     ),
//                   ),
//                   child: Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       Container(
//                         width: 6,
//                         height: 6,
//                         decoration: const BoxDecoration(
//                           shape: BoxShape.circle,
//                           color: Color(0xFF00D4AA),
//                         ),
//                       ),
//                       const SizedBox(width: 6),
//                       const Text(
//                         'Active Session',
//                         style: TextStyle(
//                           color: Color(0xFF00D4AA),
//                           fontSize: 11,
//                           fontWeight: FontWeight.w600,
//                           letterSpacing: 0.3,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           // Avatar
//           Container(
//             width: 64,
//             height: 64,
//             decoration: BoxDecoration(
//               shape: BoxShape.circle,
//               gradient: const LinearGradient(
//                 colors: [Color(0xFF6C63FF), Color(0xFF00D4AA)],
//                 begin: Alignment.topLeft,
//                 end: Alignment.bottomRight,
//               ),
//               boxShadow: [
//                 BoxShadow(
//                   color: const Color(0xFF6C63FF).withOpacity(0.4),
//                   blurRadius: 20,
//                   offset: const Offset(0, 6),
//                 ),
//               ],
//             ),
//             child: Center(
//               child: Text(
//                 displayName[0].toUpperCase(),
//                 style: const TextStyle(
//                   color: Colors.white,
//                   fontSize: 26,
//                   fontWeight: FontWeight.w700,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ─── Section Label ────────────────────────────────────────────────────────

//   Widget _buildSectionLabel(String label) {
//     return Text(
//       label,
//       style: TextStyle(
//         color: Colors.white.withOpacity(0.45),
//         fontSize: 12,
//         fontWeight: FontWeight.w600,
//         letterSpacing: 1.2,
//       ),
//     );
//   }

//   // ─── Stats Row ────────────────────────────────────────────────────────────

//   Widget _buildStatsRow() {
//     return Row(
//       children: [
//         Expanded(
//           child: _buildStatCard(
//             label: 'User ID',
//             value: '#${widget.user.id}',
//             icon: Icons.fingerprint_rounded,
//             color: const Color(0xFF6C63FF),
//           ),
//         ),
//         const SizedBox(width: 12),
//         Expanded(
//           child: _buildStatCard(
//             label: 'Status',
//             value: 'Verified',
//             icon: Icons.verified_rounded,
//             color: const Color(0xFF00D4AA),
//           ),
//         ),
//         const SizedBox(width: 12),
//         Expanded(
//           child: _buildStatCard(
//             label: 'Plan',
//             value: 'Free',
//             icon: Icons.workspace_premium_rounded,
//             color: const Color(0xFFFF8E53),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildStatCard({
//     required String label,
//     required String value,
//     required IconData icon,
//     required Color color,
//   }) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(18),
//         color: color.withOpacity(0.07),
//         border: Border.all(color: color.withOpacity(0.18), width: 1),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Icon(icon, color: color, size: 20),
//           const SizedBox(height: 10),
//           Text(
//             value,
//             style: TextStyle(
//               color: Colors.white.withOpacity(0.9),
//               fontSize: 14,
//               fontWeight: FontWeight.w700,
//               letterSpacing: -0.2,
//             ),
//           ),
//           const SizedBox(height: 2),
//           Text(
//             label,
//             style: TextStyle(
//               color: Colors.white.withOpacity(0.35),
//               fontSize: 11,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ─── Account Card ─────────────────────────────────────────────────────────

//   Widget _buildAccountCard() {
//     return Container(
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(20),
//         color: Colors.white.withOpacity(0.04),
//         border: Border.all(color: Colors.white.withOpacity(0.08)),
//       ),
//       child: Column(
//         children: [
//           _buildInfoRow(
//             icon: Icons.email_outlined,
//             label: 'Email',
//             value: widget.user.email,
//             iconColor: const Color(0xFF6C63FF),
//             showDivider: true,
//           ),
//           _buildInfoRow(
//             icon: Icons.tag_rounded,
//             label: 'Account ID',
//             value: widget.user.id.toString(),
//             iconColor: const Color(0xFF00D4AA),
//             showDivider: false,
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildInfoRow({
//     required IconData icon,
//     required String label,
//     required String value,
//     required Color iconColor,
//     required bool showDivider,
//   }) {
//     return Column(
//       children: [
//         Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
//           child: Row(
//             children: [
//               Container(
//                 width: 36,
//                 height: 36,
//                 decoration: BoxDecoration(
//                   borderRadius: BorderRadius.circular(10),
//                   color: iconColor.withOpacity(0.12),
//                 ),
//                 child: Icon(icon, color: iconColor, size: 18),
//               ),
//               const SizedBox(width: 14),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       label,
//                       style: TextStyle(
//                         color: Colors.white.withOpacity(0.4),
//                         fontSize: 11,
//                         letterSpacing: 0.3,
//                       ),
//                     ),
//                     const SizedBox(height: 2),
//                     Text(
//                       value,
//                       style: const TextStyle(
//                         color: Colors.white,
//                         fontSize: 14,
//                         fontWeight: FontWeight.w500,
//                       ),
//                       overflow: TextOverflow.ellipsis,
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ),
//         if (showDivider)
//           Divider(
//             height: 1,
//             thickness: 1,
//             indent: 18,
//             endIndent: 18,
//             color: Colors.white.withOpacity(0.06),
//           ),
//       ],
//     );
//   }

//   // ─── Quick Actions ────────────────────────────────────────────────────────

//   Widget _buildQuickActions() {
//     final actions = [
//       (Icons.person_outline_rounded, 'Profile', const Color(0xFF6C63FF)),
//       (Icons.settings_outlined, 'Settings', const Color(0xFF00D4AA)),
//       (Icons.help_outline_rounded, 'Help', const Color(0xFFFF8E53)),
//       (Icons.shield_outlined, 'Security', const Color(0xFFFF6B9D)),
//     ];

//     return GridView.count(
//       crossAxisCount: 2,
//       crossAxisSpacing: 12,
//       mainAxisSpacing: 12,
//       shrinkWrap: true,
//       physics: const NeverScrollableScrollPhysics(),
//       childAspectRatio: 2.6,
//       children: actions.map((a) => _buildActionTile(a.$1, a.$2, a.$3)).toList(),
//     );
//   }

//   Widget _buildActionTile(IconData icon, String label, Color color) {
//     return GestureDetector(
//       onTap: () => HapticFeedback.selectionClick(),
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 16),
//         decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(16),
//           color: Colors.white.withOpacity(0.04),
//           border: Border.all(color: Colors.white.withOpacity(0.08)),
//         ),
//         child: Row(
//           children: [
//             Icon(icon, color: color, size: 20),
//             const SizedBox(width: 10),
//             Text(
//               label,
//               style: TextStyle(
//                 color: Colors.white.withOpacity(0.8),
//                 fontSize: 14,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // ─── Logout Button ────────────────────────────────────────────────────────

//   Widget _buildLogoutButton() {
//     return GestureDetector(
//       onTap: _onLogout,
//       child: Container(
//         height: 56,
//         width: double.infinity,
//         decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(16),
//           color: const Color(0xFFFF6B9D).withOpacity(0.08),
//           border: Border.all(
//             color: const Color(0xFFFF6B9D).withOpacity(0.3),
//             width: 1,
//           ),
//         ),
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(
//               Icons.logout_rounded,
//               color: const Color(0xFFFF6B9D).withOpacity(0.9),
//               size: 19,
//             ),
//             const SizedBox(width: 8),
//             Text(
//               'Sign Out',
//               style: TextStyle(
//                 color: const Color(0xFFFF6B9D).withOpacity(0.9),
//                 fontSize: 15,
//                 fontWeight: FontWeight.w600,
//                 letterSpacing: 0.2,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// // ─── Logout Confirm Modal ─────────────────────────────────────────────────

// void _showLogoutConfirmModal(BuildContext context) {
//   showGeneralDialog(
//     context: context,
//     barrierDismissible: true,
//     barrierLabel: 'Logout Modal',
//     barrierColor: Colors.black.withOpacity(0.6),
//     transitionDuration: const Duration(milliseconds: 320),
//     pageBuilder: (_, __, ___) => const SizedBox.shrink(),
//     transitionBuilder: (ctx, anim, __, child) {
//       final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutBack);
//       return FadeTransition(
//         opacity: CurvedAnimation(parent: anim, curve: Curves.easeOut),
//         child: ScaleTransition(
//           scale: Tween<double>(begin: 0.87, end: 1.0).animate(curved),
//           child: _LogoutModal(parentContext: context),
//         ),
//       );
//     },
//   );
// }

// class _LogoutModal extends StatelessWidget {
//   final BuildContext parentContext;
//   const _LogoutModal({required this.parentContext});

//   void _confirmLogout(BuildContext modalContext) {
//     Navigator.of(modalContext).pop(); // close modal
//     // Reset cubit state then go back to login
//     parentContext.read<LoginCubit>().reset();
//     Navigator.of(parentContext).pushAndRemoveUntil(
//       PageRouteBuilder(
//         pageBuilder: (_, animation, __) => const LoginPage(),
//         transitionsBuilder: (_, animation, __, child) {
//           return FadeTransition(
//             opacity: animation,
//             child: SlideTransition(
//               position:
//                   Tween<Offset>(
//                     begin: const Offset(-0.06, 0),
//                     end: Offset.zero,
//                   ).animate(
//                     CurvedAnimation(
//                       parent: animation,
//                       curve: Curves.easeOutCubic,
//                     ),
//                   ),
//               child: child,
//             ),
//           );
//         },
//         transitionDuration: const Duration(milliseconds: 400),
//       ),
//       (route) => false,
//     );
//   }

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
//                 color: Colors.white.withOpacity(0.1),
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
//                     color: const Color(0xFFFF6B9D).withOpacity(0.1),
//                     border: Border.all(
//                       color: const Color(0xFFFF6B9D).withOpacity(0.25),
//                       width: 1.5,
//                     ),
//                   ),
//                   child: Icon(
//                     Icons.logout_rounded,
//                     color: const Color(0xFFFF6B9D).withOpacity(0.9),
//                     size: 28,
//                   ),
//                 ),
//                 const SizedBox(height: 20),
//                 const Text(
//                   'Sign Out?',
//                   style: TextStyle(
//                     color: Colors.white,
//                     fontSize: 20,
//                     fontWeight: FontWeight.w700,
//                     letterSpacing: -0.4,
//                   ),
//                 ),
//                 const SizedBox(height: 10),
//                 Text(
//                   "You'll need to sign in again\nto access your account.",
//                   textAlign: TextAlign.center,
//                   style: TextStyle(
//                     color: Colors.white.withOpacity(0.5),
//                     fontSize: 14,
//                     height: 1.55,
//                   ),
//                 ),
//                 const SizedBox(height: 28),
//                 Row(
//                   children: [
//                     // Cancel
//                     Expanded(
//                       child: GestureDetector(
//                         onTap: () => Navigator.of(context).pop(),
//                         child: Container(
//                           height: 50,
//                           decoration: BoxDecoration(
//                             borderRadius: BorderRadius.circular(14),
//                             color: Colors.white.withOpacity(0.07),
//                             border: Border.all(
//                               color: Colors.white.withOpacity(0.12),
//                             ),
//                           ),
//                           child: Center(
//                             child: Text(
//                               'Cancel',
//                               style: TextStyle(
//                                 color: Colors.white.withOpacity(0.75),
//                                 fontWeight: FontWeight.w600,
//                                 fontSize: 15,
//                               ),
//                             ),
//                           ),
//                         ),
//                       ),
//                     ),
//                     const SizedBox(width: 12),
//                     // Confirm
//                     Expanded(
//                       child: GestureDetector(
//                         onTap: () => _confirmLogout(context),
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
//                               'Sign Out',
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

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile/features/attendances/presentation/pages/camera_page.dart';

// ─── Replace with your actual import paths ───────────────────────────────────
// import 'package:mobile/presentation/pages/camera_page.dart';
// ─────────────────────────────────────────────────────────────────────────────

class StoreDetailPage extends StatefulWidget {
  final double latitude;
  final double longitude;
  final String address;

  const StoreDetailPage({
    super.key,
    required this.latitude,
    required this.longitude,
    required this.address,
  });

  @override
  State<StoreDetailPage> createState() => _StoreDetailPageState();
}

class _StoreDetailPageState extends State<StoreDetailPage>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _storeNameController = TextEditingController();
  final _picNameController = TextEditingController();
  final _picPhoneController = TextEditingController();

  bool _storeNameFocused = false;
  bool _picNameFocused = false;
  bool _picPhoneFocused = false;

  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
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

  @override
  void dispose() {
    _animController.dispose();
    _storeNameController.dispose();
    _picNameController.dispose();
    _picPhoneController.dispose();
    super.dispose();
  }

  void _onNext() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    HapticFeedback.lightImpact();

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CameraPage(
          latitude: widget.latitude,
          longitude: widget.longitude,
          storeName: _storeNameController.text.trim(),
          personInChargeName: _picNameController.text.trim(),
          personInChargePhone: _picPhoneController.text.trim(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      body: Column(
        children: [
          _buildHeader(context),
          Expanded(
            child: FadeTransition(
              opacity: _fadeAnim,
              child: SlideTransition(
                position: _slideAnim,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLocationSummary(),
                      const SizedBox(height: 20),
                      _buildFormCard(),
                      const SizedBox(height: 24),
                      _buildNextButton(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF1A6BFF),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -20,
            right: -20,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.06),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: Colors.white,
                        size: 17,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Store Details',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.4,
                        ),
                      ),
                      Text(
                        'Step 2 of 3 • Fill store info',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.65),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  // Step indicator
                  Row(
                    children: List.generate(3, (i) {
                      return Container(
                        margin: const EdgeInsets.only(left: 5),
                        width: i == 1 ? 18 : 7,
                        height: 7,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(4),
                          color: i == 1
                              ? Colors.white
                              : Colors.white.withOpacity(0.35),
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationSummary() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A6BFF).withOpacity(0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF1A6BFF).withOpacity(0.18)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: const Color(0xFF1A6BFF).withOpacity(0.12),
            ),
            child: const Icon(
              Icons.location_on_rounded,
              color: Color(0xFF1A6BFF),
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pinned Location',
                  style: TextStyle(
                    color: Color(0xFF1A6BFF),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  widget.address.isNotEmpty
                      ? widget.address
                      : 'Location confirmed',
                  style: const TextStyle(
                    color: Color(0xFF2D3748),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    _coordPill('${widget.latitude.toStringAsFixed(5)}° N'),
                    const SizedBox(width: 6),
                    _coordPill('${widget.longitude.toStringAsFixed(5)}° E'),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _coordPill(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFF1A6BFF).withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Color(0xFF1A6BFF),
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildFormCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1A6BFF).withOpacity(0.06),
            blurRadius: 24,
            offset: const Offset(0, 6),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildFieldLabel('Nama Toko'),
            const SizedBox(height: 8),
            _buildTextField(
              controller: _storeNameController,
              hint: 'e.g. Toko Maju Bersama',
              icon: Icons.store_outlined,
              isFocused: _storeNameFocused,
              onFocusChange: (v) => setState(() => _storeNameFocused = v),
              validator: (v) {
                if (v == null || v.trim().isEmpty)
                  return 'Nama toko is required';
                return null;
              },
            ),
            const SizedBox(height: 20),
            _buildFieldLabel('Nama PIC'),
            const SizedBox(height: 8),
            _buildTextField(
              controller: _picNameController,
              hint: 'e.g. Budi Santoso',
              icon: Icons.person_outline_rounded,
              isFocused: _picNameFocused,
              onFocusChange: (v) => setState(() => _picNameFocused = v),
              validator: (v) {
                if (v == null || v.trim().isEmpty)
                  return 'Nama PIC is required';
                return null;
              },
            ),
            const SizedBox(height: 20),
            _buildFieldLabel('No. Telepon PIC'),
            const SizedBox(height: 8),
            _buildTextField(
              controller: _picPhoneController,
              hint: 'e.g. 08123456789',
              icon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
              isFocused: _picPhoneFocused,
              onFocusChange: (v) => setState(() => _picPhoneFocused = v),
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: (v) {
                if (v == null || v.trim().isEmpty)
                  return 'No. telepon PIC is required';
                if (v.length < 9) return 'Enter a valid phone number';
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        color: Color(0xFF2D3748),
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required bool isFocused,
    required Function(bool) onFocusChange,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
  }) {
    return Focus(
      onFocusChange: onFocusChange,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isFocused
                ? const Color(0xFF1A6BFF)
                : const Color(0xFFE2E8F0),
            width: isFocused ? 1.5 : 1,
          ),
          color: isFocused
              ? const Color(0xFF1A6BFF).withOpacity(0.03)
              : const Color(0xFFF8F9FA),
        ),
        child: TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          validator: validator,
          style: const TextStyle(color: Color(0xFF2D3748), fontSize: 14),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Color(0xFFADB5BD), fontSize: 14),
            prefixIcon: Icon(
              icon,
              color: isFocused
                  ? const Color(0xFF1A6BFF)
                  : const Color(0xFFADB5BD),
              size: 18,
            ),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 14,
            ),
            errorStyle: const TextStyle(color: Color(0xFFE53E3E), fontSize: 12),
          ),
        ),
      ),
    );
  }

  Widget _buildNextButton() {
    return GestureDetector(
      onTap: _onNext,
      child: Container(
        height: 52,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: const Color(0xFF1A6BFF),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1A6BFF).withOpacity(0.32),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Next — Take Selfie',
              style: TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.2,
              ),
            ),
            SizedBox(width: 8),
            Icon(Icons.camera_alt_outlined, color: Colors.white, size: 18),
          ],
        ),
      ),
    );
  }
}
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';

// class StoreDetailPage extends StatefulWidget {
//   final double latitude;
//   final double longitude;
//   final String address;

//   const StoreDetailPage({
//     super.key,
//     required this.latitude,
//     required this.longitude,
//     required this.address,
//   });

//   @override
//   State<StoreDetailPage> createState() => _StoreDetailPageState();
// }

// class _StoreDetailPageState extends State<StoreDetailPage>
//     with SingleTickerProviderStateMixin {
//   final _formKey = GlobalKey<FormState>();
//   final _storeNameController = TextEditingController();
//   final _picNameController = TextEditingController();
//   final _picPhoneController = TextEditingController();

//   bool _storeNameFocused = false;
//   bool _picNameFocused = false;
//   bool _picPhoneFocused = false;
//   bool _isSubmitting = false;

//   late AnimationController _animController;
//   late Animation<double> _fadeAnim;
//   late Animation<Offset> _slideAnim;

//   @override
//   void initState() {
//     super.initState();
//     _animController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 600),
//     );
//     _fadeAnim = CurvedAnimation(
//       parent: _animController,
//       curve: const Interval(0.0, 0.7, curve: Curves.easeOut),
//     );
//     _slideAnim = Tween<Offset>(begin: const Offset(0, 0.05), end: Offset.zero)
//         .animate(
//           CurvedAnimation(
//             parent: _animController,
//             curve: const Interval(0.0, 0.8, curve: Curves.easeOutCubic),
//           ),
//         );
//     _animController.forward();
//   }

//   @override
//   void dispose() {
//     _animController.dispose();
//     _storeNameController.dispose();
//     _picNameController.dispose();
//     _picPhoneController.dispose();
//     super.dispose();
//   }

//   void _onSubmit() async {
//     if (!(_formKey.currentState?.validate() ?? false)) return;
//     HapticFeedback.lightImpact();

//     setState(() => _isSubmitting = true);

//     // TODO: Replace with your actual submission logic
//     // e.g. context.read<SomeCubit>().submit(...)
//     await Future.delayed(const Duration(seconds: 1)); // simulate

//     if (!mounted) return;
//     setState(() => _isSubmitting = false);

//     // Show success then pop or navigate
//     _showSuccessModal();
//   }

//   void _showSuccessModal() {
//     showGeneralDialog(
//       context: context,
//       barrierDismissible: false,
//       barrierLabel: 'Success',
//       barrierColor: Colors.black.withOpacity(0.45),
//       transitionDuration: const Duration(milliseconds: 300),
//       pageBuilder: (_, __, ___) => const SizedBox.shrink(),
//       transitionBuilder: (ctx, anim, __, child) {
//         final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutBack);
//         return FadeTransition(
//           opacity: CurvedAnimation(parent: anim, curve: Curves.easeOut),
//           child: ScaleTransition(
//             scale: Tween<double>(begin: 0.88, end: 1.0).animate(curved),
//             child: Dialog(
//               backgroundColor: Colors.transparent,
//               insetPadding: const EdgeInsets.symmetric(horizontal: 28),
//               child: Container(
//                 padding: const EdgeInsets.all(28),
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.circular(24),
//                   boxShadow: [
//                     BoxShadow(
//                       color: Colors.black.withOpacity(0.1),
//                       blurRadius: 40,
//                       offset: const Offset(0, 16),
//                     ),
//                   ],
//                 ),
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Container(
//                       width: 64,
//                       height: 64,
//                       decoration: BoxDecoration(
//                         shape: BoxShape.circle,
//                         color: const Color(0xFFF0FFF4),
//                         border: Border.all(
//                           color: const Color(0xFF38A169).withOpacity(0.25),
//                           width: 1.5,
//                         ),
//                       ),
//                       child: const Icon(
//                         Icons.check_circle_outline_rounded,
//                         color: Color(0xFF38A169),
//                         size: 30,
//                       ),
//                     ),
//                     const SizedBox(height: 16),
//                     const Text(
//                       'Store Registered!',
//                       style: TextStyle(
//                         color: Color(0xFF2D3748),
//                         fontSize: 18,
//                         fontWeight: FontWeight.w700,
//                         letterSpacing: -0.3,
//                       ),
//                     ),
//                     const SizedBox(height: 8),
//                     const Text(
//                       'Store details have been saved\nsuccessfully.',
//                       textAlign: TextAlign.center,
//                       style: TextStyle(
//                         color: Color(0xFF718096),
//                         fontSize: 14,
//                         height: 1.5,
//                       ),
//                     ),
//                     const SizedBox(height: 24),
//                     GestureDetector(
//                       onTap: () {
//                         Navigator.of(ctx).pop();
//                         Navigator.of(context).pop();
//                         Navigator.of(context).pop();
//                       },
//                       child: Container(
//                         height: 48,
//                         width: double.infinity,
//                         decoration: BoxDecoration(
//                           color: const Color(0xFF1A6BFF),
//                           borderRadius: BorderRadius.circular(13),
//                           boxShadow: [
//                             BoxShadow(
//                               color: const Color(0xFF1A6BFF).withOpacity(0.3),
//                               blurRadius: 12,
//                               offset: const Offset(0, 4),
//                             ),
//                           ],
//                         ),
//                         child: const Center(
//                           child: Text(
//                             'Done',
//                             style: TextStyle(
//                               color: Colors.white,
//                               fontWeight: FontWeight.w600,
//                               fontSize: 15,
//                             ),
//                           ),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF5F6FA),
//       body: Column(
//         children: [
//           _buildHeader(context),
//           Expanded(
//             child: FadeTransition(
//               opacity: _fadeAnim,
//               child: SlideTransition(
//                 position: _slideAnim,
//                 child: SingleChildScrollView(
//                   padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       _buildLocationSummary(),
//                       const SizedBox(height: 20),
//                       _buildFormCard(),
//                       const SizedBox(height: 24),
//                       _buildSubmitButton(),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ─── Header ───────────────────────────────────────────────────────────────

//   Widget _buildHeader(BuildContext context) {
//     return Container(
//       decoration: const BoxDecoration(
//         color: Color(0xFF1A6BFF),
//         borderRadius: BorderRadius.only(
//           bottomLeft: Radius.circular(28),
//           bottomRight: Radius.circular(28),
//         ),
//       ),
//       child: Stack(
//         children: [
//           Positioned(
//             top: -20,
//             right: -20,
//             child: Container(
//               width: 120,
//               height: 120,
//               decoration: BoxDecoration(
//                 shape: BoxShape.circle,
//                 color: Colors.white.withOpacity(0.06),
//               ),
//             ),
//           ),
//           SafeArea(
//             bottom: false,
//             child: Padding(
//               padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
//               child: Row(
//                 children: [
//                   GestureDetector(
//                     onTap: () => Navigator.of(context).pop(),
//                     child: Container(
//                       width: 38,
//                       height: 38,
//                       decoration: BoxDecoration(
//                         color: Colors.white.withOpacity(0.15),
//                         borderRadius: BorderRadius.circular(11),
//                       ),
//                       child: const Icon(
//                         Icons.arrow_back_ios_new_rounded,
//                         color: Colors.white,
//                         size: 17,
//                       ),
//                     ),
//                   ),
//                   const SizedBox(width: 14),
//                   Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       const Text(
//                         'Store Details',
//                         style: TextStyle(
//                           color: Colors.white,
//                           fontSize: 18,
//                           fontWeight: FontWeight.w700,
//                           letterSpacing: -0.4,
//                         ),
//                       ),
//                       Text(
//                         'Fill in the store information',
//                         style: TextStyle(
//                           color: Colors.white.withOpacity(0.65),
//                           fontSize: 12,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ─── Location Summary ─────────────────────────────────────────────────────

//   Widget _buildLocationSummary() {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: const Color(0xFF1A6BFF).withOpacity(0.06),
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: const Color(0xFF1A6BFF).withOpacity(0.18)),
//       ),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Container(
//             width: 36,
//             height: 36,
//             decoration: BoxDecoration(
//               borderRadius: BorderRadius.circular(10),
//               color: const Color(0xFF1A6BFF).withOpacity(0.12),
//             ),
//             child: const Icon(
//               Icons.location_on_rounded,
//               color: Color(0xFF1A6BFF),
//               size: 18,
//             ),
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const Text(
//                   'Pinned Location',
//                   style: TextStyle(
//                     color: Color(0xFF1A6BFF),
//                     fontSize: 11,
//                     fontWeight: FontWeight.w600,
//                     letterSpacing: 0.2,
//                   ),
//                 ),
//                 const SizedBox(height: 3),
//                 Text(
//                   widget.address.isNotEmpty
//                       ? widget.address
//                       : 'Location confirmed',
//                   style: const TextStyle(
//                     color: Color(0xFF2D3748),
//                     fontSize: 13,
//                     fontWeight: FontWeight.w600,
//                     height: 1.4,
//                   ),
//                 ),
//                 const SizedBox(height: 6),
//                 Row(
//                   children: [
//                     _coordPill('${widget.latitude.toStringAsFixed(5)}° N'),
//                     const SizedBox(width: 6),
//                     _coordPill('${widget.longitude.toStringAsFixed(5)}° E'),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _coordPill(String text) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
//       decoration: BoxDecoration(
//         color: const Color(0xFF1A6BFF).withOpacity(0.1),
//         borderRadius: BorderRadius.circular(6),
//       ),
//       child: Text(
//         text,
//         style: const TextStyle(
//           color: Color(0xFF1A6BFF),
//           fontSize: 11,
//           fontWeight: FontWeight.w600,
//         ),
//       ),
//     );
//   }

//   // ─── Form Card ────────────────────────────────────────────────────────────

//   Widget _buildFormCard() {
//     return Container(
//       padding: const EdgeInsets.all(20),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(20),
//         boxShadow: [
//           BoxShadow(
//             color: const Color(0xFF1A6BFF).withOpacity(0.06),
//             blurRadius: 24,
//             offset: const Offset(0, 6),
//           ),
//           BoxShadow(
//             color: Colors.black.withOpacity(0.04),
//             blurRadius: 8,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Form(
//         key: _formKey,
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Store Name
//             _buildFieldLabel('Store Name'),
//             const SizedBox(height: 8),
//             _buildTextField(
//               controller: _storeNameController,
//               hint: 'e.g. Toko Maju Bersama',
//               icon: Icons.store_outlined,
//               isFocused: _storeNameFocused,
//               onFocusChange: (v) => setState(() => _storeNameFocused = v),
//               validator: (v) {
//                 if (v == null || v.trim().isEmpty)
//                   return 'Store name is required';
//                 return null;
//               },
//             ),

//             const SizedBox(height: 20),

//             // PIC Name
//             _buildFieldLabel('Person in Charge'),
//             const SizedBox(height: 8),
//             _buildTextField(
//               controller: _picNameController,
//               hint: 'e.g. Budi Santoso',
//               icon: Icons.person_outline_rounded,
//               isFocused: _picNameFocused,
//               onFocusChange: (v) => setState(() => _picNameFocused = v),
//               validator: (v) {
//                 if (v == null || v.trim().isEmpty)
//                   return 'PIC name is required';
//                 return null;
//               },
//             ),

//             const SizedBox(height: 20),

//             // PIC Phone
//             _buildFieldLabel('PIC Phone Number'),
//             const SizedBox(height: 8),
//             _buildTextField(
//               controller: _picPhoneController,
//               hint: 'e.g. 08123456789',
//               icon: Icons.phone_outlined,
//               keyboardType: TextInputType.phone,
//               isFocused: _picPhoneFocused,
//               onFocusChange: (v) => setState(() => _picPhoneFocused = v),
//               inputFormatters: [FilteringTextInputFormatter.digitsOnly],
//               validator: (v) {
//                 if (v == null || v.trim().isEmpty)
//                   return 'Phone number is required';
//                 if (v.length < 9) return 'Enter a valid phone number';
//                 return null;
//               },
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildFieldLabel(String label) {
//     return Text(
//       label,
//       style: const TextStyle(
//         color: Color(0xFF2D3748),
//         fontSize: 13,
//         fontWeight: FontWeight.w600,
//       ),
//     );
//   }

//   Widget _buildTextField({
//     required TextEditingController controller,
//     required String hint,
//     required IconData icon,
//     required bool isFocused,
//     required Function(bool) onFocusChange,
//     TextInputType? keyboardType,
//     List<TextInputFormatter>? inputFormatters,
//     String? Function(String?)? validator,
//   }) {
//     return Focus(
//       onFocusChange: onFocusChange,
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 180),
//         decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(12),
//           border: Border.all(
//             color: isFocused
//                 ? const Color(0xFF1A6BFF)
//                 : const Color(0xFFE2E8F0),
//             width: isFocused ? 1.5 : 1,
//           ),
//           color: isFocused
//               ? const Color(0xFF1A6BFF).withOpacity(0.03)
//               : const Color(0xFFF8F9FA),
//         ),
//         child: TextFormField(
//           controller: controller,
//           keyboardType: keyboardType,
//           inputFormatters: inputFormatters,
//           validator: validator,
//           style: const TextStyle(color: Color(0xFF2D3748), fontSize: 14),
//           decoration: InputDecoration(
//             hintText: hint,
//             hintStyle: const TextStyle(color: Color(0xFFADB5BD), fontSize: 14),
//             prefixIcon: Icon(
//               icon,
//               color: isFocused
//                   ? const Color(0xFF1A6BFF)
//                   : const Color(0xFFADB5BD),
//               size: 18,
//             ),
//             border: InputBorder.none,
//             contentPadding: const EdgeInsets.symmetric(
//               horizontal: 14,
//               vertical: 14,
//             ),
//             errorStyle: const TextStyle(color: Color(0xFFE53E3E), fontSize: 12),
//           ),
//         ),
//       ),
//     );
//   }

//   // ─── Submit Button ────────────────────────────────────────────────────────

//   Widget _buildSubmitButton() {
//     return GestureDetector(
//       onTap: _isSubmitting ? null : _onSubmit,
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 180),
//         height: 52,
//         width: double.infinity,
//         decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(14),
//           color: _isSubmitting
//               ? const Color(0xFF1A6BFF).withOpacity(0.6)
//               : const Color(0xFF1A6BFF),
//           boxShadow: _isSubmitting
//               ? []
//               : [
//                   BoxShadow(
//                     color: const Color(0xFF1A6BFF).withOpacity(0.32),
//                     blurRadius: 16,
//                     offset: const Offset(0, 6),
//                   ),
//                 ],
//         ),
//         child: Center(
//           child: _isSubmitting
//               ? const SizedBox(
//                   width: 22,
//                   height: 22,
//                   child: CircularProgressIndicator(
//                     strokeWidth: 2.5,
//                     valueColor: AlwaysStoppedAnimation(Colors.white),
//                   ),
//                 )
//               : const Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Text(
//                       'Save Store',
//                       style: TextStyle(
//                         color: Colors.white,
//                         fontSize: 15,
//                         fontWeight: FontWeight.w600,
//                         letterSpacing: 0.2,
//                       ),
//                     ),
//                     SizedBox(width: 8),
//                     Icon(Icons.check_rounded, color: Colors.white, size: 18),
//                   ],
//                 ),
//         ),
//       ),
//     );
//   }
// }

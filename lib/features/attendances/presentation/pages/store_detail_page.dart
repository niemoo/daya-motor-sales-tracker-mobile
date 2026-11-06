import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/features/attendances/domain/entities/general_store_lists_entity.dart';
import 'package:mobile/features/attendances/presentation/cubit/general_store_lists/general_store_lists_cubit.dart';
import 'package:mobile/features/attendances/presentation/cubit/general_store_lists/general_store_lists_state.dart';
import 'package:mobile/features/attendances/presentation/pages/camera_page.dart';
import 'package:mobile/injection_container.dart';

class StoreDetailPage extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<GeneralStoreListsCubit>(),
      child: _StoreDetailView(
        latitude: latitude,
        longitude: longitude,
        address: address,
      ),
    );
  }
}

class _StoreDetailView extends StatefulWidget {
  final double latitude;
  final double longitude;
  final String address;

  const _StoreDetailView({
    required this.latitude,
    required this.longitude,
    required this.address,
  });

  @override
  State<_StoreDetailView> createState() => _StoreDetailViewState();
}

class _StoreDetailViewState extends State<_StoreDetailView>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _storeNameController = TextEditingController();
  final _picNameController = TextEditingController();
  final _picPhoneController = TextEditingController();

  bool _storeNameFocused = false;
  bool _picNameFocused = false;
  bool _picPhoneFocused = false;

  // ✅ State untuk suggestion store
  List<GeneralStoreListsDataEntity> _storeSuggestions = [];
  bool _showStoreSuggestions = false;
  GeneralStoreListsDataEntity? _selectedStore; // null = user ketik manual
  Timer? _storeDebounce;

  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _storeNameController.addListener(_onStoreNameChanged);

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
    _storeDebounce?.cancel();
    _storeNameController.removeListener(_onStoreNameChanged);
    _animController.dispose();
    _storeNameController.dispose();
    _picNameController.dispose();
    _picPhoneController.dispose();
    super.dispose();
  }

  // ============================
  // Store Suggestion Logic
  // ============================
  void _onStoreNameChanged() {
    final keyword = _storeNameController.text.trim();

    // Reset selected store kalau user edit manual setelah pilih dari suggestion
    if (_selectedStore != null && keyword != _selectedStore!.name) {
      _selectedStore = null;
    }

    // Minimal 3 huruf
    if (keyword.length < 3) {
      _storeDebounce?.cancel();
      setState(() {
        _storeSuggestions = [];
        _showStoreSuggestions = false;
      });
      return;
    }

    // Debounce 400ms
    _storeDebounce?.cancel();
    _storeDebounce = Timer(const Duration(milliseconds: 400), () {
      if (mounted) {
        context.read<GeneralStoreListsCubit>().getGeneralStoreLists(
          keyword: keyword,
        );
      }
    });
  }

  void _onSelectStore(GeneralStoreListsDataEntity store) {
    _storeNameController.removeListener(_onStoreNameChanged);
    _storeNameController.text = store.name;
    _storeNameController.selection = TextSelection.fromPosition(
      TextPosition(offset: store.name.length),
    );
    _storeNameController.addListener(_onStoreNameChanged);

    setState(() {
      _selectedStore = store;
      _storeSuggestions = [];
      _showStoreSuggestions = false;
    });

    HapticFeedback.selectionClick();
  }

  // ============================
  // Navigate
  // ============================
  void _onNext() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    HapticFeedback.lightImpact();

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CameraPage(
          type: 'checkin',
          latitude: widget.latitude,
          longitude: widget.longitude,
          generalStoreId: _selectedStore?.id,
          storeName: _selectedStore == null
              ? _storeNameController.text.trim()
              : null,
          personInChargeName: _picNameController.text.trim(),
          personInChargePhone: _picPhoneController.text.trim(),
        ),
      ),
    );
  }

  // ============================
  // Build
  // ============================
  @override
  Widget build(BuildContext context) {
    return BlocListener<GeneralStoreListsCubit, GeneralStoreListsState>(
      listener: (context, state) {
        if (state is GeneralStoreListsSuccess) {
          setState(() {
            _storeSuggestions = state.data.data;
            _showStoreSuggestions =
                _storeSuggestions.isNotEmpty &&
                _storeNameController.text.trim().length >= 3;
          });
        } else if (state is GeneralStoreListsFailure) {
          setState(() {
            _storeSuggestions = [];
            _showStoreSuggestions = false;
          });
        }
      },
      child: Scaffold(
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
      ),
    );
  }

  // ============================
  // Header
  // ============================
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

  // ============================
  // Location Summary
  // ============================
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

  // ============================
  // Form Card
  // ============================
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
            _buildStoreNameFieldWithSuggestion(), // ✅ ganti dengan field + suggestion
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

  // ============================
  // Store Name Field + Suggestion
  // ============================
  Widget _buildStoreNameFieldWithSuggestion() {
    return BlocBuilder<GeneralStoreListsCubit, GeneralStoreListsState>(
      builder: (context, state) {
        final isSearching =
            state is GeneralStoreListsLoading &&
            _storeNameController.text.trim().length >= 3;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Field
            Focus(
              onFocusChange: (focused) {
                setState(() => _storeNameFocused = focused);
                if (!focused) {
                  Future.delayed(const Duration(milliseconds: 150), () {
                    if (mounted) setState(() => _showStoreSuggestions = false);
                  });
                }
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _selectedStore != null
                        ? const Color(
                            0xFF38A169,
                          ) // ✅ hijau kalau dari suggestion
                        : _storeNameFocused
                        ? const Color(0xFF1A6BFF)
                        : const Color(0xFFE2E8F0),
                    width: (_storeNameFocused || _selectedStore != null)
                        ? 1.5
                        : 1,
                  ),
                  color: _selectedStore != null
                      ? const Color(0xFF38A169).withOpacity(0.03)
                      : _storeNameFocused
                      ? const Color(0xFF1A6BFF).withOpacity(0.03)
                      : const Color(0xFFF8F9FA),
                ),
                child: TextFormField(
                  controller: _storeNameController,
                  style: const TextStyle(
                    color: Color(0xFF2D3748),
                    fontSize: 14,
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Nama toko is required'
                      : null,
                  decoration: InputDecoration(
                    hintText: 'Cari atau ketik nama toko...',
                    hintStyle: const TextStyle(
                      color: Color(0xFFADB5BD),
                      fontSize: 14,
                    ),
                    prefixIcon: Icon(
                      _selectedStore != null
                          ? Icons.check_circle_outline_rounded
                          : Icons.store_outlined,
                      color: _selectedStore != null
                          ? const Color(0xFF38A169)
                          : _storeNameFocused
                          ? const Color(0xFF1A6BFF)
                          : const Color(0xFFADB5BD),
                      size: 18,
                    ),
                    suffixIcon: isSearching
                        ? const Padding(
                            padding: EdgeInsets.all(12),
                            child: SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 1.5,
                                color: Color(0xFF1A6BFF),
                              ),
                            ),
                          )
                        : _selectedStore != null
                        ? GestureDetector(
                            onTap: () {
                              // ✅ clear selection
                              setState(() {
                                _selectedStore = null;
                                _storeNameController.clear();
                                _storeSuggestions = [];
                                _showStoreSuggestions = false;
                              });
                            },
                            child: const Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: Color(0xFFADB5BD),
                            ),
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),
                    errorStyle: const TextStyle(
                      color: Color(0xFFE53E3E),
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ),

            // Badge "dari database" kalau terpilih dari suggestion
            if (_selectedStore != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF38A169).withOpacity(0.08),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: const Color(0xFF38A169).withOpacity(0.2),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.verified_outlined,
                            size: 11,
                            color: Color(0xFF38A169),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'ID: ${_selectedStore!.id} · Terdaftar di sistem',
                            style: const TextStyle(
                              color: Color(0xFF38A169),
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

            // Suggestion list
            if (_showStoreSuggestions && _storeSuggestions.isNotEmpty)
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.25,
                ),
                child: Container(
                  margin: const EdgeInsets.only(top: 6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFEDF2F7)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 16,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: ListView.separated(
                      shrinkWrap: true,
                      physics: const ClampingScrollPhysics(),
                      itemCount: _storeSuggestions.length,
                      separatorBuilder: (_, __) => const Divider(
                        height: 1,
                        color: Color(0xFFF0F0F0),
                        indent: 16,
                        endIndent: 16,
                      ),
                      itemBuilder: (context, index) {
                        final store = _storeSuggestions[index];
                        return _buildStoreSuggestionItem(store);
                      },
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildStoreSuggestionItem(GeneralStoreListsDataEntity store) {
    return GestureDetector(
      onTap: () => _onSelectStore(store),
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: const Color(0xFF1A6BFF).withOpacity(0.08),
              ),
              child: const Icon(
                Icons.store_outlined,
                size: 15,
                color: Color(0xFF1A6BFF),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    store.name,
                    style: const TextStyle(
                      color: Color(0xFF2D3748),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    'ID: ${store.id}',
                    style: const TextStyle(
                      color: Color(0xFFADB5BD),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.north_west_rounded,
              size: 13,
              color: Color(0xFFCBD5E0),
            ),
          ],
        ),
      ),
    );
  }

  // ============================
  // Field Label
  // ============================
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

  // ============================
  // Generic Text Field
  // ============================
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

  // ============================
  // Next Button
  // ============================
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

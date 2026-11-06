import 'dart:async';
import 'dart:io';
import 'package:excel/excel.dart' as excel;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/core/widgets/app_modal.dart';
import 'package:mobile/features/attendances/domain/entities/add_attendance_items_request_entity.dart';
import 'package:mobile/features/attendances/domain/entities/part_lists_entity.dart';
import 'package:mobile/features/attendances/presentation/cubit/add_attendance_items/add_attendance_items_cubit.dart';
import 'package:mobile/features/attendances/presentation/cubit/add_attendance_items/add_attendance_items_state.dart';
import 'package:mobile/features/attendances/presentation/cubit/part_lists/part_lists_cubit.dart';
import 'package:mobile/features/attendances/presentation/cubit/part_lists/part_lists_state.dart';
import 'package:mobile/features/attendances/presentation/pages/camera_page.dart';
import 'package:mobile/injection_container.dart';

class PartInputPage extends StatelessWidget {
  final int attendanceId;
  final double latitude;
  final double longitude;

  const PartInputPage({
    super.key,
    required this.attendanceId,
    required this.latitude,
    required this.longitude,
  });

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<AddAttendanceItemsCubit>()),
        BlocProvider(create: (_) => sl<PartListsCubit>()),
      ],
      child: _PartInputView(
        attendanceId: attendanceId,
        latitude: latitude,
        longitude: longitude,
      ),
    );
  }
}

class _PartInputView extends StatefulWidget {
  final int attendanceId;
  final double latitude;
  final double longitude;

  const _PartInputView({
    required this.attendanceId,
    required this.latitude,
    required this.longitude,
  });

  @override
  State<_PartInputView> createState() => _PartInputViewState();
}

class _PartInputViewState extends State<_PartInputView>
    with SingleTickerProviderStateMixin {
  final List<_PartItem> _parts = [];
  bool _isParsingExcel = false;

  String? _selectedPaymentMethod;

  static const List<String> _paymentMethods = [
    'Cash',
    'Transfer',
    'Term of Payment',
  ];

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
    super.dispose();
  }

  // ============================
  // Actions
  // ============================
  void _addPart(_PartItem item) => setState(() => _parts.add(item));
  void _editPart(int index, _PartItem item) =>
      setState(() => _parts[index] = item);
  void _deletePart(int index) {
    HapticFeedback.mediumImpact();
    setState(() => _parts.removeAt(index));
  }

  Future<void> _pickExcel() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['xlsx', 'xls'],
    );
    if (result == null || result.files.single.path == null) return;

    setState(() => _isParsingExcel = true);
    try {
      final file = File(result.files.single.path!);
      final bytes = await file.readAsBytes();
      final excelFile = excel.Excel.decodeBytes(bytes);

      final sheet = excelFile.tables[excelFile.tables.keys.first];
      if (sheet == null) return;

      final parsed = <_PartItem>[];
      for (int i = 1; i < sheet.rows.length; i++) {
        final row = sheet.rows[i];
        if (row.isEmpty) continue;

        final noPart = row.length > 1 ? (row[1]?.value?.toString() ?? '') : '';
        final qtyRaw = row.length > 2
            ? (row[2]?.value?.toString() ?? '0')
            : '0';
        final notes = row.length > 3 ? (row[3]?.value?.toString() ?? '') : '';

        if (noPart.isEmpty) continue;
        final qty = int.tryParse(qtyRaw) ?? 0;
        if (qty <= 0) continue;

        parsed.add(_PartItem(noPart: noPart, quantity: qty, notes: notes));
      }

      if (parsed.isEmpty) {
        if (mounted) _showWarningSnackbar('Tidak ada data valid di file Excel');
        return;
      }

      setState(() => _parts.addAll(parsed));
      if (mounted)
        _showSuccessSnackbar('${parsed.length} part berhasil diimport');
    } catch (e) {
      if (mounted) _showErrorSnackbar('Gagal membaca file Excel');
    } finally {
      if (mounted) setState(() => _isParsingExcel = false);
    }
  }

  Future<void> _onSubmit() async {
    if (_parts.isEmpty) {
      _goToCamera();
      return;
    }

    // Validasi payment method wajib dipilih kalau ada part
    if (_selectedPaymentMethod == null) {
      _showWarningSnackbar('Pilih metode pembayaran terlebih dahulu');
      return;
    }

    final items = _parts
        .map(
          (p) => AddAttendanceItemsRequestEntity(
            kodePart: p.noPart,
            quantity: p.quantity,
            notes: p.notes.isEmpty ? null : p.notes,
          ),
        )
        .toList();

    context.read<AddAttendanceItemsCubit>().addAttendanceItems(
      attendanceId: widget.attendanceId,
      items: items,
    );
  }

  // Future<void> _onSubmit() async {
  //   if (_parts.isEmpty) {
  //     _goToCamera();
  //     return;
  //   }

  //   // Convert ke entity request
  //   final items = _parts
  //       .map(
  //         (p) => AddAttendanceItemsRequestEntity(
  //           kodePart: p.noPart,
  //           quantity: p.quantity,
  //           notes: p.notes.isEmpty ? null : p.notes,
  //         ),
  //       )
  //       .toList();

  //   context.read<AddAttendanceItemsCubit>().addAttendanceItems(
  //     attendanceId: widget.attendanceId,
  //     items: items,
  //   );
  // }

  void _goToCamera({String? paymentMethod}) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CameraPage(
          type: 'checkout',
          latitude: widget.latitude,
          longitude: widget.longitude,
          paymentMethod: paymentMethod,
        ),
      ),
    );
  }

  void _showAddPartSheet() {
    final partListsCubit = context.read<PartListsCubit>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _PartFormSheet(
        partListsCubit: partListsCubit,
        onSave: (item) {
          _addPart(item);
          Navigator.of(context).pop();
        },
      ),
    );
  }

  void _showEditPartSheet(int index) {
    final partListsCubit = context.read<PartListsCubit>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _PartFormSheet(
        partListsCubit: partListsCubit,
        existing: _parts[index],
        onSave: (item) {
          _editPart(index, item);
          Navigator.of(context).pop();
        },
      ),
    );
  }

  void _showSuccessSnackbar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(
              Icons.check_circle_outline_rounded,
              color: Colors.white,
              size: 16,
            ),
            const SizedBox(width: 8),
            Text(msg, style: const TextStyle(fontSize: 13)),
          ],
        ),
        backgroundColor: const Color(0xFF38A169),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showErrorSnackbar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: Colors.white,
              size: 16,
            ),
            const SizedBox(width: 8),
            Text(msg, style: const TextStyle(fontSize: 13)),
          ],
        ),
        backgroundColor: const Color(0xFFE53E3E),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showWarningSnackbar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(
              Icons.warning_amber_rounded,
              color: Colors.white,
              size: 16,
            ),
            const SizedBox(width: 8),
            Text(msg, style: const TextStyle(fontSize: 13)),
          ],
        ),
        backgroundColor: const Color(0xFFD69E2E),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // ============================
  // Build
  // ============================
  @override
  Widget build(BuildContext context) {
    return BlocListener<AddAttendanceItemsCubit, AddAttendanceItemsState>(
      listener: (context, state) {
        if (state is AddAttendanceItemsSuccess) {
          _goToCamera(paymentMethod: _selectedPaymentMethod);
        } else if (state is AddAttendanceItemsFailure) {
          AppModal.show(
            context,
            type: ModalType.error,
            title: 'Gagal Menyimpan Part',
            message: state.message,
            confirmLabel: 'Coba Lagi',
          );
        }
      },
      child: BlocBuilder<AddAttendanceItemsCubit, AddAttendanceItemsState>(
        builder: (context, state) {
          final isSubmitting = state is AddAttendanceItemsLoading;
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
                      child: CustomScrollView(
                        slivers: [
                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                            sliver: SliverList(
                              delegate: SliverChildListDelegate([
                                _buildInfoBanner(),
                                const SizedBox(height: 16),
                                _buildActionRow(),
                                const SizedBox(height: 20),
                                if (_parts.isNotEmpty) ...[
                                  _buildSectionLabel(
                                    'Daftar Part (${_parts.length})',
                                  ),
                                  const SizedBox(height: 12),
                                ],
                              ]),
                            ),
                          ),
                          if (_parts.isNotEmpty)
                            SliverPadding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              sliver: SliverList(
                                delegate: SliverChildBuilderDelegate(
                                  (context, index) => Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: _buildPartCard(index),
                                  ),
                                  childCount: _parts.length,
                                ),
                              ),
                            ),
                          if (_parts.isEmpty)
                            SliverPadding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              sliver: SliverToBoxAdapter(
                                child: _buildEmptyState(),
                              ),
                            ),
                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                            sliver: SliverList(
                              delegate: SliverChildListDelegate([
                                if (_parts.isNotEmpty) ...[
                                  _buildPaymentMethodDropdown(),
                                  const SizedBox(height: 20),
                                ],
                                _buildSubmitButton(isSubmitting),
                                if (_parts.isNotEmpty) ...[
                                  const SizedBox(height: 12),
                                  _buildSkipButton(isSubmitting),
                                ],
                              ]),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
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
                        'Input Part',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.4,
                        ),
                      ),
                      Text(
                        'Step 2 of 3 • Daftar kebutuhan part',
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

  Widget _buildInfoBanner() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1A6BFF).withOpacity(0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF1A6BFF).withOpacity(0.18)),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(9),
              color: const Color(0xFF1A6BFF).withOpacity(0.12),
            ),
            child: const Icon(
              Icons.info_outline_rounded,
              color: Color(0xFF1A6BFF),
              size: 17,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Input part yang dibutuhkan dari toko ini. Kamu bisa skip jika tidak ada kebutuhan part.',
              style: TextStyle(
                color: Color(0xFF2D3748),
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionRow() {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: _showAddPartSheet,
            child: Container(
              height: 46,
              decoration: BoxDecoration(
                color: const Color(0xFF1A6BFF),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF1A6BFF).withOpacity(0.28),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_rounded, color: Colors.white, size: 18),
                  SizedBox(width: 6),
                  Text(
                    'Tambah Manual',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: GestureDetector(
            onTap: _isParsingExcel ? null : _pickExcel,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              height: 46,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFEDF2F7)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: _isParsingExcel
                  ? const Center(
                      child: SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Color(0xFF1A6BFF),
                        ),
                      ),
                    )
                  : const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.upload_file_rounded,
                          color: Color(0xFF38A169),
                          size: 18,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Upload Excel',
                          style: TextStyle(
                            color: Color(0xFF2D3748),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        color: Color(0xFF2D3748),
        fontSize: 15,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 40),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEDF2F7)),
      ),
      child: const Center(
        child: Column(
          children: [
            Icon(
              Icons.inventory_2_outlined,
              color: Color(0xFFCBD5E0),
              size: 40,
            ),
            SizedBox(height: 10),
            Text(
              'Belum ada part ditambahkan',
              style: TextStyle(color: Color(0xFFADB5BD), fontSize: 13),
            ),
            SizedBox(height: 4),
            Text(
              'Tambah manual atau upload Excel',
              style: TextStyle(color: Color(0xFFCBD5E0), fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPartCard(int index) {
    final item = _parts[index];
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFEDF2F7)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: const Color(0xFF1A6BFF).withOpacity(0.08),
            ),
            child: Center(
              child: Text(
                '${index + 1}',
                style: const TextStyle(
                  color: Color(0xFF1A6BFF),
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.noPart,
                  style: const TextStyle(
                    color: Color(0xFF2D3748),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    _buildChip(
                      icon: Icons.layers_outlined,
                      label: 'Qty: ${item.quantity}',
                    ),
                    if (item.notes.isNotEmpty) ...[
                      const SizedBox(width: 6),
                      Expanded(
                        child: _buildChip(
                          icon: Icons.notes_rounded,
                          label: item.notes,
                          ellipsis: true,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onTap: () => _showEditPartSheet(index),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: const Color(0xFFF5F6FA),
                  ),
                  child: const Icon(
                    Icons.edit_outlined,
                    size: 15,
                    color: Color(0xFF718096),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: () => _deletePart(index),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: const Color(0xFFFFF5F5),
                  ),
                  child: const Icon(
                    Icons.delete_outline_rounded,
                    size: 15,
                    color: Color(0xFFE53E3E),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChip({
    required IconData icon,
    required String label,
    bool ellipsis = false,
  }) {
    final text = Text(
      label,
      style: const TextStyle(color: Color(0xFF718096), fontSize: 11),
      overflow: ellipsis ? TextOverflow.ellipsis : null,
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFFF7FAFC),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFEDF2F7)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: const Color(0xFFADB5BD)),
          const SizedBox(width: 4),
          ellipsis ? Flexible(child: text) : text,
        ],
      ),
    );
  }

  Widget _buildSubmitButton(bool isSubmitting) {
    final hasData = _parts.isNotEmpty;
    return GestureDetector(
      onTap: isSubmitting ? null : _onSubmit,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 52,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: isSubmitting
              ? const Color(0xFF1A6BFF).withOpacity(0.6)
              : const Color(0xFF1A6BFF),
          boxShadow: isSubmitting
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
          child: isSubmitting
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    valueColor: AlwaysStoppedAnimation(Colors.white),
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      hasData ? 'Submit & Ambil Foto' : 'Lanjut Ambil Foto',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.2,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.camera_alt_outlined,
                      color: Colors.white,
                      size: 18,
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildSkipButton(bool isSubmitting) {
    return GestureDetector(
      onTap: isSubmitting ? null : _goToCamera,
      child: Container(
        height: 46,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: Colors.white,
          border: Border.all(color: const Color(0xFFEDF2F7)),
        ),
        child: const Center(
          child: Text(
            'Skip — Langsung Checkout',
            style: TextStyle(
              color: Color(0xFF718096),
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentMethodDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionLabel('Metode Pembayaran'),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _selectedPaymentMethod != null
                  ? const Color(0xFF1A6BFF).withOpacity(0.4)
                  : const Color(0xFFEDF2F7),
              width: _selectedPaymentMethod != null ? 1.5 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedPaymentMethod,
              hint: Row(
                children: [
                  Icon(
                    Icons.payment_rounded,
                    size: 18,
                    color: const Color(0xFFADB5BD),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'Pilih metode pembayaran',
                    style: TextStyle(color: Color(0xFFADB5BD), fontSize: 14),
                  ),
                ],
              ),
              isExpanded: true,
              icon: const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: Color(0xFFADB5BD),
              ),
              borderRadius: BorderRadius.circular(14),
              items: _paymentMethods.map((method) {
                return DropdownMenuItem<String>(
                  value: method,
                  child: Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: const Color(0xFF1A6BFF).withOpacity(0.08),
                        ),
                        child: Icon(
                          _paymentIcon(method),
                          size: 15,
                          color: const Color(0xFF1A6BFF),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        method,
                        style: const TextStyle(
                          color: Color(0xFF2D3748),
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (value) {
                HapticFeedback.selectionClick();
                setState(() => _selectedPaymentMethod = value);
              },
              selectedItemBuilder: (context) {
                return _paymentMethods.map((method) {
                  return Row(
                    children: [
                      Icon(
                        _paymentIcon(method),
                        size: 18,
                        color: const Color(0xFF1A6BFF),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        method,
                        style: const TextStyle(
                          color: Color(0xFF2D3748),
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  );
                }).toList();
              },
            ),
          ),
        ),
      ],
    );
  }

  IconData _paymentIcon(String method) {
    switch (method) {
      case 'Cash':
        return Icons.payments_outlined;
      case 'Transfer':
        return Icons.account_balance_outlined;
      case 'Term of Payment':
        return Icons.calendar_today_outlined;
      default:
        return Icons.payment_rounded;
    }
  }
}

// ============================
// Internal model — tidak perlu entity di presentation layer
// ============================
class _PartItem {
  final String noPart;
  final int quantity;
  final String notes;

  _PartItem({
    required this.noPart,
    required this.quantity,
    required this.notes,
  });

  _PartItem copyWith({String? noPart, int? quantity, String? notes}) {
    return _PartItem(
      noPart: noPart ?? this.noPart,
      quantity: quantity ?? this.quantity,
      notes: notes ?? this.notes,
    );
  }
}

// ============================
// Part Form Bottom Sheet
// ============================
class _PartFormSheet extends StatefulWidget {
  final _PartItem? existing;
  final void Function(_PartItem) onSave;
  final PartListsCubit partListsCubit;

  const _PartFormSheet({
    this.existing,
    required this.onSave,
    required this.partListsCubit,
  });

  @override
  State<_PartFormSheet> createState() => _PartFormSheetState();
}

class _PartFormSheetState extends State<_PartFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _noPartController;
  late TextEditingController _qtyController;
  late TextEditingController _notesController;

  bool _noPartFocused = false;
  bool _qtyFocused = false;
  bool _notesFocused = false;

  List<PartListsDataEntity> _suggestions = [];
  bool _showSuggestions = false;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _noPartController = TextEditingController(
      text: widget.existing?.noPart ?? '',
    );
    _qtyController = TextEditingController(
      text: widget.existing != null ? '${widget.existing!.quantity}' : '',
    );
    _notesController = TextEditingController(
      text: widget.existing?.notes ?? '',
    );

    // Listen perubahan text untuk trigger search part
    _noPartController.addListener(_onNoPartChanged);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _noPartController.removeListener(_onNoPartChanged);
    _noPartController.dispose();
    _qtyController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _onNoPartChanged() {
    final keyword = _noPartController.text.trim();

    // Minimal 2 huruf
    if (keyword.length < 2) {
      _debounce?.cancel();
      setState(() {
        _suggestions = [];
        _showSuggestions = false;
      });
      return;
    }

    // Debounce 400ms
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      widget.partListsCubit.getPartLists(keyword: keyword);
    });
  }

  void _onSelectSuggestion(PartListsDataEntity part) {
    // Set text tanpa trigger listener berulang
    _noPartController.removeListener(_onNoPartChanged);
    _noPartController.text = part.kodePart;
    _noPartController.selection = TextSelection.fromPosition(
      TextPosition(offset: part.kodePart.length),
    );
    _noPartController.addListener(_onNoPartChanged);

    setState(() {
      _suggestions = [];
      _showSuggestions = false;
    });
  }

  void _onSave() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    widget.onSave(
      _PartItem(
        noPart: _noPartController.text.trim(),
        quantity: int.parse(_qtyController.text.trim()),
        notes: _notesController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    return BlocProvider.value(
      value: widget.partListsCubit,
      child: BlocListener<PartListsCubit, PartListsState>(
        listener: (context, state) {
          if (state is PartListsSuccess) {
            setState(() {
              _suggestions = state.data.data;
              _showSuggestions =
                  _suggestions.isNotEmpty &&
                  _noPartController.text.trim().length >= 2;
            });
          } else if (state is PartListsFailure) {
            setState(() {
              _suggestions = [];
              _showSuggestions = false;
            });
          }
        },
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Handle
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE2E8F0),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  isEdit ? 'Edit Part' : 'Tambah Part',
                  style: const TextStyle(
                    color: Color(0xFF2D3748),
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 20),
                Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFieldLabel('Nomor Part'),
                      const SizedBox(height: 8),

                      // ✅ Nomor Part field + suggestion overlay
                      _buildNoPartFieldWithSuggestion(),

                      const SizedBox(height: 16),
                      _buildFieldLabel('Quantity'),
                      const SizedBox(height: 8),
                      _buildTextField(
                        controller: _qtyController,
                        hint: 'e.g. 5',
                        icon: Icons.layers_outlined,
                        isFocused: _qtyFocused,
                        onFocusChange: (v) => setState(() => _qtyFocused = v),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: (v) {
                          if (v == null || v.trim().isEmpty)
                            return 'Quantity wajib diisi';
                          final qty = int.tryParse(v);
                          if (qty == null || qty <= 0)
                            return 'Quantity harus lebih dari 0';
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      _buildFieldLabel('Catatan (opsional)'),
                      const SizedBox(height: 8),
                      _buildTextField(
                        controller: _notesController,
                        hint: 'e.g. Urgent, stok menipis',
                        icon: Icons.notes_rounded,
                        isFocused: _notesFocused,
                        onFocusChange: (v) => setState(() => _notesFocused = v),
                        maxLines: 2,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                GestureDetector(
                  onTap: _onSave,
                  child: Container(
                    height: 50,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(13),
                      color: const Color(0xFF1A6BFF),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF1A6BFF).withOpacity(0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        isEdit ? 'Simpan Perubahan' : 'Tambah Part',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: MediaQuery.of(context).padding.bottom + 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ============================
  // No Part Field + Suggestion
  // ============================
  Widget _buildNoPartFieldWithSuggestion() {
    return BlocBuilder<PartListsCubit, PartListsState>(
      builder: (context, state) {
        final isSearching =
            state is PartListsLoading &&
            _noPartController.text.trim().length >= 2;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Field
            Focus(
              onFocusChange: (focused) {
                setState(() => _noPartFocused = focused);
                if (!focused) {
                  // Delay dismiss suggestion sedikit biar tap suggestion sempat terpanggil
                  Future.delayed(const Duration(milliseconds: 150), () {
                    if (mounted) setState(() => _showSuggestions = false);
                  });
                }
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _noPartFocused
                        ? const Color(0xFF1A6BFF)
                        : const Color(0xFFE2E8F0),
                    width: _noPartFocused ? 1.5 : 1,
                  ),
                  color: _noPartFocused
                      ? const Color(0xFF1A6BFF).withOpacity(0.03)
                      : const Color(0xFFF8F9FA),
                ),
                child: TextFormField(
                  controller: _noPartController,
                  style: const TextStyle(
                    color: Color(0xFF2D3748),
                    fontSize: 14,
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Nomor part wajib diisi'
                      : null,
                  decoration: InputDecoration(
                    hintText: 'Ketik kode atau nama part...',
                    hintStyle: const TextStyle(
                      color: Color(0xFFADB5BD),
                      fontSize: 14,
                    ),
                    prefixIcon: Icon(
                      Icons.qr_code_rounded,
                      color: _noPartFocused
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

            // Suggestion list
            if (_showSuggestions && _suggestions.isNotEmpty)
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight:
                      MediaQuery.of(context).size.height *
                      0.25, // maks 25% tinggi layar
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
                      physics:
                          const ClampingScrollPhysics(), // ← ganti dari NeverScrollable
                      itemCount: _suggestions.length,
                      separatorBuilder: (_, __) => const Divider(
                        height: 1,
                        color: Color(0xFFF0F0F0),
                        indent: 16,
                        endIndent: 16,
                      ),
                      itemBuilder: (context, index) {
                        final part = _suggestions[index];
                        return _buildSuggestionItem(part);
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

  Widget _buildSuggestionItem(PartListsDataEntity part) {
    return GestureDetector(
      onTap: () => _onSelectSuggestion(part),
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
                Icons.inventory_2_outlined,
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
                    part.kodePart,
                    style: const TextStyle(
                      color: Color(0xFF2D3748),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    part.deskripsiPart,
                    style: const TextStyle(
                      color: Color(0xFF718096),
                      fontSize: 11,
                    ),
                    overflow: TextOverflow.ellipsis,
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
    int maxLines = 1,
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
          maxLines: maxLines,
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
}

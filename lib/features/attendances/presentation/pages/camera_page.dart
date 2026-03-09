import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/features/attendances/presentation/cubit/checkin_cubit.dart';
import 'package:mobile/features/attendances/presentation/cubit/checkin_state.dart';
import 'package:mobile/injection_container.dart';

class CameraPage extends StatelessWidget {
  final double latitude;
  final double longitude;
  final String storeName;
  final String personInChargeName;
  final String personInChargePhone;

  const CameraPage({
    super.key,
    required this.latitude,
    required this.longitude,
    required this.storeName,
    required this.personInChargeName,
    required this.personInChargePhone,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<CheckinCubit>(),
      child: _CameraView(
        latitude: latitude,
        longitude: longitude,
        storeName: storeName,
        personInChargeName: personInChargeName,
        personInChargePhone: personInChargePhone,
      ),
    );
  }
}

class _CameraView extends StatefulWidget {
  final double latitude;
  final double longitude;
  final String storeName;
  final String personInChargeName;
  final String personInChargePhone;

  const _CameraView({
    required this.latitude,
    required this.longitude,
    required this.storeName,
    required this.personInChargeName,
    required this.personInChargePhone,
  });

  @override
  State<_CameraView> createState() => _CameraViewState();
}

class _CameraViewState extends State<_CameraView>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  // ── Single controller, guarded by a mutex-like flag ──────────────────────
  CameraController? _controller;
  bool _isCameraReady = false;
  bool _isBusy = false; // true while init/flip/capture in progress
  String? _cameraError;

  List<CameraDescription> _cameras = [];
  int _cameraIndex = 1; // 1 = front, 0 = back

  File? _capturedImage;

  late AnimationController _flashAnim;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _flashAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
    );
    _initCamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _flashAnim.dispose();
    // Dispose synchronously — Flutter guarantees dispose() is called on the
    // main thread after the widget is permanently removed.
    _controller?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    if (_controller == null) return;
    if (state == AppLifecycleState.inactive) {
      await _disposeController();
    } else if (state == AppLifecycleState.resumed) {
      await _initCamera();
    }
  }

  // ── Core helpers ──────────────────────────────────────────────────────────

  Future<void> _disposeController() async {
    final c = _controller;
    _controller = null;
    if (mounted) setState(() => _isCameraReady = false);
    try {
      await c?.dispose();
    } catch (_) {}
  }

  Future<void> _initCamera() async {
    if (_isBusy) return;
    _isBusy = true;

    try {
      _cameras = await availableCameras();
    } catch (e) {
      _isBusy = false;
      if (mounted) setState(() => _cameraError = 'Cannot list cameras: $e');
      return;
    }

    if (_cameras.isEmpty) {
      _isBusy = false;
      if (mounted)
        setState(() => _cameraError = 'No camera found on this device.');
      return;
    }

    // Prefer front camera
    _cameraIndex = _cameras.length > 1 ? 1 : 0;
    await _startCamera(_cameraIndex);
    _isBusy = false;
  }

  Future<void> _startCamera(int index) async {
    // Step 1: destroy existing session first
    await _disposeController();
    if (!mounted) return;

    // Step 2: build new controller
    final cam = _cameras[index];
    final controller = CameraController(
      cam,
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );

    // Step 3: initialise — this opens the hardware camera
    try {
      await controller.initialize();
    } catch (e) {
      try {
        await controller.dispose();
      } catch (_) {}
      if (mounted) setState(() => _cameraError = 'Camera init failed: $e');
      return;
    }

    if (!mounted) {
      try {
        await controller.dispose();
      } catch (_) {}
      return;
    }

    setState(() {
      _controller = controller;
      _isCameraReady = true;
      _cameraError = null;
    });
  }

  Future<void> _flipCamera() async {
    if (_cameras.length < 2 || _isBusy || !_isCameraReady) return;
    _isBusy = true;
    setState(() => _isCameraReady = false);
    HapticFeedback.selectionClick();

    _cameraIndex = _cameraIndex == 0 ? 1 : 0;
    await _startCamera(_cameraIndex);
    _isBusy = false;
  }

  Future<void> _takePicture() async {
    if (_controller == null || !_controller!.value.isInitialized || _isBusy)
      return;

    _isBusy = true;
    HapticFeedback.mediumImpact();
    setState(() {});

    _flashAnim.forward().then((_) => _flashAnim.reverse());

    try {
      final xFile = await _controller!.takePicture();
      if (!mounted) {
        _isBusy = false;
        return;
      }
      setState(() => _capturedImage = File(xFile.path));
    } catch (e) {
      debugPrint('[Camera] takePicture failed: $e');
    } finally {
      _isBusy = false;
      if (mounted) setState(() {});
    }
  }

  void _retake() => setState(() => _capturedImage = null);

  void _onSubmitCheckin() {
    if (_capturedImage == null) return;
    HapticFeedback.lightImpact();
    final now = DateTime.now();
    context.read<CheckinCubit>().checkin(
      checkinLatitude: widget.latitude.toString(),
      checkinLongitude: widget.longitude.toString(),
      checkinTime:
          '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}',
      checkinPhoto: _capturedImage!,
      storeName: widget.storeName,
      personInChargeName: widget.personInChargeName,
      personInChargePhone: widget.personInChargePhone,
    );
  }

  // ─────────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return BlocListener<CheckinCubit, CheckinState>(
      listener: (context, state) {
        if (state is CheckinSuccess) {
          _showSuccessModal(context, state.message.checkinTime);
        } else if (state is CheckinFailure) {
          _showErrorModal(context, state.message);
        }
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            _capturedImage != null
                ? _buildPreviewScreen()
                : _buildCameraScreen(),
            // Flash overlay
            AnimatedBuilder(
              animation: _flashAnim,
              builder: (_, __) => IgnorePointer(
                child: Opacity(
                  opacity: _flashAnim.value * 0.6,
                  child: Container(color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Camera Screen ────────────────────────────────────────────────────────

  Widget _buildCameraScreen() {
    return Column(
      children: [
        _buildHeader(
          title: 'Take Selfie',
          subtitle: 'Step 3 of 3 • Photo attendance',
        ),
        Expanded(child: _buildCameraBody()),
      ],
    );
  }

  Widget _buildCameraBody() {
    if (_cameraError != null) return _buildCameraError();
    if (!_isCameraReady || _controller == null) return _buildCameraLoading();

    return Stack(
      fit: StackFit.expand,
      children: [
        CameraPreview(_controller!),
        CustomPaint(painter: _FaceGuidePainter()),
        Positioned(
          top: 24,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.45),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'Position your face in the oval',
                style: TextStyle(color: Colors.white, fontSize: 13),
              ),
            ),
          ),
        ),
        Positioned(bottom: 0, left: 0, right: 0, child: _buildControls()),
      ],
    );
  }

  Widget _buildCameraLoading() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              valueColor: AlwaysStoppedAnimation(Colors.white),
            ),
          ),
          SizedBox(height: 16),
          Text(
            'Initializing camera...',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildCameraError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.1),
              ),
              child: const Icon(
                Icons.no_photography_outlined,
                color: Colors.white70,
                size: 28,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Camera Unavailable',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _cameraError!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white54,
                fontSize: 13,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),
            GestureDetector(
              onTap: () {
                setState(() => _cameraError = null);
                _initCamera();
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A6BFF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Retry',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControls() {
    return Container(
      padding: const EdgeInsets.fromLTRB(32, 24, 32, 48),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [Colors.black.withOpacity(0.75), Colors.transparent],
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const SizedBox(width: 52),

          // Shutter
          GestureDetector(
            onTap: _isBusy ? null : _takePicture,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 100),
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _isBusy ? Colors.white60 : Colors.white,
                border: Border.all(color: const Color(0xFF1A6BFF), width: 3),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF1A6BFF).withOpacity(0.4),
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: _isBusy
                  ? const Center(
                      child: SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          valueColor: AlwaysStoppedAnimation(Color(0xFF1A6BFF)),
                        ),
                      ),
                    )
                  : const Icon(
                      Icons.camera_alt_rounded,
                      color: Color(0xFF1A6BFF),
                      size: 30,
                    ),
            ),
          ),

          // Flip
          GestureDetector(
            onTap: (_isBusy || _cameras.length < 2) ? null : _flipCamera,
            child: AnimatedOpacity(
              opacity: (_isBusy || _cameras.length < 2) ? 0.35 : 1.0,
              duration: const Duration(milliseconds: 200),
              child: Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.18),
                ),
                child: const Icon(
                  Icons.flip_camera_ios_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Preview Screen ───────────────────────────────────────────────────────

  Widget _buildPreviewScreen() {
    return Column(
      children: [
        _buildHeader(title: 'Review Photo', subtitle: 'Confirm your selfie'),
        Expanded(
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.file(_capturedImage!, fit: BoxFit.cover),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  height: 220,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        Colors.black.withOpacity(0.85),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: _buildPreviewActions(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPreviewActions() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 36),
      child: BlocBuilder<CheckinCubit, CheckinState>(
        builder: (context, state) {
          final isLoading = state is CheckinLoading;
          return Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white.withOpacity(0.2)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      color: Colors.white70,
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Make sure your face is clearly visible before submitting.',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 12,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  // Retake
                  Expanded(
                    child: GestureDetector(
                      onTap: isLoading ? null : _retake,
                      child: Container(
                        height: 50,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          color: Colors.white.withOpacity(0.15),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.3),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.replay_rounded,
                              color: Colors.white.withOpacity(0.9),
                              size: 18,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Retake',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.9),
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Submit
                  Expanded(
                    flex: 2,
                    child: GestureDetector(
                      onTap: isLoading ? null : _onSubmitCheckin,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        height: 50,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          color: isLoading
                              ? const Color(0xFF1A6BFF).withOpacity(0.6)
                              : const Color(0xFF1A6BFF),
                          boxShadow: isLoading
                              ? []
                              : [
                                  BoxShadow(
                                    color: const Color(
                                      0xFF1A6BFF,
                                    ).withOpacity(0.4),
                                    blurRadius: 14,
                                    offset: const Offset(0, 5),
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
                                    valueColor: AlwaysStoppedAnimation(
                                      Colors.white,
                                    ),
                                  ),
                                )
                              : const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      'Submit Check-In',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14,
                                      ),
                                    ),
                                    SizedBox(width: 6),
                                    Icon(
                                      Icons.check_rounded,
                                      color: Colors.white,
                                      size: 17,
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  // ─── Shared Header ────────────────────────────────────────────────────────

  Widget _buildHeader({required String title, required String subtitle}) {
    return Container(
      color: Colors.black,
      child: Container(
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
                        Text(
                          title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.4,
                          ),
                        ),
                        Text(
                          subtitle,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.65),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Row(
                      children: List.generate(
                        3,
                        (i) => Container(
                          margin: const EdgeInsets.only(left: 5),
                          width: i == 2 ? 18 : 7,
                          height: 7,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(4),
                            color: i == 2
                                ? Colors.white
                                : Colors.white.withOpacity(0.35),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Face Guide ───────────────────────────────────────────────────────────────

class _FaceGuidePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final ovalRect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height * 0.42),
      width: size.width * 0.65,
      height: size.height * 0.52,
    );
    canvas.drawPath(
      Path()
        ..addRect(Rect.fromLTWH(0, 0, size.width, size.height))
        ..addOval(ovalRect)
        ..fillType = PathFillType.evenOdd,
      Paint()..color = Colors.black.withOpacity(0.35),
    );
    canvas.drawOval(
      ovalRect,
      Paint()
        ..color = Colors.white.withOpacity(0.75)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

// ─── Success Modal ────────────────────────────────────────────────────────────

void _showSuccessModal(BuildContext context, String checkinTime) {
  HapticFeedback.mediumImpact();
  // final t = checkinTime;
  // final timeStr =
  //     '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  showGeneralDialog(
    context: context,
    barrierDismissible: false,
    barrierLabel: 'success',
    barrierColor: Colors.black.withOpacity(0.5),
    transitionDuration: const Duration(milliseconds: 320),
    pageBuilder: (_, __, ___) => const SizedBox.shrink(),
    transitionBuilder: (ctx, anim, __, _) {
      final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutBack);
      return FadeTransition(
        opacity: CurvedAnimation(parent: anim, curve: Curves.easeOut),
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.88, end: 1.0).animate(curved),
          child: Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: const EdgeInsets.symmetric(horizontal: 28),
            child: _ModalContainer(
              children: [
                _ModalIcon(
                  icon: Icons.check_circle_outline_rounded,
                  color: const Color(0xFF38A169),
                  bg: const Color(0xFFF0FFF4),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Check-In Successful!',
                  style: TextStyle(
                    color: Color(0xFF2D3748),
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FFF4),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFF38A169).withOpacity(0.2),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.access_time_rounded,
                        color: Color(0xFF38A169),
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Recorded at $checkinTime',
                        style: const TextStyle(
                          color: Color(0xFF38A169),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                _ModalButton(
                  label: 'Back to Home',
                  color: const Color(0xFF1A6BFF),
                  textColor: Colors.white,
                  onTap: () {
                    Navigator.of(ctx).pop();
                    Navigator.of(context).popUntil((r) => r.isFirst);
                  },
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

// ─── Error Modal ──────────────────────────────────────────────────────────────

void _showErrorModal(BuildContext context, String message) {
  HapticFeedback.mediumImpact();
  showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'error',
    barrierColor: Colors.black.withOpacity(0.5),
    transitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (_, __, ___) => const SizedBox.shrink(),
    transitionBuilder: (ctx, anim, __, _) {
      final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutBack);
      return FadeTransition(
        opacity: CurvedAnimation(parent: anim, curve: Curves.easeOut),
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.88, end: 1.0).animate(curved),
          child: Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: const EdgeInsets.symmetric(horizontal: 28),
            child: _ModalContainer(
              children: [
                _ModalIcon(
                  icon: Icons.error_outline_rounded,
                  color: const Color(0xFFE53E3E),
                  bg: const Color(0xFFFFF5F5),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Check-In Failed',
                  style: TextStyle(
                    color: Color(0xFF2D3748),
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFF718096),
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: _ModalButton(
                        label: 'Dismiss',
                        color: const Color(0xFFF5F6FA),
                        textColor: const Color(0xFF718096),
                        border: const Color(0xFFE2E8F0),
                        onTap: () => Navigator.of(ctx).pop(),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _ModalButton(
                        label: 'Try Again',
                        color: const Color(0xFF1A6BFF),
                        textColor: Colors.white,
                        onTap: () => Navigator.of(ctx).pop(),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

// ─── Modal Helpers ────────────────────────────────────────────────────────────

class _ModalContainer extends StatelessWidget {
  final List<Widget> children;
  const _ModalContainer({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 40,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: children),
    );
  }
}

class _ModalIcon extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color bg;
  const _ModalIcon({required this.icon, required this.color, required this.bg});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: bg,
        border: Border.all(color: color.withOpacity(0.25), width: 1.5),
      ),
      child: Icon(icon, color: color, size: 30),
    );
  }
}

class _ModalButton extends StatelessWidget {
  final String label;
  final Color color;
  final Color textColor;
  final Color? border;
  final VoidCallback onTap;
  const _ModalButton({
    required this.label,
    required this.color,
    required this.textColor,
    this.border,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 50,
        width: double.infinity,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(14),
          border: border != null ? Border.all(color: border!) : null,
          boxShadow: border == null
              ? [
                  BoxShadow(
                    color: color.withOpacity(0.3),
                    blurRadius: 14,
                    offset: const Offset(0, 5),
                  ),
                ]
              : null,
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ),
          ),
        ),
      ),
    );
  }
}

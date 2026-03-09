import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/features/attendances/domain/entities/attendance_history_entity.dart';
import 'package:mobile/features/attendances/presentation/cubit/attendance_history_cubit.dart';
import 'package:mobile/features/attendances/presentation/cubit/attendance_history_state.dart';
import 'package:mobile/features/attendances/presentation/cubit/statistic_cubit.dart';
import 'package:mobile/features/attendances/presentation/cubit/statistic_state.dart';
import 'package:mobile/features/attendances/presentation/pages/current_location_page.dart';
import 'package:mobile/features/auth/domain/entities/login_entity.dart';
import 'package:mobile/features/auth/presentation/cubit/login_cubit.dart';
import 'package:mobile/features/auth/presentation/cubit/login_state.dart';
import 'package:mobile/features/auth/presentation/pages/login_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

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

    // Load data via cubits
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StatisticCubit>().getStatistic();

      final today = DateTime.now();
      final dateStr =
          '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
      context.read<AttendanceHistoryCubit>().getDailyHistory(date: dateStr);
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Selamat Pagi';
    if (hour < 17) return 'Selamat Siang';
    return 'Selamat Malam';
  }

  String get _todayDate {
    final now = DateTime.now();
    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    const days = [
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];
    return '${days[now.weekday - 1]}, ${now.day} ${months[now.month - 1]} ${now.year}';
  }

  void _onLogout() {
    HapticFeedback.mediumImpact();
    _showLogoutConfirmModal(context);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LoginCubit, LoginState>(
      builder: (context, loginState) {
        if (loginState is! LoginSuccess) {
          // Redirect to login if state is lost (e.g. after reset)
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const LoginPage()),
              (route) => false,
            );
          });
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final login = loginState.login;
        final attendanceStatus = login.data.attendanceStatus;
        final user = login.data.user;
        final displayName = () {
          final emailName = user.email.split('@').first;
          return emailName[0].toUpperCase() + emailName.substring(1);
        }();

        return Scaffold(
          backgroundColor: const Color(0xFFF5F6FA),
          body: Column(
            children: [
              _buildHeader(displayName: displayName, login: login),
              Expanded(
                child: FadeTransition(
                  opacity: _fadeAnim,
                  child: SlideTransition(
                    position: _slideAnim,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 20),
                          _buildClockInCard(attendanceStatus: attendanceStatus),
                          const SizedBox(height: 20),
                          _buildSectionLabel('Statistik Kunjungan'),
                          const SizedBox(height: 12),
                          _buildWeeklyStats(),
                          const SizedBox(height: 20),
                          _buildSectionLabel('History Kunjungan Hari Ini'),
                          const SizedBox(height: 12),
                          _buildHistorySection(),
                          const SizedBox(height: 20),
                          _buildSectionLabel('Account'),
                          const SizedBox(height: 12),
                          _buildAccountCard(user: user),
                          const SizedBox(height: 20),
                          _buildLogoutButton(),
                          const SizedBox(height: 32),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ─── Header ───────────────────────────────────────────────────────────────

  Widget _buildHeader({
    required String displayName,
    required LoginEntity login,
  }) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF1A6BFF),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -20,
            right: -20,
            child: Container(
              width: 130,
              height: 130,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.06),
              ),
            ),
          ),
          Positioned(
            bottom: -30,
            left: 60,
            child: Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.05),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(11),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.fingerprint_rounded,
                              color: Color(0xFF1A6BFF),
                              size: 21,
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Text(
                            'OptiPart',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.3,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            displayName[0].toUpperCase(),
                            style: const TextStyle(
                              color: Color(0xFF1A6BFF),
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    '$_greeting,',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.75),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    displayName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _todayDate,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.6),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Section Label ────────────────────────────────────────────────────────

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

  // ─── Clock In Card ────────────────────────────────────────────────────────

  Widget _buildClockInCard({
    required LoginAttendanceStatusEntity attendanceStatus,
  }) {
    final isCheckedIn = attendanceStatus.isCheckedIn;
    final lastCheckinAt = attendanceStatus.lastCheckinAt;

    // Format jam dari lastCheckinAt (misal format: "2024-01-15T08:30:00")
    String displayTime = '--:--';
    if (isCheckedIn && lastCheckinAt != null) {
      try {
        final dt = DateTime.parse(lastCheckinAt);
        displayTime =
            '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
      } catch (_) {
        displayTime = lastCheckinAt.length >= 5
            ? lastCheckinAt.substring(0, 5)
            : lastCheckinAt;
      }
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1A6BFF).withOpacity(0.07),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isCheckedIn ? 'Sedang Check In' : 'Belum Check In',
                  style: TextStyle(
                    color: isCheckedIn
                        ? const Color(0xFF38A169)
                        : const Color(0xFF718096),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      displayTime,
                      style: const TextStyle(
                        color: Color(0xFF2D3748),
                        fontSize: 32,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -1,
                      ),
                    ),
                    if (isCheckedIn) ...[
                      const SizedBox(width: 8),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 5),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF38A169).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 5,
                                height: 5,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Color(0xFF38A169),
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Text(
                                'Live',
                                style: TextStyle(
                                  color: Color(0xFF38A169),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  isCheckedIn
                      ? 'Tap untuk Check Out'
                      : 'Tap untuk mulai kunjungan',
                  style: const TextStyle(
                    color: Color(0xFFADB5BD),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          GestureDetector(
            onTap: () {
              HapticFeedback.mediumImpact();
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => CurrentLocationPage(
                    // Kirim type berdasarkan status check in
                    type: isCheckedIn ? 'checkout' : 'checkin',
                  ),
                ),
              );
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutCubic,
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isCheckedIn
                    ? const Color(0xFFFFF5F5)
                    : const Color(0xFF1A6BFF),
                border: Border.all(
                  color: isCheckedIn
                      ? const Color(0xFFE53E3E).withOpacity(0.3)
                      : Colors.transparent,
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color:
                        (isCheckedIn
                                ? const Color(0xFFE53E3E)
                                : const Color(0xFF1A6BFF))
                            .withOpacity(0.3),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Icon(
                isCheckedIn ? Icons.stop_rounded : Icons.play_arrow_rounded,
                color: isCheckedIn ? const Color(0xFFE53E3E) : Colors.white,
                size: 28,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Weekly Stats (dari StatisticCubit) ──────────────────────────────────

  Widget _buildWeeklyStats() {
    return BlocBuilder<StatisticCubit, StatisticState>(
      builder: (context, state) {
        String todayVisits = '-';
        String weeklyVisits = '-';

        if (state is StatisticSuccess) {
          todayVisits = state.message.data.today.totalVisits.toString();
          weeklyVisits = state.message.data.weekly.totalVisits.toString();
        }

        return Row(
          children: [
            Expanded(
              child: _buildStatCard(
                label: 'Kunjungan Hari Ini',
                value: state is StatisticLoading ? '...' : todayVisits,
                icon: Icons.check_circle_outline_rounded,
                color: const Color(0xFF38A169),
                bg: const Color(0xFFF0FFF4),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildStatCard(
                label: 'Kunjungan Minggu Ini',
                value: state is StatisticLoading ? '...' : weeklyVisits,
                icon: Icons.playlist_add_check_circle_outlined,
                color: const Color(0xFF3869A1),
                bg: const Color(0xFFF0F5FF),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatCard({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
    required Color bg,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: bg,
        border: Border.all(color: color.withOpacity(0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 22,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF718096),
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // ─── History Kunjungan Hari Ini ───────────────────────────────────────────

  Widget _buildHistorySection() {
    return BlocBuilder<AttendanceHistoryCubit, AttendanceHistoryState>(
      builder: (context, state) {
        if (state is AttendanceHistoryLoading) {
          return Container(
            height: 100,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF1A6BFF),
                strokeWidth: 2,
              ),
            ),
          );
        }

        if (state is AttendanceHistoryFailure) {
          return Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Text(
                state.message,
                style: const TextStyle(color: Color(0xFFADB5BD), fontSize: 13),
              ),
            ),
          );
        }

        if (state is AttendanceHistorySuccess) {
          final attendances = state.message.data.attendances;

          if (attendances.isEmpty) {
            return Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.history_rounded,
                      color: Color(0xFFCBD5E0),
                      size: 36,
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Belum ada kunjungan hari ini',
                      style: TextStyle(color: Color(0xFFADB5BD), fontSize: 13),
                    ),
                  ],
                ),
              ),
            );
          }

          return Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: attendances.length,
              separatorBuilder: (_, __) => const Divider(
                height: 1,
                thickness: 1,
                indent: 16,
                endIndent: 16,
                color: Color(0xFFF0F0F0),
              ),
              itemBuilder: (context, index) {
                final item = attendances[index];
                return _buildHistoryItem(item);
              },
            ),
          );
        }

        // Initial state
        return Container(
          height: 80,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
        );
      },
    );
  }

  Widget _buildHistoryItem(AttendanceItemEntity item) {
    final isOngoing = item.status == 'ongoing' || item.checkoutTime == null;
    final statusColor = isOngoing
        ? const Color(0xFF38A169)
        : const Color(0xFF718096);
    final statusBg = isOngoing
        ? const Color(0xFFF0FFF4)
        : const Color(0xFFF7FAFC);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(11),
              color: const Color(0xFF1A6BFF).withOpacity(0.1),
            ),
            child: const Icon(
              Icons.store_rounded,
              color: Color(0xFF1A6BFF),
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.storeName,
                  style: const TextStyle(
                    color: Color(0xFF2D3748),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    const Icon(
                      Icons.login_rounded,
                      size: 11,
                      color: Color(0xFFADB5BD),
                    ),
                    const SizedBox(width: 3),
                    Text(
                      item.checkinTime,
                      style: const TextStyle(
                        color: Color(0xFFADB5BD),
                        fontSize: 11,
                      ),
                    ),
                    if (item.checkoutTime != null) ...[
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.logout_rounded,
                        size: 11,
                        color: Color(0xFFADB5BD),
                      ),
                      const SizedBox(width: 3),
                      Text(
                        item.checkoutTime!,
                        style: const TextStyle(
                          color: Color(0xFFADB5BD),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ],
                ),
                if (item.workDurationLabel.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    item.workDurationLabel,
                    style: const TextStyle(
                      color: Color(0xFFCBD5E0),
                      fontSize: 11,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: statusBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: statusColor.withOpacity(0.2)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isOngoing)
                  Container(
                    width: 5,
                    height: 5,
                    margin: const EdgeInsets.only(right: 4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: statusColor,
                    ),
                  ),
                Text(
                  isOngoing ? 'Ongoing' : 'Selesai',
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── Account Card ─────────────────────────────────────────────────────────

  Widget _buildAccountCard({required LoginUserEntity user}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildInfoRow(
            icon: Icons.alternate_email_rounded,
            label: 'Email',
            value: user.email,
            iconColor: const Color(0xFF1A6BFF),
            showDivider: true,
          ),
          _buildInfoRow(
            icon: Icons.badge_outlined,
            label: 'Employee ID',
            value: '#${user.id.toString().padLeft(4, '0')}',
            iconColor: const Color(0xFF805AD5),
            showDivider: false,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    required Color iconColor,
    required bool showDivider,
  }) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(11),
                  color: iconColor.withOpacity(0.1),
                ),
                child: Icon(icon, color: iconColor, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        color: Color(0xFFADB5BD),
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      value,
                      style: const TextStyle(
                        color: Color(0xFF2D3748),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (showDivider)
          const Divider(
            height: 1,
            thickness: 1,
            indent: 16,
            endIndent: 16,
            color: Color(0xFFF0F0F0),
          ),
      ],
    );
  }

  // ─── Logout Button ────────────────────────────────────────────────────────

  Widget _buildLogoutButton() {
    return GestureDetector(
      onTap: _onLogout,
      child: Container(
        height: 50,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: const Color(0xFFFFF5F5),
          border: Border.all(color: const Color(0xFFE53E3E).withOpacity(0.25)),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.logout_rounded, color: Color(0xFFE53E3E), size: 18),
            SizedBox(width: 8),
            Text(
              'Sign Out',
              style: TextStyle(
                color: Color(0xFFE53E3E),
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Logout Confirm Modal ─────────────────────────────────────────────────────

void _showLogoutConfirmModal(BuildContext context) {
  showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Logout Modal',
    barrierColor: Colors.black.withOpacity(0.45),
    transitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (_, __, ___) => const SizedBox.shrink(),
    transitionBuilder: (ctx, anim, __, child) {
      final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutBack);
      return FadeTransition(
        opacity: CurvedAnimation(parent: anim, curve: Curves.easeOut),
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.88, end: 1.0).animate(curved),
          child: _LogoutModal(parentContext: context),
        ),
      );
    },
  );
}

class _LogoutModal extends StatelessWidget {
  final BuildContext parentContext;
  const _LogoutModal({required this.parentContext});

  void _confirmLogout(BuildContext modalContext) {
    Navigator.of(modalContext).pop();
    parentContext.read<LoginCubit>().reset();
    Navigator.of(parentContext).pushAndRemoveUntil(
      PageRouteBuilder(
        pageBuilder: (_, animation, __) => const LoginPage(),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position:
                  Tween<Offset>(
                    begin: const Offset(-0.05, 0),
                    end: Offset.zero,
                  ).animate(
                    CurvedAnimation(
                      parent: animation,
                      curve: Curves.easeOutCubic,
                    ),
                  ),
              child: child,
            ),
          );
        },
        transitionDuration: const Duration(milliseconds: 380),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 28),
      child: Container(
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFFFF5F5),
                border: Border.all(
                  color: const Color(0xFFE53E3E).withOpacity(0.2),
                  width: 1.5,
                ),
              ),
              child: const Icon(
                Icons.logout_rounded,
                color: Color(0xFFE53E3E),
                size: 26,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Sign Out?',
              style: TextStyle(
                color: Color(0xFF2D3748),
                fontSize: 18,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              "You'll need to sign in again\nto access your dashboard.",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF718096),
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      height: 46,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: const Color(0xFFF5F6FA),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: const Center(
                        child: Text(
                          'Cancel',
                          style: TextStyle(
                            color: Color(0xFF718096),
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: GestureDetector(
                    onTap: () => _confirmLogout(context),
                    child: Container(
                      height: 46,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: const Color(0xFFE53E3E),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFE53E3E).withOpacity(0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Text(
                          'Sign Out',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
// import 'dart:ui';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:mobile/features/attendances/presentation/pages/current_location_page.dart';
// import 'package:mobile/features/auth/domain/entities/login_entity.dart';
// import 'package:mobile/features/auth/presentation/cubit/login_cubit.dart';
// import 'package:mobile/features/auth/presentation/pages/login_page.dart';

// class HomePage extends StatefulWidget {
//   final LoginEntity login;

//   const HomePage({super.key, required this.login});

//   @override
//   State<HomePage> createState() => _HomePageState();
// }

// class _HomePageState extends State<HomePage>
//     with SingleTickerProviderStateMixin {
//   late AnimationController _animController;
//   late Animation<double> _fadeAnim;
//   late Animation<Offset> _slideAnim;

//   // Mock state for clock-in/out toggle
//   bool _isClockedIn = false;
//   String _clockInTime = '--:--';

//   @override
//   void initState() {
//     super.initState();
//     _animController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 700),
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
//     super.dispose();
//   }

//   String get _greeting {
//     final hour = DateTime.now().hour;
//     if (hour < 12) return 'Selamat Pagi';
//     if (hour < 17) return 'Selamat Siang';
//     return 'Selamat Malam';
//   }

//   String get _displayName {
//     final emailName = widget.login.data.user.email.split('@').first;
//     return emailName[0].toUpperCase() + emailName.substring(1);
//   }

//   String get _todayDate {
//     final now = DateTime.now();
//     const months = [
//       'Januari',
//       'Februari',
//       'Maret',
//       'April',
//       'Mei',
//       'Juni',
//       'Juli',
//       'Agustus',
//       'September',
//       'October',
//       'November',
//       'December',
//     ];
//     const days = [
//       'Senin',
//       'Selasa',
//       'Rabu',
//       'Kamis',
//       'Jumat',
//       'Sabtu',
//       'Minggu',
//     ];
//     return '${days[now.weekday - 1]}, ${now.day} ${months[now.month - 1]} ${now.year}';
//   }

//   void _toggleClockIn() {
//     HapticFeedback.mediumImpact();
//     setState(() {
//       _isClockedIn = !_isClockedIn;
//       if (_isClockedIn) {
//         final now = DateTime.now();
//         _clockInTime =
//             '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
//       } else {
//         _clockInTime = '--:--';
//       }
//     });
//   }

//   void _onLogout() {
//     HapticFeedback.mediumImpact();
//     _showLogoutConfirmModal(context);
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF5F6FA),
//       body: Column(
//         children: [
//           _buildHeader(),
//           Expanded(
//             child: FadeTransition(
//               opacity: _fadeAnim,
//               child: SlideTransition(
//                 position: _slideAnim,
//                 child: SingleChildScrollView(
//                   padding: const EdgeInsets.symmetric(horizontal: 20),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       const SizedBox(height: 20),
//                       _buildClockInCard(),
//                       const SizedBox(height: 20),
//                       _buildSectionLabel('This Week'),
//                       const SizedBox(height: 12),
//                       _buildWeeklyStats(),
//                       const SizedBox(height: 20),
//                       _buildSectionLabel('Today\'s Schedule'),
//                       const SizedBox(height: 12),
//                       _buildScheduleCard(),
//                       // const SizedBox(height: 20),
//                       // _buildSectionLabel('Quick Actions'),
//                       // const SizedBox(height: 12),
//                       // _buildQuickActions(),
//                       const SizedBox(height: 20),
//                       _buildSectionLabel('Account'),
//                       const SizedBox(height: 12),
//                       _buildAccountCard(),
//                       const SizedBox(height: 20),
//                       _buildLogoutButton(),
//                       const SizedBox(height: 32),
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

//   Widget _buildHeader() {
//     return Container(
//       decoration: const BoxDecoration(
//         color: Color(0xFF1A6BFF),
//         borderRadius: BorderRadius.only(
//           bottomLeft: Radius.circular(32),
//           bottomRight: Radius.circular(32),
//         ),
//       ),
//       child: Stack(
//         children: [
//           // Subtle circle accents
//           Positioned(
//             top: -20,
//             right: -20,
//             child: Container(
//               width: 130,
//               height: 130,
//               decoration: BoxDecoration(
//                 shape: BoxShape.circle,
//                 color: Colors.white.withOpacity(0.06),
//               ),
//             ),
//           ),
//           Positioned(
//             bottom: -30,
//             left: 60,
//             child: Container(
//               width: 90,
//               height: 90,
//               decoration: BoxDecoration(
//                 shape: BoxShape.circle,
//                 color: Colors.white.withOpacity(0.05),
//               ),
//             ),
//           ),
//           SafeArea(
//             bottom: false,
//             child: Padding(
//               padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   // Top row
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Row(
//                         children: [
//                           Container(
//                             width: 38,
//                             height: 38,
//                             decoration: BoxDecoration(
//                               color: Colors.white,
//                               borderRadius: BorderRadius.circular(11),
//                               boxShadow: [
//                                 BoxShadow(
//                                   color: Colors.black.withOpacity(0.1),
//                                   blurRadius: 8,
//                                   offset: const Offset(0, 3),
//                                 ),
//                               ],
//                             ),
//                             child: const Icon(
//                               Icons.fingerprint_rounded,
//                               color: Color(0xFF1A6BFF),
//                               size: 21,
//                             ),
//                           ),
//                           const SizedBox(width: 10),
//                           const Text(
//                             'OptiPart',
//                             style: TextStyle(
//                               color: Colors.white,
//                               fontSize: 17,
//                               fontWeight: FontWeight.w700,
//                               letterSpacing: -0.3,
//                             ),
//                           ),
//                         ],
//                       ),
//                       // Notification + avatar
//                       Row(
//                         children: [
//                           // GestureDetector(
//                           //   onTap: () => HapticFeedback.selectionClick(),
//                           //   child: Container(
//                           //     width: 38,
//                           //     height: 38,
//                           //     decoration: BoxDecoration(
//                           //       shape: BoxShape.circle,
//                           //       color: Colors.white.withOpacity(0.15),
//                           //     ),
//                           //     child: Stack(
//                           //       alignment: Alignment.center,
//                           //       children: [
//                           //         const Icon(
//                           //           Icons.notifications_outlined,
//                           //           color: Colors.white,
//                           //           size: 20,
//                           //         ),
//                           //         Positioned(
//                           //           top: 8,
//                           //           right: 8,
//                           //           child: Container(
//                           //             width: 7,
//                           //             height: 7,
//                           //             decoration: const BoxDecoration(
//                           //               shape: BoxShape.circle,
//                           //               color: Color(0xFFFFD166),
//                           //             ),
//                           //           ),
//                           //         ),
//                           //       ],
//                           //     ),
//                           //   ),
//                           // ),
//                           // const SizedBox(width: 10),
//                           Container(
//                             width: 38,
//                             height: 38,
//                             decoration: BoxDecoration(
//                               shape: BoxShape.circle,
//                               color: Colors.white,
//                               boxShadow: [
//                                 BoxShadow(
//                                   color: Colors.black.withOpacity(0.1),
//                                   blurRadius: 8,
//                                   offset: const Offset(0, 3),
//                                 ),
//                               ],
//                             ),
//                             child: Center(
//                               child: Text(
//                                 _displayName[0].toUpperCase(),
//                                 style: const TextStyle(
//                                   color: Color(0xFF1A6BFF),
//                                   fontSize: 16,
//                                   fontWeight: FontWeight.w700,
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 20),
//                   // Greeting
//                   Text(
//                     '$_greeting,',
//                     style: TextStyle(
//                       color: Colors.white.withOpacity(0.75),
//                       fontSize: 14,
//                     ),
//                   ),
//                   const SizedBox(height: 2),
//                   Text(
//                     _displayName,
//                     style: const TextStyle(
//                       color: Colors.white,
//                       fontSize: 24,
//                       fontWeight: FontWeight.w700,
//                       letterSpacing: -0.5,
//                     ),
//                   ),
//                   const SizedBox(height: 4),
//                   Text(
//                     _todayDate,
//                     style: TextStyle(
//                       color: Colors.white.withOpacity(0.6),
//                       fontSize: 13,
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

//   // ─── Section Label ────────────────────────────────────────────────────────

//   Widget _buildSectionLabel(String label) {
//     return Text(
//       label,
//       style: const TextStyle(
//         color: Color(0xFF2D3748),
//         fontSize: 15,
//         fontWeight: FontWeight.w700,
//         letterSpacing: -0.2,
//       ),
//     );
//   }

//   // ─── Clock In Card ────────────────────────────────────────────────────────

//   Widget _buildClockInCard() {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(20),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(20),
//         boxShadow: [
//           BoxShadow(
//             color: const Color(0xFF1A6BFF).withOpacity(0.07),
//             blurRadius: 20,
//             offset: const Offset(0, 6),
//           ),
//           BoxShadow(
//             color: Colors.black.withOpacity(0.04),
//             blurRadius: 8,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Row(
//         children: [
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   _isClockedIn ? 'Currently Clocked In' : 'Not Clocked In',
//                   style: TextStyle(
//                     color: _isClockedIn
//                         ? const Color(0xFF38A169)
//                         : const Color(0xFF718096),
//                     fontSize: 13,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//                 Row(
//                   crossAxisAlignment: CrossAxisAlignment.end,
//                   children: [
//                     Text(
//                       _clockInTime,
//                       style: const TextStyle(
//                         color: Color(0xFF2D3748),
//                         fontSize: 32,
//                         fontWeight: FontWeight.w700,
//                         letterSpacing: -1,
//                       ),
//                     ),
//                     if (_isClockedIn) ...[
//                       const SizedBox(width: 8),
//                       Padding(
//                         padding: const EdgeInsets.only(bottom: 5),
//                         child: Container(
//                           padding: const EdgeInsets.symmetric(
//                             horizontal: 8,
//                             vertical: 3,
//                           ),
//                           decoration: BoxDecoration(
//                             color: const Color(0xFF38A169).withOpacity(0.1),
//                             borderRadius: BorderRadius.circular(20),
//                           ),
//                           child: Row(
//                             children: [
//                               Container(
//                                 width: 5,
//                                 height: 5,
//                                 decoration: const BoxDecoration(
//                                   shape: BoxShape.circle,
//                                   color: Color(0xFF38A169),
//                                 ),
//                               ),
//                               const SizedBox(width: 4),
//                               const Text(
//                                 'Live',
//                                 style: TextStyle(
//                                   color: Color(0xFF38A169),
//                                   fontSize: 11,
//                                   fontWeight: FontWeight.w600,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//                     ],
//                   ],
//                 ),
//                 const SizedBox(height: 4),
//                 Text(
//                   _isClockedIn ? 'Tap to clock out' : 'Tap to start your shift',
//                   style: const TextStyle(
//                     color: Color(0xFFADB5BD),
//                     fontSize: 12,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           const SizedBox(width: 16),
//           GestureDetector(
//             // onTap: _toggleClockIn,
//             onTap: () {
//               HapticFeedback.mediumImpact();
//               Navigator.of(context).push(
//                 MaterialPageRoute(builder: (_) => const CurrentLocationPage()),
//               );
//             },
//             child: AnimatedContainer(
//               duration: const Duration(milliseconds: 250),
//               curve: Curves.easeOutCubic,
//               width: 64,
//               height: 64,
//               decoration: BoxDecoration(
//                 shape: BoxShape.circle,
//                 color: _isClockedIn
//                     ? const Color(0xFFFFF5F5)
//                     : const Color(0xFF1A6BFF),
//                 border: Border.all(
//                   color: _isClockedIn
//                       ? const Color(0xFFE53E3E).withOpacity(0.3)
//                       : Colors.transparent,
//                   width: 1.5,
//                 ),
//                 boxShadow: [
//                   BoxShadow(
//                     color:
//                         (_isClockedIn
//                                 ? const Color(0xFFE53E3E)
//                                 : const Color(0xFF1A6BFF))
//                             .withOpacity(0.3),
//                     blurRadius: 16,
//                     offset: const Offset(0, 6),
//                   ),
//                 ],
//               ),
//               child: Icon(
//                 _isClockedIn ? Icons.stop_rounded : Icons.play_arrow_rounded,
//                 color: _isClockedIn ? const Color(0xFFE53E3E) : Colors.white,
//                 size: 28,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ─── Weekly Stats ─────────────────────────────────────────────────────────

//   Widget _buildWeeklyStats() {
//     return Row(
//       children: [
//         Expanded(
//           child: _buildStatCard(
//             label: 'Kunjungan Hari Ini',
//             value: '4',
//             icon: Icons.check_circle_outline_rounded,
//             color: const Color(0xFF38A169),
//             bg: const Color(0xFFF0FFF4),
//           ),
//         ),
//         const SizedBox(width: 10),
//         Expanded(
//           child: _buildStatCard(
//             label: 'Kunjungan Minggu Ini',
//             value: '0',
//             icon: Icons.playlist_add_check_circle_outlined,
//             color: const Color.fromARGB(255, 56, 105, 161),
//             bg: const Color.fromARGB(255, 240, 245, 255),
//           ),
//         ),
//         // const SizedBox(width: 10),
//         // Expanded(
//         //   child: _buildStatCard(
//         //     label: 'Late',
//         //     value: '1',
//         //     icon: Icons.schedule_rounded,
//         //     color: const Color(0xFFDD6B20),
//         //     bg: const Color(0xFFFFFAF0),
//         //   ),
//         // ),
//       ],
//     );
//   }

//   Widget _buildStatCard({
//     required String label,
//     required String value,
//     required IconData icon,
//     required Color color,
//     required Color bg,
//   }) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(16),
//         color: bg,
//         border: Border.all(color: color.withOpacity(0.15)),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Icon(icon, color: color, size: 20),
//           const SizedBox(height: 10),
//           Text(
//             value,
//             style: TextStyle(
//               color: color,
//               fontSize: 22,
//               fontWeight: FontWeight.w700,
//               letterSpacing: -0.5,
//             ),
//           ),
//           const SizedBox(height: 2),
//           Text(
//             label,
//             style: const TextStyle(
//               color: Color(0xFF718096),
//               fontSize: 11,
//               fontWeight: FontWeight.w500,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ─── Schedule Card ────────────────────────────────────────────────────────

//   Widget _buildScheduleCard() {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.04),
//             blurRadius: 10,
//             offset: const Offset(0, 3),
//           ),
//         ],
//       ),
//       child: Column(
//         children: [
//           _buildScheduleRow(
//             icon: Icons.login_rounded,
//             title: 'Check-In Time',
//             subtitle: 'Expected by 08:00 AM',
//             trailing: _isClockedIn ? _clockInTime : '--:--',
//             trailingColor: _isClockedIn
//                 ? const Color(0xFF38A169)
//                 : const Color(0xFFADB5BD),
//             iconColor: const Color(0xFF1A6BFF),
//             showDivider: true,
//           ),
//           _buildScheduleRow(
//             icon: Icons.logout_rounded,
//             title: 'Check-Out Time',
//             subtitle: 'Expected by 05:00 PM',
//             trailing: '--:--',
//             trailingColor: const Color(0xFFADB5BD),
//             iconColor: const Color(0xFFDD6B20),
//             showDivider: false,
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildScheduleRow({
//     required IconData icon,
//     required String title,
//     required String subtitle,
//     required String trailing,
//     required Color trailingColor,
//     required Color iconColor,
//     required bool showDivider,
//   }) {
//     return Column(
//       children: [
//         Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
//           child: Row(
//             children: [
//               Container(
//                 width: 38,
//                 height: 38,
//                 decoration: BoxDecoration(
//                   borderRadius: BorderRadius.circular(11),
//                   color: iconColor.withOpacity(0.1),
//                 ),
//                 child: Icon(icon, color: iconColor, size: 18),
//               ),
//               const SizedBox(width: 12),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       title,
//                       style: const TextStyle(
//                         color: Color(0xFF2D3748),
//                         fontSize: 13,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                     const SizedBox(height: 2),
//                     Text(
//                       subtitle,
//                       style: const TextStyle(
//                         color: Color(0xFFADB5BD),
//                         fontSize: 12,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               Text(
//                 trailing,
//                 style: TextStyle(
//                   color: trailingColor,
//                   fontSize: 15,
//                   fontWeight: FontWeight.w700,
//                   letterSpacing: -0.3,
//                 ),
//               ),
//             ],
//           ),
//         ),
//         if (showDivider)
//           const Divider(
//             height: 1,
//             thickness: 1,
//             indent: 16,
//             endIndent: 16,
//             color: Color(0xFFF0F0F0),
//           ),
//       ],
//     );
//   }

//   // ─── Quick Actions ────────────────────────────────────────────────────────

//   Widget _buildQuickActions() {
//     final actions = [
//       (
//         Icons.history_rounded,
//         'History',
//         const Color(0xFF1A6BFF),
//         const Color(0xFFEBF4FF),
//       ),
//       (
//         Icons.calendar_month_outlined,
//         'Schedule',
//         const Color(0xFF38A169),
//         const Color(0xFFF0FFF4),
//       ),
//       (
//         Icons.bar_chart_rounded,
//         'Reports',
//         const Color(0xFFDD6B20),
//         const Color(0xFFFFFAF0),
//       ),
//       (
//         Icons.person_outline_rounded,
//         'Profile',
//         const Color(0xFF805AD5),
//         const Color(0xFFFAF5FF),
//       ),
//     ];

//     return GridView.count(
//       crossAxisCount: 2,
//       crossAxisSpacing: 10,
//       mainAxisSpacing: 10,
//       shrinkWrap: true,
//       physics: const NeverScrollableScrollPhysics(),
//       childAspectRatio: 2.4,
//       children: actions
//           .map((a) => _buildActionTile(a.$1, a.$2, a.$3, a.$4))
//           .toList(),
//     );
//   }

//   Widget _buildActionTile(IconData icon, String label, Color color, Color bg) {
//     return GestureDetector(
//       onTap: () => HapticFeedback.selectionClick(),
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 14),
//         decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(14),
//           color: bg,
//           border: Border.all(color: color.withOpacity(0.15)),
//         ),
//         child: Row(
//           children: [
//             Container(
//               width: 34,
//               height: 34,
//               decoration: BoxDecoration(
//                 shape: BoxShape.circle,
//                 color: color.withOpacity(0.12),
//               ),
//               child: Icon(icon, color: color, size: 17),
//             ),
//             const SizedBox(width: 10),
//             Text(
//               label,
//               style: const TextStyle(
//                 color: Color(0xFF2D3748),
//                 fontSize: 13,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // ─── Account Card ─────────────────────────────────────────────────────────

//   Widget _buildAccountCard() {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.04),
//             blurRadius: 10,
//             offset: const Offset(0, 3),
//           ),
//         ],
//       ),
//       child: Column(
//         children: [
//           _buildInfoRow(
//             icon: Icons.alternate_email_rounded,
//             label: 'Email',
//             value: widget.login.data.user.email,
//             iconColor: const Color(0xFF1A6BFF),
//             showDivider: true,
//           ),
//           _buildInfoRow(
//             icon: Icons.badge_outlined,
//             label: 'Employee ID',
//             value: '#${widget.login.data.user.id.toString().padLeft(4, '0')}',
//             iconColor: const Color(0xFF805AD5),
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
//           padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
//           child: Row(
//             children: [
//               Container(
//                 width: 38,
//                 height: 38,
//                 decoration: BoxDecoration(
//                   borderRadius: BorderRadius.circular(11),
//                   color: iconColor.withOpacity(0.1),
//                 ),
//                 child: Icon(icon, color: iconColor, size: 18),
//               ),
//               const SizedBox(width: 12),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       label,
//                       style: const TextStyle(
//                         color: Color(0xFFADB5BD),
//                         fontSize: 11,
//                         fontWeight: FontWeight.w500,
//                       ),
//                     ),
//                     const SizedBox(height: 2),
//                     Text(
//                       value,
//                       style: const TextStyle(
//                         color: Color(0xFF2D3748),
//                         fontSize: 13,
//                         fontWeight: FontWeight.w600,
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
//           const Divider(
//             height: 1,
//             thickness: 1,
//             indent: 16,
//             endIndent: 16,
//             color: Color(0xFFF0F0F0),
//           ),
//       ],
//     );
//   }

//   // ─── Logout Button ────────────────────────────────────────────────────────

//   Widget _buildLogoutButton() {
//     return GestureDetector(
//       onTap: _onLogout,
//       child: Container(
//         height: 50,
//         width: double.infinity,
//         decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(14),
//           color: const Color(0xFFFFF5F5),
//           border: Border.all(color: const Color(0xFFE53E3E).withOpacity(0.25)),
//         ),
//         child: const Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(Icons.logout_rounded, color: Color(0xFFE53E3E), size: 18),
//             SizedBox(width: 8),
//             Text(
//               'Sign Out',
//               style: TextStyle(
//                 color: Color(0xFFE53E3E),
//                 fontSize: 14,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// // ─── Logout Confirm Modal ─────────────────────────────────────────────────────

// void _showLogoutConfirmModal(BuildContext context) {
//   showGeneralDialog(
//     context: context,
//     barrierDismissible: true,
//     barrierLabel: 'Logout Modal',
//     barrierColor: Colors.black.withOpacity(0.45),
//     transitionDuration: const Duration(milliseconds: 300),
//     pageBuilder: (_, __, ___) => const SizedBox.shrink(),
//     transitionBuilder: (ctx, anim, __, child) {
//       final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutBack);
//       return FadeTransition(
//         opacity: CurvedAnimation(parent: anim, curve: Curves.easeOut),
//         child: ScaleTransition(
//           scale: Tween<double>(begin: 0.88, end: 1.0).animate(curved),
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
//     Navigator.of(modalContext).pop();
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
//                     begin: const Offset(-0.05, 0),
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
//         transitionDuration: const Duration(milliseconds: 380),
//       ),
//       (route) => false,
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Dialog(
//       backgroundColor: Colors.transparent,
//       insetPadding: const EdgeInsets.symmetric(horizontal: 28),
//       child: Container(
//         padding: const EdgeInsets.all(28),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(24),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.1),
//               blurRadius: 40,
//               offset: const Offset(0, 16),
//             ),
//           ],
//         ),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Container(
//               width: 60,
//               height: 60,
//               decoration: BoxDecoration(
//                 shape: BoxShape.circle,
//                 color: const Color(0xFFFFF5F5),
//                 border: Border.all(
//                   color: const Color(0xFFE53E3E).withOpacity(0.2),
//                   width: 1.5,
//                 ),
//               ),
//               child: const Icon(
//                 Icons.logout_rounded,
//                 color: Color(0xFFE53E3E),
//                 size: 26,
//               ),
//             ),
//             const SizedBox(height: 16),
//             const Text(
//               'Sign Out?',
//               style: TextStyle(
//                 color: Color(0xFF2D3748),
//                 fontSize: 18,
//                 fontWeight: FontWeight.w700,
//                 letterSpacing: -0.3,
//               ),
//             ),
//             const SizedBox(height: 8),
//             const Text(
//               "You'll need to sign in again\nto access your dashboard.",
//               textAlign: TextAlign.center,
//               style: TextStyle(
//                 color: Color(0xFF718096),
//                 fontSize: 14,
//                 height: 1.5,
//               ),
//             ),
//             const SizedBox(height: 24),
//             Row(
//               children: [
//                 Expanded(
//                   child: GestureDetector(
//                     onTap: () => Navigator.of(context).pop(),
//                     child: Container(
//                       height: 46,
//                       decoration: BoxDecoration(
//                         borderRadius: BorderRadius.circular(12),
//                         color: const Color(0xFFF5F6FA),
//                         border: Border.all(color: const Color(0xFFE2E8F0)),
//                       ),
//                       child: const Center(
//                         child: Text(
//                           'Cancel',
//                           style: TextStyle(
//                             color: Color(0xFF718096),
//                             fontWeight: FontWeight.w600,
//                             fontSize: 14,
//                           ),
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(width: 10),
//                 Expanded(
//                   child: GestureDetector(
//                     onTap: () => _confirmLogout(context),
//                     child: Container(
//                       height: 46,
//                       decoration: BoxDecoration(
//                         borderRadius: BorderRadius.circular(12),
//                         color: const Color(0xFFE53E3E),
//                         boxShadow: [
//                           BoxShadow(
//                             color: const Color(0xFFE53E3E).withOpacity(0.3),
//                             blurRadius: 12,
//                             offset: const Offset(0, 4),
//                           ),
//                         ],
//                       ),
//                       child: const Center(
//                         child: Text(
//                           'Sign Out',
//                           style: TextStyle(
//                             color: Colors.white,
//                             fontWeight: FontWeight.w600,
//                             fontSize: 14,
//                           ),
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

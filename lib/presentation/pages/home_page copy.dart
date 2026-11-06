import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:mobile/core/widgets/app_modal.dart';
import 'package:mobile/features/attendances/domain/entities/attendance_history_entity.dart';
import 'package:mobile/features/attendances/domain/entities/statistic_entity.dart';
import 'package:mobile/features/attendances/presentation/cubit/attendance_history/attendance_history_cubit.dart';
import 'package:mobile/features/attendances/presentation/cubit/attendance_history/attendance_history_state.dart';
import 'package:mobile/features/attendances/presentation/cubit/statistic/statistic_cubit.dart';
import 'package:mobile/features/attendances/presentation/cubit/statistic/statistic_state.dart';
import 'package:mobile/features/attendances/presentation/pages/current_location_page.dart';
import 'package:mobile/features/auth/domain/entities/login_entity.dart';
import 'package:mobile/features/auth/presentation/cubit/session/session_cubit.dart';
import 'package:mobile/features/auth/presentation/cubit/session/session_state.dart';
import 'package:mobile/features/auth/presentation/pages/login_page.dart';
import 'package:mobile/features/auth/presentation/pages/profile_page.dart';
import 'package:mobile/injection_container.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());

    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<SessionCubit>()..loadSession()),
        BlocProvider(
          create: (_) =>
              sl<AttendanceHistoryCubit>()..getDailyHistory(date: today),
        ),
        BlocProvider(
          create: (_) => sl<StatisticCubit>()..getStatistic(date: today),
        ),
      ],
      child: const HomePageView(),
    );
  }
}

class HomePageView extends StatefulWidget {
  const HomePageView({super.key});

  @override
  State<HomePageView> createState() => _HomePageViewState();
}

class _HomePageViewState extends State<HomePageView>
    with SingleTickerProviderStateMixin {
  AttendanceHistoryEntity? _attendanceHistory;
  StatisticEntity? _statistic;
  LoginUserEntity? _user;

  String? _displayUserName;
  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Selamat Pagi';
    if (hour < 17) return 'Selamat Siang';
    return 'Selamat Malam';
  }

  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  bool _isAttendanceLoaded = false;
  bool _isStatisticLoaded = false;

  bool get _isAllLoaded => _isAttendanceLoaded && _isStatisticLoaded;

  // ============================
  // Retry Load Data
  // ============================
  void _retryAll() {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    setState(() {
      _isAttendanceLoaded = false;
      _isStatisticLoaded = false;
      _attendanceHistory = null;
      _statistic = null;
    });
    context.read<AttendanceHistoryCubit>().getDailyHistory(date: today);
    context.read<StatisticCubit>().getStatistic(date: today);
  }

  // // ============================
  // // Logout
  // // ============================
  // void _onLogout() {
  //   HapticFeedback.mediumImpact();
  //   _showLogoutConfirmModal(context);
  // }

  // ============================
  // Initialization
  // ============================
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final sessionState = context.read<SessionCubit>().state;
      if (sessionState is SessionLoaded) {
        final name = sessionState.user.email.split('@').first;
        setState(() {
          _user = sessionState.user;
          _displayUserName = name[0].toUpperCase() + name.substring(1);
        });
      }
    });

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
    super.dispose();
  }

  // ============================
  // Build Method Widget
  // ============================
  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<SessionCubit, SessionState>(
          listener: (context, state) {
            if (state is SessionLoaded) {
              final name = state.user.email.split('@').first;
              setState(() {
                _user = state.user;
                _displayUserName = name[0].toUpperCase() + name.substring(1);
              });
            }
          },
        ),
        BlocListener<AttendanceHistoryCubit, AttendanceHistoryState>(
          listener: (context, state) {
            if (state is AttendanceHistorySuccess) {
              setState(() {
                _attendanceHistory = state.data;
                _isAttendanceLoaded = true;
              });
            } else if (state is AttendanceHistoryFailure) {
              AppModal.show(
                context,
                type: ModalType.error,
                title: 'Gagal Memuat Data',
                message: state.message,
                confirmLabel: 'Coba Lagi',
                onConfirm: _retryAll,
              );
            }
          },
        ),
        BlocListener<StatisticCubit, StatisticState>(
          listener: (context, state) {
            if (state is StatisticSuccess) {
              setState(() {
                _statistic = state.data;
                _isStatisticLoaded = true;
              });
            } else if (state is StatisticFailure) {
              AppModal.show(
                context,
                type: ModalType.error,
                title: 'Gagal Memuat Data',
                message: state.message,
                confirmLabel: 'Coba Lagi',
                onConfirm: _retryAll,
              );
            }
          },
        ),
      ],
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F6FA),
        body: _isAllLoaded
            ? FadeTransition(
                opacity: _fadeAnim,
                child: SlideTransition(
                  position: _slideAnim,
                  child: CustomScrollView(
                    slivers: [
                      SliverToBoxAdapter(
                        child: _buildHeader(
                          displayName: _displayUserName ?? '',
                          todayDate: _attendanceHistory?.data.dateLabel ?? '',
                        ),
                      ),

                      SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        sliver: SliverList(
                          delegate: SliverChildListDelegate([
                            const SizedBox(height: 20),
                            if (_attendanceHistory?.data.ongoing != null) ...[
                              _buildOngoingBanner(
                                _attendanceHistory!.data.ongoing!,
                              ),
                              const SizedBox(height: 12),
                            ],
                            _buildClockInCard(
                              _attendanceHistory?.data.canCheckin ?? true,
                              _attendanceHistory?.data.ongoing?.checkinTimeFull,
                            ),
                            const SizedBox(height: 20),
                            _buildSectionLabel('Statistik Kunjungan'),
                            const SizedBox(height: 12),
                            _buildDailyWeeklyStats(),
                            const SizedBox(height: 20),
                            _buildSectionLabel('History Kunjungan Hari Ini'),
                            const SizedBox(height: 12),
                            _buildHistorySection(),
                            // const SizedBox(height: 20),
                            // _buildLogoutButton(),
                            const SizedBox(height: 32),
                          ]),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            : const Center(child: CircularProgressIndicator()),
      ),
    );
  }

  // ============================
  // Ongoing Banner Widget
  // ============================
  Widget _buildOngoingBanner(AttendanceHistoryOnGoingEntity ongoing) {
    String checkinLabel = '--:--';
    try {
      final dt = DateTime.parse(ongoing.checkinTimeFull);
      checkinLabel = DateFormat('HH:mm').format(dt);
    } catch (_) {}

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FFF4),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF38A169).withOpacity(0.25)),
      ),
      child: Row(
        children: [
          // Pulse dot
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF38A169).withOpacity(0.15),
                ),
              ),
              Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFF38A169),
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Sedang berlangsung',
                  style: TextStyle(
                    color: Color(0xFF38A169),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  ongoing.storeName,
                  style: const TextStyle(
                    color: Color(0xFF276749),
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: const Color(0xFF38A169).withOpacity(0.3),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.login_rounded,
                  size: 11,
                  color: Color(0xFF38A169),
                ),
                const SizedBox(width: 4),
                Text(
                  'Sejak $checkinLabel',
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
    );
  }

  // ============================
  // Header Widget
  // ============================
  Widget _buildHeader({required String displayName, required todayDate}) {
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
            // bottom: false,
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
                      GestureDetector(
                        onTap: () => _showProfileSheet(context),
                        child: Container(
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
                              displayName.isNotEmpty
                                  ? displayName[0].toUpperCase()
                                  : '?',
                              style: const TextStyle(
                                color: Color(0xFF1A6BFF),
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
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
                    todayDate,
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

  void _showProfileSheet(BuildContext context) {
    if (_user == null) return;
    HapticFeedback.mediumImpact();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _ProfileSheet(
        displayName: _displayUserName ?? '',
        email: _user?.email ?? '',
        role: _user?.role ?? '',
        user: _user!,
        onLogout: () {
          Navigator.of(context).pop();
          _showLogoutConfirmModal(context);
        },
      ),
    );
  }

  // ============================
  // Section Label Widget
  // ============================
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

  // ============================
  // Clock In/Out Card Widget
  // ============================
  Widget _buildClockInCard(bool canCheckIn, String? checkinTimeFull) {
    String displayTime = '--:--';
    if (checkinTimeFull != null && checkinTimeFull != '--:--') {
      try {
        final dt = DateTime.parse(checkinTimeFull);
        displayTime = DateFormat('HH:mm').format(dt);
      } catch (_) {}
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
                  canCheckIn ? 'Belum Check In' : 'Sedang Check In',
                  style: TextStyle(
                    color: canCheckIn
                        ? const Color(0xFF718096)
                        : const Color(0xFF38A169),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      canCheckIn ? '--:--' : displayTime,
                      style: const TextStyle(
                        color: Color(0xFF2D3748),
                        fontSize: 32,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -1,
                      ),
                    ),

                    const SizedBox(width: 8),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  canCheckIn
                      ? 'Tap untuk mulai kunjungan'
                      : 'Tap untuk Check Out',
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
                    type: canCheckIn ? 'checkin' : 'checkout',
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
                color: canCheckIn
                    ? const Color(0xFF1A6BFF)
                    : const Color(0xFFE53E3E),
                // : const Color(0xFFFFF5F5),
                border: Border.all(
                  color: Colors.transparent,
                  //  canCheckIn
                  //     ? Colors.transparent
                  // : const Color(0xFFE53E3E),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color:
                        (canCheckIn
                                ? const Color(0xFF1A6BFF)
                                : const Color(0xFFE53E3E))
                            .withOpacity(0.3),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Icon(
                canCheckIn ? Icons.play_arrow_rounded : Icons.stop_rounded,
                color: canCheckIn ? Colors.white : Colors.white,
                size: 28,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================
  // Daily & Weekly Stats Widget
  // ============================
  Widget _buildDailyWeeklyStats() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                label: 'Kunjungan Hari Ini',
                value: _statistic != null
                    ? _statistic!.data.today.totalVisits.toString()
                    : '...',
                icon: Icons.check_circle_outline_rounded,
                color: const Color(0xFF38A169),
                bg: const Color(0xFFF0FFF4),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildStatCard(
                label: 'Kunjungan Minggu Ini',
                value: _statistic != null
                    ? _statistic!.data.weekly.totalVisits.toString()
                    : '...',
                icon: Icons.playlist_add_check_circle_outlined,
                color: const Color(0xFF3869A1),
                bg: const Color(0xFFF0F5FF),
              ),
            ),
          ],
        ),
        if (_statistic != null) ...[
          const SizedBox(height: 10),
          _buildWeeklyBarChart(_statistic!.data.weekly),
        ],
      ],
    );
  }

  // ============================
  // Weekly Bar Chart Widget
  // ============================
  Widget _buildWeeklyBarChart(WeeklyStatsEntity weekly) {
    final days = weekly.days;
    final maxVisits = days.map((d) => d.visits).reduce((a, b) => a > b ? a : b);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEDF2F7)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Tren Mingguan',
                style: TextStyle(
                  color: Color(0xFF2D3748),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                'Rata-rata ${weekly.averagePerDay.toStringAsFixed(1)}/hari',
                style: const TextStyle(color: Color(0xFFADB5BD), fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 80,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: days.map((day) {
                final isToday = day.isToday;
                final ratio = maxVisits == 0 ? 0.0 : day.visits / maxVisits;

                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        // Visit count — tampil kalau > 0
                        if (day.visits > 0)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Text(
                              '${day.visits}',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: isToday
                                    ? const Color(0xFF1A6BFF)
                                    : const Color(0xFF718096),
                              ),
                            ),
                          ),
                        // Bar
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 600),
                          curve: Curves.easeOutCubic,
                          height: ratio == 0 ? 4 : 56 * ratio,
                          decoration: BoxDecoration(
                            color: isToday
                                ? const Color(0xFF1A6BFF)
                                : ratio == 0
                                ? const Color(0xFFEDF2F7)
                                : const Color(0xFFBEE3F8),
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 8),
          // Day labels
          Row(
            children: days.map((day) {
              final isToday = day.isToday;
              return Expanded(
                child: Center(
                  child: Text(
                    day.dayShort,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: isToday ? FontWeight.w700 : FontWeight.w400,
                      color: isToday
                          ? const Color(0xFF1A6BFF)
                          : const Color(0xFFADB5BD),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // ============================
  // Statistic Card Widget
  // ============================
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

  // ============================
  // History Section Widget
  // ============================
  Widget _buildHistorySection() {
    final state = context.watch<AttendanceHistoryCubit>().state;

    if (state is AttendanceHistoryLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 32),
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
      final attendances = state.data.data.attendances;

      if (attendances.isEmpty) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 32),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFEDF2F7)),
          ),
          child: const Center(
            child: Column(
              children: [
                Icon(Icons.history_rounded, color: Color(0xFFCBD5E0), size: 36),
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

      return Column(
        children: attendances
            .map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _buildHistoryItem(item),
              ),
            )
            .toList(),
      );
    }

    return const SizedBox.shrink();
  }

  // ===========================
  // History Item Widget
  // ============================
  Widget _buildHistoryItem(AttendanceItemEntity item) {
    final isOngoing = item.status == 'ongoing' || item.checkoutTime == null;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: isOngoing
                  ? const Color(0xFFEBF8FF)
                  : const Color(0xFFF7FAFC),
            ),
            child: Icon(
              Icons.store_rounded,
              size: 18,
              color: isOngoing
                  ? const Color(0xFF3182CE)
                  : const Color(0xFFADB5BD),
            ),
          ),
          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        item.storeName,
                        style: const TextStyle(
                          color: Color(0xFF2D3748),
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    _buildStatusBadge(isOngoing),
                  ],
                ),
                const SizedBox(height: 3),

                if (item.isAutoCheckout) ...[
                  const SizedBox(height: 4),
                  _buildAutoCheckoutBadge(),
                ],

                // PIC
                Text(
                  '${item.personInChargeName} · ${item.personInChargePhone}',
                  style: const TextStyle(
                    color: Color(0xFF718096),
                    fontSize: 12,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 10),

                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _buildTimeChip(
                      label: 'Masuk',
                      time: item.checkinTime,
                      active: true,
                    ),
                    _buildTimeChip(
                      label: 'Keluar',
                      time: item.checkoutTime ?? '--:--',
                      active: item.checkoutTime != null,
                    ),
                    if (item.workDurationLabel != null &&
                        item.workDurationLabel!.isNotEmpty)
                      _buildDurationChip(item.workDurationLabel!),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================
  // Auto Checkout Badge Widget
  // ============================
  Widget _buildAutoCheckoutBadge() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFAF0),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: const Color(0xFFD69E2E).withOpacity(0.4)),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.alarm_off_rounded, size: 11, color: Color(0xFFD69E2E)),
              SizedBox(width: 4),
              Text(
                'Auto checkout',
                style: TextStyle(
                  color: Color(0xFFD69E2E),
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ============================
  // Status Badge Widget
  // ============================
  Widget _buildStatusBadge(bool isOngoing) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isOngoing ? const Color(0xFFF0FFF4) : const Color(0xFFF7FAFC),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isOngoing
              ? const Color(0xFF38A169).withOpacity(0.3)
              : const Color(0xFFCBD5E0),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isOngoing) ...[
            Container(
              width: 5,
              height: 5,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFF38A169),
              ),
            ),
            const SizedBox(width: 4),
          ],
          Text(
            isOngoing ? 'Ongoing' : 'Selesai',
            style: TextStyle(
              color: isOngoing
                  ? const Color(0xFF38A169)
                  : const Color(0xFF718096),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // ===========================
  // Time Chip Widget
  // ===========================
  Widget _buildTimeChip({
    required String label,
    required String time,
    required bool active,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF7FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFEDF2F7)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.access_time_rounded,
            size: 12,
            color: active ? const Color(0xFF718096) : const Color(0xFFCBD5E0),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: active ? const Color(0xFF718096) : const Color(0xFFCBD5E0),
            ),
          ),
          const SizedBox(width: 4),
          Text(
            time,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: active ? const Color(0xFF2D3748) : const Color(0xFFCBD5E0),
            ),
          ),
        ],
      ),
    );
  }

  // ============================
  // Duration Chip Widget
  // ============================
  Widget _buildDurationChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF7FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFEDF2F7)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.timelapse_rounded,
            size: 12,
            color: Color(0xFF718096),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF2D3748),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileSheet extends StatelessWidget {
  final String displayName;
  final String email;
  final String role;
  final LoginUserEntity user;
  final VoidCallback onLogout;

  const _ProfileSheet({
    required this.displayName,
    required this.email,
    required this.role,
    required this.user,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFFE2E8F0),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 24),

          // Avatar + info
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F6FA),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFEDF2F7)),
            ),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF1A6BFF).withOpacity(0.1),
                    border: Border.all(
                      color: const Color(0xFF1A6BFF).withOpacity(0.2),
                      width: 1.5,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      displayName.isNotEmpty
                          ? displayName[0].toUpperCase()
                          : '?',
                      style: const TextStyle(
                        color: Color(0xFF1A6BFF),
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayName,
                        style: const TextStyle(
                          color: Color(0xFF2D3748),
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        email,
                        style: const TextStyle(
                          color: Color(0xFF718096),
                          fontSize: 12,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (role.isNotEmpty) ...[
                        const SizedBox(height: 5),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1A6BFF).withOpacity(0.08),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            role,
                            style: const TextStyle(
                              color: Color(0xFF1A6BFF),
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Menu items
          _buildMenuItem(
            icon: Icons.person_outline_rounded,
            label: 'Profile',
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => ProfilePage(user: user)),
              );
            },
          ),

          const Divider(height: 1, color: Color(0xFFF0F0F0)),

          _buildMenuItem(
            icon: Icons.logout_rounded,
            label: 'Sign Out',
            color: const Color(0xFFE53E3E),
            onTap: () {
              Navigator.of(context).pop();
              onLogout();
            },
          ),

          SizedBox(height: MediaQuery.of(context).padding.bottom + 16),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color color = const Color(0xFF2D3748),
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: color == const Color(0xFF2D3748)
                    ? const Color(0xFFF5F6FA)
                    : const Color(0xFFFFF5F5),
              ),
              child: Icon(icon, size: 18, color: color),
            ),
            const SizedBox(width: 14),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 13,
              color: color == const Color(0xFF2D3748)
                  ? const Color(0xFFCBD5E0)
                  : color.withOpacity(0.5),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================
// Logout Confirmation Modal
// ============================
void _showLogoutConfirmModal(BuildContext context) {
  final sessionCubit = context.read<SessionCubit>();

  showDialog(
    context: context,
    barrierDismissible: true,
    barrierColor: Colors.black.withOpacity(0.45),
    builder: (ctx) {
      return TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.88, end: 1.0),
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutBack,
        builder: (_, scale, child) =>
            Transform.scale(scale: scale, child: child),
        child: _LogoutModal(sessionCubit: sessionCubit),
      );
    },
  );
}

// ============================
// Logout Confirmation Modal Widget
// ============================

class _LogoutModal extends StatelessWidget {
  final SessionCubit sessionCubit;

  const _LogoutModal({required this.sessionCubit});

  Future<void> _confirmLogout(BuildContext context) async {
    Navigator.of(context).pop();

    await Future.delayed(const Duration(milliseconds: 150));

    Navigator.of(context).pushAndRemoveUntil(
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

    unawaited(sessionCubit.clearStorageOnly());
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
              "You'll need to sign in again\nto access your app.",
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

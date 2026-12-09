
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../api/schedule_api.dart';
import '../authentication/services/api_client.dart' as auth;
import '../models/schedule.dart';
import '../theme/tanamin_palette.dart';
import 'schedule_history_page.dart';

class SchedulePage extends StatefulWidget {
  const SchedulePage({
    super.key,
    this.refreshTrigger = 0,
    this.onOpenJournal,
  });

  final int refreshTrigger;
  final VoidCallback? onOpenJournal;

  @override
  State<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends State<SchedulePage> {
  late final ScheduleApi _scheduleApi;
  late Future<TodaySchedule> _todayFuture;

  // Task yang sedang diproses API.
  final Set<int> _completingTaskIds = {};

  // Card yang sedang menunggu animasi subtask.
  final Set<String> _pendingRemovalKeys = {};

  // Card yang sedang dianimasikan keluar.
  final Set<String> _removingMissionKeys = {};

  // Card yang sudah selesai dianimasikan.
  final Set<String> _hiddenMissionKeys = {};

  static const Duration _taskAnimationDuration =
      Duration(milliseconds: 450);

  static const Duration _taskSettleDelay =
      Duration(milliseconds: 550);

  static const Duration _cardExitDuration =
      Duration(milliseconds: 850);

  // ==========================================
  // INITIALIZATION & AUTO REFRESH
  // ==========================================

  @override
  void initState() {
    super.initState();

    _scheduleApi = ScheduleApi(
      context.read<auth.ApiClient>(),
    );

    // Ambil data saat halaman pertama kali dibuat.
    _todayFuture = _scheduleApi.getToday();
  }

  @override
  void didUpdateWidget(covariant SchedulePage oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Ambil ulang data setiap kali tab Schedule dibuka.
    if (oldWidget.refreshTrigger != widget.refreshTrigger) {
      _todayFuture = _scheduleApi.getToday();
    }
  }

  // ==========================================
  // MISSION HELPERS
  // ==========================================

  // Membuat identitas unik berdasarkan nama tanaman
  // dan ID task dalam mission.
  String _missionKey(ScheduleMission mission) {
    final taskIds = mission.tasks
        .map((task) => task.id)
        .join('-');

    return '${mission.plantName}:$taskIds';
  }

  bool _isMissionCompleted(ScheduleMission mission) {
    return mission.tasks.isNotEmpty &&
        mission.tasks.every((task) => task.isCompleted);
  }

  // Mengatur visibilitas card tanpa mengubah perhitungan progress.
  bool _shouldShowMission(ScheduleMission mission) {
    final key = _missionKey(mission);

    // Card sudah selesai menjalankan animasi keluar.
    if (_hiddenMissionKeys.contains(key)) {
      return false;
    }

    // Card tetap terlihat selama menunggu atau sedang keluar.
    if (_pendingRemovalKeys.contains(key) ||
        _removingMissionKeys.contains(key)) {
      return true;
    }

    // Mission yang sudah selesai sebelum halaman dibuka
    // tidak perlu ditampilkan lagi.
    return !_isMissionCompleted(mission);
  }

  // ==========================================
  // REFRESH DATA
  // ==========================================

  Future<void> _reloadToday() async {
    if (!mounted) return;

    final future = _scheduleApi.getToday();

    setState(() {
      _todayFuture = future;
    });

    try {
      await future;
    } catch (_) {
      // Error akan ditangani oleh FutureBuilder.
    }
  }

  // ==========================================
  // COMPLETE TASK + ANIMATION
  // ==========================================

  Future<void> _completeTask(
    ScheduleTask task,
    ScheduleMission mission,
  ) async {
    if (task.isCompleted ||
        _completingTaskIds.contains(task.id)) {
      return;
    }

    final missionKey = _missionKey(mission);

    setState(() {
      _completingTaskIds.add(task.id);
    });

    try {
      // 1. Simpan penyelesaian task ke backend.
      final result =
          await _scheduleApi.completeTask(task.id);

      if (!mounted) return;

      // 2. Update status lokal agar animasi subtask berjalan.
      setState(() {
        task.isCompleted = true;

        // Jika seluruh task selesai, card tetap ditampilkan
        // sampai jeda animasi selesai.
        if (_isMissionCompleted(mission)) {
          _pendingRemovalKeys.add(missionKey);
        }
      });

      final allMissionCompleted =
          _isMissionCompleted(mission);

      if (allMissionCompleted) {
        // 3. Tunggu animasi warna subtask selesai.
        await Future.delayed(_taskSettleDelay);

        if (!mounted) return;

        // 4. Mulai animasi card keluar.
        setState(() {
          _removingMissionKeys.add(missionKey);
        });

        // 5. Tunggu animasi card selesai.
        await Future.delayed(_cardExitDuration);

        if (!mounted) return;

        // 6. Hilangkan card dari daftar yang ditampilkan.
        setState(() {
          _pendingRemovalKeys.remove(missionKey);
          _removingMissionKeys.remove(missionKey);
          _hiddenMissionKeys.add(missionKey);
        });
      }

      // 7. Sinkronisasi ulang dengan backend.
      await _reloadToday();

      if (!mounted) return;

      final alreadyCompleted =
          result['already_completed'] == true;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            allMissionCompleted
                ? '${mission.plantName} berhasil dirawat seluruhnya!'
                : alreadyCompleted
                    ? 'Tugas sudah pernah diselesaikan.'
                    : 'Tugas berhasil diselesaikan!',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyelesaikan tugas: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _completingTaskIds.remove(task.id);
        });
      }
    }
  }

  // ==========================================
  // JOURNAL NAVIGATION
  // ==========================================

  void _openJournal() {
    final callback = widget.onOpenJournal;

    if (callback != null) {
      callback();
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Navigasi ke Journal belum diatur.'),
      ),
    );
  }

  // ==========================================
  // HISTORY
  // ==========================================

  void _openHistory() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const CareHistoryPage(),
      ),
    );
  }

  // ==========================================
  // PLANT ICON
  // ==========================================

  IconData _plantIcon(String plantName) {
    final name = plantName.toLowerCase();

    if (name.contains('cabai')) {
      return Icons.local_florist;
    }

    if (name.contains('labu')) {
      return Icons.eco;
    }

    if (name.contains('tomat')) {
      return Icons.spa;
    }

    return Icons.grass;
  }

  // ==========================================
  // MAIN BUILD
  // ==========================================

  @override
  State<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends State<SchedulePage> {
  late final List<ScheduleMission> _schedules = mockMissions;
  final Set<String> _animatingPlants = {};
  final Map<String, GlobalKey<AnimatedListState>> _taskListKeys = {};
  final Map<String, List<ScheduleTask>> _originalTaskOrder = {};

  @override
  void initState() {
    super.initState();

    for (final mission in _schedules) {
      _taskListKeys[mission.plantName] =
          GlobalKey<AnimatedListState>();

      _originalTaskOrder[mission.plantName] =
          List<ScheduleTask>.from(mission.tasks);
    }
  }

  int get _totalTasks {
    return _schedules.fold(
      0,
      (total, mission) => total + mission.tasks.length,
    );
  }

  int get _completedTasks {
    return _schedules.fold(
      0,
      (total, mission) =>
          total + mission.tasks.where((task) => task.isCompleted).length,
    );
  }

  double get _progress {
    if (_totalTasks == 0) return 0;
    return _completedTasks / _totalTasks;
  }

  Future<void> _toggleTask(
    ScheduleTask task,
    String plantName,
  ) async {
    if (_animatingPlants.contains(plantName)) return;

    final mission = _schedules.firstWhere(
      (m) => m.plantName == plantName,
    );

    setState(() {
      _animatingPlants.add(plantName);
      task.isCompleted = !task.isCompleted;
    });

    // Tunggu animasi perubahan warna selesai.
    await Future.delayed(
      const Duration(milliseconds: 650),
    );

    if (!mounted) return;

    final oldIndex = mission.tasks.indexOf(task);

    // Susun ulang: pending dahulu, completed kemudian.
    final sortedTasks = List<ScheduleTask>.from(mission.tasks);

    final originalOrder = _originalTaskOrder[plantName]!;

    sortedTasks.sort((a, b) {
      if (a.isCompleted != b.isCompleted) {
        return a.isCompleted ? 1 : -1;
      }

      return originalOrder.indexOf(a).compareTo(
        originalOrder.indexOf(b),
      );
    });

    final newIndex = sortedTasks.indexOf(task);

    if (oldIndex != newIndex) {
      final listKey = _taskListKeys[plantName]!;

      // Keluarkan task dari posisi lama.
      setState(() {
        mission.tasks.removeAt(oldIndex);
      });

      listKey.currentState?.removeItem(
        oldIndex,
        (context, animation) {
          return _buildRemovingTask(task, animation);
        },
        duration: const Duration(milliseconds: 350),
      );

      // Masukkan task ke posisi baru.
      await Future.delayed(
        const Duration(milliseconds: 100),
      );

      if (!mounted) return;

      setState(() {
        mission.tasks.insert(newIndex, task);
      });

      listKey.currentState?.insertItem(
        newIndex,
        duration: const Duration(milliseconds: 350),
      );

      await Future.delayed(
        const Duration(milliseconds: 350),
      );
    }

    if (!mounted) return;

    setState(() {
      _animatingPlants.remove(plantName);
    });
  }
  Widget _buildRemovingTask(
    ScheduleTask task,
    Animation<double> animation,
  ) {
    return SizeTransition(
      sizeFactor: animation,
      axisAlignment: -1,
      child: FadeTransition(
        opacity: animation,
        child: _buildTaskRow(
          task,
          '',
        ),
      ),
    );
  }

  void _openHistory() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Riwayat perawatan belum tersedia.'),
      ),
    );
  }

  IconData _plantIcon(String plantName) {
    final name = plantName.toLowerCase();

    if (name.contains('cabai')) return Icons.local_florist;
    if (name.contains('labu')) return Icons.eco;
    if (name.contains('tomat')) return Icons.spa;

    return Icons.grass;
  }

  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9F5),
      body: SafeArea(
        child: FutureBuilder<TodaySchedule>(
          key: ValueKey(widget.refreshTrigger),
          future: _todayFuture,
          builder: (context, snapshot) {
            // Loading state.
            if (snapshot.connectionState ==
                    ConnectionState.waiting &&
                !snapshot.hasData) {
              return const Center(
                child: CircularProgressIndicator(
                  color: TanaminColors.forest,
                ),
              );
            }

            // Error state.
            if (snapshot.hasError) {
              return _buildErrorState(snapshot.error);
            }

            if (!snapshot.hasData) {
              return const Center(
                child: Text('Data jadwal tidak tersedia.'),
              );
            }

            final todaySchedule = snapshot.data!;

            // Semua mission dari backend.
            // Jangan menghapus data dari list ini untuk progress.
            final allSchedules = todaySchedule.missions;

            // Hitung total seluruh task.
            final totalTasks = allSchedules.fold<int>(
              0,
              (total, mission) =>
                  total + mission.tasks.length,
            );

            // Hitung semua task yang sudah selesai.
            final completedTasks = allSchedules.fold<int>(
              0,
              (total, mission) =>
                  total +
                  mission.tasks.where(
                    (task) => task.isCompleted,
                  ).length,
            );

            final progress = totalTasks == 0
                ? 0.0
                : completedTasks / totalTasks;

            // Hindari menganggap 0/0 sebagai 100%.
            final allTasksCompleted =
                totalTasks > 0 &&
                completedTasks == totalTasks;

            // Filter hanya untuk tampilan card.
            // Tidak digunakan untuk menghitung progress.
            final visibleSchedules = allSchedules
                .where(_shouldShowMission)
                .toList();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header dan progress card dibuat bertumpuk.
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    _buildHeader(),

                    Positioned(
                      left: 20,
                      right: 20,
                      bottom: -70,
                      child: _buildProgressCard(
                        totalTasks: totalTasks,
                        completedTasks: completedTasks,
                        progress: progress,
                        needsPlant: todaySchedule.needsPlant,
                      ),
                    ),
                  ],
                ),

                // Memberikan ruang untuk floating progress card.
                const SizedBox(height: 94),

                // Area tugas tetap menjadi satu-satunya area scroll.
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _reloadToday,
                    color: TanaminColors.forest,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.zero,
                      children: [
                        _buildSectionHeader(),

                        if (todaySchedule.needsPlant)
                          _buildNoPlantState()
                        else if (visibleSchedules.isEmpty)
                          Padding(
                            padding: const EdgeInsets.all(32),
                            child: Center(
                              child: Text(
                                allTasksCompleted
                                    ? 'Kamu telah menyelesaikan semua tugas hari ini. '
                                        'Datang lagi besok yaa! 🌱'
                                    : 'Belum ada jadwal perawatan hari ini.',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.black54,
                                  fontSize: 14,
                                  height: 1.5,
                                ),
                              ),
                            ),
                          )
                        else
                          ...visibleSchedules.map(
                            _buildAnimatedPlantCard,
                          ),

                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // ==========================================
  // ERROR STATE
  // ==========================================

  Widget _buildErrorState(Object? error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off,
              size: 48,
              color: Colors.redAccent,
            ),
            const SizedBox(height: 12),
            const Text(
              'Gagal mengambil jadwal.',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '$error',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _reloadToday,
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // NO PLANT STATE
  // ==========================================

  Widget _buildNoPlantState() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 48, 28, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 68,
            height: 68,
            decoration: const BoxDecoration(
              color: Color(0xFFEAF2E8),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.menu_book_outlined,
              size: 32,
              color: TanaminColors.forest,
            ),
          ),

          const SizedBox(height: 18),

          const Text(
            'Belum ada tanaman di Jurnal',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: TanaminColors.deepForest,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Tambahkan tanaman ke Jurnal terlebih dahulu '
            'agar kami bisa membuat jadwal perawatan harianmu.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              height: 1.5,
              color: Colors.black54,
            ),
          ),

          const SizedBox(height: 20),

          ElevatedButton.icon(
            onPressed: _openJournal,
            icon: const Icon(Icons.add),
            label: const Text('Buka Jurnal'),
            style: ElevatedButton.styleFrom(
              backgroundColor: TanaminColors.forest,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 13,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // HEADER TANAMIN
  // ==========================================

  Widget _buildHeader() {
    return SizedBox(
      height: 182,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: ClipPath(
              clipper: _HeaderCurveClipper(),
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      TanaminColors.deepForest,
                      TanaminColors.forest,
                    ],
                  ),
                ),
                child: Stack(
                  children: [
                    // Lingkaran dekorasi kanan atas.
                    Positioned(
                      right: -48,
                      top: -58,
                      child: _decorCircle(
                        176,
                        Colors.white.withValues(alpha: 0.06),
                      ),
                    ),

                    // Lingkaran dekorasi kiri bawah.
                    Positioned(
                      left: -40,
                      bottom: -60,
                      child: _decorCircle(
                        148,
                        TanaminColors.sage.withValues(alpha: 0.16),
                      ),
                    ),

                    // Konten header.
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        20, 16, 12, 30,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Tinggi 48 px agar posisi teks
                          // sama dengan header Kebunku.
                          SizedBox(
                            height: 48,
                            child: Row(
                              crossAxisAlignment:
                                  CrossAxisAlignment.center,
                              children: [
                                _brandMark(),

                                const SizedBox(width: 10),

                                const Text(
                                  'Tanamin',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.2,
                                    color: Colors.white,
                                  ),
                                ),

                                const Spacer(),
                              ],
                            ),
                          ),

                          const SizedBox(height: 8),

                          const Text(
                            'Jadwal Perawatan',
                            style: TextStyle(
                              fontSize: 28,
                              height: 1.1,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.4,
                              color: Colors.white,
                            ),
                          ),

                          const SizedBox(height: 6),

                          Text(
                            'Pastikan tanamanmu tetap terawat hari ini.',
                            style: TextStyle(
                              fontSize: 13.5,
                              height: 1.4,
                              color: Colors.white.withValues(
                                alpha: 0.82,
                              ),
                            ),
                          ),
                        ],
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
  }

  Widget _decorCircle(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }

  Widget _brandMark() {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(11),
      ),
      child: const Icon(
        Icons.eco_outlined,
        size: 20,
        color: Colors.white,
      ),
    );
  }

  // ==========================================
  // PROGRESS CARD
  // ==========================================

  Widget _buildProgressCard({
    required int totalTasks,
    required int completedTasks,
    required double progress,
    required bool needsPlant,
  }) {
    return Container(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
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
                'Progres Hari Ini',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '${(progress * 100).round()}%',
                style: const TextStyle(
                  color: TanaminColors.forest,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: const Color(0xFFE8EEE7),
              valueColor:
                  const AlwaysStoppedAnimation<Color>(
                TanaminColors.forest,
              ),
            ),
          ),

          const SizedBox(height: 12),

          Text(
            needsPlant
                ? 'Tambahkan tanaman ke Jurnal untuk memulai.'
                : '$completedTasks dari $totalTasks tugas selesai',
            style: const TextStyle(
              color: Colors.black54,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // SECTION HEADER
  // ==========================================

  Widget _buildSectionHeader() {
    return Container(
      color: const Color(0xFFF7F9F5),
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 12,
      ),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              'Tugas Hari Ini',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          TextButton(
            onPressed: _openHistory,
            child: const Text(
              'Riwayat Perawatan',
              style: TextStyle(
                color: TanaminColors.forest,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // ANIMATED PLANT CARD
  // ==========================================

  Widget _buildAnimatedPlantCard(ScheduleMission mission) {
    final missionKey = _missionKey(mission);

    final isRemoving =
        _removingMissionKeys.contains(missionKey);

    return TweenAnimationBuilder<double>(
      key: ValueKey(missionKey),
      tween: Tween<double>(
        begin: 1.0,
        end: isRemoving ? 0.0 : 1.0,
      ),
      duration: const Duration(milliseconds: 850),
      curve: Curves.easeInOutCubic,
      builder: (context, value, child) {
        return ClipRect(
          child: Align(
            alignment: Alignment.topCenter,
            heightFactor: value,
            child: Opacity(
              opacity: value,
              child: Transform.translate(
                offset: Offset(
                  120 * (1 - value),
                  0,
                ),
                child: child,
              ),
            ),
          ),
        );
      },
      child: _buildPlantCard(mission),
    );
  }

  // ==========================================
  // PLANT CARD
  // ==========================================

  Widget _buildPlantCard(ScheduleMission mission) {
    final completed = mission.tasks
        .where((task) => task.isCompleted)
        .length;

    return Container(
      margin: const EdgeInsets.fromLTRB(
        20, 8, 20, 12,
      ),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF2E8),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  _plantIcon(mission.plantName),
                  color: TanaminColors.forest,
                  size: 24,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Text(
                  mission.plantName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              Text(
                '$completed/${mission.tasks.length}',
                style: const TextStyle(
                  color: TanaminColors.forest,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),
          const Divider(height: 1),
          const SizedBox(height: 8),

          Column(
            children: mission.tasks.map((task) {
              return _buildTaskRow(task, mission);
            }).toList(),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // TASK ROW
  // ==========================================

  Widget _buildTaskRow(
    ScheduleTask task,
    ScheduleMission mission,
  ) {
    final isCompleting =
        _completingTaskIds.contains(task.id);

    return GestureDetector(
      onTap: task.isCompleted || isCompleting
          ? null
          : () => _completeTask(task, mission),
      child: AnimatedContainer(
        duration: _taskAnimationDuration,
        curve: Curves.easeInOut,
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 9,
        ),
        decoration: BoxDecoration(
          color: task.isCompleted
              ? const Color(0xFFE2F1E3)
              : Colors.white,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Checkbox(
              value: task.isCompleted,
              activeColor: TanaminColors.forest,
              onChanged: task.isCompleted || isCompleting
                  ? null
                  : (_) => _completeTask(task, mission),
            ),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.taskTypeLabel,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      decoration: task.isCompleted
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                      color: task.isCompleted
                          ? Colors.black38
                          : Colors.black87,
                    ),
                  ),

                  const SizedBox(height: 3),

                  Text(
                    isCompleting
                        ? 'Menyimpan...'
                        : task.isCompleted
                            ? 'Selesai'
                            : 'Belum selesai',
                    style: const TextStyle(
                      color: Colors.black45,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),

            if (task.isCompleted)
              const Icon(
                Icons.check_circle,
                color: TanaminColors.forest,
                size: 19,
              )
            else if (isCompleting)
              const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: TanaminColors.forest,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// HEADER CURVE
// ==========================================

class _HeaderCurveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    return Path()
      ..lineTo(0, size.height - 26)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height + 20,
        size.width,
        size.height - 26,
      )
      ..lineTo(size.width, 0)
      ..close();
  }

  @override
  bool shouldReclip(
    covariant CustomClipper<Path> oldClipper,
  ) {
    return false;
  }
}

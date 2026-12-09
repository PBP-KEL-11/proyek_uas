
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../api/schedule_api.dart';
import '../authentication/services/api_client.dart' as auth;
import '../models/schedule.dart';
import '../theme/tanamin_palette.dart';

class SchedulePage extends StatefulWidget {
  const SchedulePage({super.key});

  @override
  State<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends State<SchedulePage> {
  late final ScheduleApi _scheduleApi;
  late Future<TodaySchedule> _todayFuture;

  final Set<int> _completingTaskIds = {};

  @override
  void initState() {
    super.initState();

    _scheduleApi = ScheduleApi(
      context.read<auth.ApiClient>(),
    );

    _todayFuture = _scheduleApi.getToday();
  }

  // Mengambil ulang jadwal dari backend.
  Future<void> _reloadToday() async {
    if (!mounted) return;

    final future = _scheduleApi.getToday();

    setState(() {
      _todayFuture = future;
    });

    try {
      await future;
    } catch (_) {
      // Error akan ditampilkan melalui FutureBuilder.
    }
  }

  // Menyelesaikan tugas melalui API Django.
  Future<void> _completeTask(ScheduleTask task) async {
    if (task.isCompleted ||
        _completingTaskIds.contains(task.id)) {
      return;
    }

    setState(() {
      _completingTaskIds.add(task.id);
    });

    try {
      final result = await _scheduleApi.completeTask(task.id);

      if (!mounted) return;

      await _reloadToday();

      if (!mounted) return;

      final alreadyCompleted =
          result['already_completed'] == true;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            alreadyCompleted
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

  void _openHistory() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Riwayat perawatan belum tersedia.'),
      ),
    );
  }

  // Menentukan ikon berdasarkan nama tanaman.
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9F5),
      body: SafeArea(
        child: FutureBuilder<TodaySchedule>(
          future: _todayFuture,
          builder: (context, snapshot) {
            // Loading state.
            if (snapshot.connectionState == ConnectionState.waiting &&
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

            final schedules = snapshot.data!.missions;

            final totalTasks = schedules.fold<int>(
              0,
              (total, mission) =>
                  total + mission.tasks.length,
            );

            final completedTasks = schedules.fold<int>(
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

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ===================================
                // FIXED AREA
                // Tidak ikut bergerak saat scrolling.
                // ===================================

                _buildHeader(),

                _buildProgressCard(
                  totalTasks: totalTasks,
                  completedTasks: completedTasks,
                  progress: progress,
                ),

                // ===================================
                // SCROLLABLE AREA
                // Hanya bagian ini yang bisa di-scroll.
                // ===================================

                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _reloadToday,
                    color: TanaminColors.forest,
                    child: ListView(
                      physics:
                          const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.zero,
                      children: [
                        _buildSectionHeader(),

                        if (schedules.isEmpty)
                          const Padding(
                            padding: EdgeInsets.all(32),
                            child: Center(
                              child: Text(
                                'Belum ada jadwal perawatan hari ini.',
                                textAlign: TextAlign.center,
                              ),
                            ),
                          )
                        else
                          ...schedules.map(_buildPlantCard),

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
  // HEADER TANAMIN
  // ==========================================

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        24, 24, 24, 30,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            TanaminColors.deepForest,
            TanaminColors.forest,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(28),
        ),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tanamin',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 12),
          Text(
            'Jadwal Perawatan',
            style: TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Pastikan tanamanmu tetap terawat hari ini.',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 13,
            ),
          ),
        ],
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
  }) {
    return Container(
      margin: const EdgeInsets.fromLTRB(
        20, 20, 20, 16,
      ),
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
            '$completedTasks dari $totalTasks tugas selesai',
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

          // Daftar tugas tanpa AnimatedList.
          Column(
            children: mission.tasks.map((task) {
              return _buildTaskRow(task);
            }).toList(),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // TASK ROW
  // ==========================================

  Widget _buildTaskRow(ScheduleTask task) {
    final isCompleting =
        _completingTaskIds.contains(task.id);

    return GestureDetector(
      onTap: task.isCompleted || isCompleting
          ? null
          : () => _completeTask(task),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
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
                  : (_) => _completeTask(task),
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

import 'package:flutter/material.dart';

import '../models/schedule.dart';
import '../models/schedule_mock.dart';
import '../theme/tanamin_palette.dart';

class SchedulePage extends StatefulWidget {
  const SchedulePage({super.key});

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
        child: Column(
          children: [
            // Bagian atas: tidak ikut scroll
            _buildHeader(),
            _buildProgressCard(),
            _buildSectionHeader(),

            // Bagian bawah: hanya daftar tanaman yang scroll
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.only(bottom: 24),
                itemCount: _schedules.length,
                itemBuilder: (context, index) {
                  final mission = _schedules[index];
                  return _buildPlantCard(mission);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }


  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 30),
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

  Widget _buildProgressCard() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 20, 20, 16),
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
                '${(_progress * 100).round()}%',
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
              value: _progress,
              minHeight: 10,
              backgroundColor: const Color(0xFFE8EEE7),
              valueColor: const AlwaysStoppedAnimation<Color>(
                TanaminColors.forest,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '$_completedTasks dari $_totalTasks tugas selesai',
            style: const TextStyle(
              color: Colors.black54,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader() {
    return Container(
      color: const Color(0xFFF7F9F5),
      padding: const EdgeInsets.symmetric(horizontal: 20),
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

  Widget _buildPlantCard(ScheduleMission mission) {
    final completed = mission.tasks
        .where((task) => task.isCompleted)
        .length;

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 8, 20, 12),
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
          SizedBox(
            child: AnimatedList(
              key: _taskListKeys[mission.plantName],
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              initialItemCount: mission.tasks.length,
              itemBuilder: (context, index, animation) {
                final task = mission.tasks[index];

                return SizeTransition(
                  sizeFactor: animation,
                  axisAlignment: -1,
                  child: FadeTransition(
                    opacity: animation,
                    child: _buildTaskRow(
                      task,
                      mission.plantName,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  
  Widget _buildTaskRow(ScheduleTask task, String plantName) {
    final isLocked = _animatingPlants.contains(plantName);

    return IgnorePointer(
      ignoring: isLocked,
      child: GestureDetector(
        onTap: () => _toggleTask(task, plantName),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 650),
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
                onChanged: (_) => _toggleTask(task, plantName),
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
                      task.isCompleted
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
                ),
            ],
          ),
        ),
      ),
    );
  }
}


// class _SectionHeaderDelegate extends SliverPersistentHeaderDelegate {
//   final Widget child;

//   _SectionHeaderDelegate({required this.child});

//   @override
//   double get minExtent => 58;

//   @override
//   double get maxExtent => 58;

//   @override
//   Widget build(
//     BuildContext context,
//     double shrinkOffset,
//     bool overlapsContent,
//   ) {
//     return child;
//   }

//   @override
//   bool shouldRebuild(covariant _SectionHeaderDelegate oldDelegate) {
//     return oldDelegate.child != child;
//   }
// }

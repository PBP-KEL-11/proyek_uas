
import 'schedule.dart';

final List<ScheduleMission> mockMissions = [
  ScheduleMission(
    plantName: 'Cabai',
    tasks: [
      ScheduleTask.fromMock(
        id: 1,
        plantName: 'Cabai',
        taskType: 'SIRAM',
        taskTypeLabel: 'Siram Air',
        isCompleted: true,
      ),
      ScheduleTask.fromMock(
        id: 2,
        plantName: 'Cabai',
        taskType: 'PUPUK',
        taskTypeLabel: 'Beri Pupuk',
        isCompleted: false,
      ),
      ScheduleTask.fromMock(
        id: 3,
        plantName: 'Cabai',
        taskType: 'POT',
        taskTypeLabel: 'Ganti Pot',
        isCompleted: false,
      ),
      ScheduleTask.fromMock(
        id: 4,
        plantName: 'Cabai',
        taskType: 'PANTAU',
        taskTypeLabel: 'Cek Hama',
        isCompleted: false,
      ),
    ],
    done: 1,
    total: 4,
    percent: 25,
    isComplete: false,
  ),
  ScheduleMission(
    plantName: 'Labu',
    tasks: [
      ScheduleTask.fromMock(
        id: 5,
        plantName: 'Labu',
        taskType: 'SIRAM',
        taskTypeLabel: 'Siram Air',
        isCompleted: false,
      ),
      ScheduleTask.fromMock(
        id: 6,
        plantName: 'Labu',
        taskType: 'PUPUK',
        taskTypeLabel: 'Beri Pupuk',
        isCompleted: false,
      ),
      ScheduleTask.fromMock(
        id: 7,
        plantName: 'Labu',
        taskType: 'POT',
        taskTypeLabel: 'Ganti Pot',
        isCompleted: false,
      ),
      ScheduleTask.fromMock(
        id: 8,
        plantName: 'Labu',
        taskType: 'PANTAU',
        taskTypeLabel: 'Cek Hama',
        isCompleted: false,
      ),
    ],
    done: 0,
    total: 4,
    percent: 0,
    isComplete: false,
  ),
];

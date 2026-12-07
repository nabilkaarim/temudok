import 'package:equatable/equatable.dart';

enum SlotStatus { available, almostFull, full }

class ScheduleSlot extends Equatable {
  final int id;
  final int doctorId;
  final DateTime date;
  final String startTime;
  final String endTime;
  final SlotStatus status;
  final int quota;
  final int booked;

  const ScheduleSlot({
    required this.id,
    required this.doctorId,
    required this.date,
    required this.startTime,
    required this.endTime,
    this.status = SlotStatus.available,
    this.quota = 1,
    this.booked = 0,
  });

  bool get isAvailable => status != SlotStatus.full;

  ScheduleSlot copyWith({
    int? id,
    int? doctorId,
    DateTime? date,
    String? startTime,
    String? endTime,
    SlotStatus? status,
    int? quota,
    int? booked,
  }) {
    return ScheduleSlot(
      id: id ?? this.id,
      doctorId: doctorId ?? this.doctorId,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      status: status ?? this.status,
      quota: quota ?? this.quota,
      booked: booked ?? this.booked,
    );
  }

  @override
  List<Object?> get props => [
        id,
        doctorId,
        date,
        startTime,
        endTime,
        status,
        quota,
        booked,
      ];
}

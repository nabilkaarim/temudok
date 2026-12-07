import 'package:equatable/equatable.dart';

enum BookingStatus {
  pendingPayment,
  waitingConfirmation,
  confirmed,
  ongoing,
  completed,
  cancelled,
}

enum BookingType { offline, online }

class Booking extends Equatable {
  final String id;
  final String bookingCode;
  final int patientId;
  final int doctorId;
  final String doctorName;
  final String poliName;
  final DateTime date;
  final String time;
  final BookingStatus status;
  final BookingType type;
  final String? complaint;
  final DateTime createdAt;
  final int price;
  final int bookingFee;
  final int paidAmount;

  const Booking({
    required this.id,
    required this.bookingCode,
    required this.patientId,
    required this.doctorId,
    required this.doctorName,
    required this.poliName,
    required this.date,
    required this.time,
    required this.status,
    required this.type,
    this.complaint,
    required this.createdAt,
    this.price = 0,
    this.bookingFee = 0,
    this.paidAmount = 0,
  });

  bool get isActive =>
      status == BookingStatus.pendingPayment ||
      status == BookingStatus.waitingConfirmation ||
      status == BookingStatus.confirmed ||
      status == BookingStatus.ongoing;

  bool get isCompleted => status == BookingStatus.completed;

  bool get isCancelled => status == BookingStatus.cancelled;

  Booking copyWith({
    String? id,
    String? bookingCode,
    int? patientId,
    int? doctorId,
    String? doctorName,
    String? poliName,
    DateTime? date,
    String? time,
    BookingStatus? status,
    BookingType? type,
    String? complaint,
    DateTime? createdAt,
    int? price,
    int? bookingFee,
    int? paidAmount,
  }) {
    return Booking(
      id: id ?? this.id,
      bookingCode: bookingCode ?? this.bookingCode,
      patientId: patientId ?? this.patientId,
      doctorId: doctorId ?? this.doctorId,
      doctorName: doctorName ?? this.doctorName,
      poliName: poliName ?? this.poliName,
      date: date ?? this.date,
      time: time ?? this.time,
      status: status ?? this.status,
      type: type ?? this.type,
      complaint: complaint ?? this.complaint,
      createdAt: createdAt ?? this.createdAt,
      price: price ?? this.price,
      bookingFee: bookingFee ?? this.bookingFee,
      paidAmount: paidAmount ?? this.paidAmount,
    );
  }

  @override
  List<Object?> get props => [
        id,
        bookingCode,
        patientId,
        doctorId,
        doctorName,
        poliName,
        date,
        time,
        status,
        type,
        complaint,
        createdAt,
        price,
        bookingFee,
        paidAmount,
      ];
}

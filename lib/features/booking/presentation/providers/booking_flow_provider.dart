import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/models/poli.dart';
import '../../../../shared/models/doctor.dart';
import '../../../../shared/models/schedule_slot.dart';
import '../../../../shared/models/booking.dart';

class BookingFlowState {
  final Poli? selectedPoli;
  final Doctor? selectedDoctor;
  final ScheduleSlot? selectedSlot;
  final String? complaint;
  final Booking? confirmedBooking;

  const BookingFlowState({
    this.selectedPoli,
    this.selectedDoctor,
    this.selectedSlot,
    this.complaint,
    this.confirmedBooking,
  });

  BookingFlowState copyWith({
    Poli? selectedPoli,
    Doctor? selectedDoctor,
    ScheduleSlot? selectedSlot,
    String? complaint,
    Booking? confirmedBooking,
    bool clearPoli = false,
    bool clearDoctor = false,
    bool clearSlot = false,
    bool clearComplaint = false,
    bool clearConfirmedBooking = false,
  }) {
    return BookingFlowState(
      selectedPoli: clearPoli ? null : selectedPoli ?? this.selectedPoli,
      selectedDoctor:
          clearDoctor ? null : selectedDoctor ?? this.selectedDoctor,
      selectedSlot: clearSlot ? null : selectedSlot ?? this.selectedSlot,
      complaint: clearComplaint ? null : complaint ?? this.complaint,
      confirmedBooking: clearConfirmedBooking
          ? null
          : confirmedBooking ?? this.confirmedBooking,
    );
  }

  bool get canSelectDoctor => selectedPoli != null;
  bool get canSelectSchedule => selectedDoctor != null;
  bool get canFillData => selectedSlot != null;
  bool get canConfirm => selectedSlot != null;
}

class BookingFlowNotifier extends StateNotifier<BookingFlowState> {
  BookingFlowNotifier() : super(const BookingFlowState());

  void selectPoli(Poli poli) {
    state = state.copyWith(
      selectedPoli: poli,
      clearDoctor: true,
      clearSlot: true,
    );
  }

  void selectDoctor(Doctor doctor) {
    state = state.copyWith(
      selectedDoctor: doctor,
      clearSlot: true,
    );
  }

  void selectSlot(ScheduleSlot slot) {
    state = state.copyWith(selectedSlot: slot);
  }

  void setComplaint(String? complaint) {
    state = state.copyWith(complaint: complaint);
  }

  Booking confirmBooking({required int patientId}) {
    final now = DateTime.now();
    final bookingCode =
        'JD-${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-${now.millisecond.toString().padLeft(3, '0')}';

    final booking = Booking(
      id: 'bk-${DateTime.now().millisecondsSinceEpoch}-${Random().nextInt(9999)}',
      bookingCode: bookingCode,
      patientId: patientId,
      doctorId: state.selectedDoctor!.id,
      doctorName: state.selectedDoctor!.name,
      poliName: state.selectedPoli!.name,
      date: state.selectedSlot!.date,
      time: state.selectedSlot!.startTime,
      status: BookingStatus.waitingConfirmation,
      type: BookingType.offline,
      complaint: state.complaint,
      createdAt: now,
      price: state.selectedDoctor!.priceOffline,
      bookingFee: 50000,
      paidAmount: 50000,
    );

    state = state.copyWith(confirmedBooking: booking);
    return booking;
  }

  void reset() {
    state = const BookingFlowState();
  }
}

final bookingFlowProvider =
    StateNotifierProvider<BookingFlowNotifier, BookingFlowState>((ref) {
  return BookingFlowNotifier();
});

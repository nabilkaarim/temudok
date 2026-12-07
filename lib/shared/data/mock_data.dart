import '../models/poli.dart';
import '../models/doctor.dart';
import '../models/schedule_slot.dart';
import '../models/booking.dart';
import '../models/patient.dart';

final mockPoliList = <Poli>[
  const Poli(
    id: 1,
    name: 'Poli Umum',
    description: 'Layanan kesehatan dasar dan konsultasi pencegahan penyakit.',
    iconName: 'stethoscope',
    imageAsset: 'assets/images/poli_umum.jpg',
  ),
  const Poli(
    id: 2,
    name: 'Poli Gigi',
    description:
        'Pemeriksaan rutin, pembersihan karang, dan perawatan gigi estetika.',
    iconName: 'dentistry',
    imageAsset: 'assets/images/poli_gigi.jpg',
  ),
  const Poli(
    id: 3,
    name: 'Poli Anak',
    description:
        'Konsultasi tumbuh kembang, imunisasi, dan perawatan pediatrik.',
    iconName: 'child_care',
    imageAsset: 'assets/images/poli_anak.jpg',
  ),
  const Poli(
    id: 4,
    name: 'Poli Penyakit Dalam',
    description: 'Diagnosis dan pengobatan penyakit organ dalam dewasa.',
    iconName: 'monitor_heart',
    imageAsset: 'assets/images/poli_penyakit_dalam.webp',
  ),
  const Poli(
    id: 5,
    name: 'Poli Mata',
    description: 'Pemeriksaan kesehatan mata dan gangguan penglihatan.',
    iconName: 'visibility',
    imageAsset: 'assets/images/poli_mata.jpg',
  ),
];

final mockDoctorList = <Doctor>[
  const Doctor(
    id: 1,
    name: 'dr. Andi Wijaya',
    poliId: 1,
    specialization: 'Dokter Umum',
    scheduleSummary: 'Senin–Jumat, 08:00–14:00',
    rating: 4.8,
    priceOffline: 120000,
    priceOnline: 100000,
    photoAsset: 'assets/images/dokter_andi_wijaya.png',
  ),
  const Doctor(
    id: 2,
    name: 'dr. Siti Rahayu',
    poliId: 1,
    specialization: 'Dokter Umum',
    scheduleSummary: 'Senin–Jumat, 15:00–20:00',
    rating: 4.7,
    priceOffline: 120000,
    priceOnline: 100000,
    photoAsset: 'assets/images/dokter_siti_rahayu.jpg',
  ),
  const Doctor(
    id: 3,
    name: 'drg. Budi Santoso',
    poliId: 2,
    specialization: 'Dokter Gigi',
    scheduleSummary: 'Selasa & Kamis, 09:00–16:00',
    rating: 4.9,
    priceOffline: 200000,
    priceOnline: 150000,
    photoAsset: 'assets/images/dokter_budi_santoso.jpg',
  ),
  const Doctor(
    id: 4,
    name: 'dr. Dewi Lestari, Sp.A',
    poliId: 3,
    specialization: 'Dokter Anak',
    scheduleSummary: 'Senin–Rabu, 08:00–14:00',
    rating: 4.9,
    priceOffline: 250000,
    priceOnline: 200000,
    photoAsset: 'assets/images/dokter_dewi_lestari.jpg',
  ),
  const Doctor(
    id: 5,
    name: 'dr. Eko Prasetyo, Sp.PD',
    poliId: 4,
    specialization: 'Spesialis Penyakit Dalam',
    scheduleSummary: 'Jumat, 08:00–12:00',
    rating: 4.6,
    priceOffline: 300000,
    priceOnline: 250000,
    photoAsset: 'assets/images/dokter_eko_prasetyo.avif',
  ),
  const Doctor(
    id: 6,
    name: 'dr. Farida Nuraini, Sp.M',
    poliId: 5,
    specialization: 'Spesialis Mata',
    scheduleSummary: 'Senin & Kamis, 10:00–15:00',
    rating: 4.8,
    priceOffline: 280000,
    priceOnline: 220000,
    photoAsset: 'assets/images/dokter_farida_nuraini.jpg',
  ),
];

List<ScheduleSlot> generateMockSlots(int doctorId, DateTime startDate) {
  final slots = <ScheduleSlot>[];
  var id = doctorId * 1000;

  for (int day = 0; day < 14; day++) {
    final date = startDate.add(Duration(days: day));
    final isWeekend =
        date.weekday == DateTime.saturday || date.weekday == DateTime.sunday;
    if (isWeekend) continue;

    const startHour = 8;
    const endHour = 16;

    for (int hour = startHour; hour < endHour; hour++) {
      for (int minute = 0; minute < 60; minute += 30) {
        final timeStr =
            '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
        final endMinute = minute + 30;
        final endHourStr = endMinute == 60
            ? '${(hour + 1).toString().padLeft(2, '0')}:00'
            : '${hour.toString().padLeft(2, '0')}:${endMinute.toString().padLeft(2, '0')}';

        final sameDay = date.year == DateTime.now().year &&
            date.month == DateTime.now().month &&
            date.day == DateTime.now().day;
        final slotDateTime = DateTime(
          date.year,
          date.month,
          date.day,
          hour,
          minute,
        );
        final isPast = sameDay && slotDateTime.isBefore(DateTime.now());
        if (isPast) continue;

        final booked = (id % 5 == 0) ? 1 : 0;
        final status = booked == 1 ? SlotStatus.full : SlotStatus.available;

        slots.add(ScheduleSlot(
          id: id++,
          doctorId: doctorId,
          date: date,
          startTime: timeStr,
          endTime: endHourStr,
          status: status,
          quota: 1,
          booked: booked,
        ));
      }
    }
  }

  return slots;
}

const mockPatient = Patient(
  id: 1,
  name: 'Budi Setiawan',
  phone: '081234567890',
  email: 'budi.setiawan@email.com',
  dateOfBirth: '1990-05-15',
  gender: 'Laki-laki',
  address: 'Jl. Mawar No. 10, Jakarta',
);

final mockBookingList = <Booking>[
  Booking(
    id: 'b1',
    bookingCode: 'JD-20250701-001',
    patientId: 1,
    doctorId: 1,
    doctorName: 'dr. Andi Wijaya',
    poliName: 'Poli Umum',
    date: DateTime.now().add(const Duration(days: 2)),
    time: '09:00',
    status: BookingStatus.waitingConfirmation,
    type: BookingType.offline,
    complaint: 'Demam dan sakit kepala',
    createdAt: DateTime.now().subtract(const Duration(days: 5)),
    price: 120000,
    bookingFee: 50000,
    paidAmount: 50000,
  ),
  Booking(
    id: 'b2',
    bookingCode: 'JD-20250620-002',
    patientId: 1,
    doctorId: 3,
    doctorName: 'drg. Budi Santoso',
    poliName: 'Poli Gigi',
    date: DateTime.now().subtract(const Duration(days: 10)),
    time: '10:00',
    status: BookingStatus.completed,
    type: BookingType.offline,
    complaint: 'Sakit gigi berlubang',
    createdAt: DateTime.now().subtract(const Duration(days: 15)),
    price: 200000,
    bookingFee: 50000,
    paidAmount: 200000,
  ),
  Booking(
    id: 'b3',
    bookingCode: 'JD-20250615-003',
    patientId: 1,
    doctorId: 2,
    doctorName: 'dr. Siti Rahayu',
    poliName: 'Poli Umum',
    date: DateTime.now().subtract(const Duration(days: 20)),
    time: '15:30',
    status: BookingStatus.cancelled,
    type: BookingType.offline,
    complaint: 'Batuk pilek',
    createdAt: DateTime.now().subtract(const Duration(days: 22)),
    price: 120000,
    bookingFee: 50000,
    paidAmount: 50000,
  ),
];

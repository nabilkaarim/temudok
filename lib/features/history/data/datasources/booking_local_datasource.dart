import 'package:hive_flutter/hive_flutter.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/models/booking.dart';

class BookingLocalDataSource {
  final Box<dynamic> _box;

  BookingLocalDataSource(this._box);

  List<Booking> loadBookings() {
    final raw = _box.get(AppConstants.bookingsKey) as List<dynamic>?;
    if (raw == null) return [];

    return raw.map((item) {
      final json = Map<String, dynamic>.from(item as Map);
      return _bookingFromJson(json);
    }).toList();
  }

  Future<void> saveBookings(List<Booking> bookings) async {
    final data = bookings.map((b) => _bookingToJson(b)).toList();
    await _box.put(AppConstants.bookingsKey, data);
    // Flush tidak di-await agar UI tidak terasa lambat saat konfirmasi.
    // Data sudah tersimpan di memori dan akan ditulis ke disk secara async.
    _box.flush();
  }

  Future<void> addBooking(Booking booking) async {
    final raw = _box.get(AppConstants.bookingsKey) as List<dynamic>? ?? [];
    final data =
        raw.map((item) => Map<String, dynamic>.from(item as Map)).toList();
    data.add(_bookingToJson(booking));
    await _box.put(AppConstants.bookingsKey, data);
    _box.flush();
  }

  Map<String, dynamic> _bookingToJson(Booking booking) {
    return {
      'id': booking.id,
      'bookingCode': booking.bookingCode,
      'patientId': booking.patientId,
      'doctorId': booking.doctorId,
      'doctorName': booking.doctorName,
      'poliName': booking.poliName,
      'date': booking.date.toIso8601String(),
      'time': booking.time,
      'status': booking.status.name,
      'type': booking.type.name,
      'complaint': booking.complaint,
      'createdAt': booking.createdAt.toIso8601String(),
      'price': booking.price,
      'bookingFee': booking.bookingFee,
      'paidAmount': booking.paidAmount,
    };
  }

  Booking _bookingFromJson(Map<String, dynamic> json) {
    return Booking(
      id: json['id'] as String,
      bookingCode: json['bookingCode'] as String,
      patientId: json['patientId'] as int,
      doctorId: json['doctorId'] as int,
      doctorName: json['doctorName'] as String,
      poliName: json['poliName'] as String,
      date: DateTime.parse(json['date'] as String),
      time: json['time'] as String,
      status: BookingStatus.values.byName(json['status'] as String),
      type: BookingType.values.byName(json['type'] as String),
      complaint: json['complaint'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      price: (json['price'] as num?)?.toInt() ?? 0,
      bookingFee: (json['bookingFee'] as num?)?.toInt() ?? 0,
      paidAmount: (json['paidAmount'] as num?)?.toInt() ?? 0,
    );
  }
}

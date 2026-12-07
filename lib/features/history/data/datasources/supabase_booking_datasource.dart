import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../shared/models/booking.dart';
import '../../../../shared/models/doctor.dart';
import '../../../../shared/models/poli.dart';

class SupabaseBookingDataSource {
  final SupabaseClient _client;

  SupabaseBookingDataSource(this._client);

  Future<List<Booking>> loadBookings(String userId) async {
    try {
      final rows = await _client
          .from('bookings')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      return rows.map((row) => _bookingFromRow(row)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> addBooking(Booking booking, String userId) async {
    try {
      await _client.from('bookings').insert({
        'user_id': userId,
        'booking_code': booking.bookingCode,
        'doctor_id': booking.doctorId,
        'doctor_name': booking.doctorName,
        'poli_name': booking.poliName,
        'date': booking.date.toIso8601String().split('T')[0],
        'time': booking.time,
        'status': booking.status.name,
        'complaint': booking.complaint,
        'price': booking.price,
        'booking_fee': booking.bookingFee,
        'paid_amount': booking.paidAmount,
        'created_at': booking.createdAt.toIso8601String(),
      });
      print('✅ Booking tersimpan ke Supabase: ${booking.bookingCode}');
    } catch (e) {
      print('❌ Gagal simpan booking: $e');
    }
  }

  Future<void> cancelBooking(String bookingId) async {
    await _client
        .from('bookings')
        .update({'status': BookingStatus.cancelled.name}).eq('id', bookingId);
  }

  Future<void> confirmExamination(String bookingId) async {
    await _client
        .from('bookings')
        .update({'status': BookingStatus.confirmed.name}).eq('id', bookingId);
  }

  Future<void> payFullBooking(String bookingId, int price) async {
    await _client.from('bookings').update({
      'status': BookingStatus.completed.name,
      'paid_amount': price,
    }).eq('id', bookingId);
  }

  Future<List<Poli>> loadPoli() async {
    try {
      final rows = await _client.from('poli').select().order('id');

      print('✅ Load poli dari Supabase: ${rows.length} data');
      return rows
          .map((row) => Poli(
                id: row['id'],
                name: row['name'],
                description: row['description'] ?? '',
                iconName: row['icon_name'] ?? '',
                imageAsset: row['image_asset'],
              ))
          .toList();
    } catch (e) {
      print('❌ Gagal load poli: $e');
      return [];
    }
  }

  Future<List<Doctor>> loadDoctors({int? poliId}) async {
    try {
      var query = _client.from('doctors').select().eq('active', true);
      if (poliId != null) {
        query = query.eq('poli_id', poliId);
      }

      final rows = await query.order('id');

      return rows
          .map((row) => Doctor(
                id: row['id'],
                poliId: row['poli_id'],
                name: row['name'],
                specialization: row['specialization'],
                photoAsset: row['photo_asset'],
                scheduleSummary: row['schedule_summary'],
                rating: (row['rating'] as num).toDouble(),
                priceOffline: row['price'] ?? 0,
              ))
          .toList();
    } catch (e) {
      return [];
    }
  }

  Booking _bookingFromRow(Map<String, dynamic> row) {
    return Booking(
      id: row['id'],
      bookingCode: row['booking_code'],
      patientId: 0, // not needed with Supabase RLS
      doctorId: row['doctor_id'] ?? 0,
      doctorName: row['doctor_name'] ?? '',
      poliName: row['poli_name'] ?? '',
      date: DateTime.parse(row['date']),
      time: row['time'] ?? '',
      status: BookingStatus.values.byName(row['status']),
      type: BookingType.offline,
      complaint: row['complaint'],
      createdAt: DateTime.parse(row['created_at']),
      price: row['price'] ?? 0,
      bookingFee: row['booking_fee'] ?? 0,
      paidAmount: row['paid_amount'] ?? 0,
    );
  }
}

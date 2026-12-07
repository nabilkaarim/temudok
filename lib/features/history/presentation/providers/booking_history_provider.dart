import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/supabase_client.dart';
import '../../../../shared/models/booking.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/datasources/supabase_booking_datasource.dart';

final supabaseBookingDataSourceProvider =
    Provider<SupabaseBookingDataSource>((ref) {
  return SupabaseBookingDataSource(ref.watch(supabaseClientProvider));
});

class BookingHistoryNotifier extends StateNotifier<List<Booking>?> {
  final SupabaseBookingDataSource _dataSource;
  final Ref _ref;

  BookingHistoryNotifier(this._dataSource, this._ref) : super(null) {
    _load();
  }

  Future<void> _load() async {
    final user = _ref.read(authProvider).user;
    if (user == null) {
      state = [];
      return;
    }

    state = null;
    final bookings = await _dataSource.loadBookings(user.id);
    state = bookings;
  }

  Future<void> addBooking(Booking booking) async {
    final user = _ref.read(authProvider).user;
    if (user == null) return;

    state = [booking, ...?state];
    await _dataSource.addBooking(booking, user.id);
  }

  Future<void> cancelBooking(String bookingId) async {
    await _dataSource.cancelBooking(bookingId);

    final current = state ?? [];
    state = current.map((b) {
      if (b.id == bookingId) {
        return b.copyWith(status: BookingStatus.cancelled);
      }
      return b;
    }).toList();
  }

  Future<void> confirmExamination(String bookingId) async {
    await _dataSource.confirmExamination(bookingId);

    final current = state ?? [];
    state = current.map((b) {
      if (b.id == bookingId) {
        return b.copyWith(status: BookingStatus.confirmed);
      }
      return b;
    }).toList();
  }

  Future<void> payFullBooking(Booking booking) async {
    await _dataSource.payFullBooking(booking.id, booking.price);

    final current = state ?? [];
    state = current.map((b) {
      if (b.id == booking.id) {
        return b.copyWith(
          status: BookingStatus.completed,
          paidAmount: booking.price,
        );
      }
      return b;
    }).toList();
  }
}

final bookingHistoryProvider =
    StateNotifierProvider<BookingHistoryNotifier, List<Booking>?>((ref) {
  ref.watch(authProvider);
  return BookingHistoryNotifier(
    ref.watch(supabaseBookingDataSourceProvider),
    ref,
  );
});

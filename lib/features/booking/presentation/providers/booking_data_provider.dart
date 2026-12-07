import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/supabase_client.dart';
import '../../../../shared/models/poli.dart';
import '../../../../shared/models/doctor.dart';
import '../../../history/data/datasources/supabase_booking_datasource.dart';

final poliListProvider = FutureProvider<List<Poli>>((ref) async {
  final datasource =
      SupabaseBookingDataSource(ref.watch(supabaseClientProvider));
  return datasource.loadPoli();
});

final doctorListProvider =
    FutureProvider.family<List<Doctor>, int?>((ref, poliId) async {
  final datasource =
      SupabaseBookingDataSource(ref.watch(supabaseClientProvider));
  return datasource.loadDoctors(poliId: poliId);
});

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://mqqsetcsfwjrqszuuksv.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im1xcXNldGNzZndqcnFzenV1a3N2Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODMwNzA2MjUsImV4cCI6MjA5ODY0NjYyNX0.pfd_FMsywOkg6XesQDtEpO7tdO7IW7mHfFUPZ6RcryE',
  );

  await Hive.initFlutter();
  await Hive.openBox<dynamic>('auth');

  runApp(
    const ProviderScope(
      child: TemuDokApp(),
    ),
  );
}

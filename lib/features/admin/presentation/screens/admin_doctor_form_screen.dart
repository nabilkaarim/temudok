import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../../../shared/models/doctor.dart';
import '../../../../shared/data/mock_data.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../home/presentation/screens/home_screen.dart';

class AdminDoctorFormScreen extends ConsumerStatefulWidget {
  final Doctor? doctor;

  const AdminDoctorFormScreen({super.key, this.doctor});

  @override
  ConsumerState<AdminDoctorFormScreen> createState() =>
      _AdminDoctorFormScreenState();
}

class _AdminDoctorFormScreenState extends ConsumerState<AdminDoctorFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _specializationCtrl = TextEditingController();
  final _scheduleCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  String? _photoPath;

  int _selectedPoliId = 1;
  bool _isLoading = false;

  final _days = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu'
  ];
  final _selectedDays = <String>{};
  TimeOfDay _startTime = const TimeOfDay(hour: 8, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 14, minute: 0);

  bool get isEdit => widget.doctor != null;

  @override
  void initState() {
    super.initState();
    if (widget.doctor != null) {
      _nameCtrl.text = widget.doctor!.name;
      _specializationCtrl.text = widget.doctor!.specialization;
      _scheduleCtrl.text = widget.doctor!.scheduleSummary ?? '';
      _priceCtrl.text = widget.doctor!.priceOffline.toString();
      _photoPath = widget.doctor!.photoAsset;
      _selectedPoliId = widget.doctor!.poliId;

      // Parse existing schedule
      final schedule = widget.doctor!.scheduleSummary ?? '';
      _parseSchedule(schedule);
    }
  }

  void _parseSchedule(String schedule) {
    if (schedule.isEmpty) return;
    for (final day in _days) {
      if (schedule.contains(day)) _selectedDays.add(day);
    }
    final timeMatch =
        RegExp(r'(\d{2}):(\d{2})–(\d{2}):(\d{2})').firstMatch(schedule);
    if (timeMatch != null) {
      _startTime = TimeOfDay(
        hour: int.parse(timeMatch.group(1)!),
        minute: int.parse(timeMatch.group(2)!),
      );
      _endTime = TimeOfDay(
        hour: int.parse(timeMatch.group(3)!),
        minute: int.parse(timeMatch.group(4)!),
      );
    }
  }

  String _buildScheduleSummary() {
    if (_selectedDays.isEmpty) return '';
    final sorted = _selectedDays.toList()
      ..sort((a, b) => _days.indexOf(a).compareTo(_days.indexOf(b)));
    final daysStr = sorted.join(', ');
    final timeStr =
        '${_startTime.hour.toString().padLeft(2, '0')}:${_startTime.minute.toString().padLeft(2, '0')}–${_endTime.hour.toString().padLeft(2, '0')}:${_endTime.minute.toString().padLeft(2, '0')}';
    return '$daysStr, $timeStr';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _specializationCtrl.dispose();
    _scheduleCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickTime(bool isStart) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isStart ? _startTime : _endTime,
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startTime = picked;
        } else {
          _endTime = picked;
        }
      });
    }
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() => _photoPath = picked.path);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final scheduleSummary = _buildScheduleSummary();
    if (scheduleSummary.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih minimal satu hari')),
      );
      return;
    }

    setState(() => _isLoading = true);

    final data = {
      'poli_id': _selectedPoliId,
      'name': _nameCtrl.text.trim(),
      'specialization': _specializationCtrl.text.trim(),
      'schedule_summary': scheduleSummary,
      'price': int.tryParse(_priceCtrl.text.trim()) ?? 0,
      'photo_asset': _photoPath,
      'active': true,
    };

    try {
      if (isEdit) {
        await Supabase.instance.client
            .from('doctors')
            .update(data)
            .eq('id', widget.doctor!.id);
      } else {
        await Supabase.instance.client.from('doctors').insert(data);
      }

      if (mounted) {
        ref.invalidate(adminDoctorProvider);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isEdit ? 'Dokter diupdate' : 'Dokter ditambahkan'),
          ),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Dokter' : 'Tambah Dokter'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DropdownButtonFormField<int>(
                value: _selectedPoliId,
                items: mockPoliList.map((p) {
                  return DropdownMenuItem(value: p.id, child: Text(p.name));
                }).toList(),
                onChanged: (v) => setState(() => _selectedPoliId = v!),
                decoration: const InputDecoration(labelText: 'Poli'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Nama Dokter'),
                validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _specializationCtrl,
                decoration: const InputDecoration(labelText: 'Spesialisasi'),
                validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _priceCtrl,
                decoration: const InputDecoration(labelText: 'Harga'),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 20),
              Text('Jadwal Praktik',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: _days.map((day) {
                  final selected = _selectedDays.contains(day);
                  return FilterChip(
                    label: Text(day),
                    selected: selected,
                    onSelected: (val) {
                      setState(() {
                        if (val) {
                          _selectedDays.add(day);
                        } else {
                          _selectedDays.remove(day);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ListTile(
                      title: const Text('Jam Mulai'),
                      subtitle: Text(_startTime.format(context)),
                      trailing: const Icon(Icons.access_time),
                      onTap: () => _pickTime(true),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                        side: const BorderSide(color: Colors.grey),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ListTile(
                      title: const Text('Jam Selesai'),
                      subtitle: Text(_endTime.format(context)),
                      trailing: const Icon(Icons.access_time),
                      onTap: () => _pickTime(false),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                        side: const BorderSide(color: Colors.grey),
                      ),
                    ),
                  ),
                ],
              ),
              if (isEdit)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    'Saat ini: ${_scheduleCtrl.text}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(8),
                    image: _photoPath != null && File(_photoPath!).existsSync()
                        ? DecorationImage(
                            image: FileImage(File(_photoPath!)),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: _photoPath == null || !File(_photoPath!).existsSync()
                      ? const Icon(Icons.add_a_photo,
                          size: 40, color: Colors.grey)
                      : null,
                ),
              ),
              const SizedBox(height: 24),
              AppButton(
                label: isEdit ? 'Update Dokter' : 'Tambah Dokter',
                onPressed: _save,
                isLoading: _isLoading,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../shared/data/mock_data.dart';
import '../../../../shared/models/schedule_slot.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_stepper.dart';
import '../providers/booking_flow_provider.dart';

class SelectScheduleScreen extends ConsumerStatefulWidget {
  final int doctorId;

  const SelectScheduleScreen({super.key, required this.doctorId});

  @override
  ConsumerState<SelectScheduleScreen> createState() =>
      _SelectScheduleScreenState();
}

class _SelectScheduleScreenState extends ConsumerState<SelectScheduleScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
  }

  @override
  Widget build(BuildContext context) {
    final flow = ref.watch(bookingFlowProvider);
    final allSlots = generateMockSlots(widget.doctorId, DateTime.now());
    final daySlots = allSlots
        .where((s) =>
            _selectedDay != null &&
            s.date.year == _selectedDay!.year &&
            s.date.month == _selectedDay!.month &&
            s.date.day == _selectedDay!.day)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pilih Jadwal'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AppStepper(
                currentStep: 3,
                totalSteps: 5,
                label: 'Langkah 3 dari 5',
              ),
              const SizedBox(height: 16),
              Text(
                'Pilih Tanggal & Jam',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: 4),
              Text(
                'Pilih tanggal dan slot waktu yang tersedia.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.neutralTextSecondary,
                    ),
              ),
              const SizedBox(height: 12),
              _buildCalendar(),
              const SizedBox(height: 16),
              Text(
                'Slot Tersedia ${_selectedDay?.toFormattedDate() ?? ''}',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 12),
              Expanded(
                child: daySlots.isEmpty
                    ? const Center(
                        child: Text('Tidak ada slot tersedia di tanggal ini'),
                      )
                    : GridView.builder(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          childAspectRatio: 2.2,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                        ),
                        itemCount: daySlots.length,
                        itemBuilder: (context, index) {
                          final slot = daySlots[index];
                          final isSelected = flow.selectedSlot?.id == slot.id;
                          return _SlotChip(
                            slot: slot,
                            isSelected: isSelected,
                            onTap: slot.isAvailable
                                ? () => ref
                                    .read(bookingFlowProvider.notifier)
                                    .selectSlot(slot)
                                : null,
                          );
                        },
                      ),
              ),
              const SizedBox(height: 12),
              AppButton(
                label: 'Lanjut',
                onPressed: flow.selectedSlot != null
                    ? () => context.push('/booking/data')
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCalendar() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: TableCalendar(
        firstDay: DateTime.now(),
        lastDay: DateTime.now().add(const Duration(days: 60)),
        focusedDay: _focusedDay,
        selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
        onDaySelected: (selectedDay, focusedDay) {
          setState(() {
            _selectedDay = selectedDay;
            _focusedDay = focusedDay;
          });
          ref.read(bookingFlowProvider.notifier).selectSlot(
                ScheduleSlot(
                  id: -1,
                  doctorId: -1,
                  date: DateTime.now(),
                  startTime: '',
                  endTime: '',
                ),
              );
        },
        onPageChanged: (focusedDay) => _focusedDay = focusedDay,
        calendarFormat: CalendarFormat.week,
        startingDayOfWeek: StartingDayOfWeek.monday,
        availableCalendarFormats: const {
          CalendarFormat.week: 'Minggu',
        },
        headerStyle: const HeaderStyle(
          titleCentered: true,
          formatButtonVisible: false,
          titleTextStyle: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        daysOfWeekHeight: 28,
        rowHeight: 52,
        calendarStyle: const CalendarStyle(
          todayDecoration: BoxDecoration(
            color: AppColors.surfaceContainerLow,
            shape: BoxShape.circle,
          ),
          selectedDecoration: BoxDecoration(
            color: AppColors.onSurface,
            shape: BoxShape.circle,
          ),
          disabledTextStyle: TextStyle(color: AppColors.neutralTextMuted),
        ),
      ),
    );
  }
}

class _SlotChip extends StatelessWidget {
  final ScheduleSlot slot;
  final bool isSelected;
  final VoidCallback? onTap;

  const _SlotChip({
    required this.slot,
    required this.isSelected,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color borderColor;
    Color bgColor;
    Color textColor;

    if (isSelected) {
      borderColor = AppColors.onSurface;
      bgColor = AppColors.surfaceContainerLow;
      textColor = AppColors.neutralTextPrimary;
    } else if (slot.status == SlotStatus.full) {
      borderColor = AppColors.border;
      bgColor = AppColors.surfaceContainer;
      textColor = AppColors.neutralTextMuted;
    } else if (slot.status == SlotStatus.almostFull) {
      borderColor = AppColors.warning;
      bgColor = AppColors.surface;
      textColor = AppColors.warning;
    } else {
      borderColor = AppColors.success;
      bgColor = AppColors.successLight;
      textColor = AppColors.success;
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: borderColor),
        ),
        child: Text(
          slot.startTime,
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.w500,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

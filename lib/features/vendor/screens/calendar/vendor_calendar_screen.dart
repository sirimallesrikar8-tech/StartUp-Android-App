import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/viewmodels/vendor_calendar_viewmodel.dart';
import '../../models/vendor_slot_model.dart';
import 'vendor_edit_slot_sheet.dart';

class VendorCalendarScreen extends StatefulWidget {
  const VendorCalendarScreen({super.key});

  @override
  State<VendorCalendarScreen> createState() => _VendorCalendarScreenState();
}

class _VendorCalendarScreenState extends State<VendorCalendarScreen> {
  DateTime? start;
  DateTime? end;

  static const Color primary = Color(0xFFF97316);
  static const Color bg = Color(0xFFFFF8EE);

  bool _initialized = false; // ✅ FIX

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!_initialized) {
        _initialized = true;
        context.read<VendorCalendarViewModel>().init();
      }
    });
  }

  /// ✅ SEND ONLY HH:mm TO BACKEND
  String _timeOnly(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return "$h:$m";
  }

  /// ✅ CLEAN TIME RANGE (HH:mm → AM/PM)
  String _timeRange(String start, String end) {
    final s = _parseTime(start);
    final e = _parseTime(end);
    return "${s.format(context)} – ${e.format(context)}";
  }

 TimeOfDay _parseTime(String value) {
  // ✅ If backend sends ISO datetime
  if (value.contains('T')) {
    final dt = DateTime.parse(value).toLocal();
    return TimeOfDay(hour: dt.hour, minute: dt.minute);
  }

  // ✅ If already HH:mm
  final parts = value.split(':');
  return TimeOfDay(
    hour: int.parse(parts[0]),
    minute: int.parse(parts[1]),
  );
}


  /// ✅ STATUS COLOR
  Color _statusColor(String status) {
    switch (status) {
      case 'BOOKED':
        return Colors.red;
      case 'BLOCKED':
        return Colors.grey;
      default:
        return Colors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<VendorCalendarViewModel>();

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        title: const Text(
          'My Calendar',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Select Date',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                Text(
                  _monthYear(vm.selectedDate),
                  style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: primary),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Container(
              decoration: _card(),
              child: CalendarDatePicker(
                initialDate: vm.selectedDate,
                firstDate: DateTime.now(),
                lastDate: DateTime.now().add(const Duration(days: 365)),
                onDateChanged: (d) {
                  setState(() {
                    start = null;
                    end = null;
                  });
                  vm.changeDate(d);
                },
              ),
            ),

            const SizedBox(height: 24),

            const Text('Create New Slot',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),

            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: _timeField(
                    label: 'Start Time',
                    value: start,
                    onPick: (v) => setState(() => start = v),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _timeField(
                    label: 'End Time',
                    value: end,
                    onPick: (v) => setState(() => end = v),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                onPressed: (start == null || end == null || vm.isLoading)
                    ? null
                    : () async {
                        /// ❗ FIX 1: END MUST BE AFTER START
                        if (!end!.isAfter(start!)) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content:
                                  Text("End time must be after start time"),
                            ),
                          );
                          return;
                        }

                        /// ❗ FIX 2: BLOCK PAST TIME (TODAY ONLY)
                        final now = DateTime.now();
                        if (vm.selectedDate.year == now.year &&
                            vm.selectedDate.month == now.month &&
                            vm.selectedDate.day == now.day &&
                            start!.isBefore(now)) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content:
                                    Text("Cannot create slot in the past")),
                          );
                          return;
                        }

                        await vm.createSlot(
                          start: _timeOnly(start!),
                          end: _timeOnly(end!),
                        );

                        setState(() {
                          start = null;
                          end = null;
                        });
                      },
                child: vm.isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Create Slot',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),

            const SizedBox(height: 32),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('MY SLOTS',
                    style:
                        TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
                Text('${vm.slots.length} SLOTS',
                    style: const TextStyle(
                        color: primary, fontWeight: FontWeight.bold)),
              ],
            ),

            const SizedBox(height: 12),

            if (vm.slots.isEmpty)
              const Center(child: Text('No slots created'))
            else
              ...vm.slots.map(_slotCard),
          ],
        ),
      ),
    );
  }

  Widget _slotCard(VendorSlot slot) {
    final vm = context.read<VendorCalendarViewModel>();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: _card(),
      child: Row(
        children: [
          const Icon(Icons.access_time, color: primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_timeRange(slot.startTime, slot.endTime),
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: _statusColor(slot.status).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(slot.status,
                      style: TextStyle(
                          color: _statusColor(slot.status),
                          fontWeight: FontWeight.bold,
                          fontSize: 12)),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: () async {
              await vm.deleteSlot(slot.id);
              vm.fetchSlots(); // ✅ FIX 3: AUTO REFRESH
            },
          ),
        ],
      ),
    );
  }

  Widget _timeField({
    required String label,
    required DateTime? value,
    required Function(DateTime) onPick,
  }) {
    final vm = context.read<VendorCalendarViewModel>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12)),
        const SizedBox(height: 4),
        InkWell(
          onTap: () async {
            final t = await showTimePicker(
              context: context,
              initialTime: TimeOfDay.now(),
            );
            if (t != null) {
              final d = vm.selectedDate;
              onPick(DateTime(d.year, d.month, d.day, t.hour, t.minute));
            }
          },
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: _card(),
            child: Row(
              children: [
                const Icon(Icons.schedule, color: primary),
                const SizedBox(width: 8),
                Text(value == null
                    ? 'Select'
                    : TimeOfDay.fromDateTime(value).format(context)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  BoxDecoration _card() => BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
        ],
      );

  String _monthYear(DateTime d) => '${_month(d.month)} ${d.year}';

  String _month(int m) => const [
        'January',
        'February',
        'March',
        'April',
        'May',
        'June',
        'July',
        'August',
        'September',
        'October',
        'November',
        'December'
      ][m - 1];
}

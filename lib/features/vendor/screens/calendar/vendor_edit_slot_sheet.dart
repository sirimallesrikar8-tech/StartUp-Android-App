import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/vendor_slot_model.dart';
import '../../models/viewmodels/vendor_calendar_viewmodel.dart';

class VendorEditSlotSheet extends StatefulWidget {
  final VendorSlot slot;

  const VendorEditSlotSheet({super.key, required this.slot});

  @override
  State<VendorEditSlotSheet> createState() => _VendorEditSlotSheetState();
}

class _VendorEditSlotSheetState extends State<VendorEditSlotSheet> {
  late TimeOfDay start;
  late TimeOfDay end;

  @override
  void initState() {
    super.initState();
    start = _parse(widget.slot.startTime);
    end = _parse(widget.slot.endTime);
  }

  /// ✅ HH:mm → TimeOfDay
  TimeOfDay _parse(String t) {
    final parts = t.split(':');
    return TimeOfDay(
      hour: int.parse(parts[0]),
      minute: int.parse(parts[1]),
    );
  }

  /// ✅ TimeOfDay → HH:mm
  String _toHHmm(TimeOfDay t) {
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.read<VendorCalendarViewModel>();

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            title: const Text('Start'),
            trailing: Text(start.format(context)),
            onTap: () async {
              final t = await showTimePicker(
                context: context,
                initialTime: start,
              );
              if (t != null) setState(() => start = t);
            },
          ),
          ListTile(
            title: const Text('End'),
            trailing: Text(end.format(context)),
            onTap: () async {
              final t = await showTimePicker(
                context: context,
                initialTime: end,
              );
              if (t != null) setState(() => end = t);
            },
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () async {
              await vm.editSlot(
                slotId: widget.slot.id,
                start: _toHHmm(start),
                end: _toHHmm(end),
              );
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}

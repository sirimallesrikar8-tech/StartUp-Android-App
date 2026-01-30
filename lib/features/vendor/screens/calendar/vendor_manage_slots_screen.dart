import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/viewmodels/vendor_calendar_viewmodel.dart';
import '../../models/vendor_slot_model.dart';

class VendorManageSlotsScreen extends StatelessWidget {
  const VendorManageSlotsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<VendorCalendarViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Manage Slots"),
      ),
      body: Column(
        children: [
          // ✅ SAME DATE CONTEXT (NO PICKER)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              "Selected Date: ${vm.formattedDate}",
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),

          const Divider(),

          // ✅ SLOT LIST WITH DELETE
          Expanded(
            child: vm.isLoading
                ? const Center(child: CircularProgressIndicator())
                : vm.slots.isEmpty
                    ? const Center(child: Text("No slots found"))
                    : ListView.builder(
                        itemCount: vm.slots.length,
                        itemBuilder: (_, index) {
                          final VendorSlot slot = vm.slots[index];

                          return ListTile(
                            title: Text(
                              "${slot.startTime} - ${slot.endTime}",
                            ),
                            subtitle: Text("Status: ${slot.status}"),
                            trailing: IconButton(
                              icon: const Icon(
                                Icons.delete,
                                color: Colors.red,
                              ),
                              onPressed: () async {
                                final confirm =
                                    await _confirmDelete(context);

                                if (confirm) {
                                  await vm.deleteSlot(slot.id);
                                }
                              },
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Future<bool> _confirmDelete(BuildContext context) async {
    return await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text("Delete Slot"),
            content: const Text(
              "Are you sure you want to delete this slot?",
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text("Cancel"),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text("Delete"),
              ),
            ],
          ),
        ) ??
        false;
  }
}
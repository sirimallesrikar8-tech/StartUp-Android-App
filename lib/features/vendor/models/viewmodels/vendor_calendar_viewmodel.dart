import 'package:flutter/foundation.dart';

import '../../../../core/services/token_service.dart';
import '../../services/vendor_slot_service.dart';
import '../vendor_slot_model.dart';

class VendorCalendarViewModel extends ChangeNotifier {
  DateTime selectedDate = DateTime.now();
  List<VendorSlot> slots = [];
  bool isLoading = false;

  int? vendorId;

  Future<void> init() async {
    vendorId = await TokenService.getVendorId();
    await fetchSlots();
  }

  String get formattedDate =>
      "${selectedDate.year}-${_two(selectedDate.month)}-${_two(selectedDate.day)}";

  /// 🚫 OVERLAP CHECK
  bool _hasOverlap(String start, String end) {
    int toMinutes(String t) {
      final p = t.split(':');
      return int.parse(p[0]) * 60 + int.parse(p[1]);
    }

    final ns = toMinutes(start);
    final ne = toMinutes(end);

    for (final s in slots) {
      final es = toMinutes(s.startTime);
      final ee = toMinutes(s.endTime);
      if (ns < ee && ne > es) return true;
    }
    return false;
  }

  Future<void> fetchSlots() async {
    if (vendorId == null) return;

    isLoading = true;
    notifyListeners();

    try {
      slots = await VendorSlotService.getSlots(
        vendorId: vendorId!,
        date: formattedDate,
      );
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  /// ✅ CREATE SLOT
 Future<void> createSlot({
  required String start,
  required String end,
}) async {
  if (vendorId == null) {
    throw Exception("Vendor ID missing");
  }

  /// 🚫 BLOCK OVERLAP
  if (_hasOverlap(start, end)) {
    throw Exception("Slot overlaps with existing slot");
  }

  isLoading = true;
  notifyListeners();

  try {
    await VendorSlotService.createSlot(
      vendorId: vendorId!,        // ✅ PASS IT
      date: formattedDate,
      start: start,
      end: end,
    );

    await fetchSlots();
  } finally {
    isLoading = false;
    notifyListeners();
  }
}


  /// ✅ EDIT SLOT (FIXED – NO STATUS)
  Future<String?> editSlot({
    required int slotId,
    required String start,
    required String end,
  }) async {
    if (vendorId == null) return "Vendor not found";

    isLoading = true;
    notifyListeners();

    try {
      await VendorSlotService.editSlot(
        slotId: slotId,
        date: formattedDate,
        start: start,
        end: end,
      );
      await fetchSlots();
      return null;
    } catch (e) {
      return e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteSlot(int slotId) async {
    await VendorSlotService.deleteSlot(slotId);
    await fetchSlots();
  }

  void changeDate(DateTime date) {
    selectedDate = date;
    fetchSlots();
  }

  String _two(int n) => n.toString().padLeft(2, '0');
}

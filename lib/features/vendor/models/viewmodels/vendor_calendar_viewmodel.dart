import 'package:flutter/foundation.dart';

import '../../../../core/services/token_service.dart';
import '../../services/vendor_slot_service.dart';
import '../vendor_slot_model.dart';

class VendorCalendarViewModel extends ChangeNotifier {
  DateTime selectedDate = DateTime.now();
  List<VendorSlot> slots = [];
  bool isLoading = false;

  int? vendorId;

  /// ================= INIT =================
  Future<void> init() async {
    vendorId = await TokenService.getVendorId();
    await fetchSlots();
  }

  String get formattedDate =>
      "${selectedDate.year}-${_two(selectedDate.month)}-${_two(selectedDate.day)}";

  /// ================= FETCH SLOTS (✅ FIXED) =================
  Future<void> fetchSlots() async {
    if (vendorId == null) return;

    isLoading = true;
    notifyListeners();

    try {
      slots = await VendorSlotService.getSlots(
        vendorId: vendorId!,
        date: formattedDate,
      );
    } catch (_) {
      slots = [];
    }

    isLoading = false;
    notifyListeners();
  }

  /// ================= OVERLAP CHECK (UNCHANGED) =================
  bool _hasOverlap(String start, String end) {
    int toMinutes(String value) {
      // ✅ If ISO string
      if (value.contains('T')) {
        final dt = DateTime.parse(value).toLocal();
        return dt.hour * 60 + dt.minute;
      }

      // ✅ If HH:mm
      final parts = value.split(':');
      return int.parse(parts[0]) * 60 + int.parse(parts[1]);
    }

    final ns = toMinutes(start);
    final ne = toMinutes(end);

    for (final s in slots) {
      final es = toMinutes(s.startTime);
      final ee = toMinutes(s.endTime);

      if (ns < ee && ne > es) {
        return true;
      }
    }
    return false;
  }

  /// ================= CREATE SLOT =================
  Future<void> createSlot({
    required String start,
    required String end,
  }) async {
    if (vendorId == null) {
      throw Exception("Vendor ID missing");
    }

    if (_hasOverlap(start, end)) {
      throw Exception("Slot overlaps with existing slot");
    }

    isLoading = true;
    notifyListeners();

    try {
      await VendorSlotService.createSlot(
        vendorId: vendorId!,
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

  /// ================= EDIT SLOT =================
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

  /// ================= DELETE SLOT =================
  Future<void> deleteSlot(int slotId) async {
    await VendorSlotService.deleteSlot(slotId);
    await fetchSlots();
  }

  /// ================= CHANGE DATE =================
  void changeDate(DateTime date) {
    selectedDate = date;
    fetchSlots();
  }

  String _two(int n) => n.toString().padLeft(2, '0');
}
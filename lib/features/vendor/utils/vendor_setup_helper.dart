import '../services/vendor_service.dart';
import '../../../core/services/token_service.dart';

class VendorSetupHelper {
  static Future<bool> isSetupCompleted() async {
    final vendorId = await TokenService.getVendorId();

    // 🔴 If vendorId itself is missing → setup NOT done
    if (vendorId == null) return false;

    final details = await VendorService.getVendorDetails();

    // 🔴 Null or empty business name → setup NOT done
    if (details == null) return false;
    if (details.businessName.trim().isEmpty) return false;

    return true;
  }
}

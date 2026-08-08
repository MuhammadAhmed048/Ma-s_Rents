import 'package:share_plus/share_plus.dart';

class ShareService {
  /// Shares an image file using the system share dialog.
  Future<void> shareImage(String filePath) async {
    await Share.shareXFiles(
      [XFile(filePath)],
      text: "Ma Rents Invoice",
    );
  }
}

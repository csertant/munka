import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import 'utils.dart';

Future<Result<void>> safeShareFile({
  required String filePath,
  required String fileName,
  String? mimeType,
}) async {
  try {
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(filePath, name: fileName, mimeType: mimeType)],
      ),
    );
    return const Result.ok(null);
  } on Exception catch (e) {
    return Result.error(e);
  }
}

Future<Result<void>> safeLaunchUrl({required Uri url}) async {
  if (await canLaunchUrl(url)) {
    await launchUrl(url);
    return const Result.ok(null);
  } else {
    return Result.error(AppError('Could not launch $url'));
  }
}

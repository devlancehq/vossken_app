import 'package:url_launcher/url_launcher.dart';

import '../../../domain/errors.dart';
import '../../../utils/result.dart';
import 'link_repository.dart';

typedef LaunchLink = Future<bool> Function(Uri link, {LaunchMode mode});

class LinkRepositoryLocal implements LinkRepository {
  LinkRepositoryLocal({this._launch = launchUrl});

  final LaunchLink _launch;

  @override
  Future<Result<void>> open(Uri link) async {
    final isWeb = link.isScheme('http') || link.isScheme('https');
    if (isWeb && link.host.isNotEmpty) {
      try {
        if (await _launch(link, mode: LaunchMode.externalApplication)) {
          return const Result.ok(null);
        }
      } on Exception {
        // Reported below. The details could hold the link.
      }
    }
    return const Result.error(AppException(AppError.linkNotOpened));
  }
}

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/app_exception.dart';
import '../../core/ui/widgets.dart';
import '../catalog/catalog_controller.dart';
import 'member_controller.dart';

/// Tirer vers le bas : tout recharger, et dire ce qui n'a pas marché.
Future<void> pullToRefresh(BuildContext context) async {
  final container = ProviderScope.containerOf(context, listen: false);
  AppException? error;
  await Future.wait([
    container.read(catalogProvider.notifier).refresh().onError<AppException>((e, _) => error ??= e),
    MemberController.sync(container).then((e) => error ??= e),
  ]);
  if (error != null && context.mounted) showError(context, error!);
}

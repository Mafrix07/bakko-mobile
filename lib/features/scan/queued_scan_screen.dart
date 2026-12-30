import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/offline/outbox_controller.dart';
import '../catalog/catalog.dart';
import 'widgets/queued_stages.dart';

/// Achat gardé dans le téléphone, faute de réseau.
class QueuedScanScreen extends ConsumerWidget {
  const QueuedScanScreen({required this.clientUuid, required this.merchant, required this.amount, super.key});

  final String clientUuid;
  final Merchant merchant;
  final int amount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scan = ref.watch(outboxProvider.select((q) => q.where((s) => s.clientUuid == clientUuid).firstOrNull));
    if (scan == null) return QueuedSent(shop: merchant, amount: amount);
    return scan.isPending ? QueuedKept(shop: merchant, amount: amount) : QueuedFailed(scan);
  }
}

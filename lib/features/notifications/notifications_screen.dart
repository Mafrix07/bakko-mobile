import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/ui/widgets.dart';
import '../member/member.dart';
import '../member/member_controller.dart';
import '../member/pull_to_refresh.dart';
import 'widgets/notice_tile.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  Timer? _read;

  @override
  void initState() {
    super.initState();
    // Le temps de voir lesquelles étaient nouvelles.
    _read = Timer(const Duration(milliseconds: 1500), () => ref.read(memberProvider.notifier).readAllNotices());
  }

  @override
  void dispose() {
    _read?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final notices = ref.watch(memberProvider.select((m) => m.notices)) ?? const <Notice>[];
    return DetailScaffold(
      header: const PageHeader('Notifications'),
      onRefresh: () => pullToRefresh(context),
      children: [
        if (notices.isEmpty)
          const EmptyState(icon: LucideIcons.bellOff, title: 'Tout est calme', text: 'Tes gains, commandes et bons plans s\'afficheront ici.'),
        for (final n in notices) Padding(key: ValueKey(n.id), padding: const EdgeInsets.only(bottom: 8), child: NoticeTile(n)),
      ],
    );
  }
}

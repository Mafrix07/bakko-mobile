import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/theme.dart';
import '../../../core/ui/widgets.dart';
import '../../../core/utils/format.dart';
import '../../../navigation.dart';
import '../../auth/account.dart';
import '../../member/member_controller.dart';
import '../../notifications/notifications_screen.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader(this.account, {super.key});
  final Account account;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Tap(label: 'Mon profil', onTap: () => goTab(context, ShellTab.profile), child: InitialAvatar(account.initial)),
          const SizedBox(width: 12),
          Expanded(child: Greeting(account)),
          const SizedBox(width: 12),
          const NoticeBell(),
        ],
      );
}

class Greeting extends StatelessWidget {
  const Greeting(this.account, {super.key});
  final Account account;

  @override
  Widget build(BuildContext context) => Tap(
        scale: 1,
        onTap: () => goTab(context, ShellTab.profile),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${greeting()}, ${account.firstName}', maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(13, w: 500, c: BakkoColors.muted)),
            IconText(LucideIcons.mapPin, '${account.neighborhood}, Lomé', size: 16, iconColor: BakkoColors.greenInk, style: ts(15, w: 600, c: BakkoColors.ink)),
          ],
        ),
      );
}

class NoticeBell extends ConsumerWidget {
  const NoticeBell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread = ref.watch(memberProvider.select((m) => m.unread));
    return Stack(
      clipBehavior: Clip.none,
      children: [
        BkIconButton(
          LucideIcons.bell,
          label: unread > 0 ? 'Notifications, $unread non lues' : 'Notifications',
          onTap: () => open(context, const NotificationsScreen()),
        ),
        if (unread > 0)
          Positioned(
            right: -4,
            top: -4,
            child: IgnorePointer(child: ExcludeSemantics(child: PopIn(from: 0, child: CountBadge(unread, bg: BakkoColors.danger, fg: Colors.white, ring: BakkoColors.surface)))),
          ),
      ],
    );
  }
}

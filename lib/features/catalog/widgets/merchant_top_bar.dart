import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/config/env.dart';
import '../../../core/ui/theme.dart';
import '../../../core/ui/widgets.dart';
import '../catalog.dart';
import 'merchant_cards.dart';

/// Boutons posés sur la photo ; le fond et le nom apparaissent en défilant.
class MerchantTopBar extends StatelessWidget {
  const MerchantTopBar(this.m, {required this.scroll, super.key});
  final Merchant m;
  final ScrollController scroll;

  Future<void> _share() => SharePlus.instance.share(ShareParams(
        title: m.name,
        text: '${m.name} sur Bakko : ${m.rate} % de ton argent revient ! ${Env.webUrl}/boutique/${m.id}',
      ));

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: scroll,
        builder: (context, _) {
          final y = scroll.hasClients ? scroll.offset : 0.0;
          return Container(
            color: BakkoColors.surface.withValues(alpha: ((y - 140) / 80).clamp(0, 1) * .96),
            padding: EdgeInsets.fromLTRB(16, MediaQuery.paddingOf(context).top + 10, 16, 8),
            child: Row(
              children: [
                BkIconButton(LucideIcons.chevronLeft, label: 'Retour', onTap: () => Navigator.pop(context)),
                const SizedBox(width: 8),
                Expanded(
                  child: Opacity(
                    opacity: ((y - 180) / 60).clamp(0, 1),
                    child: ExcludeSemantics(
                      child: Text(m.name, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(16, w: 700)),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                BkIconButton(LucideIcons.share2, label: 'Partager', iconSize: 18, onTap: _share),
                const SizedBox(width: 8),
                FavButton(m.id!, size: 40),
              ],
            ),
          );
        },
      );
}

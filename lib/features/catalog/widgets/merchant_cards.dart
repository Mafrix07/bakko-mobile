import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/theme.dart';
import '../../../core/ui/widgets.dart';
import '../../../navigation.dart';
import '../../auth/auth_controller.dart';
import '../../member/member_controller.dart';
import '../catalog.dart';
import '../catalog_controller.dart';

/// Distance depuis le quartier du membre.
final distanceProvider = Provider<double Function(Merchant)>((ref) {
  final catalog = ref.watch(shownCatalogProvider);
  final quarter = ref.watch(authProvider.select((s) => s is SignedIn ? s.account.neighborhood : null));
  return (m) => catalog.distance(m, quarter);
});

class FavButton extends ConsumerWidget {
  const FavButton(this.merchantId, {this.size = 36, super.key});

  final String merchantId;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fav = ref.watch(memberProvider.select((m) => m.favorites.contains(merchantId)));
    return Tap(
      scale: .8,
      label: fav ? 'Retirer des favoris' : 'Ajouter aux favoris',
      onTap: () {
        Haptic.pop();
        ref.read(memberProvider.notifier).toggleFavorite(merchantId);
      },
      child: Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: Color(0x2E0F172A), offset: Offset(0, 1), blurRadius: 3)],
        ),
        child: PopIn(
          key: ValueKey(fav),
          from: fav ? .3 : 1,
          ms: 400,
          child: fav
              ? const Icon(Icons.favorite_rounded, size: 19, color: BakkoColors.danger)
              : const Icon(LucideIcons.heart, size: 17, color: BakkoColors.ink),
        ),
      ),
    );
  }
}

/// Carte verticale, pour les carrousels de l'accueil.
class MerchantCard extends ConsumerWidget {
  const MerchantCard(this.m, {super.key});
  final Merchant m;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final distance = km(ref.watch(distanceProvider)(m));
    return SizedBox(
      width: 240,
      child: Tap(
        scale: .985,
        onTap: () => openShop(context, m.id!),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Photo.merchant(m, width: 240, height: 136, radius: 16, iconSize: 40),
                Positioned(
                  left: 10,
                  top: 10,
                  child: Row(
                    children: [
                      CashbackBadge(m.rate!, boosted: m.boosted),
                      if (m.boostLabel case final label?) ...[
                        const SizedBox(width: 6),
                        Tag(label, bg: BakkoColors.ink, fg: BakkoColors.gold, size: 11, pad: const EdgeInsets.symmetric(horizontal: 8, vertical: 4)),
                      ],
                    ],
                  ),
                ),
                Positioned(right: 10, top: 10, child: FavButton(m.id!)),
                if (m.orderable)
                  Positioned(
                    left: 10,
                    bottom: 10,
                    child: Tag(
                      m.delivery != null ? 'Livraison' : 'À emporter',
                      icon: m.delivery != null ? LucideIcons.bike : LucideIcons.shoppingBag,
                      bg: BakkoColors.ink.withValues(alpha: .75),
                      fg: Colors.white,
                      size: 11,
                    ),
                  ),
                if (m.isNew)
                  const Positioned(right: 10, bottom: 10, child: Tag('Nouveau', bg: Colors.white, fg: BakkoColors.greenInk, size: 11, pad: EdgeInsets.symmetric(horizontal: 8, vertical: 4))),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(2, 10, 2, 0),
              child: Text(m.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(15, w: 600, ls: -.01)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(2, 2, 2, 0),
              child: Row(
                children: [
                  Stars(m.rating),
                  Flexible(
                    child: Text('  ·  ${m.quarter}  ·  $distance', maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(13, c: BakkoColors.muted)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Ligne compacte, pour les listes.
class MerchantRow extends ConsumerWidget {
  const MerchantRow(this.m, {super.key});
  final Merchant m;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Tap(
        scale: .99,
        onTap: () => openShop(context, m.id!),
        child: Container(
          padding: const EdgeInsets.fromLTRB(10, 10, 14, 10),
          decoration: cardBox(18),
          child: Row(
            children: [
              Photo.merchant(m, width: 68, height: 68, radius: 14, iconSize: 26),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(m.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(15, w: 600, ls: -.01)),
                    Text(
                      '${m.category.label} · ${m.quarter} · ${km(ref.watch(distanceProvider)(m))}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ts(13, c: BakkoColors.muted),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Stars(m.rating, reviews: m.reviews),
                        if (m.orderable)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(color: BakkoColors.surface, borderRadius: BorderRadius.circular(6)),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(LucideIcons.bike, size: 12, color: BakkoColors.ink2),
                                const SizedBox(width: 4),
                                Text('Commande', style: ts(11, w: 600, c: BakkoColors.ink2)),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  CashbackBadge(m.rate!, boosted: m.boosted, small: true, onPhoto: false),
                  if (m.boostLabel case final label?)
                    Padding(padding: const EdgeInsets.only(top: 4), child: Text(label, style: ts(11, w: 600, c: BakkoColors.goldInk))),
                ],
              ),
            ],
          ),
        ),
      );
}

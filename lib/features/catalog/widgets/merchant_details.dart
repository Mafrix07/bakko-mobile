import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/ui/theme.dart';
import '../../../core/ui/widgets.dart';
import '../../../core/utils/format.dart';
import '../../../navigation.dart';
import '../catalog.dart';
import 'merchant_cards.dart';

abstract final class MenuTitle {
  static String of(Category c) => switch (c.id) {
        'barbier' || 'beaute' || 'services' => 'Prestations',
        'resto' || 'maquis' || 'boissons' => 'Le menu',
        _ => 'Produits',
      };
}

class MerchantHeading extends StatelessWidget {
  const MerchantHeading(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(top: 28, bottom: 8), child: Text(text, style: ts(18, w: 700)));
}

/// Catégorie, nom, note, quartier, horaires.
class MerchantIdentity extends ConsumerWidget {
  const MerchantIdentity(this.m, {super.key});
  final Merchant m;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconText(glyph(m.category.icon), m.category.label, size: 16, gap: 6, style: ts(13, w: 600, c: m.accent)),
          const SizedBox(height: 4),
          Semantics(header: true, child: Text(m.name, style: ts(26, w: 700, h: 1.1, ls: -.025))),
          if (m.tagline.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 4), child: Text(m.tagline, style: ts(15, c: BakkoColors.muted))),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Stars(m.rating, reviews: m.reviews),
              IconText(LucideIcons.mapPin, '${m.quarter} · ${km(ref.watch(distanceProvider)(m))}', style: ts(13, w: 500, c: BakkoColors.ink2)),
              if (m.closesAt.isNotEmpty)
                IconText(Icons.circle, 'Ouvert · ferme à ${m.closesAt}', size: 8, gap: 6, iconColor: BakkoColors.green, style: ts(13, w: 500, c: BakkoColors.greenInk)),
            ],
          ),
          const SizedBox(height: 20),
        ],
      );
}

/// « 10 % de ton argent revient » ; carte sombre quand le taux est boosté.
class MerchantRateCard extends StatelessWidget {
  const MerchantRateCard(this.m, {super.key});
  final Merchant m;

  @override
  Widget build(BuildContext context) => FadeUp(
        delay: 150,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: m.boosted ? nightBox(20) : cardBox(),
          child: Row(
            children: [
              const PopIn(from: .7, delay: 200, turn: -.35, child: Coin(42)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${m.rate} % de ton argent revient', style: ts(18, w: 700, h: 1.25, c: m.boosted ? Colors.white : BakkoColors.ink)),
                    const SizedBox(height: 2),
                    Text(
                      m.boosted
                          ? '${m.boostLabel ?? 'Offre du moment'} au lieu de ${m.baseRate} %'
                          : 'Pour ${money(5000)} dépensés, tu récupères ${money(cashbackOf(5000, m.rate!))}',
                      style: ts(13, c: m.boosted ? Colors.white70 : BakkoColors.ink2),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
}

/// Livraison et retrait : prix et délais.
class OrderInfo extends StatelessWidget {
  const OrderInfo(this.m, {super.key});
  final Merchant m;

  String get _text {
    final ready = m.pickupEta;
    if (m.delivery case final d?) {
      return 'Livraison ${money(d.fee)}${d.eta.isEmpty ? '' : ' · ${d.eta}'} — ${ready == null ? 'ou à emporter' : 'ou à emporter en $ready'}';
    }
    return ready == null ? 'À emporter' : 'À emporter · prêt en $ready';
  }

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(top: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: cardBox(16),
        child: Row(
          children: [
            const Icon(LucideIcons.bike, size: 20, color: BakkoColors.greenInk),
            const SizedBox(width: 12),
            Expanded(child: Text(_text, style: ts(13, w: 500, c: BakkoColors.ink2))),
          ],
        ),
      );
}

class HowToEarn extends StatelessWidget {
  const HowToEarn(this.m, {super.key});
  final Merchant m;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(top: 20),
        padding: const EdgeInsets.all(20),
        decoration: cardBox(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Comment gagner ici', style: ts(16, w: 700)),
            const EarnStep(LucideIcons.banknote, 'Paie comme d\'habitude', 'Espèces, Mixx by Yas ou Flooz.'),
            EarnStep(LucideIcons.scanLine, 'Scanne le QR Bakko à la caisse', 'Ou tape le code ${m.code} affiché sur le chevalet.'),
            const EarnStep(LucideIcons.badgeCheck, 'Le vendeur valide', 'Ton cashback tombe sur ton compte.', green: true),
            const SizedBox(height: 20),
            BkButton('Je suis sur place, je scanne', icon: LucideIcons.scanLine, variant: Bv.dark, onTap: () => openScanner(context)),
          ],
        ),
      );
}

class EarnStep extends StatelessWidget {
  const EarnStep(this.icon, this.title, this.text, {this.green = false, super.key});
  final IconData icon;
  final String title;
  final String text;
  final bool green;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconChip(icon, bg: green ? BakkoColors.greenSoft : BakkoColors.surface, fg: green ? BakkoColors.greenInk : BakkoColors.ink),
            const SizedBox(width: 12),
            Expanded(child: TitleText(title, text)),
          ],
        ),
      );
}

/// Adresse, horaires, téléphone. Ce que la boutique n'a pas rempli n'apparaît pas.
class PracticalInfo extends StatelessWidget {
  const PracticalInfo(this.m, {super.key});
  final Merchant m;

  @override
  Widget build(BuildContext context) {
    final place = m.address.isEmpty ? m.name : m.address;
    return DividedCard(
      children: [
        InfoRow(
          LucideIcons.mapPin,
          place,
          '${m.quarter}, Lomé',
          action: BkButton(
            'Y aller',
            icon: LucideIcons.navigation,
            size: Bs.sm,
            block: false,
            variant: Bv.soft,
            onTap: () => openExternal(context, 'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent('$place, ${m.quarter}, Lomé')}'),
          ),
        ),
        if (m.hours.isNotEmpty) InfoRow(LucideIcons.clock, m.hours, 'Tous les jours'),
        if (togoPhone(m.phone) case final phone?)
          InfoRow(
            LucideIcons.phone,
            '+228 ${prettyPhone(phone)}',
            'Appeler la boutique',
            action: BkButton('Appeler', size: Bs.sm, block: false, variant: Bv.outline, onTap: () => openExternal(context, 'tel:+228$phone')),
          ),
      ],
    );
  }
}

class InfoRow extends StatelessWidget {
  const InfoRow(this.icon, this.title, this.text, {this.action, super.key});
  final IconData icon;
  final String title;
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            IconChip(icon),
            const SizedBox(width: 12),
            Expanded(child: TitleText(title, text, maxLines: 1)),
            ?action,
          ],
        ),
      );
}

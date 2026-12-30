import 'package:flutter/material.dart';

import '../../../core/ui/theme.dart';
import '../../../core/ui/widgets.dart';
import '../../../navigation.dart';
import '../../catalog/catalog.dart';
import '../../referral/referral_screen.dart';

typedef Promo = ({String eyebrow, String title, String cta, String? shop, String photo});

/// Bannières de la PWA (src/data/catalog.ts). Le taux affiché est toujours celui du catalogue.
const _promos = <Promo>[
  (eyebrow: 'Chez Tonton · {quarter}', title: 'Ton shawarma paie ton forfait', cta: '{rate} % remboursés', shop: 'tonton', photo: 'assets/img/p/tonton-xl.webp'),
  (eyebrow: 'Pizza Délice', title: 'Cashback x2 chez Pizza Délice', cta: '{rate} % remboursés', shop: 'pizzadelice', photo: 'assets/img/m/pizzadelice.webp'),
  (eyebrow: 'Concours Top Parrain', title: '50 000 F à gagner en invitant tes amis', cta: 'Je participe', shop: null, photo: 'assets/img/amis.webp'),
  (eyebrow: 'Fresh Cut · {quarter}', title: 'Ta coupe te rapporte {rate} %', cta: 'Voir le salon', shop: 'freshcut', photo: 'assets/img/m/freshcut.webp'),
];

class PromoCarousel extends StatefulWidget {
  const PromoCarousel(this.catalog, {super.key});
  final Catalog catalog;

  @override
  State<PromoCarousel> createState() => _PromoCarouselState();
}

class _PromoCarouselState extends State<PromoCarousel> {
  final _pages = PageController(viewportFraction: .88);
  int _index = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  /// Une offre n'est montrée que si la boutique existe ; « x2 » seulement si elle double vraiment.
  bool _isTrue(Promo p) {
    if (p.shop == null) return true;
    final shop = widget.catalog.byId(p.shop);
    if (shop == null) return false;
    return p.shop != 'pizzadelice' || shop.rate! >= 2 * shop.baseRate!;
  }

  @override
  Widget build(BuildContext context) {
    final promos = _promos.where(_isTrue).toList();
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        children: [
          SizedBox(
            height: 164 * MediaQuery.textScalerOf(context).scale(20) / 20, // suit la taille de texte du téléphone
            child: PageView.builder(
              controller: _pages,
              padEnds: false,
              itemCount: promos.length,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (_, i) => Padding(
                padding: EdgeInsets.only(left: i == 0 ? 16 : 6, right: 6),
                child: PromoCard(promos[i], shop: widget.catalog.byId(promos[i].shop)),
              ),
            ),
          ),
          const SizedBox(height: 12),
          PageDots(count: promos.length, index: _index),
        ],
      ),
    );
  }
}

class PromoCard extends StatelessWidget {
  const PromoCard(this.promo, {required this.shop, super.key});
  final Promo promo;
  final Merchant? shop;

  String _fill(String s) => s.replaceAll('{rate}', '${shop?.rate}').replaceAll('{quarter}', shop?.quarter ?? '');

  @override
  Widget build(BuildContext context) => Tap(
        scale: .985,
        onTap: () => shop == null ? open(context, const ReferralScreen()) : openShop(context, shop!.id!),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(promo.photo, fit: BoxFit.cover, alignment: const Alignment(0, -.5), cacheWidth: 900, excludeFromSemantics: true),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [for (final a in const [.85, .5, .0]) BakkoColors.ink.withValues(alpha: a)]),
                ),
              ),
              FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: .72,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_fill(promo.eyebrow), maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(12.5, w: 500, c: const Color(0xCCFFFFFF))),
                      const SizedBox(height: 6),
                      Expanded(child: Text(_fill(promo.title), maxLines: 3, overflow: TextOverflow.ellipsis, style: ts(20, w: 700, c: Colors.white, h: 1.15, ls: -.02))),
                      Tag(_fill(promo.cta), bg: BakkoColors.green, fg: BakkoColors.ink, size: 12.5, pad: const EdgeInsets.symmetric(horizontal: 12, vertical: 5)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}

class PageDots extends StatelessWidget {
  const PageDots({required this.count, required this.index, super.key});
  final int count;
  final int index;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 6,
          children: [
            for (var i = 0; i < count; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: i == index ? 16 : 6,
                height: 6,
                decoration: BoxDecoration(color: i == index ? BakkoColors.ink : const Color(0xFFCBD5E1), borderRadius: BorderRadius.circular(9)),
              ),
          ],
        ),
      );
}

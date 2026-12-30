import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../features/catalog/catalog.dart';
import '../theme.dart';

/// Icônes du catalogue ; un nom inconnu affiche un colis (comme components/ui/Glyph.tsx).
const _glyphs = <String, IconData>{
  'Apple': LucideIcons.apple, 'BatteryCharging': LucideIcons.batteryCharging, 'Bed': LucideIcons.bed, 'Beef': LucideIcons.beef,
  'BriefcaseBusiness': LucideIcons.briefcaseBusiness, 'Candy': LucideIcons.candy, 'Cherry': LucideIcons.cherry,
  'Citrus': LucideIcons.citrus, 'Coffee': LucideIcons.coffee, 'CookingPot': LucideIcons.cookingPot, 'CupSoda': LucideIcons.cupSoda,
  'Droplet': LucideIcons.droplet, 'Droplets': LucideIcons.droplets, 'Drumstick': LucideIcons.drumstick, 'Fish': LucideIcons.fish,
  'Flame': LucideIcons.flame, 'Flower2': LucideIcons.flower2, 'Footprints': LucideIcons.footprints, 'Gem': LucideIcons.gem,
  'Hand': LucideIcons.hand, 'Headphones': LucideIcons.headphones, 'Leaf': LucideIcons.leaf, 'Milk': LucideIcons.milk,
  'Package': LucideIcons.package, 'Paintbrush': LucideIcons.paintbrush, 'Pizza': LucideIcons.pizza, 'PlugZap': LucideIcons.plugZap,
  'Popcorn': LucideIcons.popcorn, 'Salad': LucideIcons.salad, 'Sandwich': LucideIcons.sandwich, 'Scissors': LucideIcons.scissors,
  'ShieldCheck': LucideIcons.shieldCheck, 'Shirt': LucideIcons.shirt, 'ShoppingBag': LucideIcons.shoppingBag,
  'ShoppingBasket': LucideIcons.shoppingBasket, 'Smartphone': LucideIcons.smartphone, 'Soup': LucideIcons.soup,
  'Sparkles': LucideIcons.sparkles, 'Store': LucideIcons.store, 'UtensilsCrossed': LucideIcons.utensilsCrossed,
  'WashingMachine': LucideIcons.washingMachine, 'Wheat': LucideIcons.wheat, 'Wind': LucideIcons.wind,
};

IconData glyph(String name) => _glyphs[name] ?? LucideIcons.package;

/// Photo, ou tuile à l'icône tant qu'il n'y en a pas (ou qu'elle ne se charge pas).
class Photo extends StatelessWidget {
  const Photo({required this.src, required this.icon, required this.tint, required this.accent, required this.iconSize, this.width, this.height, this.radius = 0, super.key});

  Photo.merchant(Merchant m, {required this.iconSize, this.width, this.height, this.radius = 0, super.key})
      : src = m.photo,
        icon = m.icon,
        tint = m.tint,
        accent = m.accent;

  Photo.product(Merchant m, {required this.src, required this.icon, required this.iconSize, this.width, this.height, this.radius = 0, super.key})
      : tint = m.tint,
        accent = m.accent;

  final String? src;
  final String icon;
  final Color tint;
  final Color accent;
  final double iconSize;
  final double? width;
  final double? height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final s = src;
    const align = Alignment(0, -.4);
    final tile = IconTile(icon, tint: tint, accent: accent, iconSize: iconSize);
    // Décodée à la taille affichée : les grandes photos ne saturent pas les petits téléphones.
    final cache = width == null || width! > 200 ? 1080 : (width! * MediaQuery.devicePixelRatioOf(context) * 1.6).round();
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        width: width,
        height: height,
        child: switch (s) {
          null => tile,
          _ when s.startsWith('assets/') =>
            Image.asset(s, fit: BoxFit.cover, alignment: align, cacheWidth: cache, excludeFromSemantics: true, errorBuilder: (_, _, _) => tile),
          _ => ColoredBox(
              color: BakkoColors.photo,
              child: Image.network(s, fit: BoxFit.cover, alignment: align, cacheWidth: cache, excludeFromSemantics: true, errorBuilder: (_, _, _) => tile),
            ),
        },
      ),
    );
  }
}

class IconTile extends StatelessWidget {
  const IconTile(this.icon, {required this.tint, required this.accent, required this.iconSize, super.key});
  final String icon;
  final Color tint;
  final Color accent;
  final double iconSize;

  @override
  Widget build(BuildContext context) => ColoredBox(color: tint, child: Center(child: Icon(glyph(icon), size: iconSize, color: accent)));
}

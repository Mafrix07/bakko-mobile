import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/network/app_exception.dart';
import '../../core/ui/theme.dart';
import '../../core/ui/widgets.dart';
import '../../core/utils/format.dart';
import '../../core/utils/location.dart';
import '../../navigation.dart';
import '../auth/auth_controller.dart';
import '../catalog/catalog.dart';
import '../member/member_controller.dart';
import '../orders/orders_screen.dart';
import 'cart.dart';
import 'widgets/cart_lines.dart';
import 'widgets/cart_total.dart';
import 'widgets/delivery_fields.dart';
import 'widgets/order_choices.dart';

class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key});

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  final _address = TextEditingController();
  final _landmark = TextEditingController();
  late bool _delivery = ref.read(cartSummaryProvider).merchant?.delivery != null;
  String _payment = 'mixx';
  bool _sending = false;

  bool _locating = false;
  Fix? _fix;

  @override
  void initState() {
    super.initState();
    if (ref.read(authProvider) case SignedIn(:final account)) _address.text = '${account.neighborhood ?? ''}, ';
  }

  @override
  void dispose() {
    _address.dispose();
    _landmark.dispose();
    super.dispose();
  }

  Future<void> _send(Merchant m) async {
    if (_sending) return;
    setState(() => _sending = true);
    final delivery = _delivery && m.delivery != null;
    final fix = delivery && !_locating ? _fix : null;
    final landmark = _landmark.text.trim();
    try {
      final order = await ref.read(memberProvider.notifier).placeOrder({
        'merchant_id': m.id,
        'items': ref.read(cartProvider).items,
        'mode': delivery ? 'delivery' : 'pickup',
        'payment': _payment,
        'address': delivery ? _address.text.trim() : null,
        'delivery_lat': fix?.lat,
        'delivery_lng': fix?.lng,
        'delivery_accuracy_m': fix?.accuracy,
        'delivery_landmark': delivery && landmark.isNotEmpty ? landmark : null,
      });
      if (!mounted) return;
      ref.read(cartProvider.notifier).clear();
      Haptic.success();
      await Navigator.of(context).pushReplacement(MaterialPageRoute<void>(builder: (_) => OrderScreen(id: order.id)));
    } on AppException catch (e) {
      if (!mounted) return;
      setState(() => _sending = false);
      if (!e.maybeSent) return showError(context, e);
      // Coupure en plein envoi : renvoyer pourrait créer une deuxième commande.
      final check = await confirmSheet(
        context,
        icon: LucideIcons.cloudOff,
        title: 'Connexion coupée',
        text: 'On ne sait pas si ta commande est partie. Regarde tes commandes : si elle y est, ne la refais pas.',
        yes: 'Voir mes commandes',
        no: 'Revenir au panier',
      );
      if (check && mounted) await open(context, const OrdersScreen());
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartSummaryProvider);
    final m = cart.merchant;
    if (m == null || cart.lines.isEmpty) return const EmptyCart();
    final delivery = _delivery && m.delivery != null;
    final fee = delivery ? m.delivery!.fee : 0;
    final ready = (!delivery || _address.text.trim().length > 6) && cart.lines.every((l) => l.$1.available) && !_locating;
    return DetailScaffold(
      header: PageHeader(
        'Mon panier',
        subtitle: m.name,
        right: BkIconButton(LucideIcons.trash2, label: 'Vider le panier', bg: Colors.transparent, fg: BakkoColors.muted, shadow: false, onTap: ref.read(cartProvider.notifier).clear),
      ),
      bottom: BkButton(
        _sending ? 'Envoi de la commande…' : 'Commander · ${money(cart.subtotal + fee)}',
        busy: _sending,
        onTap: ready ? () => _send(m) : null,
      ),
      children: [
        CartLines(shop: m, lines: cart.lines),
        const CartHeading('Comment tu le récupères ?'),
        ModeChoice(shop: m, delivery: delivery, onChanged: (v) => setState(() => _delivery = v)),
        // Gardé en vie : changer d'avis n'efface ni l'adresse ni la position.
        Visibility(
          visible: delivery,
          maintainState: true,
          child: DeliveryFields(
            address: _address,
            landmark: _landmark,
            onAddress: () => setState(() {}),
            onPosition: (fix, {required locating}) => setState(() {
              _fix = fix;
              _locating = locating;
            }),
          ),
        ),
        const CartHeading('Tu paies comment ?'),
        PaymentChoice(value: _payment, delivery: delivery, onChanged: (v) => setState(() => _payment = v)),
        CartTotal(cart: cart, shop: m, fee: fee),
      ],
    );
  }
}

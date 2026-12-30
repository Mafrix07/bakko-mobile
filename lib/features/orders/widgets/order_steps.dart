import 'package:flutter/material.dart';

import '../../../core/ui/theme.dart';
import '../../../core/ui/widgets.dart';
import '../../catalog/catalog.dart';
import '../../member/member.dart';

class OrderCancelled extends StatelessWidget {
  const OrderCancelled({super.key});

  @override
  Widget build(BuildContext context) => SurfaceCard(
        padding: const EdgeInsets.all(20),
        child: Center(child: Text('Commande annulée', style: ts(18, w: 700, c: BakkoColors.muted))),
      );
}

enum StepState { done, active, waiting }

/// Suivi : envoyée, en préparation, prête ou en route, remise.
class OrderSteps extends StatelessWidget {
  const OrderSteps({required this.order, required this.shop, super.key});
  final Order order;
  final Merchant shop;

  @override
  Widget build(BuildContext context) {
    final delivery = order.delivery;
    final steps = [
      ('Commande envoyée', '${shop.name} a bien reçu ta commande.'),
      ('En préparation', 'On prépare tout avec soin.'),
      delivery ? ('En route', 'Le livreur arrive chez toi.') : ('Prête à récupérer', 'Passe chez ${shop.name}, ${shop.quarter}.'),
      (delivery ? 'Livrée' : 'Récupérée', 'Ton cashback tombe sur ton compte.'),
    ];
    final current = order.status.index;
    final finished = order.status == OrderStatus.done;
    return SurfaceCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          for (final (i, (title, text)) in steps.indexed)
            OrderStep(
              number: i + 1,
              title: title,
              text: text,
              last: i == steps.length - 1,
              state: finished || i < current ? StepState.done : i == current ? StepState.active : StepState.waiting,
            ),
        ],
      ),
    );
  }
}

class OrderStep extends StatelessWidget {
  const OrderStep({required this.number, required this.title, required this.text, required this.state, required this.last, super.key});
  final int number;
  final String title;
  final String text;
  final StepState state;
  final bool last;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Column(
              children: [
                StepBullet(number, state: state),
                if (!last)
                  Expanded(child: Container(width: 2, constraints: const BoxConstraints(minHeight: 16), color: state == StepState.done ? BakkoColors.green : BakkoColors.line)),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(top: 4, bottom: last ? 0 : 20),
                child: state == StepState.waiting ? Text(title, style: ts(16, w: 700, c: BakkoColors.faint)) : TitleText(title, text, size: 16, w: 700),
              ),
            ),
          ],
        ),
      );
}

class StepBullet extends StatelessWidget {
  const StepBullet(this.number, {required this.state, super.key});
  final int number;
  final StepState state;

  @override
  Widget build(BuildContext context) => SizedBox.square(
        dimension: 32,
        child: Stack(
          fit: StackFit.expand,
          clipBehavior: Clip.none,
          children: [
            if (state == StepState.active) const StepPulse(),
            DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: switch (state) { StepState.done => BakkoColors.green, StepState.active => BakkoColors.ink, StepState.waiting => BakkoColors.surface },
              ),
              child: Center(
                child: state == StepState.done
                    ? const Icon(Icons.check_rounded, size: 20, color: BakkoColors.ink)
                    : Text('$number', style: ts(13, w: 700, c: state == StepState.active ? Colors.white : BakkoColors.faint, h: 1)),
              ),
            ),
          ],
        ),
      );
}

class StepPulse extends StatelessWidget {
  const StepPulse({super.key});

  @override
  Widget build(BuildContext context) => Loop(
        ms: 1500,
        still: 1,
        builder: (_, t) => Transform.scale(
          scale: 1 + .7 * t,
          child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, color: BakkoColors.green.withValues(alpha: .5 * (1 - t)))),
        ),
      );
}

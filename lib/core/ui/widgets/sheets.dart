import 'package:flutter/material.dart';

import '../theme.dart';

/// Tiroir qui monte du bas, se ferme en glissant vers le bas.
Future<T?> showSheet<T>(BuildContext context, WidgetBuilder builder, {bool dark = false}) => showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      elevation: 0,
      backgroundColor: dark ? BakkoColors.ink : BakkoColors.card,
      barrierColor: const Color(0x730F172A),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      clipBehavior: Clip.antiAlias,
      builder: (_) => SheetBody(dark: dark, builder: builder),
    );

class SheetBody extends StatelessWidget {
  const SheetBody({required this.dark, required this.builder, super.key});
  final bool dark;
  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) => DefaultTextStyle.merge(
        style: TextStyle(color: dark ? Colors.white : BakkoColors.ink),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SheetHandle(dark: dark),
              Flexible(child: SingleChildScrollView(child: Builder(builder: builder))),
            ],
          ),
        ),
      );
}

class SheetHandle extends StatelessWidget {
  const SheetHandle({required this.dark, super.key});
  final bool dark;

  @override
  Widget build(BuildContext context) => Container(
        width: 40,
        height: 6,
        margin: const EdgeInsets.only(top: 12, bottom: 8),
        decoration: BoxDecoration(color: dark ? const Color(0x40FFFFFF) : BakkoColors.line, borderRadius: BorderRadius.circular(9)),
      );
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/app_exception.dart';
import '../../core/ui/widgets.dart';
import '../catalog/catalog_controller.dart';
import 'auth_controller.dart';

/// Dernière étape de l'inscription : prénom et quartier (exigés par l'API pour scanner).
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _name = TextEditingController();
  final _referral = TextEditingController();
  String? _neighborhood;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadCatalog());
  }

  @override
  void dispose() {
    _name.dispose();
    _referral.dispose();
    super.dispose();
  }

  Future<void> _loadCatalog() async {
    if (mounted) await ref.read(catalogProvider.notifier).refreshIfStale();
  }

  Future<void> _submit() async {
    setState(() => _busy = true);
    try {
      final name = _name.text.trim();
      if (name.length < 2) throw const AppException('invalid_name');
      final neighborhood = _neighborhood;
      if (neighborhood == null) throw const AppException('invalid_neighborhood');
      await ref.read(authProvider.notifier).completeProfile(
            firstName: name,
            neighborhood: neighborhood,
            referral: _referral.text.trim(),
          );
    } catch (e) {
      if (mounted) showError(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final neighborhoods = ref.watch(catalogProvider)?.neighborhoods ?? const <String>[];
    return Scaffold(
      appBar: AppBar(title: const Text('Bienvenue')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            TextField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              autofillHints: const [AutofillHints.givenName],
              inputFormatters: [LengthLimitingTextInputFormatter(30)],
              decoration: const InputDecoration(labelText: 'Ton prénom'),
            ),
            const SizedBox(height: 16),
            if (neighborhoods.isEmpty)
              OutlinedButton(onPressed: _loadCatalog, child: const Text('Charger les quartiers'))
            else
              DropdownButtonFormField<String>(
                initialValue: _neighborhood,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Ton quartier'),
                items: [for (final n in neighborhoods) DropdownMenuItem(value: n, child: Text(n))],
                onChanged: (v) => setState(() => _neighborhood = v),
              ),
            const SizedBox(height: 16),
            TextField(
              controller: _referral,
              textCapitalization: TextCapitalization.characters,
              inputFormatters: [LengthLimitingTextInputFormatter(20)],
              decoration: const InputDecoration(labelText: 'Code de parrainage (facultatif)'),
            ),
            const SizedBox(height: 24),
            PrimaryButton(label: 'Commencer', busy: _busy, onPressed: _submit),
            TextButton(
              onPressed: _busy ? null : () => ref.read(authProvider.notifier).signOut(),
              child: const Text('Se déconnecter'),
            ),
          ],
        ),
      ),
    );
  }
}

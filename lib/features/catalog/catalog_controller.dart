import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/network/app_exception.dart';
import '../../core/providers.dart';
import '../scan/qr_payload.dart';
import 'catalog.dart';

final catalogProvider = NotifierProvider<CatalogController, Catalog?>(CatalogController.new);

/// Le catalogue à afficher : vide tant que rien n'est chargé.
final shownCatalogProvider = Provider<Catalog>((ref) => ref.watch(catalogProvider) ?? Catalog.empty);

/// Catalogue public, gardé dans un fichier pour reconnaître les boutiques hors ligne.
/// (Données publiques : le stockage chiffré est réservé au reste.)
class CatalogController extends Notifier<Catalog?> {
  static const _maxAge = Duration(minutes: 15);

  late Future<void> _ready;
  Future<void>? _loading;
  DateTime? _fetchedAt;

  @override
  Catalog? build() {
    _ready = _readCache();
    return null;
  }

  Future<File> _file() async => File('${(await getApplicationSupportDirectory()).path}/catalog.json');

  Future<void> _readCache() async {
    try {
      final file = await _file();
      if (!await file.exists()) return;
      final cached = Catalog.fromJson(jsonDecode(await file.readAsString()) as Map<String, dynamic>);
      state ??= cached;
    } catch (_) {
      // Cache absent ou abîmé : il sera réécrit.
    }
  }

  Future<void> refresh() => _loading ??= _fetch().whenComplete(() => _loading = null);

  Future<void> _fetch() async {
    final (json, catalog) =
        await ref.read(apiProvider).get('catalog', (j) => (j, Catalog.fromJson(j)), anonymous: true);
    state = catalog;
    _fetchedAt = DateTime.now();
    try {
      final file = await _file();
      // Écriture puis renommage : jamais de fichier à moitié écrit.
      final temp = await File('${file.path}.tmp').writeAsString(jsonEncode(json), flush: true);
      await temp.rename(file.path);
    } catch (_) {
      // Pas de place : le catalogue reste en mémoire.
    }
  }

  Future<void> refreshIfStale() async {
    await _ready;
    final at = _fetchedAt;
    if (at != null && DateTime.now().difference(at).abs() < _maxAge) return;
    try {
      await refresh();
    } on AppException {
      // Le cache reste utilisable.
    }
  }

  /// Boutique d'un QR déjà validé : l'identifiant et le code doivent désigner la même.
  Future<Merchant> fromQr(QrPayload qr) async {
    final merchant = await fromCode(qr.code);
    if (merchant.id != null && qr.merchantId != null && merchant.id != qr.merchantId) throw const AppException('invalid_qr');
    return merchant;
  }

  Future<Merchant> fromCode(String code) async {
    await _ready;
    final known = state?.byCode(code);
    if (known != null) return known;
    try {
      await refresh(); // boutique peut-être ouverte depuis le dernier chargement
    } on AppException {
      return Merchant.unverified(code);
    }
    return state?.byCode(code) ?? (throw const AppException('unknown_merchant'));
  }
}

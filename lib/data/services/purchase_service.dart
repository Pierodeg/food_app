import 'package:flutter_riverpod/flutter_riverpod.dart';
// ignore: unused_import
import 'package:purchases_flutter/purchases_flutter.dart';

// ─── RevenueCat temporaneamente disabilitato ──────────────────────────────────
// TODO: reinserire chiave API RevenueCat e riabilitare i metodi reali

class PurchaseService {
  // ─── Inizializzazione (no-op) ─────────────────────────────────────────────

  static Future<void> initialize() async {
    // RevenueCat disabilitato temporaneamente
  }

  // ─── Acquisto mensile ─────────────────────────────────────────────────────

  Future<bool> purchaseMonthly() async => false;

  // ─── Acquisto annuale ─────────────────────────────────────────────────────

  Future<bool> purchaseYearly() async => false;

  // ─── Ripristina acquisti ──────────────────────────────────────────────────

  Future<bool> restorePurchases() async => false;

  // ─── Verifica stato premium ───────────────────────────────────────────────

  Future<bool> isPremium() async => false;
}

// ─── Provider ─────────────────────────────────────────────────────────────────

final purchaseServiceProvider = Provider<PurchaseService>((ref) {
  return PurchaseService();
});

final isPremiumProvider = FutureProvider<bool>((ref) async {
  final service = ref.watch(purchaseServiceProvider);
  return service.isPremium();
});

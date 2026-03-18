import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

// ─── Chiavi prodotto ──────────────────────────────────────────────────────────

class PurchaseService {
  static const String _revenueCatApiKey = 'YOUR_REVENUECAT_API_KEY';
  static const String productMonthly = 'premium_monthly';
  static const String productYearly = 'premium_yearly';

  // ─── Inizializzazione ────────────────────────────────────────────────────────

  static Future<void> initialize() async {
    await Purchases.setLogLevel(LogLevel.debug);
    await Purchases.configure(
      PurchasesConfiguration(_revenueCatApiKey),
    );
  }

  // ─── Prodotti disponibili ────────────────────────────────────────────────────

  Future<List<Package>> getOfferings() async {
    try {
      final offerings = await Purchases.getOfferings();
      final current = offerings.current;
      if (current == null) return [];
      return current.availablePackages;
    } catch (_) {
      return [];
    }
  }

  // ─── Acquisto mensile ────────────────────────────────────────────────────────

  Future<bool> purchaseMonthly() async {
    try {
      final offerings = await Purchases.getOfferings();
      final pkg = offerings.current?.monthly;
      if (pkg == null) return false;
      final info = await Purchases.purchasePackage(pkg);
      return _hasPremium(info);
    } on PurchasesErrorCode catch (_) {
      return false;
    } catch (_) {
      return false;
    }
  }

  // ─── Acquisto annuale ────────────────────────────────────────────────────────

  Future<bool> purchaseYearly() async {
    try {
      final offerings = await Purchases.getOfferings();
      final pkg = offerings.current?.annual;
      if (pkg == null) return false;
      final info = await Purchases.purchasePackage(pkg);
      return _hasPremium(info);
    } on PurchasesErrorCode catch (_) {
      return false;
    } catch (_) {
      return false;
    }
  }

  // ─── Ripristina acquisti ─────────────────────────────────────────────────────

  Future<bool> restorePurchases() async {
    try {
      final info = await Purchases.restorePurchases();
      return _hasPremium(info);
    } catch (_) {
      return false;
    }
  }

  // ─── Verifica stato premium ──────────────────────────────────────────────────

  Future<bool> isPremium() async {
    try {
      final info = await Purchases.getCustomerInfo();
      return _hasPremium(info);
    } catch (_) {
      return false;
    }
  }

  bool _hasPremium(CustomerInfo info) {
    return info.entitlements.active.containsKey('premium');
  }
}

// ─── Provider ─────────────────────────────────────────────────────────────────

final purchaseServiceProvider = Provider<PurchaseService>((ref) {
  return PurchaseService();
});

final isPremiumProvider = FutureProvider<bool>((ref) async {
  final service = ref.watch(purchaseServiceProvider);
  return service.isPremium();
});

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SubscriptionService extends ChangeNotifier {
  bool _isPremium = false;
  DateTime? _expiryDate;

  bool get isPremium => _isPremium;
  DateTime? get expiryDate => _expiryDate;

  SubscriptionService() {
    _loadSubscriptionStatus();
  }

  Future<void> _loadSubscriptionStatus() async {
    final prefs = await SharedPreferences.getInstance();
    _isPremium = prefs.getBool('isPremium') ?? false;

    final expiryDateString = prefs.getString('expiryDate');
    if (expiryDateString != null) {
      _expiryDate = DateTime.parse(expiryDateString);

      // Check if subscription has expired
      if (_expiryDate!.isBefore(DateTime.now())) {
        _isPremium = false;
        _expiryDate = null;
        await prefs.setBool('isPremium', false);
        await prefs.remove('expiryDate');
      }
    }

    notifyListeners();
  }

  Future<void> setPremiumStatus(bool isPremium, {DateTime? expiryDate}) async {
    _isPremium = isPremium;
    _expiryDate = expiryDate;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isPremium', isPremium);

    if (expiryDate != null) {
      await prefs.setString('expiryDate', expiryDate.toIso8601String());
    } else {
      await prefs.remove('expiryDate');
    }

    notifyListeners();
  }

  // Simulate purchasing a subscription
  Future<bool> purchaseSubscription(String plan) async {
    try {
      // In a real app, this would connect to a payment processor
      // and validate the purchase server-side

      DateTime expiry;
      if (plan == 'monthly') {
        expiry = DateTime.now().add(const Duration(days: 30));
      } else if (plan == 'yearly') {
        expiry = DateTime.now().add(const Duration(days: 365));
      } else {
        return false;
      }

      await setPremiumStatus(true, expiryDate: expiry);
      return true;
    } catch (e) {
      print('Error purchasing subscription: $e');
      return false;
    }
  }

  // Cancel subscription
  Future<bool> cancelSubscription() async {
    try {
      await setPremiumStatus(false);
      return true;
    } catch (e) {
      print('Error canceling subscription: $e');
      return false;
    }
  }
}

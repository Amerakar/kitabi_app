import 'package:flutter/foundation.dart';

class WalletController extends ChangeNotifier {
  int _coins;

  WalletController({int initialCoins = 20}) : _coins = initialCoins;

  int get coins => _coins;

  bool canAfford(int cost) => cost >= 0 && _coins >= cost;

  bool trySpendCoins(int cost) {
    if (cost < 0 || _coins < cost) return false;
    _coins -= cost;
    notifyListeners();
    return true;
  }

  void refundCoins(int amount) {
    if (amount <= 0) return;
    _coins += amount;
    notifyListeners();
  }
}
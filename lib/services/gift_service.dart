// lib/services/gift_service.dart
import '../models/gift_model.dart';

class GiftService {
  // Mock coin balance - in a real app this would come from a provider or API
  int _coinBalance = 5000;

  int getCoinBalance() => _coinBalance;

  void setCoinBalance(int balance) => _coinBalance = balance;

  // Deduct coins when a gift is sent
  bool deductCoins(int amount) {
    if (_coinBalance >= amount) {
      _coinBalance -= amount;
      return true;
    }
    return false;
  }

  // Get all available gifts
  Future<List<Gift>> getAllGifts() async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));

    // Return mock gift data
    return [
      Gift(
        id: 'rose',
        name: 'Rose',
        category: 'mini',
        priceCoins: 100,
        lottieAsset: 'assets/lottie/rose.json',
      ),
      Gift(
        id: 'love_letter',
        name: 'Love Letter',
        category: 'mini',
        priceCoins: 200,
        lottieAsset: 'assets/lottie/love_letter.json',
      ),
      Gift(
        id: 'chocolate_box',
        name: 'Chocolate Box',
        category: 'mini',
        priceCoins: 300,
        lottieAsset: 'assets/lottie/chocolate.json',
      ),
      Gift(
        id: 'teddy_bear',
        name: 'Teddy Bear',
        category: 'premium',
        priceCoins: 500,
        lottieAsset: 'assets/lottie/teddy_bear.json',
      ),
      Gift(
        id: 'diamond',
        name: 'Diamond',
        category: 'premium',
        priceCoins: 1000,
        lottieAsset: 'assets/lottie/diamond.json',
      ),
      Gift(
        id: 'sports_car',
        name: 'Sports Car',
        category: 'special',
        priceCoins: 5000,
        lottieAsset: 'assets/lottie/car.json',
      ),
      Gift(
        id: 'rocket',
        name: 'Rocket',
        category: 'special',
        priceCoins: 10000,
        lottieAsset: 'assets/lottie/rocket.json',
      ),
      Gift(
        id: 'crown',
        name: 'Royal Crown',
        category: 'special',
        priceCoins: 20000,
        lottieAsset: 'assets/lottie/crown.json',
      ),
    ];
  }

  // Get gifts by category
  Future<List<Gift>> getGiftsByCategory(String category) async {
    final allGifts = await getAllGifts();
    return allGifts.where((gift) => gift.category == category).toList();
  }
}

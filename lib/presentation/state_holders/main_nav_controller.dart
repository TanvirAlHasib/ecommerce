import 'package:flutter/material.dart';

/// State holder for bottom navigation tab switching across screens.
class MainNavController extends ChangeNotifier {
  int _selectedIndex = 0;

  int get selectedIndex => _selectedIndex;

  void changeIndex(int index) {
    if (_selectedIndex == index) return;
    _selectedIndex = index;
    notifyListeners();
  }

  void selectHome() => changeIndex(0);
  void selectCategories() => changeIndex(1);
  void selectCart() => changeIndex(2);
  void selectWishlist() => changeIndex(3);
}

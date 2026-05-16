import 'package:flutter/material.dart';

// Simple global notifier for tab index
class NavigationProvider extends ChangeNotifier {
  int _currentTabIndex = 0;
  
  int get currentTabIndex => _currentTabIndex;
  
  void setTabIndex(int index) {
    if (_currentTabIndex != index) {
      _currentTabIndex = index;
      notifyListeners();
    }
  }
}
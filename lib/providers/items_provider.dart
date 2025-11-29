import 'package:flutter/foundation.dart';
import '../models/list_item_model.dart';

/// Efficient state management using Provider with selective notifications
class ItemsProvider extends ChangeNotifier {
  final List<ListItemModel> _allItems = [];
  FilterType _currentFilter = FilterType.all;
  int _selectiveRebuildCount = 0;

  // Image URLs
  final List<String> _imageUrls = List.generate(
    200,
    (index) => 'https://picsum.photos/200/300?random=${index + 1}',
  );

  ItemsProvider() {
    _initializeItems();
  }

  void _initializeItems() {
    _allItems.addAll(
      List.generate(
        1000,
        (index) => ListItemModel(
          id: index,
          title: 'Item #$index',
          imageUrl: _imageUrls[index % _imageUrls.length],
          isLiked: false,
          likeCount: (index * 3) % 100,
        ),
      ),
    );
  }

  FilterType get currentFilter => _currentFilter;
  int get selectiveRebuildCount => _selectiveRebuildCount;
  int get totalItems => _allItems.length;
  int get likedCount => _allItems.where((item) => item.isLiked).length;

  List<ListItemModel> get filteredItems {
    switch (_currentFilter) {
      case FilterType.liked:
        return _allItems.where((item) => item.isLiked).toList();
      case FilterType.notLiked:
        return _allItems.where((item) => !item.isLiked).toList();
      case FilterType.all:
      default:
        return _allItems;
    }
  }

  ListItemModel getItem(int id) {
    return _allItems.firstWhere((item) => item.id == id);
  }

  // ✅ GOOD: Only notifies listeners, but Selector ensures only changed items rebuild
  void toggleLike(int itemId) {
    final index = _allItems.indexWhere((item) => item.id == itemId);
    if (index == -1) return;

    final item = _allItems[index];
    // Create new immutable object instead of mutating
    _allItems[index] = item.copyWith(
      isLiked: !item.isLiked,
      likeCount: item.likeCount + (item.isLiked ? -1 : 1),
    );
    _selectiveRebuildCount++;

    // Notify listeners - Selector will compare old vs new item
    // Only items where the reference changed will rebuild
    notifyListeners();
  }

  // ✅ GOOD: Only rebuilds filter bar and list, not individual items
  void changeFilter(FilterType filter) {
    _currentFilter = filter;
    notifyListeners();
  }
}

/// Individual item provider for granular control
class SingleItemProvider extends ChangeNotifier {
  ListItemModel _item;

  SingleItemProvider(this._item);

  ListItemModel get item => _item;

  void toggleLike() {
    // Create new immutable object instead of mutating
    _item = _item.copyWith(
      isLiked: !_item.isLiked,
      likeCount: _item.likeCount + (_item.isLiked ? -1 : 1),
    );
    notifyListeners(); // Only this item rebuilds!
  }
}

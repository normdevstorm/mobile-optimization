/// Model for a list item with like state
/// Immutable for proper change detection with Selector
class ListItemModel {
  final int id;
  final String title;
  final String imageUrl;
  final bool isLiked;
  final int likeCount;

  const ListItemModel({
    required this.id,
    required this.title,
    required this.imageUrl,
    this.isLiked = false,
    this.likeCount = 0,
  });

  /// Create a copy with modified fields
  ListItemModel copyWith({
    int? id,
    String? title,
    String? imageUrl,
    bool? isLiked,
    int? likeCount,
  }) {
    return ListItemModel(
      id: id ?? this.id,
      title: title ?? this.title,
      imageUrl: imageUrl ?? this.imageUrl,
      isLiked: isLiked ?? this.isLiked,
      likeCount: likeCount ?? this.likeCount,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ListItemModel &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          imageUrl == other.imageUrl &&
          isLiked == other.isLiked &&
          likeCount == other.likeCount;

  @override
  int get hashCode =>
      id.hashCode ^
      title.hashCode ^
      imageUrl.hashCode ^
      isLiked.hashCode ^
      likeCount.hashCode;
}

/// Filter options
enum FilterType { all, liked, notLiked }

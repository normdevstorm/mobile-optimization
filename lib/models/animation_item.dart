/// Model for animation demo items
class AnimationItem {
  final int id;
  final String title;
  final String imageUrl;
  final double progress;

  const AnimationItem({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.progress,
  });

  AnimationItem copyWith({
    int? id,
    String? title,
    String? imageUrl,
    double? progress,
  }) {
    return AnimationItem(
      id: id ?? this.id,
      title: title ?? this.title,
      imageUrl: imageUrl ?? this.imageUrl,
      progress: progress ?? this.progress,
    );
  }
}

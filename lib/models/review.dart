class Review {
  final int id;
  final String customerName;
  final int foodId;
  final String content;
  final int rating;
  final String createdAt;

  Review({
    required this.id,
    required this.customerName,
    required this.foodId,
    required this.content,
    required this.rating,
    required this.createdAt,
  });
}
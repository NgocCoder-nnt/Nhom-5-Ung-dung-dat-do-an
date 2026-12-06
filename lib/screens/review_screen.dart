import 'package:flutter/material.dart';
import '../models/review.dart';
import '../utils/app_theme.dart';

class ReviewScreen extends StatefulWidget {
  const ReviewScreen({super.key});

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  final contentController = TextEditingController();
  int rating = 5;

  final List<Review> reviews = [];

  @override
  void dispose() {
    contentController.dispose();
    super.dispose();
  }

  void submitReview() {
    if (contentController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập nội dung đánh giá')),
      );
      return;
    }

    setState(() {
      reviews.insert(
        0,
        Review(
          id: DateTime.now().millisecondsSinceEpoch,
          customerName: 'Khách hàng',
          foodId: 0,
          content: contentController.text.trim(),
          rating: rating,
          createdAt: DateTime.now().toString(),
        ),
      );
      contentController.clear();
      rating = 5;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Cảm ơn bạn đã đánh giá!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Đánh giá ứng dụng')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Bạn cảm thấy Foodie thế nào?',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (index) {
              return IconButton(
                onPressed: () => setState(() => rating = index + 1),
                icon: Icon(
                  index < rating ? Icons.star : Icons.star_border,
                  color: Colors.orange,
                  size: 35,
                ),
              );
            }),
          ),
          TextField(
            controller: contentController,
            maxLines: 4,
            decoration: const InputDecoration(
              hintText: 'Nhập nhận xét của bạn...',
            ),
          ),
          const SizedBox(height: 14),
          ElevatedButton(
            onPressed: submitReview,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.all(14),
            ),
            child: const Text('Gửi đánh giá'),
          ),
          const SizedBox(height: 25),
          const Text(
            'Đánh giá gần đây',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          if (reviews.isEmpty)
            const Text('Chưa có đánh giá nào.')
          else
            ...reviews.map(
                  (review) => Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.person),
                  ),
                  title: Text(review.customerName),
                  subtitle: Text(review.content),
                  trailing: Text('⭐ ${review.rating}'),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
import 'package:flutter/material.dart';
import '../models/food.dart';
import '../utils/app_theme.dart';

class FoodCard extends StatelessWidget {
  final Food food;
  final VoidCallback onAdd;
  final VoidCallback? onTap;

  const FoodCard({
    super.key,
    required this.food,
    required this.onAdd,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Image.network(
                food.image,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: AppTheme.secondary.withValues(alpha: 0.25),
                  child: const Center(
                    child: Icon(Icons.fastfood, size: 45),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    food.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.text,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${food.price.toStringAsFixed(0)} đ',
                    style: const TextStyle(
                      color: AppTheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: onAdd,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 7),
                      ),
                      child: const Text('Thêm +'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
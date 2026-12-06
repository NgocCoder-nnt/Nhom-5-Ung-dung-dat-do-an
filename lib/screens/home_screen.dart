import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/food.dart';
import '../models/restaurant.dart';
import '../providers/cart_provider.dart';
import '../utils/app_theme.dart';
import '../widgets/food_card.dart';
import '../widgets/restaurant_card.dart';
import '../database/database_helper.dart';
import 'restaurant_screen.dart';
import 'cart_screen.dart';
import 'order_screen.dart';
import 'profile_screen.dart';
import 'map_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedIndex = 0;
  String searchText = '';

  List<Restaurant> restaurants = [];
  List<Food> foods = [];

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    try {
      final restaurantData =
      await DatabaseHelper.instance.getRestaurants();

      final foodData =
      await DatabaseHelper.instance.getFoods();

      debugPrint('========== KIỂM TRA DATABASE ==========');
      debugPrint('Số nhà hàng: ${restaurantData.length}');
      debugPrint('Số món ăn: ${foodData.length}');

      for (var r in restaurantData) {
        debugPrint('Nhà hàng: ${r.id} - ${r.name}');
      }

      for (var f in foodData.take(10)) {
        debugPrint(
          'Món: ${f.name} | RestaurantId: ${f.restaurantId}',
        );
      }

      if (!mounted) return;

      setState(() {
        restaurants = restaurantData;
        foods = foodData;
        isLoading = false;
      });
    } catch (e, stackTrace) {
      debugPrint('LỖI DATABASE: $e');
      debugPrint('$stackTrace');

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });
    }
  }


  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildHome(),
      const OrderScreen(),
      const MapScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: SafeArea(child: pages[selectedIndex]),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppTheme.primary,
        unselectedItemColor: AppTheme.grey,
        onTap: (index) {
          setState(() => selectedIndex = index);
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Trang chủ',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_outlined),
            label: 'Đơn hàng',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.map_outlined),
            label: 'Bản đồ',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Cá nhân',
          ),
        ],
      ),
      floatingActionButton: selectedIndex == 0
          ? Consumer<CartProvider>(
        builder: (context, cart, child) {
          return FloatingActionButton(
            backgroundColor: AppTheme.primary,
            foregroundColor: Colors.white,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const CartScreen(),
                ),
              );
            },
            child: Badge(
              label: Text('${cart.itemCount}'),
              isLabelVisible: cart.itemCount > 0,
              child: const Icon(Icons.shopping_cart),
            ),
          );
        },
      )
          : null,
    );
  }

  Widget _buildHome() {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    final filteredFoods = foods.where((food) {
      return food.name.toLowerCase().contains(searchText.toLowerCase());
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Xin chào 👋', style: TextStyle(color: AppTheme.grey)),
                  Text(
                    'Hôm nay ăn gì?',
                    style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.text,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.location_on, color: AppTheme.primary),
            const Text('TP. Hồ Chí Minh'),
          ],
        ),
        const SizedBox(height: 18),
        TextField(
          decoration: const InputDecoration(
            hintText: 'Tìm món ăn bạn yêu thích...',
            prefixIcon: Icon(Icons.search),
          ),
          onChanged: (value) {
            setState(() => searchText = value);
          },
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppTheme.secondary.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'FOODIE',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.text,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text('Đặt món dễ dàng – Giao hàng tận nơi'),
                  ],
                ),
              ),
              Icon(Icons.delivery_dining, size: 65, color: AppTheme.primary),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Nhà hàng nổi bật',
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 220,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: restaurants.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final restaurant = restaurants[index];

              return SizedBox(
                width: 190,
                child: RestaurantCard(
                  restaurant: restaurant,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => RestaurantScreen(
                          restaurant: restaurant,
                          foods: foods
                              .where((f) => f.restaurantId == restaurant.id)
                              .toList(),
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 20),
        Text(
          searchText.isEmpty ? 'Món ăn phổ biến' : 'Kết quả tìm kiếm',
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        if (filteredFoods.isEmpty)
          const Padding(
            padding: EdgeInsets.all(20),
            child: Center(child: Text('Không tìm thấy món ăn phù hợp')),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: filteredFoods.length,
            gridDelegate:
            const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.70,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemBuilder: (context, index) {
              final food = filteredFoods[index];

              return FoodCard(
                food: food,
                onAdd: () {
                  context.read<CartProvider>().addToCart(food);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Đã thêm ${food.name}')),
                  );
                },
              );
            },
          ),
      ],
    );
  }
}
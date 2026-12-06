import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/order.dart';
import '../utils/app_theme.dart';
import 'tracking_screen.dart';

class OrderScreen extends StatefulWidget {
  const OrderScreen({super.key});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  late Future<List<Order>> ordersFuture;

  @override
  void initState() {
    super.initState();
    ordersFuture = DatabaseHelper.instance.getOrders();
  }

  Future<void> refreshOrders() async {
    setState(() {
      ordersFuture = DatabaseHelper.instance.getOrders();
    });
    await ordersFuture;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Đơn hàng của tôi'),
        actions: [
          IconButton(
            onPressed: refreshOrders,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<List<Order>>(
        future: ordersFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final orders = snapshot.data ?? [];

          if (orders.isEmpty) {
            return const Center(
              child: Text('Bạn chưa có đơn hàng nào'),
            );
          }

          return RefreshIndicator(
            onRefresh: refreshOrders,
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: orders.length,
              itemBuilder: (context, index) {
                final order = orders[index];

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: AppTheme.secondary,
                      child: Icon(Icons.receipt_long, color: AppTheme.text),
                    ),
                    title: Text(
                      'Đơn hàng #${order.id}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      '${order.createdAt.substring(0, 16).replaceFirst('T', ' ')}\n'
                          '${order.total.toStringAsFixed(0)} đ\n'
                          'Trạng thái: ${order.status}',
                    ),
                    isThreeLine: true,
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => TrackingScreen(order: order),
                        ),
                      ).then((_) => refreshOrders());
                    },
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../database/database_helper.dart';
import '../models/order.dart';
import '../providers/cart_provider.dart';
import '../services/auth_service.dart';
import '../utils/app_theme.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();

  String paymentMethod = 'Thanh toán khi nhận hàng (COD)';
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    nameController.text = AuthService.currentName;
    phoneController.text = AuthService.currentPhone;
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    super.dispose();
  }

  Future<void> placeOrder() async {
    if (!_formKey.currentState!.validate()) return;

    final cart = context.read<CartProvider>();

    if (cart.items.isEmpty) return;

    setState(() => isSaving = true);

    try {
      final order = Order(
        id: 0,
        customerName: nameController.text.trim(),
        phone: phoneController.text.trim(),
        address: addressController.text.trim(),
        total: cart.totalPrice,
        paymentMethod: paymentMethod,
        status: 'Đang xác nhận',
        createdAt: DateTime.now().toIso8601String(),
      );

      final orderId = await DatabaseHelper.instance.insertOrder(order);

      cart.clearCart();

      if (!mounted) return;

      if (paymentMethod == 'Chuyển khoản QR (demo)') {
        await showDialog(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('Thanh toán QR demo'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.qr_code_2, size: 150),
                const Text('Đây là mã QR minh họa. Không phải giao dịch ngân hàng thật.'),
                const SizedBox(height: 10),
                Text(
                  'Số tiền: ${order.total.toStringAsFixed(0)} đ',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Đã hiểu'),
              ),
            ],
          ),
        );
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Đặt hàng thành công! Mã đơn: $orderId')),
      );

      Navigator.pop(context);
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Không thể tạo đơn hàng: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final total = context.watch<CartProvider>().totalPrice;

    return Scaffold(
      appBar: AppBar(title: const Text('Xác nhận đơn hàng')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Thông tin người nhận',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Họ và tên',
                prefixIcon: Icon(Icons.person_outline),
              ),
              validator: (value) =>
              value == null || value.trim().isEmpty
                  ? 'Vui lòng nhập họ tên'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Số điện thoại',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
              validator: (value) {
                if (value == null || !RegExp(r'^[0-9]{10,11}$').hasMatch(value)) {
                  return 'Số điện thoại phải có 10–11 chữ số';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: addressController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Địa chỉ giao hàng',
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
              validator: (value) =>
              value == null || value.trim().isEmpty
                  ? 'Vui lòng nhập địa chỉ'
                  : null,
            ),
            const SizedBox(height: 22),
            const Text(
              'Phương thức thanh toán',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
            RadioListTile<String>(
              value: 'Thanh toán khi nhận hàng (COD)',
              groupValue: paymentMethod,
              activeColor: AppTheme.primary,
              title: const Text('Thanh toán khi nhận hàng (COD)'),
              onChanged: (value) {
                setState(() => paymentMethod = value!);
              },
            ),
            RadioListTile<String>(
              value: 'Chuyển khoản QR (demo)',
              groupValue: paymentMethod,
              activeColor: AppTheme.primary,
              title: const Text('Chuyển khoản QR (demo)'),
              onChanged: (value) {
                setState(() => paymentMethod = value!);
              },
            ),
            const SizedBox(height: 20),
            Text(
              'Tổng thanh toán: ${total.toStringAsFixed(0)} đ',
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: AppTheme.primary,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isSaving ? null : placeOrder,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(15),
                ),
                child: isSaving
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('XÁC NHẬN ĐẶT HÀNG'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/order.dart';
import '../utils/app_theme.dart';
import 'map_screen.dart';

class TrackingScreen extends StatefulWidget {
  final Order order;

  const TrackingScreen({
    super.key,
    required this.order,
  });

  @override
  State<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen> {
  late String status;

  final List<String> statuses = [
    'Đang xác nhận',
    'Đã xác nhận',
    'Đang chuẩn bị món',
    'Đang giao hàng',
    'Đã giao hàng',
  ];

  @override
  void initState() {
    super.initState();
    status = widget.order.status;
  }

  Future<void> changeStatus(String value) async {
    setState(() => status = value);
    await DatabaseHelper.instance.updateOrderStatus(
      widget.order.id,
      value,
    );
  }

  @override
  Widget build(BuildContext context) {
    int currentStep = statuses.indexOf(status);
    if (currentStep < 0) currentStep = 0;

    return Scaffold(
      appBar: AppBar(title: Text('Theo dõi đơn #${widget.order.id}')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Icon(
            Icons.delivery_dining,
            size: 85,
            color: AppTheme.primary,
          ),
          const Center(
            child: Text(
              'Trạng thái giao hàng',
              style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 20),
          Stepper(
            currentStep: currentStep,
            controlsBuilder: (_, __) => const SizedBox.shrink(),
            steps: statuses.map((value) {
              final index = statuses.indexOf(value);

              return Step(
                title: Text(value),
                content: Text(
                  index <= currentStep
                      ? 'Đã hoàn thành bước này'
                      : 'Đang chờ xử lý',
                ),
                isActive: index <= currentStep,
                state: index < currentStep
                    ? StepState.complete
                    : index == currentStep
                    ? StepState.editing
                    : StepState.indexed,
              );
            }).toList(),
          ),
          const SizedBox(height: 15),
          const Text(
            'Thông tin giao hàng',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text('Người nhận: ${widget.order.customerName}'),
          Text('Số điện thoại: ${widget.order.phone}'),
          Text('Địa chỉ: ${widget.order.address}'),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const MapScreen(),
                ),
              );
            },
            icon: const Icon(Icons.map),
            label: const Text('Xem bản đồ'),
          ),
          const SizedBox(height: 18),

          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            value: status,
            decoration: const InputDecoration(
              labelText: 'Cập nhật trạng thái',
            ),
            items: statuses.map((value) {
              return DropdownMenuItem(
                value: value,
                child: Text(value),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) changeStatus(value);
            },
          ),
        ],
      ),
    );
  }
}
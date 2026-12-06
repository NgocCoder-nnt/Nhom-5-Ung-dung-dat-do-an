import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../utils/app_theme.dart';

class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const restaurantLocation = LatLng(10.8015, 106.6268);
    const deliveryLocation = LatLng(10.8050, 106.6350);

    return Scaffold(
      appBar: AppBar(title: const Text('Bản đồ giao hàng')),
      body: Column(
        children: [
          Expanded(
            child: FlutterMap(
              options: const MapOptions(
                initialCenter: restaurantLocation,
                initialZoom: 14,
              ),
              children: [
                TileLayer(
                  urlTemplate:
                  'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.foodie_app',
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: restaurantLocation,
                      width: 50,
                      height: 50,
                      child: const Icon(
                        Icons.restaurant,
                        color: Colors.red,
                        size: 38,
                      ),
                    ),
                    Marker(
                      point: deliveryLocation,
                      width: 50,
                      height: 50,
                      child: const Icon(
                        Icons.location_on,
                        color: AppTheme.primary,
                        size: 42,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            color: Colors.white,
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Thông tin vị trí',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 10),
                Row(
                  children: [
                    Icon(Icons.restaurant, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Nhà hàng mẫu'),
                  ],
                ),
                SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.location_on, color: AppTheme.primary),
                    SizedBox(width: 8),
                    Text('Vị trí giao hàng mẫu'),
                  ],
                ),
                SizedBox(height: 10),
                Text(
                  'Bản đồ sử dụng OpenStreetMap và vị trí minh họa. '
                      'Ứng dụng chưa lấy GPS thực tế hoặc theo dõi shipper trực tiếp.',
                  style: TextStyle(color: AppTheme.grey, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
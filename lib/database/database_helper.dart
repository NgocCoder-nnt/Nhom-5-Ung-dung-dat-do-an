
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'dart:io';
import 'package:flutter/services.dart';
import '../models/order.dart';
import '../models/food.dart';
import '../models/restaurant.dart';

class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;

    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'food.db');

    // Sao chép food.db từ assets vào bộ nhớ ứng dụng nếu chưa có
    final file = File(path);

    if (!await file.exists()) {
      final data = await rootBundle.load('assets/database/food.db');

      final bytes = data.buffer.asUint8List(
        data.offsetInBytes,
        data.lengthInBytes,
      );

      await file.writeAsBytes(bytes, flush: true);
    }

    _database = await openDatabase(path);

// Tạo bảng còn thiếu
    await _createTables(_database!);

// Thêm nhà hàng nếu chưa có
    await _insertRestaurants(_database!);

    return _database!;
  }

  // Tạo các bảng
  Future<void> _createTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS orders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        customerName TEXT NOT NULL,
        phone TEXT NOT NULL,
        address TEXT NOT NULL,
        total REAL NOT NULL,
        paymentMethod TEXT NOT NULL,
        status TEXT NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS restaurants (
        id INTEGER PRIMARY KEY,
        name TEXT NOT NULL,
        address TEXT,
        image TEXT,
        description TEXT,
        rating REAL,
        latitude REAL,
        longitude REAL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS foods (
        id INTEGER PRIMARY KEY,
        restaurantId INTEGER NOT NULL,
        categoryId INTEGER NOT NULL,
        name TEXT NOT NULL,
        description TEXT,
        price REAL NOT NULL,
        image TEXT,
        isAvailable INTEGER DEFAULT 1,
        rating REAL DEFAULT 5,
        FOREIGN KEY (restaurantId)
          REFERENCES restaurants(id)
      )
    ''');
  }

  // Thêm dữ liệu nhà hàng ban đầu
  Future<void> _insertRestaurants(Database db) async {
    final restaurants = [
      Restaurant(
        id: 1,
        name: 'Cơm Ngon Foodie',
        address: 'Quận Tân Phú, TP. Hồ Chí Minh',
        image: 'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=700',
        description: 'Các món cơm thơm ngon mỗi ngày.',
        rating: 4.8,
        latitude: 10.8015,
        longitude: 106.6268,
      ),
      Restaurant(
        id: 2,
        name: 'Mì Cay Foodie',
        address: 'Quận Tân Bình, TP. Hồ Chí Minh',
        image: 'https://images.unsplash.com/photo-1569718212165-3a8278d5f624?w=700',
        description: 'Mì và các món nước hấp dẫn.',
        rating: 4.7,
        latitude: 10.8010,
        longitude: 106.6520,
      ),
      Restaurant(
        id: 3,
        name: 'Chicken Foodie',
        address: 'Quận 10, TP. Hồ Chí Minh',
        image: 'https://images.unsplash.com/photo-1626082927389-6cd097cdc6ec?w=700',
        description: 'Gà rán giòn ngon.',
        rating: 4.8,
        latitude: 10.7730,
        longitude: 106.6670,
      ),
      Restaurant(
        id: 4,
        name: 'Burger Station',
        address: 'Quận 10, TP. Hồ Chí Minh',
        image: 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=700',
        description: 'Burger thơm ngon.',
        rating: 4.6,
        latitude: 10.7730,
        longitude: 106.6670,
      ),
      Restaurant(
        id: 5,
        name: 'Pizza House',
        address: 'Quận Tân Bình, TP. Hồ Chí Minh',
        image: 'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=700',
        description: 'Pizza với nhiều loại topping.',
        rating: 4.7,
        latitude: 10.8010,
        longitude: 106.6520,
      ),
      Restaurant(
        id: 6,
        name: 'Fresh Drink',
        address: 'Quận Tân Phú, TP. Hồ Chí Minh',
        image: 'https://images.unsplash.com/photo-1544145945-f90425340c7e?w=700',
        description: 'Đồ uống tươi mát.',
        rating: 4.5,
        latitude: 10.8015,
        longitude: 106.6268,
      ),
      Restaurant(
        id: 7,
        name: 'Ăn Vặt Foodie',
        address: 'Quận Tân Phú, TP. Hồ Chí Minh',
        image: 'https://images.unsplash.com/photo-1621939514649-280e2aa7f3c2?w=700',
        description: 'Các món ăn vặt hấp dẫn.',
        rating: 4.6,
        latitude: 10.8015,
        longitude: 106.6268,
      ),
      Restaurant(
        id: 8,
        name: 'Hải Sản Foodie',
        address: 'Quận Tân Bình, TP. Hồ Chí Minh',
        image: 'https://images.unsplash.com/photo-1559737558-2f5a35f4523b?w=700',
        description: 'Hải sản tươi ngon.',
        rating: 4.9,
        latitude: 10.8010,
        longitude: 106.6520,
      ),
    ];

    final batch = db.batch();

    for (final restaurant in restaurants) {
      batch.insert(
        'restaurants',
        restaurant.toMap(),
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }

    await batch.commit(noResult: true);
  }

  // Đọc 100 món ăn từ XML và lưu vào SQLite

  // Lấy tất cả món ăn
  Future<List<Food>> getFoods() async {
    final db = await database;

    final result = await db.query(
      'foods',
      orderBy: 'id ASC',
    );

    return result.map((item) => Food.fromMap(item)).toList();
  }

  // Lấy tất cả nhà hàng
  Future<List<Restaurant>> getRestaurants() async {
    final db = await database;

    final result = await db.query(
      'restaurants',
      orderBy: 'id ASC',
    );

    return result.map((item) => Restaurant.fromMap(item)).toList();
  }

  // Lấy món ăn theo nhà hàng
  Future<List<Food>> getFoodsByRestaurant(int restaurantId) async {
    final db = await database;

    final result = await db.query(
      'foods',
      where: 'restaurantId = ?',
      whereArgs: [restaurantId],
      orderBy: 'id ASC',
    );

    return result.map((item) => Food.fromMap(item)).toList();
  }

  // Lấy món ăn theo danh mục
  Future<List<Food>> getFoodsByCategory(int categoryId) async {
    final db = await database;

    final result = await db.query(
      'foods',
      where: 'categoryId = ?',
      whereArgs: [categoryId],
      orderBy: 'id ASC',
    );

    return result.map((item) => Food.fromMap(item)).toList();
  }

  // Thêm đơn hàng
  Future<int> insertOrder(Order order) async {
    final db = await database;
    return db.insert('orders', order.toMap());
  }

  // Lấy danh sách đơn hàng
  Future<List<Order>> getOrders() async {
    final db = await database;

    final result = await db.query(
      'orders',
      orderBy: 'id DESC',
    );

    return result.map((item) => Order.fromMap(item)).toList();
  }

  // Lấy đơn hàng theo ID
  Future<Order?> getOrderById(int id) async {
    final db = await database;

    final result = await db.query(
      'orders',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (result.isEmpty) return null;

    return Order.fromMap(result.first);
  }

  // Cập nhật trạng thái đơn hàng
  Future<void> updateOrderStatus(int id, String status) async {
    final db = await database;

    await db.update(
      'orders',
      {'status': status},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/product.dart';
import '../models/order.dart';

class DBHelper {
  static final DBHelper _instance = DBHelper._internal();
  factory DBHelper() => _instance;
  DBHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    String path = join(await getDatabasesPath(), 'ecommerce.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _createTables,
    );
  }

  Future<void> _createTables(Database db, int version) async {
    await db.execute('''
      CREATE TABLE products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        description TEXT,
        price REAL NOT NULL,
        category TEXT,
        imageUrl TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE cart (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        productId INTEGER NOT NULL,
        quantity INTEGER NOT NULL DEFAULT 1,
        FOREIGN KEY (productId) REFERENCES products(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE orders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL,
        totalAmount REAL NOT NULL,
        status TEXT NOT NULL
      )
    ''');

    await _insertSampleData(db);
  }

  Future<void> _insertSampleData(Database db) async {
    final List<Map<String, dynamic>> sampleProducts = [
      {
        'name': 'Smartphone Samsung Galaxy A55',
        'description': 'Écran AMOLED 6.6 pouces, 128Go, caméra triple 50MP. Batterie 5000mAh, charge rapide 25W. Android 14.',
        'price': 185000.0,
        'category': 'Électronique',
        'imageUrl': 'https://images.unsplash.com/photo-1511707171634-5f897ff02aa9?w=400&h=300&fit=crop',
      },
      {
        'name': 'Écouteurs Sony WH-1000XM5',
        'description': 'Casque sans fil avec réduction de bruit active de classe mondiale. Autonomie 30h, son Hi-Res Audio.',
        'price': 95000.0,
        'category': 'Électronique',
        'imageUrl': 'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=400&h=300&fit=crop',
      },
      {
        'name': 'Sac à dos Nike Brasilia',
        'description': 'Sac à dos sport 30L, compartiments multiples, dos rembourré ergonomique. Tissu polyester résistant.',
        'price': 22000.0,
        'category': 'Mode',
        'imageUrl': 'https://images.unsplash.com/photo-1553062407-98eeb64c6a62?w=400&h=300&fit=crop',
      },
      {
        'name': 'Montre Samsung Galaxy Watch 6',
        'description': 'Suivi santé avancé, GPS, fréquence cardiaque, SpO2. Étanche 5ATM, autonomie 40h.',
        'price': 120000.0,
        'category': 'Électronique',
        'imageUrl': 'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=400&h=300&fit=crop',
      },
      {
        'name': 'Flutter & Dart - Guide Complet',
        'description': 'Maîtrisez Flutter 3 de zéro à expert avec des projets réels. 450 pages, exercices inclus. Édition 2026.',
        'price': 12000.0,
        'category': 'Livres',
        'imageUrl': 'https://images.unsplash.com/photo-1532012197267-da84d127e765?w=400&h=300&fit=crop',
      },
      {
        'name': 'Chargeur Anker 65W USB-C',
        'description': 'Chargeur GaN ultra-compact 65W, compatible PD 3.0. Charge simultanée 2 appareils. Câble inclus.',
        'price': 18000.0,
        'category': 'Électronique',
        'imageUrl': 'https://images.unsplash.com/photo-1583863788434-e58a36330cf0?w=400&h=300&fit=crop',
      },
      {
        'name': 'Sneakers Nike Air Max 270',
        'description': 'Chaussures running avec bulle Air Max visible. Tige en mesh respirant, semelle intermédiaire foam.',
        'price': 65000.0,
        'category': 'Mode',
        'imageUrl': 'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=400&h=300&fit=crop',
      },
      {
        'name': 'Lampe de Bureau LED Intelligente',
        'description': 'Lampe LED 12W, 3 températures de couleur, intensité réglable. Port USB intégré, bras flexible 360°.',
        'price': 15000.0,
        'category': 'Maison',
        'imageUrl': 'https://images.unsplash.com/photo-1507473885765-e6ed057f782c?w=400&h=300&fit=crop',
      },
      {
        'name': 'iPad Apple 10ème génération',
        'description': 'Tablette 10.9 pouces, puce A14 Bionic, 64Go Wi-Fi. Écran Liquid Retina, caméra 12MP. USB-C.',
        'price': 320000.0,
        'category': 'Électronique',
        'imageUrl': 'https://images.unsplash.com/photo-1544244015-0df4592987d0?w=400&h=300&fit=crop',
      },
      {
        'name': 'Parfum Hugo Boss Bottled',
        'description': 'Eau de toilette 100ml. Fragrance boisée et épicée pour homme. Longue tenue, senteur signature.',
        'price': 35000.0,
        'category': 'Beauté',
        'imageUrl': 'https://images.unsplash.com/photo-1541643600914-78b084683702?w=400&h=300&fit=crop',
      },
    ];

    for (var product in sampleProducts) {
      await db.insert('products', product);
    }
  }

  Future<List<Product>> getProducts() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('products');
    return List.generate(maps.length, (i) => Product.fromMap(maps[i]));
  }

  Future<void> addToCart(int productId) async {
    final db = await database;
    final existing = await db.query('cart', where: 'productId = ?', whereArgs: [productId]);
    if (existing.isNotEmpty) {
      await db.rawUpdate('UPDATE cart SET quantity = quantity + 1 WHERE productId = ?', [productId]);
    } else {
      await db.insert('cart', {'productId': productId, 'quantity': 1});
    }
  }

  Future<List<Map<String, dynamic>>> getCartItems() async {
    final db = await database;
    return await db.rawQuery('''
      SELECT cart.id, cart.quantity,
             products.id as productId, products.name, products.price,
             products.imageUrl, products.description, products.category
      FROM cart
      JOIN products ON cart.productId = products.id
    ''');
  }

  Future<void> removeFromCart(int cartId) async {
    final db = await database;
    await db.delete('cart', where: 'id = ?', whereArgs: [cartId]);
  }

  Future<void> clearCart() async {
    final db = await database;
    await db.delete('cart');
  }

  Future<void> updateCartQuantity(int cartId, int quantity) async {
    final db = await database;
    if (quantity <= 0) {
      await removeFromCart(cartId);
    } else {
      await db.update('cart', {'quantity': quantity}, where: 'id = ?', whereArgs: [cartId]);
    }
  }

  Future<int> getCartCount() async {
    final items = await getCartItems();
    return items.fold(0, (sum, item) => sum + (item['quantity'] as int));
  }

  Future<int> createOrder(double total) async {
    final db = await database;
    return await db.insert('orders', {
      'date': DateTime.now().toIso8601String(),
      'totalAmount': total,
      'status': 'Confirmée',
    });
  }

  Future<List<Order>> getOrders() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('orders', orderBy: 'id DESC');
    return List.generate(maps.length, (i) => Order.fromMap(maps[i]));
  }
}

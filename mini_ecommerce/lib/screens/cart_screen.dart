import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import 'order_confirmation_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final DBHelper _db = DBHelper();
  List<Map<String, dynamic>> _cartItems = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCart();
  }

  Future<void> _loadCart() async {
    final items = await _db.getCartItems();
    setState(() {
      _cartItems = items;
      _isLoading = false;
    });
  }

  double get _total => _cartItems.fold(
        0,
        (sum, item) => sum + ((item['price'] as num).toDouble() * (item['quantity'] as int)),
      );

  int get _totalItems => _cartItems.fold(
        0,
        (sum, item) => sum + (item['quantity'] as int),
      );

  Future<void> _removeItem(int cartId) async {
    await _db.removeFromCart(cartId);
    _loadCart();
  }

  Future<void> _updateQty(int cartId, int qty) async {
    await _db.updateCartQuantity(cartId, qty);
    _loadCart();
  }

  Future<void> _validerCommande() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Confirmer la commande'),
        content: Text(
          'Vous allez passer une commande de ${_total.toStringAsFixed(0)} FCFA pour $_totalItems article(s).\n\nConfirmer ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6C3FE8), foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Confirmer'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final orderId = await _db.createOrder(_total);
      await _db.clearCart();
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => OrderConfirmationScreen(orderId: orderId, total: _total),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text('Mon Panier 🛒'),
        backgroundColor: const Color(0xFF6C3FE8),
        foregroundColor: Colors.white,
        actions: [
          if (_cartItems.isNotEmpty)
            TextButton(
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Vider le panier'),
                    content: const Text('Supprimer tous les articles ?'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Non')),
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('Oui', style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                );
                if (confirm == true) {
                  await _db.clearCart();
                  _loadCart();
                }
              },
              child: const Text('Vider', style: TextStyle(color: Colors.white70)),
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF6C3FE8)))
          : _cartItems.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0ECFF),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.shopping_cart_outlined, size: 70, color: Color(0xFF6C3FE8)),
                      ),
                      const SizedBox(height: 20),
                      const Text('Votre panier est vide', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      const Text('Ajoutez des produits pour commencer', style: TextStyle(color: Colors.grey)),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6C3FE8),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        ),
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Continuer mes achats'),
                      ),
                    ],
                  ),
                )
              : Column(
                  children: [
                    // Résumé en haut
                    Container(
                      margin: const EdgeInsets.all(12),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0ECFF),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.info_outline, color: Color(0xFF6C3FE8), size: 18),
                          const SizedBox(width: 8),
                          Text(
                            '$_totalItems article(s) dans votre panier',
                            style: const TextStyle(color: Color(0xFF6C3FE8), fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),

                    // Liste articles
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        itemCount: _cartItems.length,
                        itemBuilder: (context, index) {
                          final item = _cartItems[index];
                          final price = (item['price'] as num).toDouble();
                          final qty = item['quantity'] as int;
                          return Dismissible(
                            key: Key('cart_${item['id']}'),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              margin: const EdgeInsets.only(bottom: 10),
                              decoration: BoxDecoration(
                                color: Colors.redAccent,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Icon(Icons.delete, color: Colors.white),
                            ),
                            onDismissed: (_) => _removeItem(item['id']),
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(14),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(10),
                                child: Row(
                                  children: [
                                    // Image
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: Image.network(
                                        item['imageUrl'],
                                        width: 70,
                                        height: 70,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => Container(
                                          width: 70,
                                          height: 70,
                                          color: const Color(0xFFF0ECFF),
                                          child: const Icon(Icons.shopping_bag_outlined, color: Color(0xFF6C3FE8)),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    // Infos
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item['name'],
                                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            '${price.toStringAsFixed(0)} FCFA / unité',
                                            style: const TextStyle(color: Colors.grey, fontSize: 12),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            'Total: ${(price * qty).toStringAsFixed(0)} FCFA',
                                            style: const TextStyle(
                                              color: Color(0xFF6C3FE8),
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    // Contrôle quantité
                                    Column(
                                      children: [
                                        Container(
                                          decoration: BoxDecoration(
                                            border: Border.all(color: const Color(0xFF6C3FE8).withOpacity(0.3)),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              InkWell(
                                                onTap: () => _updateQty(item['id'], qty - 1),
                                                child: Container(
                                                  padding: const EdgeInsets.all(4),
                                                  child: const Icon(Icons.remove, size: 16, color: Color(0xFF6C3FE8)),
                                                ),
                                              ),
                                              Padding(
                                                padding: const EdgeInsets.symmetric(horizontal: 8),
                                                child: Text(
                                                  '$qty',
                                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                                ),
                                              ),
                                              InkWell(
                                                onTap: () => _updateQty(item['id'], qty + 1),
                                                child: Container(
                                                  padding: const EdgeInsets.all(4),
                                                  child: const Icon(Icons.add, size: 16, color: Color(0xFF6C3FE8)),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        InkWell(
                                          onTap: () => _removeItem(item['id']),
                                          child: const Text(
                                            'Retirer',
                                            style: TextStyle(color: Colors.redAccent, fontSize: 12),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    // Récapitulatif + bouton commander
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.08),
                            blurRadius: 12,
                            offset: const Offset(0, -3),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Sous-total', style: TextStyle(color: Colors.grey)),
                              Text('${_total.toStringAsFixed(0)} FCFA'),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: const [
                              Text('Livraison', style: TextStyle(color: Colors.grey)),
                              Text('Gratuite', style: TextStyle(color: Colors.green)),
                            ],
                          ),
                          const Divider(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('TOTAL', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                              Text(
                                '${_total.toStringAsFixed(0)} FCFA',
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF6C3FE8),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF6C3FE8),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                elevation: 2,
                              ),
                              onPressed: _validerCommande,
                              child: const Text(
                                'Valider la commande →',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
    );
  }
}

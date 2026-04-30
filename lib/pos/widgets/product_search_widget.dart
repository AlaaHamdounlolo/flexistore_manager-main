import 'package:flutter/material.dart';
import '../data/models.dart';
import '../data/cart_state.dart';

class ProductSearchWidget extends StatelessWidget {
  const ProductSearchWidget({super.key});

  static const List<String> _categories = [
    'All', 'Phones', 'Laptops', 'Tablets', 'Audio', 'Wearables', 'Accessories',
  ];

  static const List<Map<String, dynamic>> _dummyProducts = [
    {'id': 'SAM-GS24-128', 'name': 'Samsung Galaxy S24', 'sku': 'SAM-GS24-128', 'category': 'Phones', 'price': 999.99, 'stock': 15},
    {'id': 'APL-MBA-M2', 'name': 'MacBook Air M2', 'sku': 'APL-MBA-M2', 'category': 'Laptops', 'price': 1299.99, 'stock': 8},
    {'id': 'APL-APP-2', 'name': 'AirPods Pro', 'sku': 'APL-APP-2', 'category': 'Audio', 'price': 249.99, 'stock': 24},
    {'id': 'APL-IPP-129', 'name': 'iPad Pro 12.9', 'sku': 'APL-IPP-129', 'category': 'Tablets', 'price': 1099.99, 'stock': 12},
    {'id': 'APL-AWU-2', 'name': 'Apple Watch Ultra', 'sku': 'APL-AWU-2', 'category': 'Wearables', 'price': 799.99, 'stock': 10},
    {'id': 'APL-MK-US', 'name': 'Magic Keyboard', 'sku': 'APL-MK-US', 'category': 'Accessories', 'price': 349.99, 'stock': 18},
    {'id': 'SAM-GS23-256', 'name': 'Samsung Galaxy S23', 'sku': 'SAM-GS23-256', 'category': 'Phones', 'price': 899.99, 'stock': 20},
    {'id': 'SNY-WH-1000', 'name': 'Sony WH-1000XM5', 'sku': 'SNY-WH-1000', 'category': 'Audio', 'price': 399.99, 'stock': 14},
    {'id': 'LOG-MXM-3', 'name': 'Logitech MX Master 3', 'sku': 'LOG-MXM-3', 'category': 'Accessories', 'price': 99.99, 'stock': 32},
    {'id': 'DEL-US-27', 'name': 'Dell UltraSharp Monitor', 'sku': 'DEL-US-27', 'category': 'Accessories', 'price': 549.99, 'stock': 7},
  ];

  static const Map<String, Color> _categoryColors = {
    'Phones': Color(0xFF3B82F6), 'Laptops': Color(0xFF8B5CF6),
    'Audio': Color(0xFF06B6D4), 'Tablets': Color(0xFFEC4899),
    'Wearables': Color(0xFF14B8A6), 'Accessories': Color(0xFFF59E0B),
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildSearchRow(),
        const SizedBox(height: 12),
        _buildCategoryTabs(),
        const SizedBox(height: 12),
        Expanded(child: _buildProductTable()),
      ],
    );
  }

  Widget _buildSearchRow() {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFF334155), width: 1),
            ),
            child: const Row(
              children: [
                SizedBox(width: 14),
                Icon(Icons.search, color: Colors.white38, size: 20),
                SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    style: TextStyle(color: Colors.white, fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'Search products or scan barcode...',
                      hintStyle: TextStyle(color: Colors.white30, fontSize: 14),
                      border: InputBorder.none, isDense: true, contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(right: 14),
                  child: Icon(Icons.barcode_reader, color: Colors.white38, size: 22),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFF334155), width: 1),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.assignment_return_outlined, color: Colors.white54, size: 20),
              SizedBox(width: 8),
              Text('Return Item', style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryTabs() {
    return Container(
      height: 40,
      decoration: BoxDecoration(color: const Color(0xFF1E293B), borderRadius: BorderRadius.circular(10)),
      child: Row(
        children: _categories.map((cat) {
          final bool isSelected = cat == 'All';
          return Expanded(
            child: Container(
              alignment: Alignment.center,
              margin: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFF334155) : Colors.transparent,
                borderRadius: BorderRadius.circular(7),
              ),
              child: Text(cat, style: TextStyle(
                color: isSelected ? Colors.white : Colors.white54,
                fontSize: 13, fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              )),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildProductTable() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A), borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF1E293B), width: 1),
      ),
      child: Column(
        children: [
          _buildTableHeader(),
          const Divider(color: Color(0xFF1E293B), height: 1, thickness: 1),
          Expanded(
            child: ListView.separated(
              itemCount: _dummyProducts.length,
              separatorBuilder: (_, __) => const Divider(color: Color(0xFF1E293B), height: 1, thickness: 1),
              itemBuilder: (context, index) => _buildProductRow(_dummyProducts[index]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTableHeader() {
    const style = TextStyle(color: Colors.white38, fontSize: 12, fontWeight: FontWeight.w600);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: const Row(children: [
        Expanded(flex: 3, child: Text('Product', style: style)),
        Expanded(flex: 2, child: Text('SKU', style: style)),
        Expanded(flex: 2, child: Text('Category', style: style)),
        Expanded(flex: 2, child: Text('Price', style: style)),
        Expanded(flex: 2, child: Text('Stock', style: style)),
        Expanded(flex: 1, child: Text('Action', style: style)),
      ]),
    );
  }

  Widget _buildProductRow(Map<String, dynamic> product) {
    final String category = product['category'] as String;
    final Color catColor = _categoryColors[category] ?? Colors.grey;
    final int stock = product['stock'] as int;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(
        children: [
          Expanded(flex: 3, child: Text(product['name'] as String,
            style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500),
            maxLines: 1, overflow: TextOverflow.ellipsis)),
          Expanded(flex: 2, child: Text(product['sku'] as String,
            style: const TextStyle(color: Colors.white38, fontSize: 13))),
          Expanded(flex: 2, child: Align(alignment: Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: catColor.withOpacity(0.15), borderRadius: BorderRadius.circular(6)),
              child: Text(category, style: TextStyle(color: catColor, fontSize: 12, fontWeight: FontWeight.w600)),
            ))),
          Expanded(flex: 2, child: Text('\$${(product['price'] as double).toStringAsFixed(2)}',
            style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700))),
          Expanded(flex: 2, child: Text('$stock units',
            style: TextStyle(color: stock < 10 ? const Color(0xFFF59E0B) : const Color(0xFF4ADE80),
              fontSize: 13, fontWeight: FontWeight.w500))),
          // ── "+ Add" wired to CartState ──
          Expanded(flex: 1, child: Align(alignment: Alignment.centerLeft,
            child: SizedBox(height: 32, child: ElevatedButton.icon(
              onPressed: () {
                CartState.instance.addToCart(CartItem(
                  id: product['id'] as String,
                  name: product['name'] as String,
                  price: product['price'] as double,
                ));
              },
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Add', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3B82F6), foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)), elevation: 0),
            )))),
        ],
      ),
    );
  }
}

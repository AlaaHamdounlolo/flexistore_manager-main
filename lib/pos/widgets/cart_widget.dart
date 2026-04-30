import 'package:flutter/material.dart';
import '../data/models.dart';
import '../data/cart_state.dart';
import 'checkout_dialog.dart';

/// Right pane of the POS screen – the "Current Sale" cart.
///
/// Fully reactive via [ValueListenableBuilder] on [CartState.itemsNotifier].
class CartWidget extends StatelessWidget {
  const CartWidget({super.key});

  CartState get _cart => CartState.instance;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF1E293B), width: 1),
      ),
      child: ValueListenableBuilder<List<CartItem>>(
        valueListenable: _cart.itemsNotifier,
        builder: (context, items, _) {
          final double subtotal = _cart.cartTotal;
          final double tax = subtotal * 0.10;
          final double total = subtotal + tax;
          final int count = _cart.itemCount;

          return Column(
            children: [
              _buildHeader(count),
              const Divider(color: Color(0xFF1E293B), height: 1, thickness: 1),
              _buildPaymentToggle(),
              const Divider(color: Color(0xFF1E293B), height: 1, thickness: 1),
              Expanded(child: items.isEmpty ? _buildEmptyState() : _buildCartList(items)),
              const Divider(color: Color(0xFF1E293B), height: 1, thickness: 1),
              _buildFooter(subtotal, tax, total, items),
            ],
          );
        },
      ),
    );
  }

  // ── Header ─────────────────────────────────────────────────────────────────
  Widget _buildHeader(int count) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF3B82F6).withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.shopping_cart_rounded, color: Color(0xFF3B82F6), size: 20),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Current Sale',
                style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700)),
              const SizedBox(height: 2),
              Text('$count item${count == 1 ? '' : 's'}',
                style: const TextStyle(color: Colors.white38, fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }

  // ── Payment toggle ─────────────────────────────────────────────────────────
  Widget _buildPaymentToggle() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 52,
              decoration: BoxDecoration(
                color: const Color(0xFF22C55E).withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFF22C55E).withOpacity(0.4), width: 1.5),
              ),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.attach_money_rounded, color: Color(0xFF4ADE80), size: 22),
                  SizedBox(height: 4),
                  Text('Cash', style: TextStyle(color: Color(0xFF4ADE80), fontSize: 12, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              height: 52,
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFF334155), width: 1),
              ),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.calendar_today_outlined, color: Colors.white54, size: 20),
                  SizedBox(height: 4),
                  Text('Installment', style: TextStyle(color: Colors.white54, fontSize: 12, fontWeight: FontWeight.w500)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Empty state ────────────────────────────────────────────────────────────
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.shopping_cart_outlined, color: Colors.white.withOpacity(0.08), size: 72),
          const SizedBox(height: 16),
          const Text('Cart is empty',
            style: TextStyle(color: Colors.white38, fontSize: 16, fontWeight: FontWeight.w500)),
          const SizedBox(height: 6),
          const Text('Click on products to add them',
            style: TextStyle(color: Colors.white24, fontSize: 13)),
        ],
      ),
    );
  }

  // ── Cart items list ────────────────────────────────────────────────────────
  Widget _buildCartList(List<CartItem> items) {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: items.length,
      separatorBuilder: (_, __) =>
          const Divider(color: Color(0xFF1E293B), height: 1, indent: 16, endIndent: 16),
      itemBuilder: (context, index) {
        final item = items[index];
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.name,
                      style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500),
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 3),
                    Text('\$${item.price.toStringAsFixed(2)} each',
                      style: const TextStyle(color: Colors.white38, fontSize: 12)),
                  ],
                ),
              ),
              // Qty controls
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFF334155), width: 1),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _qtyButton(Icons.remove, () => _cart.updateQuantity(item.id, -1)),
                    Container(
                      constraints: const BoxConstraints(minWidth: 32),
                      alignment: Alignment.center,
                      child: Text('${item.quantity}',
                        style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
                    ),
                    _qtyButton(Icons.add, () => _cart.updateQuantity(item.id, 1)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 64,
                child: Text('\$${item.lineTotal.toStringAsFixed(2)}',
                  textAlign: TextAlign.right,
                  style: const TextStyle(color: Color(0xFF60A5FA), fontSize: 14, fontWeight: FontWeight.w700)),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: () => _cart.removeFromCart(item.id),
                borderRadius: BorderRadius.circular(6),
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(Icons.close, color: Colors.redAccent, size: 16),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _qtyButton(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(padding: const EdgeInsets.all(6), child: Icon(icon, color: Colors.white54, size: 14)),
    );
  }

  // ── Footer ─────────────────────────────────────────────────────────────────
  Widget _buildFooter(double subtotal, double tax, double total, List<CartItem> items) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
      child: Column(
        children: [
          // Discount row
          Row(children: [
            Expanded(child: Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B), borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFF334155), width: 1)),
              child: const Align(alignment: Alignment.centerLeft,
                child: Text('Discount %', style: TextStyle(color: Colors.white30, fontSize: 13))),
            )),
            const SizedBox(width: 8),
            Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B), borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFF334155), width: 1)),
              child: const Center(
                child: Text('Clear', style: TextStyle(color: Colors.white54, fontSize: 13, fontWeight: FontWeight.w500))),
            ),
          ]),
          const SizedBox(height: 16),
          _summaryRow('Subtotal', '\$${subtotal.toStringAsFixed(2)}'),
          const SizedBox(height: 8),
          _summaryRow('Tax (10%)', '\$${tax.toStringAsFixed(2)}'),
          const SizedBox(height: 12),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('Total', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
            Text('\$${total.toStringAsFixed(2)}',
              style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
          ]),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(child: SizedBox(height: 44, child: OutlinedButton.icon(
              onPressed: () => _cart.clearCart(),
              icon: const Icon(Icons.close, size: 18),
              label: const Text('Clear', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white54,
                side: const BorderSide(color: Color(0xFF334155), width: 1),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
            ))),
            const SizedBox(width: 12),
            Expanded(flex: 2, child: SizedBox(height: 44, child: ElevatedButton.icon(
              onPressed: items.isEmpty ? null : () => CheckoutDialog.show(context),
              icon: const Icon(Icons.check, size: 18),
              label: const Text('Complete', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF22C55E), foregroundColor: Colors.white,
                disabledBackgroundColor: const Color(0xFF22C55E).withOpacity(0.3),
                disabledForegroundColor: Colors.white38,
                elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
            ))),
          ]),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value) {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(label, style: const TextStyle(color: Colors.white38, fontSize: 13)),
      Text(value, style: const TextStyle(color: Colors.white54, fontSize: 13)),
    ]);
  }
}

import 'dart:ui';
import 'package:flutter/material.dart';
import '../data/cart_state.dart';

/// Checkout dialog shown when the user presses "Complete".
///
/// Features:
///   • Client selection (dummy list)
///   • Cash / Installments toggle
///   • Conditional months input with monthly-payment preview
///   • Summary + Confirm / Cancel actions
///
/// Uses glassmorphism backdrop blur for the dialog surface.
class CheckoutDialog extends StatefulWidget {
  const CheckoutDialog({super.key});

  /// Convenience method to show the dialog from anywhere.
  static Future<void> show(BuildContext context) {
    return showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (_) => const CheckoutDialog(),
    );
  }

  @override
  State<CheckoutDialog> createState() => _CheckoutDialogState();
}

class _CheckoutDialogState extends State<CheckoutDialog> {
  // ── Local state ────────────────────────────────────────────────────────────
  static const List<String> _clients = ['Walking Customer', 'Alaa', 'Mohamed'];

  String _selectedClient = _clients.first;
  bool _isCash = true; // true = Cash, false = Installments
  final TextEditingController _monthsCtrl = TextEditingController(text: '3');

  double get _total => CartState.instance.cartTotal * 1.10; // incl. 10 % tax
  int get _months => int.tryParse(_monthsCtrl.text) ?? 1;
  double get _monthly => _months > 0 ? _total / _months : _total;

  @override
  void dispose() {
    _monthsCtrl.dispose();
    super.dispose();
  }

  // ── Build ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Center(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Material(
            color: Colors.transparent,
            child: Container(
              width: 480,
              constraints: const BoxConstraints(maxHeight: 600),
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A).withOpacity(0.92),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withOpacity(0.08)),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.4), blurRadius: 40, offset: const Offset(0, 16)),
                ],
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(),
                    const SizedBox(height: 24),
                    _buildClientSelector(),
                    const SizedBox(height: 20),
                    _buildPaymentToggle(),
                    if (!_isCash) ...[
                      const SizedBox(height: 20),
                      _buildInstallmentInputs(),
                    ],
                    const SizedBox(height: 24),
                    _buildDivider(),
                    const SizedBox(height: 20),
                    _buildSummary(),
                    const SizedBox(height: 28),
                    _buildActions(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ═════════════════════════════════════════════════════════════════════════════
  // Sub-widgets
  // ═════════════════════════════════════════════════════════════════════════════

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFF22C55E).withOpacity(0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.point_of_sale_rounded, color: Color(0xFF4ADE80), size: 24),
        ),
        const SizedBox(width: 14),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Checkout', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
            SizedBox(height: 2),
            Text('Finalize the current sale', style: TextStyle(color: Colors.white38, fontSize: 13)),
          ],
        ),
        const Spacer(),
        InkWell(
          onTap: () => Navigator.of(context).pop(),
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.close, color: Colors.white38, size: 20),
          ),
        ),
      ],
    );
  }

  // ── Client selector ────────────────────────────────────────────────────────
  Widget _buildClientSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Client', style: TextStyle(color: Colors.white54, fontSize: 13, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Container(
          height: 46,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFF334155)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedClient,
              isExpanded: true,
              dropdownColor: const Color(0xFF1E293B),
              icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white38),
              style: const TextStyle(color: Colors.white, fontSize: 14),
              items: _clients.map((c) => DropdownMenuItem(value: c, child: Row(
                children: [
                  Icon(c == 'Walking Customer' ? Icons.person_outline : Icons.person,
                    color: Colors.white38, size: 18),
                  const SizedBox(width: 10),
                  Text(c),
                ],
              ))).toList(),
              onChanged: (v) { if (v != null) setState(() => _selectedClient = v); },
            ),
          ),
        ),
      ],
    );
  }

  // ── Payment method toggle ──────────────────────────────────────────────────
  Widget _buildPaymentToggle() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Payment Method', style: TextStyle(color: Colors.white54, fontSize: 13, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: _paymentOption(
              label: 'Cash',
              icon: Icons.attach_money_rounded,
              selected: _isCash,
              selectedColor: const Color(0xFF22C55E),
              onTap: () => setState(() => _isCash = true),
            )),
            const SizedBox(width: 12),
            Expanded(child: _paymentOption(
              label: 'Installments',
              icon: Icons.calendar_month_rounded,
              selected: !_isCash,
              selectedColor: const Color(0xFF3B82F6),
              onTap: () => setState(() => _isCash = false),
            )),
          ],
        ),
      ],
    );
  }

  Widget _paymentOption({
    required String label,
    required IconData icon,
    required bool selected,
    required Color selectedColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 56,
        decoration: BoxDecoration(
          color: selected ? selectedColor.withOpacity(0.12) : const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? selectedColor.withOpacity(0.5) : const Color(0xFF334155),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: selected ? selectedColor : Colors.white38, size: 22),
            const SizedBox(width: 10),
            Text(label, style: TextStyle(
              color: selected ? selectedColor : Colors.white54,
              fontSize: 14, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  // ── Installment inputs ─────────────────────────────────────────────────────
  Widget _buildInstallmentInputs() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF3B82F6).withOpacity(0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF3B82F6).withOpacity(0.15)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Expanded(
                child: Text('Number of Months',
                  style: TextStyle(color: Colors.white70, fontSize: 13)),
              ),
              SizedBox(
                width: 80,
                height: 40,
                child: TextField(
                  controller: _monthsCtrl,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600),
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: const Color(0xFF1E293B),
                    contentPadding: const EdgeInsets.symmetric(vertical: 8),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Color(0xFF334155)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Color(0xFF334155)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Color(0xFF3B82F6)),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Monthly Payment',
                  style: TextStyle(color: Colors.white54, fontSize: 13)),
                Text('\$${_monthly.toStringAsFixed(2)} / mo',
                  style: const TextStyle(color: Color(0xFF60A5FA), fontSize: 15, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Divider ────────────────────────────────────────────────────────────────
  Widget _buildDivider() {
    return Container(
      height: 1,
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [
          Colors.transparent, Colors.white.withOpacity(0.08), Colors.transparent,
        ]),
      ),
    );
  }

  // ── Summary ────────────────────────────────────────────────────────────────
  Widget _buildSummary() {
    final subtotal = CartState.instance.cartTotal;
    final tax = subtotal * 0.10;
    return Column(
      children: [
        _row('Subtotal', '\$${subtotal.toStringAsFixed(2)}'),
        const SizedBox(height: 6),
        _row('Tax (10%)', '\$${tax.toStringAsFixed(2)}'),
        const SizedBox(height: 10),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('Total', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
          Text('\$${_total.toStringAsFixed(2)}',
            style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
        ]),
      ],
    );
  }

  Widget _row(String label, String value) {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(label, style: const TextStyle(color: Colors.white38, fontSize: 13)),
      Text(value, style: const TextStyle(color: Colors.white54, fontSize: 13)),
    ]);
  }

  // ── Actions ────────────────────────────────────────────────────────────────
  Widget _buildActions() {
    final method = _isCash ? 'Cash' : 'Installments';
    return Row(
      children: [
        Expanded(child: SizedBox(height: 48, child: OutlinedButton(
          onPressed: () => Navigator.of(context).pop(),
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.white54,
            side: const BorderSide(color: Color(0xFF334155)),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: const Text('Cancel', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        ))),
        const SizedBox(width: 14),
        Expanded(flex: 2, child: SizedBox(height: 48, child: ElevatedButton.icon(
          onPressed: () {
            Navigator.of(context).pop();
            CartState.instance.clearCart();
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text('Processing Sale for $_selectedClient via $method...'),
              backgroundColor: const Color(0xFF22C55E),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              margin: const EdgeInsets.all(16),
            ));
          },
          icon: const Icon(Icons.check_circle_outline_rounded, size: 20),
          label: const Text('Confirm Sale', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF22C55E), foregroundColor: Colors.white,
            elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ))),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import '../widgets/product_search_widget.dart';
import '../widgets/cart_widget.dart';

/// POS Screen – Stage 1: Static Layout Skeleton
///
/// Split layout:
///   • Left pane  (~65%) – Product search + category tabs + product table
///   • Right pane (~35%) – Cart / current sale
class PosScreen extends StatelessWidget {
  const PosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B1120),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Left Pane: Product search & table ────────────────
            const Expanded(
              flex: 65,
              child: ProductSearchWidget(),
            ),

            const SizedBox(width: 16),

            // ── Right Pane: Cart ─────────────────────────────────
            const Expanded(
              flex: 35,
              child: CartWidget(),
            ),
          ],
        ),
      ),
    );
  }
}

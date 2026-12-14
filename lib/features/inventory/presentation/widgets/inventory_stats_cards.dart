import 'package:flutter/material.dart';

import '../../domain/entities/product_entity.dart';

class InventoryStatsCards extends StatelessWidget {
  final List<ProductEntity> products;

  const InventoryStatsCards({super.key, required this.products});

  @override
  Widget build(BuildContext context) {
    final totalProducts = products.length;
    final totalCategories = products.map((e) => e.categoryId).toSet().length;
    final shortagesCount =
        products.where((p) => p.currentQuantity <= p.minQty).length;

    return Row(
      children: [
        StatCardWidget(
          title: 'إجمالي الأصناف',
          value: totalProducts.toString(),
          icon: Icons.inventory_2,
          color: Colors.blue,
        ),
        const SizedBox(width: 12),
        StatCardWidget(
          title: 'الأقسام النشطة',
          value: totalCategories.toString(),
          icon: Icons.category,
          color: Colors.orange,
        ),
        const SizedBox(width: 12),
        StatCardWidget(
          title: 'نواقص المخزون',
          value: shortagesCount.toString(),
          icon: Icons.warning_amber_rounded,
          color: shortagesCount > 0 ? Colors.red : Colors.green,
        ),
      ],
    );
  }
}

class StatCardWidget extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const StatCardWidget({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: color.withOpacity(0.1),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                    Text(
                      value,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

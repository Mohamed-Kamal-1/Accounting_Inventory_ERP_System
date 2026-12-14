import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/product_entity.dart';
import '../bloc/inventory_bloc.dart';
import '../bloc/inventory_event.dart';
import '../bloc/inventory_state.dart';
import 'product_form_dialog.dart';

class ProductsTable extends StatelessWidget {
  final InventoryLoaded state;

  const ProductsTable({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    if (state.filteredProducts.isEmpty) {
      return const Center(
        child: Text(
          'لا توجد أصناف تطابق البحث',
          style: TextStyle(color: Colors.grey, fontSize: 16),
        ),
      );
    }

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListView.separated(
        itemCount: state.filteredProducts.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final product = state.filteredProducts[index];
          final isLowStock = product.currentQuantity <= product.minQty;

          return ListTile(
            leading: CircleAvatar(
              backgroundColor:
                  isLowStock ? Colors.red.shade400 : const Color(0xFF3498DB),
              child: Icon(
                isLowStock ? Icons.warning_amber_rounded : Icons.inventory,
                color: Colors.white,
                size: 20,
              ),
            ),
            title: Text(
              product.name,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              'شراء: ${product.purchasePrice} ج.م  |  بيع: ${product.salePrice} ج.م  |  حد الطلب: ${product.minQty}',
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: isLowStock
                        ? Colors.red.withOpacity(0.12)
                        : Colors.green.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'الرصيد: ${product.currentQuantity}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isLowStock ? Colors.red : Colors.green.shade700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: 'تعديل الصنف',
                  icon: const Icon(Icons.edit_outlined, color: Colors.blue),
                  onPressed: () {
                    final bloc = context.read<InventoryBloc>();
                    showDialog(
                      context: context,
                      builder: (ctx) => ProductFormDialog(
                        categories: state.categories,
                        productToEdit: product,
                        onSave: (updatedProduct, _) {
                          bloc.add(UpdateProductEvent(updatedProduct));
                        },
                      ),
                    );
                  },
                ),
                IconButton(
                  tooltip: 'حذف الصنف',
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () => _confirmDelete(context, product),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _confirmDelete(BuildContext context, ProductEntity product) {
    final bloc = context.read<InventoryBloc>();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: Text('هل أنت متأكد من حذف الصنف "${product.name}"؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              bloc.add(DeleteProductEvent(product.id));
              Navigator.pop(ctx);
            },
            child: const Text('حذف', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

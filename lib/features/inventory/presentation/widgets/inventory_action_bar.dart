import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/inventory_bloc.dart';
import '../bloc/inventory_event.dart';
import '../bloc/inventory_state.dart';

class InventoryActionBar extends StatelessWidget {
  final InventoryLoaded state;

  const InventoryActionBar({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.sizeOf(context).width < 650;

    final searchField = TextField(
      onChanged: (query) {
        context.read<InventoryBloc>().add(SearchProductsEvent(query));
      },
      decoration: const InputDecoration(
        hintText: 'ابحث عن صنف بالاسم أو الكود...',
        prefixIcon: Icon(Icons.search),
        border: OutlineInputBorder(),
        isDense: true,
        contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      ),
    );

    final categoryDropdown = DropdownButtonFormField<String>(
      initialValue: state.selectedCategoryId,
      isExpanded: true,
      decoration: const InputDecoration(
        border: OutlineInputBorder(),
        isDense: true,
        contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      ),
      items: [
        const DropdownMenuItem(value: 'all', child: Text('جميع الأقسام')),
        ...state.categories.map(
          (c) => DropdownMenuItem(value: c.id, child: Text(c.name)),
        ),
      ],
      onChanged: (catId) {
        if (catId != null) {
          context.read<InventoryBloc>().add(FilterByCategoryEvent(catId));
        }
      },
    );

    final shortagesChip = FilterChip(
      label: const Text('النواقص فقط'),
      selected: state.showShortagesOnly,
      selectedColor: Colors.red.shade100,
      checkmarkColor: Colors.red,
      onSelected: (selected) {
        context.read<InventoryBloc>().add(ToggleShortagesFilterEvent(selected));
      },
    );

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: isMobile
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  searchField,
                  const SizedBox(height: 10),
                  categoryDropdown,
                  const SizedBox(height: 10),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: shortagesChip,
                  ),
                ],
              )
            : Row(
                children: [
                  Expanded(flex: 2, child: searchField),
                  const SizedBox(width: 12),
                  Expanded(flex: 1, child: categoryDropdown),
                  const SizedBox(width: 12),
                  shortagesChip,
                ],
              ),
      ),
    );
  }
}

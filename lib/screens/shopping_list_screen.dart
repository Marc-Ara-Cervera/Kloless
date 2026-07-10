import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/summer_theme.dart';
import '../providers/shopping_list_provider.dart';
import '../models/shopping_list_item.dart';
import '../utils/food_details_manager.dart';
import '../widgets/duo_card.dart';
import '../widgets/duo_animated_waves.dart';

class ShoppingListScreen extends StatelessWidget {
  const ShoppingListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ShoppingListProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Lista de la Compra',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: SummerTheme.primaryBlue,
                fontWeight: FontWeight.w900,
              ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        actions: [
          if (provider.items.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep, color: SummerTheme.warningOrange),
              onPressed: () {
                _showClearConfirmation(context, provider);
              },
              tooltip: 'Limpiar comprados',
            ),
        ],
      ),
      body: Stack(
        children: [
          const Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: DuoAnimatedWaves(
              height: 150,
              wave1Color: Color(0x333F8EFC),
              wave2Color: Color(0x223F8EFC),
            ),
          ),
          provider.isLoading
              ? const Center(
                  child: CircularProgressIndicator(
                    color: SummerTheme.primaryBlue,
                  ),
                )
              : provider.items.isEmpty
                  ? _buildEmptyState(context)
                  : _buildList(context, provider.items),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.9),
                shape: BoxShape.circle,
                boxShadow: const [
                  BoxShadow(
                    color: SummerTheme.cardShadowColor,
                    offset: Offset(0, 4),
                  )
                ],
              ),
              child: const Icon(
                Icons.shopping_cart_outlined,
                size: 80,
                color: SummerTheme.textGrey,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              '¡Tu lista está vacía!',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: SummerTheme.textDark,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              'Escanea productos y guárdalos aquí para tenerlos a mano cuando vayas al supermercado.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: SummerTheme.textGrey,
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildList(BuildContext context, List<ShoppingListItem> items) {
    return ListView.builder(
      padding: const EdgeInsets.only(top: 24, left: 16, right: 16, bottom: 100),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12.0),
          child: _ShoppingListItemCard(item: item),
        );
      },
    );
  }

  void _showClearConfirmation(BuildContext context, ShoppingListProvider provider) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Limpiar lista', style: TextStyle(fontWeight: FontWeight.bold, color: SummerTheme.textDark)),
        content: const Text('¿Estás seguro de que quieres eliminar todos los productos que ya has comprado?'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar', style: TextStyle(color: SummerTheme.textGrey, fontWeight: FontWeight.bold)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: SummerTheme.warningOrange,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              provider.clearPurchased();
              Navigator.of(context).pop();
            },
            child: const Text('Borrar comprados', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}

class _ShoppingListItemCard extends StatelessWidget {
  final ShoppingListItem item;

  const _ShoppingListItemCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final provider = context.read<ShoppingListProvider>();
    final isPurchased = item.isPurchased;
    final statusColor = item.isApproved ? SummerTheme.primaryGreen : SummerTheme.warningOrange;
    final statusIcon = item.isApproved ? Icons.check_circle : Icons.warning_amber_rounded;

    return Dismissible(
      key: Key(item.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20.0),
        decoration: BoxDecoration(
          color: SummerTheme.errorRed,
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Icon(Icons.delete, color: Colors.white, size: 30),
      ),
      onDismissed: (_) {
        provider.removeItem(item.id);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Producto eliminado', style: TextStyle(fontWeight: FontWeight.bold)),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            action: SnackBarAction(
              label: 'Deshacer',
              textColor: Colors.white,
              onPressed: () {
                provider.addItem(item); // Simple undo
              },
            ),
          ),
        );
      },
      child: GestureDetector(
        onTap: () {
          if (item.ean != null && item.ean!.isNotEmpty) {
            FoodDetailsManager.show(context, item.ean!);
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Este producto no tiene detalles adicionales.')),
            );
          }
        },
        child: AnimatedOpacity(
          opacity: isPurchased ? 0.6 : 1.0,
          duration: const Duration(milliseconds: 300),
          child: DuoCard(
            backgroundColor: isPurchased ? SummerTheme.backgroundGrey : Colors.white,
            shadowColor: isPurchased ? Colors.transparent : SummerTheme.cardShadowColor,
            shadowOffset: isPurchased ? 0.0 : 4.0,
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Icono de estado (Apto o Atención)
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(statusIcon, color: statusColor, size: 24),
                ),
                const SizedBox(width: 16),
                
                // Detalles del producto
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.productName,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w900,
                              color: SummerTheme.textDark,
                              decoration: isPurchased ? TextDecoration.lineThrough : null,
                            ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${item.calories} kcal',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: SummerTheme.textGrey,
                            ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(width: 12),
                
                // Checkbox estilo Duo
                GestureDetector(
                  onTap: () {
                    provider.togglePurchased(item.id);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: isPurchased ? SummerTheme.primaryBlue : Colors.white,
                      border: Border.all(
                        color: isPurchased ? SummerTheme.primaryBlue : SummerTheme.textDark,
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: isPurchased
                        ? const Icon(Icons.check, color: Colors.white, size: 20)
                        : null,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

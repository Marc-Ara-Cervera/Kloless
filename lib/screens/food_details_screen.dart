import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/summer_theme.dart';
import '../services/ai_scanner_service.dart';
import '../services/open_food_facts_service.dart';
import '../providers/shopping_list_provider.dart';
import '../models/shopping_list_item.dart';
import '../widgets/duo_animated_waves.dart';


class FoodDetailsScreen extends StatefulWidget {
  final String ean;

  const FoodDetailsScreen({super.key, required this.ean});

  @override
  State<FoodDetailsScreen> createState() => _FoodDetailsScreenState();
}

class _FoodDetailsScreenState extends State<FoodDetailsScreen> {
  bool _isLoading = true;
  NutritionalData? _data;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final data = await OpenFoodFactsService.buscarProductoPorEAN(widget.ean);
      if (mounted) {
        setState(() {
          _data = data;
          _isLoading = false;
          if (data == null) {
            _errorMessage = 'No se encontraron datos para este producto.';
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Ocurrió un error al cargar el producto.';
        });
      }
    }
  }

  void _saveToShoppingList() {
    if (_data == null) return;
    
    final shoppingList = context.read<ShoppingListProvider>();
    
    // Por defecto marcamos como true ya que el usuario lo añade manualmente desde los detalles
    // Se podría extender para evaluar con IA antes de guardar.
    final item = ShoppingListItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      productName: _data!.productName,
      calories: _data!.calories,
      isApproved: true, 
      addedAt: DateTime.now(),
      ean: widget.ean,
    );
    
    shoppingList.addItem(item);
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Añadido a la lista de la compra 🛒', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: SummerTheme.primaryGreen,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F6F3), // Hueso / Warm Minimalist
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: SummerTheme.textDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Detalles',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w900,
                color: SummerTheme.textDark,
              ),
        ),
        centerTitle: true,
        actions: [
          if (!_isLoading && _data != null)
            IconButton(
              icon: const Icon(Icons.bookmark_add_outlined, color: SummerTheme.primaryBlue, size: 28),
              onPressed: _saveToShoppingList,
              tooltip: 'Añadir a la lista',
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: SummerTheme.primaryBlue));
    }

    if (_errorMessage != null || _data == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline_rounded, size: 64, color: SummerTheme.errorRed),
              const SizedBox(height: 16),
              Text(
                _errorMessage ?? 'Producto no encontrado',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: SummerTheme.textDark),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return Stack(
      children: [
        // Olas animadas sutiles de fondo en la parte inferior
        const Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: DuoAnimatedWaves(
            height: 150,
            wave1Color: Color(0x113F8EFC),
            wave2Color: Color(0x083F8EFC),
          ),
        ),
        SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeaderCard(),
              const SizedBox(height: 24),
              _buildBentoGrid(),
              const SizedBox(height: 24),
              _buildIngredientsCard(),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ],
    );
  }

  // Double-Bezel Style Card
  Widget _buildDoubleBezelCard({required Widget child, Color innerColor = Colors.white, double padding = 20}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.05), // Carcasa Exterior
        borderRadius: BorderRadius.circular(32),
      ),
      padding: const EdgeInsets.all(6),
      child: Container(
        decoration: BoxDecoration(
          color: innerColor, // Núcleo Interior
          borderRadius: BorderRadius.circular(26), // 32 - 6
          boxShadow: const [
            BoxShadow(
              color: Colors.white,
              offset: Offset(0, 1),
              blurRadius: 1,
              spreadRadius: 0,
              blurStyle: BlurStyle.inner,
            )
          ],
        ),
        padding: EdgeInsets.all(padding),
        child: child,
      ),
    );
  }

  Widget _buildHeaderCard() {
    return _buildDoubleBezelCard(
      innerColor: Colors.white,
      padding: 24,
      child: Column(
        children: [
          if (_data!.imageUrl != null && _data!.imageUrl!.isNotEmpty)
            GestureDetector(
              onTap: () {
                showDialog(
                  context: context,
                  builder: (_) => Dialog(
                    backgroundColor: Colors.transparent,
                    insetPadding: const EdgeInsets.all(16),
                    child: Stack(
                      alignment: Alignment.topRight,
                      children: [
                        InteractiveViewer(
                          child: Image.network(_data!.imageUrl!),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.white, size: 30),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ),
                );
              },
              child: Container(
                height: 160,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  image: DecorationImage(
                    image: NetworkImage(_data!.imageUrl!),
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            )
          else
            Container(
              height: 120,
              decoration: BoxDecoration(
                color: SummerTheme.backgroundGrey,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Center(
                child: Icon(Icons.fastfood_rounded, size: 64, color: SummerTheme.textGrey),
              ),
            ),
          const SizedBox(height: 20),
          if (_data!.brand != null && _data!.brand!.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFFBF3DB), // Amarillo pálido
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _data!.brand!.toUpperCase(),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFFD49A00),
                  letterSpacing: 1.2,
                ),
              ),
            ),
          const SizedBox(height: 12),
          Text(
            _data!.productName,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: SummerTheme.textDark,
              height: 1.1,
            ),
            textAlign: TextAlign.center,
          ),
          if (_data!.nutriscoreGrade != null && _data!.nutriscoreGrade!.isNotEmpty && _data!.nutriscoreGrade != 'UNKNOWN')
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: _buildNutriscoreBadge(_data!.nutriscoreGrade!),
            ),
        ],
      ),
    );
  }

  Widget _buildBentoGrid() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              flex: 2,
              child: _buildMacroCard(
                title: 'Calorías',
                value: '${_data!.calories}',
                unit: 'kcal',
                color: const Color(0xFFFDEBEC), // Rojo pálido
                textColor: SummerTheme.errorRed,
                icon: Icons.local_fire_department_rounded,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              flex: 2,
              child: _buildMacroCard(
                title: 'Proteínas',
                value: '${_data!.protein}',
                unit: 'g',
                color: const Color(0xFFE1F3FE), // Azul pálido
                textColor: SummerTheme.primaryBlue,
                icon: Icons.fitness_center_rounded,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              flex: 2,
              child: _buildMacroCard(
                title: 'Grasas',
                value: '${_data!.fat}',
                unit: 'g',
                color: const Color(0xFFFBF3DB), // Amarillo pálido
                textColor: SummerTheme.warningOrange,
                icon: Icons.opacity_rounded,
                subtitle: 'Sat: ${_data!.saturatedFat}g',
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              flex: 2,
              child: _buildMacroCard(
                title: 'Carbos',
                value: '${_data!.carbs}',
                unit: 'g',
                color: const Color(0xFFEDF3EC), // Verde pálido
                textColor: SummerTheme.primaryGreen,
                icon: Icons.grain_rounded,
                subtitle: 'Azúcar: ${_data!.sugar}g',
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              flex: 2,
              child: _buildMacroCard(
                title: 'Fibra / Sal',
                value: '${_data!.fiber}',
                unit: 'g',
                color: const Color(0xFFF3E8FF), // Morado pálido
                textColor: const Color(0xFF7E22CE), // Morado fuerte
                icon: Icons.spa_rounded,
                subtitle: 'Sal: ${_data!.salt}g',
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              flex: 2,
              child: _buildMacroCard(
                title: 'Supermercado',
                value: _data!.store != null && _data!.store!.isNotEmpty ? _data!.store! : '-',
                unit: '',
                color: const Color(0xFFE0F2FE), // Celeste pálido
                textColor: const Color(0xFF0369A1), // Azul fuerte
                icon: Icons.storefront_rounded,
                subtitle: _data!.polyalcohols > 0 ? 'Polialcoholes: ${_data!.polyalcohols}g' : null,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMacroCard({
    required String title,
    required String value,
    required String unit,
    required Color color,
    required Color textColor,
    required IconData icon,
    String? subtitle,
  }) {
    return _buildDoubleBezelCard(
      innerColor: color,
      padding: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title.toUpperCase(),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: textColor.withValues(alpha: 0.8),
                    letterSpacing: 1.0,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 4),
              Icon(icon, size: 16, color: textColor.withValues(alpha: 0.6)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: textColor,
                      height: 1.0,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 2),
              Text(
                unit,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: textColor.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: textColor.withValues(alpha: 0.7),
              ),
            ),
          ]
        ],
      ),
    );
  }

  Widget _buildIngredientsCard() {
    return _buildDoubleBezelCard(
      innerColor: Colors.white,
      padding: 24,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: SummerTheme.backgroundGrey,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.list_alt_rounded, size: 20, color: SummerTheme.textDark),
              ),
              const SizedBox(width: 12),
              const Text(
                'Ingredientes',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: SummerTheme.textDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            _data!.ingredients.isNotEmpty
                ? _data!.ingredients
                : 'La lista de ingredientes no está disponible para este producto.',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: SummerTheme.textGrey,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNutriscoreBadge(String grade) {
    Color badgeColor;
    switch (grade) {
      case 'A':
        badgeColor = const Color(0xFF038141);
        break;
      case 'B':
        badgeColor = const Color(0xFF85BB2F);
        break;
      case 'C':
        badgeColor = const Color(0xFFFECB02);
        break;
      case 'D':
        badgeColor = const Color(0xFFEE8100);
        break;
      case 'E':
        badgeColor = const Color(0xFFE63E11);
        break;
      default:
        badgeColor = SummerTheme.textGrey;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: badgeColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: badgeColor.withValues(alpha: 0.3),
            offset: const Offset(0, 4),
            blurRadius: 8,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Nutri-Score',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: Text(
              grade,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w900,
                color: badgeColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

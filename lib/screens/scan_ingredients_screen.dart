import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import '../theme/summer_theme.dart';
import '../widgets/duo_card.dart';
import '../widgets/duo_button.dart';
import '../widgets/duo_page_route.dart';
import 'scan_ingredients_review_screen.dart';
import '../services/ai_scanner_service.dart';
import '../main.dart'; // Para acceder a la lista global 'cameras'

class ScanIngredientsScreen extends StatefulWidget {
  final NutritionalData data;

  const ScanIngredientsScreen({super.key, required this.data});

  @override
  State<ScanIngredientsScreen> createState() => _ScanIngredientsScreenState();
}

class _ScanIngredientsScreenState extends State<ScanIngredientsScreen> with SingleTickerProviderStateMixin {
  CameraController? _controller;
  bool _isCameraInitialized = false;
  bool _isScanning = false;
  final AIScannerService _scannerService = AIScannerService();
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _initCamera();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);
  }

  Future<void> _initCamera() async {
    if (cameras.isEmpty) return;
    
    _controller = CameraController(
      cameras.first,
      ResolutionPreset.high,
      enableAudio: false,
    );

    try {
      await _controller!.initialize();
      if (mounted) {
        setState(() {
          _isCameraInitialized = true;
        });
      }
    } catch (e) {
      debugPrint('Camera init error: $e');
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    _scannerService.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _takePictureAndScan() async {
    if (_isScanning) return;
    
    setState(() {
      _isScanning = true;
    });

    try {
      String imagePath = '';
      if (_controller != null && _controller!.value.isInitialized) {
        await _controller!.setFlashMode(FlashMode.torch);
        await Future.delayed(const Duration(milliseconds: 200));
        
        final XFile file = await _controller!.takePicture();
        imagePath = file.path;
        
        await _controller!.setFlashMode(FlashMode.off);
      }
      
      final String extractedIngredients = await _scannerService.extractIngredientsFromImage(imagePath);
      
      if (!mounted) return;
      
      setState(() {
        _isScanning = false;
      });

      final updatedData = NutritionalData(
        calories: widget.data.calories,
        fat: widget.data.fat,
        saturatedFat: widget.data.saturatedFat,
        carbs: widget.data.carbs,
        sugar: widget.data.sugar,
        fiber: widget.data.fiber,
        protein: widget.data.protein,
        salt: widget.data.salt,
        polyalcohols: widget.data.polyalcohols,
        rawText: widget.data.rawText,
        ingredients: extractedIngredients,
        productName: widget.data.productName,
      );

      Navigator.push(context, DuoPageRoute(child: ScanIngredientsReviewScreen(data: updatedData)));
    } catch (e) {
      debugPrint('Scan error: $e');
      if (mounted) {
        setState(() {
          _isScanning = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Error al escanear ingredientes')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SummerTheme.backgroundLight,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 10,
                )
              ]
            ),
            child: const Icon(Icons.close, color: SummerTheme.textDark),
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          if (_isCameraInitialized && _controller != null)
            SizedBox.expand(
              child: CameraPreview(_controller!),
            )
          else
            Container(
              color: SummerTheme.backgroundGrey,
              width: double.infinity,
              height: double.infinity,
              child: const Center(child: CircularProgressIndicator(color: SummerTheme.primaryGreen)),
            ),
            
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.3),
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.5),
                ],
              ),
            ),
          ),
          
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 20),
                DuoCard(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  backgroundColor: Colors.white.withValues(alpha: 0.9),
                  shadowColor: Colors.black12,
                  child: Text(
                    'Enfoca la lista de ingredientes',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: SummerTheme.textDark,
                    ),
                  ),
                ),
                
                Expanded(
                  child: Center(
                    child: AnimatedBuilder(
                      animation: _pulseController,
                      builder: (context, child) {
                        return Container(
                          width: 300,
                          height: 200,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: SummerTheme.primaryGreen.withValues(alpha: 0.5 + (_pulseController.value * 0.5)),
                              width: 4,
                            ),
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: _isScanning 
                            ? const Center(
                                child: SizedBox(
                                  width: 60,
                                  height: 60,
                                  child: CircularProgressIndicator(
                                    color: SummerTheme.primaryGreen,
                                    strokeWidth: 8,
                                  ),
                                ),
                              ) 
                            : null,
                        );
                      }
                    ),
                  ),
                ),
                
                Padding(
                  padding: const EdgeInsets.only(bottom: 40, left: 24, right: 24),
                  child: _isScanning
                      ? DuoCard(
                          backgroundColor: Colors.white.withValues(alpha: 0.9),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text('Leyendo ingredientes...', 
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: SummerTheme.textDark)
                              ),
                            ],
                          ),
                        )
                      : DuoButton(
                          text: 'ESCANEAR',
                          icon: Icons.camera_alt_rounded,
                          color: SummerTheme.primaryGreen,
                          shadowColor: SummerTheme.primaryGreenShadow,
                          onPressed: _takePictureAndScan,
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

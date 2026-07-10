import 'dart:io';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import '../theme/summer_theme.dart';
import '../widgets/duo_page_route.dart';
import 'scan_review_screen.dart';
import '../services/ai_scanner_service.dart';
import '../services/open_food_facts_service.dart';
import '../utils/camera_util.dart';
import 'scan_result_approved_screen.dart';
import 'scan_result_warning_screen.dart';
import '../widgets/water_loading_animation.dart';
import '../services/llm_ai_service.dart';
import 'package:provider/provider.dart';
import '../providers/user_profile_provider.dart';
import '../widgets/duo_button.dart';
import '../main.dart'; // To access the global 'cameras' list

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> with TickerProviderStateMixin {
  CameraController? _controller;
  bool _isCameraInitialized = false;
  bool _isScanning = false;
  bool _isBarcodeMode = true; // Empieza en modo escáner de barras
  bool _isProcessingImage = false;
  int _lastProcessedTime = 0;
  
  final AIScannerService _scannerService = AIScannerService();
  
  late AnimationController _laserController;
  late Animation<double> _laserAnimation;

  @override
  void initState() {
    super.initState();
    _laserController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    _laserAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _laserController,
        curve: Curves.easeInOutSine, // Hace que el movimiento sea elástico, más lento en extremos y rápido al centro
      ),
    );
    final isTest = Platform.environment.containsKey('FLUTTER_TEST');
    if (!isTest) {
      _laserController.repeat(reverse: true);
    }
    _initCamera();
  }

  Future<void> _initCamera() async {
    if (cameras.isEmpty) return;
    
    _controller = CameraController(
      cameras.first,
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: Platform.isAndroid ? ImageFormatGroup.nv21 : ImageFormatGroup.bgra8888,
    );

    try {
      await _controller!.initialize();
      if (mounted) {
        setState(() {
          _isCameraInitialized = true;
        });
        if (_isBarcodeMode) {
          _startBarcodeStream();
        }
      }
    } catch (e) {
      debugPrint('Camera init error: $e');
    }
  }

  void _startBarcodeStream() {
    if (_controller == null || !_controller!.value.isInitialized) return;
    
    _controller!.startImageStream((CameraImage image) async {
      if (_isProcessingImage || !_isBarcodeMode) return;
      
      final now = DateTime.now().millisecondsSinceEpoch;
      if (now - _lastProcessedTime < 800) return; // Procesar cada 800ms para no saturar
      
      _isProcessingImage = true;
      _lastProcessedTime = now;

      try {
        final inputImage = CameraUtils.inputImageFromCameraImage(image, cameras.first);
        if (inputImage != null) {
          final ean = await _scannerService.scanBarcodeFromImage(inputImage);
          if (ean != null && ean.isNotEmpty && mounted && _isBarcodeMode) {
            // ¡Código encontrado!
            await _handleEanDetected(ean);
          }
        }
      } catch (e) {
        debugPrint("Error en stream de barras: $e");
      } finally {
        _isProcessingImage = false;
      }
    });
  }

  Future<void> _handleEanDetected(String ean) async {
    // Parar el stream mientras procesamos
    if (_controller != null) {
      await _controller!.stopImageStream();
    }
    
    // Pausar la cámara para evitar bloqueos (bug CameraX Vivo) en segundo plano
    try {
      if (Platform.isAndroid && _controller != null) {
        await _controller!.pausePreview();
      }
    } catch (_) {}
    
    setState(() {
      _isScanning = true;
    });

    try {
      final NutritionalData? offData = await OpenFoodFactsService.buscarProductoPorEAN(ean);
      
      if (!mounted) return;

      if (offData != null) {
        if (offData.ingredients.isEmpty) {
          // Encontrado en OFF pero sin ingredientes, vamos a la pantalla manual
          Navigator.push(
            context, 
            DuoPageRoute(child: ScanReviewScreen(data: offData)),
          ).then((_) {
            if (mounted && _controller != null) {
              try { _controller!.resumePreview(); } catch (_) {}
            }
            if (mounted && _isBarcodeMode) {
              _startBarcodeStream();
            }
          });
        } else {
          // Encontrado en OFF con ingredientes, vamos directamente a la IA saltando la revisión
          showGeneralDialog(
            context: context,
            barrierDismissible: false,
            barrierColor: Colors.black87,
            pageBuilder: (context, animation, secondaryAnimation) {
              return const WaterLoadingScreen();
            },
          );

          final userProfile = Provider.of<UserProfileProvider>(context, listen: false);
          final llmScanner = LLMAiService(apiKey: userProfile.apiKey);

          try {
            final result = await llmScanner.evaluateWithAI(offData, userProfile);

            if (!mounted) return;
            Navigator.pop(context); // Quitar carga

            setState(() {
              _isScanning = false;
            });
            
            Navigator.push(
              context, 
              PageRouteBuilder(
                transitionDuration: const Duration(milliseconds: 1000),
                pageBuilder: (context, anim, secAnim) => result.isApproved 
                    ? ScanResultApprovedScreen(result: result)
                    : ScanResultWarningScreen(result: result),
                transitionsBuilder: (context, anim, secAnim, child) {
                  if (anim.status == AnimationStatus.completed) {
                    return child;
                  }
                  return Stack(
                    children: [
                      child,
                      FadeTransition(
                        opacity: Tween<double>(begin: 1.0, end: 0.0).animate(
                          CurvedAnimation(parent: anim, curve: Curves.easeOut)
                        ),
                        child: const WaterLoadingScreen(isExiting: true),
                      ),
                    ],
                  );
                },
              )
            ).then((_) {
              if (mounted && _controller != null) {
                try { _controller!.resumePreview(); } catch (_) {}
              }
              if (mounted && _isBarcodeMode) {
                _startBarcodeStream();
              }
            });
          } catch (e) {
            debugPrint('[ScanScreen] Error en evaluación IA: $e');
            if (mounted) {
              Navigator.pop(context); // Quitar carga aunque haya error
              setState(() {
                _isScanning = false;
                _isBarcodeMode = false;
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Error al analizar el producto. Intenta de nuevo.'),
                  backgroundColor: SummerTheme.pinkWatermelon,
                ),
              );
            }
          }
        }
      } else {
        // No encontrado en OFF -> Fallback a OCR
        setState(() {
          _isScanning = false;
          _isBarcodeMode = false; // Cambiamos a modo texto
        });
        
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Producto no encontrado. Por favor, haz una foto a la información nutricional.'),
          backgroundColor: SummerTheme.primaryGreen,
          duration: Duration(seconds: 4),
        ));
      }
    } catch (e) {
      debugPrint('Error al procesar EAN: $e');
      if (mounted) {
        setState(() {
          _isScanning = false;
          _isBarcodeMode = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _laserController.dispose();
    _controller?.dispose();
    _scannerService.dispose();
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
      
      final extractedData = await _scannerService.extractDataFromImage(imagePath);
      
      if (!mounted) return;
      
      setState(() {
        _isScanning = false;
      });

      // Pausar preview en Android para evitar bugs en segundo plano
      try {
        if (Platform.isAndroid && _controller != null) {
          await _controller!.pausePreview();
        }
      } catch (_) {}

      if (!mounted) return;

      Navigator.push(
        context, 
        DuoPageRoute(child: ScanReviewScreen(data: extractedData)),
      ).then((_) {
        if (mounted && _controller != null && _controller!.value.isInitialized) {
          _controller!.resumePreview();
        }
      });
    } catch (e) {
      debugPrint('Scan error: $e');
      if (mounted) {
        setState(() {
          _isScanning = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Error al escanear')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.white.withValues(alpha: 0.8),
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text(
          'Kloless',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: SummerTheme.pinkWatermelon,
              ),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          // Camera Feed
          if (_isCameraInitialized && _controller != null)
            SizedBox.expand(
              child: CameraPreview(_controller!),
            )
          else
            Container(
              color: Colors.grey[900],
              width: double.infinity,
              height: double.infinity,
              child: const Center(child: Icon(Icons.camera_alt, color: Colors.white54, size: 64)),
            ),
            
          // Gradient Overlay
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.3),
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.4),
                ],
              ),
            ),
          ),
          
          // Scanning Reticle Overlay
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 250,
                  height: 250,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: SummerTheme.blueOcean.withValues(alpha: 0.5),
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Stack(
                    children: [
                      Positioned(top: 0, left: 0, child: _buildCorner(top: true, left: true)),
                      Positioned(top: 0, right: 0, child: _buildCorner(top: true, left: false)),
                      Positioned(bottom: 0, left: 0, child: _buildCorner(top: false, left: true)),
                      Positioned(bottom: 0, right: 0, child: _buildCorner(top: false, left: false)),
                      
                      if (!_isScanning)
                        AnimatedBuilder(
                          animation: _laserAnimation,
                          builder: (context, child) {
                            final double topPos = 16 + (218 * _laserAnimation.value);
                            return Positioned(
                              top: topPos,
                              left: 20,
                              right: 20,
                              child: Container(
                                height: 3,
                                decoration: BoxDecoration(
                                  color: SummerTheme.tertiary, // Pool Blue
                                  borderRadius: BorderRadius.circular(9),
                                  boxShadow: [
                                    BoxShadow(
                                      color: SummerTheme.tertiary.withValues(alpha: 0.8),
                                      blurRadius: 8,
                                      spreadRadius: 2.5,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                        
                      if (_isScanning)
                        const Center(
                          child: CircularProgressIndicator(
                            color: SummerTheme.blueOcean,
                            strokeWidth: 6,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    _isScanning 
                        ? 'Analizando...' 
                        : (_isBarcodeMode ? 'Apunta al código de barras' : 'Haz una foto a los ingredientes'),
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: Colors.white,
                        ),
                  ),
                ),
              ],
            ),
          ),
          
          // Shutter Button (sólo visible si no estamos en modo código de barras, o si falla y pasamos a manual)
          if (!_isBarcodeMode)
            Positioned(
              bottom: 40,
              left: 24,
              right: 24,
              child: DuoButton(
                text: 'HACER FOTO A INGREDIENTES',
                color: SummerTheme.pinkWatermelon,
                shadowColor: SummerTheme.primaryShadow,
                iconWidget: const AnimatedCameraIcon(),
                onPressed: _isScanning ? null : _takePictureAndScan,
              ),
            ),
          Positioned(
            bottom: 0,
            left: 0,
            child: SizedBox(
              width: 1,
              height: 1,
              child: Opacity(
                opacity: 0.0,
                child: TextField(
                  key: const Key('barcode_scanner_test_input'),
                  onSubmitted: (ean) {
                    _handleEanDetected(ean);
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCorner({required bool top, required bool left}) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        border: Border(
          top: top ? const BorderSide(color: SummerTheme.blueOcean, width: 4) : BorderSide.none,
          bottom: !top ? const BorderSide(color: SummerTheme.blueOcean, width: 4) : BorderSide.none,
          left: left ? const BorderSide(color: SummerTheme.blueOcean, width: 4) : BorderSide.none,
          right: !left ? const BorderSide(color: SummerTheme.blueOcean, width: 4) : BorderSide.none,
        ),
        borderRadius: BorderRadius.only(
          topLeft: top && left ? const Radius.circular(24) : Radius.zero,
          topRight: top && !left ? const Radius.circular(24) : Radius.zero,
          bottomLeft: !top && left ? const Radius.circular(24) : Radius.zero,
          bottomRight: !top && !left ? const Radius.circular(24) : Radius.zero,
        ),
      ),
    );
  }
}

class AnimatedCameraIcon extends StatefulWidget {
  const AnimatedCameraIcon({super.key});

  @override
  State<AnimatedCameraIcon> createState() => _AnimatedCameraIconState();
}

class _AnimatedCameraIconState extends State<AnimatedCameraIcon> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    final isTest = Platform.environment.containsKey('FLUTTER_TEST');
    if (!isTest) {
      _controller.repeat(reverse: true);
    }
    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween<double>(begin: 1.0, end: 1.25).chain(CurveTween(curve: Curves.easeOutBack)), weight: 50),
      TweenSequenceItem(tween: Tween<double>(begin: 1.25, end: 1.0).chain(CurveTween(curve: Curves.easeInBack)), weight: 50),
    ]).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: const Icon(
        Icons.camera_alt,
        color: Colors.white,
        size: 24,
      ),
    );
  }
}

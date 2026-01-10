import 'dart:async';
import 'dart:ui';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../theme_4tek.dart';
import 'home_screen.dart';

// Services + models pour précharger les données "brutes"
import '../services/product_service.dart';
import '../services/category_service.dart';
import '../services/brand_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _loading = true;
  bool _noInternet = false;
  String? _errorMessage;

  final _productService = const ProductService();
  final _categoryService = const CategoryService();
  final _brandService = const BrandService();

  @override
  void initState() {
    super.initState();
    _boot(); // on démarre la procédure au lancement
  }

  /// Vérifie s'il y a une connexion internet réelle (pas juste WiFi activé).
  Future<bool> _hasInternet() async {
    final connectivity = await Connectivity().checkConnectivity();
    if (connectivity == ConnectivityResult.none) {
      return false;
    }

    try {
      // Test rapide vers le site (ou un autre endpoint fiable)
      final res = await http
          .get(Uri.parse('http://4tek.tn'))
          .timeout(const Duration(seconds: 4));
      return res.statusCode >= 200 && res.statusCode < 500;
    } catch (_) {
      return false;
    }
  }

  Future<void> _boot() async {
    setState(() {
      _loading = true;
      _noInternet = false;
      _errorMessage = null;
    });

    // 1) Vérifier internet
    final online = await _hasInternet();
    if (!online) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _noInternet = true;
        _errorMessage =
        'Pas de connexion Internet.\nVérifie ta connexion et réessaie.';
      });
      return;
    }

    try {
      // 2) Précharger les "données brutes" en parallèle
      //    (même si HomeScreen les redemandera, ça laisse le temps au backend)
      await Future.wait([
        _productService.fetchBestDeals(),
        _productService.fetchNewArrivals(),
        _categoryService.fetchPopularCategories(),
        _brandService.fetchBrands(),
      ]);

      // 3) Quand tout est OK, on passe au HomeScreen
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => const HomeScreen(),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _errorMessage = 'Erreur lors du chargement des données.\n$e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Stack(
        children: [
          // Dégradé de fond
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF020617),
                  Color(0xFF020617),
                ],
              ),
            ),
          ),

          // Effet blur léger
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
            child: Container(color: Colors.black.withOpacity(0.15)),
          ),

          // Contenu centré
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Logo
                Image.asset(
                  'lib/assets/images/4tek_logo.png',
                  height: 140,
                ),
                const SizedBox(height: 24),

                // Loader + texte d'état
                if (_loading) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 14,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 30,
                          height: 30,
                          child: CircularProgressIndicator(
                            strokeWidth: 3,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              Color(0xFF22D3EE),
                            ),
                            backgroundColor: Colors.white.withOpacity(0.1),
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          'Chargement de 4TEK...',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  if (_noInternet) ...[
                    const SizedBox(height: 8),
                    const Icon(
                      Icons.wifi_off_rounded,
                      color: Colors.redAccent,
                      size: 32,
                    ),
                  ],
                  if (_errorMessage != null) ...[
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: Text(
                        _errorMessage!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  ElevatedButton.icon(
                    onPressed: _boot,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 10,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    icon: const Icon(Icons.refresh, size: 18),
                    label: const Text(
                      'Réessayer',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

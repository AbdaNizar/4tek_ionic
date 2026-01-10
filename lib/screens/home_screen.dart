import 'package:flutter/material.dart';

import '../notifications/notifications_poller.dart';
import '../theme_4tek.dart';

import '../models/product_summary.dart';
import '../models/category_summary.dart';
import '../models/brand_summary.dart';

import '../services/product_service.dart';
import '../services/category_service.dart';
import '../services/brand_service.dart';


import '../widgets/home/home_categories_strip.dart';
import '../widgets/home/home_header.dart';
import '../widgets/home/home_banner.dart';
import '../widgets/home/home_sections.dart';
import '../widgets/home/home_brands_strip.dart';
import '../widgets/home/home_products_carousel.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});


  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _pollerStarted = false;
  final productService = const ProductService();
  final categoryService = const CategoryService();
  final brandService = const BrandService();

  late Future<List<ProductSummary>> _rawBestDealsFuture;
  late Future<List<ProductSummary>> _rawNewArrivalsFuture;
  late Future<List<CategorySummary>> _popularCategoriesFuture;
  late Future<List<BrandSummary>> _brandsFuture;

  @override
  void initState() {
    super.initState();

    // 🔹 On récupère les données "brutes"
    _rawBestDealsFuture = productService.fetchBestDeals();
    _rawNewArrivalsFuture = productService.fetchNewArrivals();
    _popularCategoriesFuture = categoryService.fetchPopularCategories();
    _brandsFuture = brandService.fetchBrands();
  }

  /// Calcul du pourcentage de remise (en %), 0 si pas de remise
  double _discountPercent(ProductSummary p) {
    if (p.oldPrice == null || p.oldPrice! <= 0 || p.oldPrice! <= p.price) {
      return 0;
    }
    return ((p.oldPrice! - p.price) / p.oldPrice!) * 100;
  }
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_pollerStarted) {
      _pollerStarted = true;
      NotificationsPoller().start(context);
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Column(
        children: [
          // 🔹 Header (logo + recherche + overlay + compte)
          const HomeHeader(),

          // 🔹 Contenu scrollable
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF0F172A),
                    Color(0xFF020617),
                  ],
                ),
              ),
              child: SafeArea(
                top: false, // déjà pris en compte dans HomeHeader
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),

                      // ===== BANNIÈRE PRINCIPALE =====
                      const HomeBannerStub(),
                      const SizedBox(height: 18),

                      // ===== CATEGORIES POPULAIRES =====
                      const SizedBox(height: 8),
                      Text(
                        'Catégories Populaires',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      FutureBuilder<List<CategorySummary>>(
                        future: _popularCategoriesFuture,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          }
                          if (snapshot.hasError) {
                            return Text(
                              'Erreur: ${snapshot.error}',
                              style: const TextStyle(color: AppColors.danger),
                            );
                          }
                          final cats = snapshot.data ?? [];
                          if (cats.isEmpty) {
                            return Text(
                              'Aucune catégorie.',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: AppColors.muted),
                            );
                          }
                          return CategoriesStrip(categories: cats);
                        },
                      ),

                      const SizedBox(height: 24),

                      // ===== MEILLEURES OFFRES =====
                      const SectionSeparator(label: 'Meilleures offres'),
                      const SizedBox(height: 12),
                      FutureBuilder<List<ProductSummary>>(
                        future: _rawBestDealsFuture,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          }
                          if (snapshot.hasError) {
                            return Text(
                              'Erreur: ${snapshot.error}',
                              style: const TextStyle(color: AppColors.danger),
                            );
                          }

                          // 🔹 On garde seulement les produits qui ont une vraie remise
                          List<ProductSummary> products =
                          (snapshot.data ?? []).where((p) {
                            return p.oldPrice != null &&
                                p.oldPrice! > p.price &&
                                p.oldPrice! > 0;
                          }).toList();

                          // 🔹 Tri par meilleure remise (%)
                          products.sort((a, b) {
                            final da = _discountPercent(a);
                            final db = _discountPercent(b);
                            return db.compareTo(da); // décroissant
                          });

                          // 🔹 On peut limiter à 10 si tu veux
                          if (products.length > 10) {
                            products = products.sublist(0, 10);
                          }

                          if (products.isEmpty) {
                            return Text(
                              'Aucune offre trouvée.',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: AppColors.muted),
                            );
                          }

                          return ProductsCarousel(products: products);
                        },
                      ),

                      const SizedBox(height: 24),

                      // ===== NOUVEAUTÉS =====
                      const SectionSeparator(label: 'Nouveautés'),
                      const SizedBox(height: 12),
                      FutureBuilder<List<ProductSummary>>(
                        future: _rawNewArrivalsFuture,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          }
                          if (snapshot.hasError) {
                            return Text(
                              'Erreur: ${snapshot.error}',
                              style: const TextStyle(color: AppColors.danger),
                            );
                          }

                          // 🔹 Ne garder que les produits isNew == true
                          final products = (snapshot.data ?? [])
                              .where((p) => p.isNew == true)
                              .toList();

                          if (products.isEmpty) {
                            return Text(
                              'Aucune nouveauté trouvée.',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: AppColors.muted),
                            );
                          }

                          return ProductsCarousel(products: products);
                        },
                      ),

                      const SizedBox(height: 24),

                      // ===== MARQUES =====
                      const SectionSeparatorCenter(label: 'Nos marques'),
                      const SizedBox(height: 12),
                      FutureBuilder<List<BrandSummary>>(
                        future: _brandsFuture,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          }
                          if (snapshot.hasError) {
                            return Text(
                              'Erreur: ${snapshot.error}',
                              style: const TextStyle(color: AppColors.danger),
                            );
                          }
                          final brands = snapshot.data ?? [];
                          if (brands.isEmpty) {
                            return Text(
                              'Aucune marque.',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: AppColors.muted),
                            );
                          }

                          return Container(
                            height: 100,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(24),
                              gradient: const LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Color(0xFF020617),
                                  Color(0xFF020A1F),
                                ],
                              ),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.12),
                              ),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            child: BrandsStrip(brands: brands),
                          );
                        },
                      ),

                      const SizedBox(height: 24),

                      // ===== CONTACT =====
                      const SectionSeparatorCenter(label: 'Contactez nous'),
                      const SizedBox(height: 12),
                      const ContactUsRow(),

                      const SizedBox(height: 24),

                      // ===== AVANTAGES =====
                      const SectionSeparatorCenter(label: 'Pourquoi choisir 4tek ?'),
                      const SizedBox(height: 12),
                      const AdvantagesCard(),

                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

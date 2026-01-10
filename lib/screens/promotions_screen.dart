// lib/screens/promotions_screen.dart
import 'package:flutter/material.dart';

import '../theme_4tek.dart';
import '../models/product_summary.dart';
import '../services/product_service.dart';
import 'product_detail_screen.dart';
import '../widgets/home/home_header.dart'; // ⬅️ header global

class PromotionsScreen extends StatefulWidget {
  const PromotionsScreen({super.key});

  @override
  State<PromotionsScreen> createState() => _PromotionsScreenState();
}

class _PromotionsScreenState extends State<PromotionsScreen> {
  final _productService = const ProductService();
  late Future<List<ProductSummary>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<ProductSummary>> _load() async {
    final raw = await _productService.fetchBestDeals();

    // on ne garde que les produits avec vraie remise
    final discounted = raw.where((p) {
      return p.oldPrice != null &&
          p.oldPrice! > 0 &&
          p.oldPrice! > p.price;
    }).toList();

    // tri par remise %
    discounted.sort((a, b) {
      final da = _discountPercent(a);
      final db = _discountPercent(b);
      return db.compareTo(da);
    });

    return discounted;
  }

  double _discountPercent(ProductSummary p) {
    if (p.oldPrice == null || p.oldPrice! <= 0 || p.oldPrice! <= p.price) {
      return 0;
    }
    return ((p.oldPrice! - p.price) / p.oldPrice!) * 100;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF020617),
      body: Container(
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
          top: false,
          child: Column(
            children: [
              const SizedBox(height: 8),
              const HomeHeader(), // ⬅️ header global
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  children: const [
                    _BackButton(),
                    SizedBox(width: 8),
                    Text(
                      'Promotions',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    setState(() {
                      _future = _load();
                    });
                    await _future;
                  },
                  child: FutureBuilder<List<ProductSummary>>(
                    future: _future,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState ==
                          ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(),
                        );
                      }
                      if (snapshot.hasError) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Text(
                              'Erreur : ${snapshot.error}',
                              style: const TextStyle(
                                color: AppColors.danger,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        );
                      }

                      final products = snapshot.data ?? [];
                      if (products.isEmpty) {
                        return const Center(
                          child: Text(
                            'Aucune promotion pour le moment.',
                            style: TextStyle(
                              color: AppColors.muted,
                            ),
                          ),
                        );
                      }

                      return LayoutBuilder(
                        builder: (context, constraints) {
                          final isWide = constraints.maxWidth > 600;
                          final crossAxisCount = isWide ? 3 : 2;

                          return GridView.builder(
                            padding: const EdgeInsets.all(12),
                            gridDelegate:
                            SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: crossAxisCount,
                              childAspectRatio: 0.70,
                              mainAxisSpacing: 12,
                              crossAxisSpacing: 12,
                            ),
                            itemCount: products.length,
                            itemBuilder: (context, index) {
                              final p = products[index];
                              final discount = _discountPercent(p);
                              return _ProductCard(
                                product: p,
                                discount: discount,
                              );
                            },
                          );
                        },
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final ProductSummary product;
  final double discount;

  const _ProductCard({
    required this.product,
    required this.discount,
  });

  @override
  Widget build(BuildContext context) {
    final hasOldPrice =
        product.oldPrice != null && product.oldPrice! > product.price;

    return InkWell(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ProductDetailScreen(summary: product),
          ),
        );
      },
      borderRadius: BorderRadius.circular(18),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withOpacity(0.08)),
          boxShadow: const [
            BoxShadow(
              blurRadius: 16,
              offset: Offset(0, 10),
              color: Colors.black45,
            ),
          ],
        ),
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🔹 Image en Expanded pour mieux gérer la hauteur
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.network(
                        product.imageUrl ??
                            'http://4tek.tn/assets/no-image.png',
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: Colors.black26,
                          child: const Icon(
                            Icons.image_not_supported_outlined,
                            color: Colors.white54,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (hasOldPrice)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.redAccent,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '-${discount.toStringAsFixed(0)}%',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Text(
              product.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 4),
            _RatingRow(product: product),
            const SizedBox(height: 4),
            if (hasOldPrice) ...[
              Text(
                '${product.oldPrice!.toStringAsFixed(3)} ${product.currency}',
                style: const TextStyle(
                  color: AppColors.muted,
                  fontSize: 11,
                  decoration: TextDecoration.lineThrough,
                ),
              ),
              const SizedBox(height: 2),
            ],
            Text(
              '${product.price.toStringAsFixed(3)} ${product.currency}',
              style: const TextStyle(
                color: AppColors.ok,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}


class _RatingRow extends StatelessWidget {
  final ProductSummary product;
  const _RatingRow({required this.product});

  @override
  Widget build(BuildContext context) {
    final avg = product.ratingAvg.clamp(0, 5);

    return Row(
      children: [
        ...List.generate(5, (i) {
          final filled = i + 1 <= avg;
          return Icon(
            filled ? Icons.star : Icons.star_border,
            size: 14,
            color: Colors.amber,
          );
        }),
        const SizedBox(width: 4),
        Text(
          product.ratingCount > 0
              ? '(${product.ratingCount})'
              : 'Pas d\'avis',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppColors.muted,
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton();

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: () => Navigator.of(context).pop(),
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.06),
          borderRadius: BorderRadius.circular(999),
        ),
        child: const Icon(
          Icons.arrow_back_ios_new_rounded,
          size: 16,
          color: Colors.white,
        ),
      ),
    );
  }
}

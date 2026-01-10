import 'package:_4tek/screens/sub_category_products_screen.dart';
import 'package:flutter/material.dart';

import '../theme_4tek.dart';
import '../models/category_summary.dart';
import '../models/sub_category_summary.dart';
import '../services/sub_category_service.dart';
import '../widgets/home/home_header.dart';

class CategorySubCategoriesScreen extends StatefulWidget {
  final CategorySummary category;

  const CategorySubCategoriesScreen({super.key, required this.category});

  @override
  State<CategorySubCategoriesScreen> createState() =>
      _CategorySubCategoriesScreenState();
}

class _CategorySubCategoriesScreenState
    extends State<CategorySubCategoriesScreen> {
  final _service = const SubCategoryService();
  late Future<List<SubCategorySummary>> _future;

  @override
  void initState() {
    super.initState();
    _future = _service.fetchByCategory(widget.category.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Column(
        children: [
          const HomeHeader(),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: FutureBuilder<List<SubCategorySummary>>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }
                  if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        'Erreur: ${snapshot.error}',
                        style: const TextStyle(color: AppColors.danger),
                      ),
                    );
                  }

                  final subs = snapshot.data ?? [];

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Titre + retour
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(
                              Icons.arrow_back,
                              color: Colors.white,
                            ),
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            widget.category.name,
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      if (subs.isEmpty)
                        Text(
                          'Aucune sous-catégorie pour cette catégorie.',
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(color: AppColors.muted),
                        )
                      else
                        Expanded(
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              // nombre de colonnes (responsive)
                              final width = constraints.maxWidth;
                              int crossAxisCount = 2;
                              if (width > 1100) {
                                crossAxisCount = 3;
                              } else if (width > 800) {
                                crossAxisCount = 2;
                              }

                              return GridView.builder(
                                gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: crossAxisCount,
                                  childAspectRatio: 4 / 3,
                                  crossAxisSpacing: 16,
                                  mainAxisSpacing: 16,
                                ),
                                itemCount: subs.length,
                                itemBuilder: (context, index) {
                                  final s = subs[index];

                                  // Image de fond : imageUrl > iconUrl > banner
                                  final img = s.imageUrl ??
                                      s.iconUrl ??
                                      (s.banners.isNotEmpty
                                          ? s.banners.first
                                          : null);

                                  return _SubCategoryCard(
                                    sub: s,
                                    imageUrl: img,
                                    onTap: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              SubCategoryProductsScreen(
                                                subCategory: s,
                                              ),
                                        ),
                                      );
                                    },
                                  );
                                },
                              );
                            },
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SubCategoryCard extends StatelessWidget {
  final SubCategorySummary sub;
  final String? imageUrl;
  final VoidCallback onTap;

  const _SubCategoryCard({
    required this.sub,
    required this.imageUrl,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bgImage = imageUrl;
    final iconForCircle = sub.iconUrl ?? imageUrl;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withOpacity(0.08)),
          boxShadow: const [
            BoxShadow(
              blurRadius: 14,
              offset: Offset(0, 8),
              color: Colors.black45,
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            // IMAGE DE FOND SUR TOUTE LA CARD
            Positioned.fill(
              child: bgImage == null || bgImage.trim().isEmpty
                  ? Container(
                color: const Color(0xFF0F172A),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.category,
                  color: Colors.white38,
                  size: 32,
                ),
              )
                  : Image.network(
                bgImage,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: const Color(0xFF0F172A),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.image_not_supported_outlined,
                    color: Colors.white38,
                    size: 32,
                  ),
                ),
              ),
            ),

            // GRADIENT EN BAS POUR LE TEXTE
            Positioned.fill(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Color(0xCC020617),
                      Color(0x00020617),
                    ],
                  ),
                ),
              ),
            ),

            // PETIT AVATAR / ICÔNE EN HAUT À GAUCHE
            Positioned(
              top: 10,
              left: 10,
              child: _circleImg(iconForCircle),
            ),

            // TEXTE + NOMBRE PRODUITS EN BAS
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // Nom de la sous-catégorie
                  Expanded(
                    child: Text(
                      sub.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Badge nombre de produits
                  _badge(sub.productsCount),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _circleImg(String? url) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: Colors.black.withOpacity(0.45),
        border: Border.all(
          color: Colors.white.withOpacity(0.35),
          width: 0.7,
        ),
      ),
      child: ClipOval(
        child: (url == null || url.trim().isEmpty)
            ? const Icon(
          Icons.apps_rounded,
          color: Colors.white70,
          size: 20,
        )
            : Image.network(
          url,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const Icon(
            Icons.image_not_supported_outlined,
            color: Colors.white70,
            size: 20,
          ),
        ),
      ),
    );
  }

  Widget _badge(int count) {
    final label = count == 1 ? '1 produit' : '$count produits';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.cyanAccent.withOpacity(0.16),
        border: Border.all(color: Colors.cyanAccent.withOpacity(0.7)),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.shopping_bag_outlined,
            size: 14,
            color: Colors.cyanAccent,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              color: Colors.cyanAccent,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

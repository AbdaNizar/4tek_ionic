import 'package:flutter/material.dart';

import '../../../theme_4tek.dart';
import '../../../models/category_summary.dart';
import '../../../screens/category_sub_categories_screen.dart';

class CategoriesStrip extends StatelessWidget {
  final List<CategorySummary> categories;

  const CategoriesStrip({super.key, required this.categories});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 140,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final c = categories[index];

          final imgUrl = c.imageUrl ?? c.iconUrl ?? '';

          return InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => CategorySubCategoriesScreen(category: c),
                ),
              );
            },
            child: Container(
              width: 180,
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.white.withOpacity(0.1)),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  // IMAGE SUR TOUTE LA CARD
                  Positioned.fill(
                    child: imgUrl.isNotEmpty
                        ? Image.network(
                      imgUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: Colors.black26,
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.image_not_supported_outlined,
                          color: Colors.white54,
                        ),
                      ),
                    )
                        : Container(
                      color: Colors.black26,
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.category,
                        color: Colors.white54,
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

                  // NOM DE LA CATÉGORIE
                  Positioned(
                    left: 10,
                    right: 10,
                    bottom: 10,
                    child: Text(
                      c.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

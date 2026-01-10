import 'package:flutter/material.dart';

import '../../theme_4tek.dart';
import '../../models/brand_summary.dart';
import '../../screens/search_results_screen.dart';

class BrandsStrip extends StatelessWidget {
  final List<BrandSummary> brands;

  const BrandsStrip({super.key, required this.brands});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      itemCount: brands.length,
      separatorBuilder: (_, __) => const SizedBox(width: 12),
      itemBuilder: (context, index) {
        final b = brands[index];

        return InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () {
            final q = b.slug.trim();
            if (q.isEmpty) return;

            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => SearchResultsScreen(initialQuery: q),
              ),
            );
          },
          child: Container(
            width: 120,
            decoration: BoxDecoration(
              color: AppColors.card.withOpacity(0.95),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: Colors.white.withOpacity(0.08),
              ),
              boxShadow: const [
                BoxShadow(
                  blurRadius: 14,
                  offset: Offset(0, 8),
                  color: Colors.black45,
                ),
              ],
            ),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo
                Container(
                  width: 64,
                  height: 40,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: Colors.white.withOpacity(0.06),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: b.logoUrl == null || b.logoUrl!.trim().isEmpty
                      ? const Icon(Icons.image_outlined,
                      color: Colors.white54, size: 20)
                      : Image.network(
                    b.logoUrl!,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.image_not_supported_outlined,
                      color: Colors.white54,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

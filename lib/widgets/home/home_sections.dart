import 'package:flutter/material.dart';
import '../../../theme_4tek.dart';

class SectionSeparatorCenter extends StatelessWidget {
  final String label;
  const SectionSeparatorCenter({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    final lineColor = Colors.white.withOpacity(0.2);
    return Row(
      children: [
        Expanded(child: Container(height: 1, color: lineColor)),
        const SizedBox(width: 8),
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(child: Container(height: 1, color: lineColor)),
      ],
    );
  }
}

class SectionSeparator extends StatelessWidget {
  final String label;
  const SectionSeparator({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    final lineColor = Colors.white.withOpacity(0.15);
    return Row(
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(child: Container(height: 1, color: lineColor)),
      ],
    );
  }
}

class ContactUsRow extends StatelessWidget {
  const ContactUsRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _contactCircle(
          icon: Icons.phone,
          color: const Color(0xFF16A34A),
        ),
        _contactCircle(
          icon: Icons.messenger,
          color: const Color(0xFF0EA5E9),
        ),
        _contactCircle(
          icon: Icons.mail,
          color: const Color(0xFF4F46E5),
        ),
      ],
    );
  }

  Widget _contactCircle({required IconData icon, required Color color}) {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        boxShadow: const [
          BoxShadow(
            blurRadius: 16,
            offset: Offset(0, 6),
            color: Colors.black45,
          ),
        ],
      ),
      child: Icon(icon, color: Colors.white, size: 26),
    );
  }
}

class AdvantagesCard extends StatelessWidget {
  const AdvantagesCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card.withOpacity(0.8),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
        boxShadow: const [
          BoxShadow(
            blurRadius: 20,
            offset: Offset(0, 8),
            color: Colors.black54,
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: Colors.orangeAccent,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.local_shipping, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Livraison rapide',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Recevez vos commandes partout en Tunisie en 24-48h.',
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: AppColors.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

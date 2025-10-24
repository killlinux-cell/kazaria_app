import 'package:flutter/material.dart';
import '../../utils/constants.dart';

/// Section Marques Populaires - Grid de logos
class BrandsSection extends StatelessWidget {
  const BrandsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // En-tête
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.stars,
                    color: AppColors.primary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '🏷️ Marques Populaires',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                      Text(
                        'Découvrez nos marques partenaires',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textMedium,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Grid de marques
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 4,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1,
              children: _brands.map((brand) {
                return _BrandCard(brand: brand);
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

/// Card individuelle de marque
class _BrandCard extends StatelessWidget {
  final BrandInfo brand;

  const _BrandCard({required this.brand});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Voir tous les produits ${brand.name}'),
            duration: const Duration(seconds: 1),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.grey200,
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icône/Logo de la marque
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: brand.color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                brand.icon,
                color: brand.color,
                size: 24,
              ),
            ),
            const SizedBox(height: 6),
            // Nom de la marque
            Text(
              brand.name,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

/// Modèle de données pour les marques
class BrandInfo {
  final String name;
  final IconData icon;
  final Color color;

  const BrandInfo({
    required this.name,
    required this.icon,
    required this.color,
  });
}

/// Liste des marques populaires (exemples)
final List<BrandInfo> _brands = [
  const BrandInfo(
    name: 'Samsung',
    icon: Icons.phone_android,
    color: Color(0xFF1428A0),
  ),
  const BrandInfo(
    name: 'Apple',
    icon: Icons.apple,
    color: Color(0xFF000000),
  ),
  const BrandInfo(
    name: 'Nike',
    icon: Icons.sports_soccer,
    color: Color(0xFFFF6B00),
  ),
  const BrandInfo(
    name: 'Adidas',
    icon: Icons.sports_basketball,
    color: Color(0xFF000000),
  ),
  const BrandInfo(
    name: 'Sony',
    icon: Icons.headphones,
    color: Color(0xFF003087),
  ),
  const BrandInfo(
    name: 'LG',
    icon: Icons.tv,
    color: Color(0xFFFF0040),
  ),
  const BrandInfo(
    name: 'HP',
    icon: Icons.computer,
    color: Color(0xFF0096D6),
  ),
  const BrandInfo(
    name: 'Canon',
    icon: Icons.camera_alt,
    color: Color(0xFFE60012),
  ),
];


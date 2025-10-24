import 'package:flutter/material.dart';
import '../../utils/constants.dart';
import '../../screens/promotions/black_friday_screen.dart';
import '../../screens/promotions/flash_sales_screen.dart';

/// Boutons d'accès rapide aux promotions (Black Friday et Ventes Flash)
class PromoButtons extends StatelessWidget {
  const PromoButtons({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.space4),
      child: Row(
        children: [
          // Bouton Black Friday
          Expanded(
            child: _PromoButton(
              height: 100,
              gradient: const LinearGradient(
                colors: [Color(0xFF000000), Color(0xFF1A1A1A)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shadowColor: AppColors.warning.withOpacity(0.3),
              decorativeIcons: [
                Positioned(
                  top: 10,
                  right: 10,
                  child: Icon(
                    Icons.star,
                    color: AppColors.warning.withOpacity(0.3),
                    size: 30,
                  ),
                ),
                Positioned(
                  bottom: 15,
                  left: 15,
                  child: Icon(
                    Icons.star,
                    color: AppColors.warning.withOpacity(0.2),
                    size: 20,
                  ),
                ),
              ],
              content: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.warning,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      'BLACK',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'FRIDAY',
                    style: TextStyle(
                      color: AppColors.warning,
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      '-80%',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const BlackFridayScreen()),
                );
              },
            ),
          ),
          
          const SizedBox(width: AppSizes.space3),
          
          // Bouton Ventes Flash
          Expanded(
            child: _PromoButton(
              height: 100,
              gradient: const LinearGradient(
                colors: [AppColors.error, Color(0xFFDC2626)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shadowColor: AppColors.error.withOpacity(0.3),
              decorativeIcons: [
                Positioned(
                  top: 5,
                  right: 5,
                  child: Icon(
                    Icons.flash_on,
                    color: Colors.white.withOpacity(0.2),
                    size: 40,
                  ),
                ),
              ],
              content: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    children: const [
                      Icon(
                        Icons.flash_on,
                        color: Colors.white,
                        size: 20,
                      ),
                      SizedBox(width: 3),
                      Text(
                        'VENTES',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 1),
                  const Text(
                    'FLASH',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      '24H',
                      style: TextStyle(
                        color: AppColors.error,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const FlashSalesScreen()),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Widget de bouton promotionnel avec gradient et effets
class _PromoButton extends StatelessWidget {
  final double height;
  final Gradient gradient;
  final Color shadowColor;
  final List<Widget> decorativeIcons;
  final Widget content;
  final VoidCallback onTap;

  const _PromoButton({
    required this.height,
    required this.gradient,
    required this.shadowColor,
    required this.decorativeIcons,
    required this.content,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: shadowColor,
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Icônes décoratives
            ...decorativeIcons,
            // Contenu
            Padding(
              padding: const EdgeInsets.all(12),
              child: content,
            ),
          ],
        ),
      ),
    );
  }
}


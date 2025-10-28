import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/product_model.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';
import '../config/api_config.dart';
import '../providers/favorites_provider.dart';

class ModernProductCard extends StatefulWidget {
  final ProductModel product;
  final VoidCallback? onTap;
  final VoidCallback? onFavorite;
  final bool? isFavorite;

  const ModernProductCard({
    super.key,
    required this.product,
    this.onTap,
    this.onFavorite,
    this.isFavorite,
  });

  @override
  State<ModernProductCard> createState() => _ModernProductCardState();
}

class _ModernProductCardState extends State<ModernProductCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _favoriteAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: AppAnimations.normal,
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.98,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: AppAnimations.easeOut,
    ));
    _favoriteAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: AppAnimations.bounceOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    _animationController.forward();
  }

  void _onTapUp(TapUpDetails details) {
    _animationController.reverse();
  }

  void _onTapCancel() {
    _animationController.reverse();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<FavoritesProvider>(
      builder: (context, favoritesProvider, _) {
        final isProductFavorite = widget.isFavorite ?? 
            favoritesProvider.isFavorite(widget.product.id);
        
        return AnimatedBuilder(
          animation: _scaleAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: _scaleAnimation.value,
              child: GestureDetector(
                onTapDown: _onTapDown,
                onTapUp: _onTapUp,
                onTapCancel: _onTapCancel,
                onTap: widget.onTap,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppSizes.radiusXL),
                    boxShadow: AppShadows.shadowLG,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppSizes.radiusXL),
                    child: Container(
                      decoration: const BoxDecoration(
                        gradient: AppColors.cardGradient,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Image avec overlay moderne
                          _buildImageSection(isProductFavorite, favoritesProvider),
                          
                          // Contenu de la carte
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(AppSizes.space3),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // Nom du produit
                                  Flexible(child: _buildProductName()),
                                  
                                  const SizedBox(height: AppSizes.space1),
                                  
                                  // Rating avec style moderne
                                  _buildRating(),
                                  
                                  const Spacer(),
                                  
                                  // Prix avec design moderne
                                  _buildPrice(),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildImageSection(bool isFavorite, FavoritesProvider favoritesProvider) {
    return Stack(
      children: [
        // Image principale
        Container(
          height: 150,
          width: double.infinity,
          child: CachedNetworkImage(
            imageUrl: widget.product.image != null && 
                widget.product.image!.startsWith('http')
                ? widget.product.image!
                : '${ApiConfig.imageBaseUrl}/${widget.product.image ?? ''}',
            fit: BoxFit.contain,
            placeholder: (context, url) => Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.grey100, AppColors.grey200],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: const Center(
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                ),
              ),
            ),
            errorWidget: (context, url, error) => Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.grey100, AppColors.grey200],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: const Icon(
                Icons.image_outlined,
                size: 48,
                color: AppColors.grey400,
              ),
            ),
          ),
        ),

        // Overlay gradient moderne
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withOpacity(0.1),
                ],
                stops: const [0.6, 1.0],
              ),
            ),
          ),
        ),

        // Badge de réduction moderne
        if (widget.product.hasDiscount)
          Positioned(
            top: AppSizes.space3,
            left: AppSizes.space3,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.space2,
                vertical: AppSizes.space1,
              ),
              decoration: BoxDecoration(
                gradient: AppColors.accentGradient,
                borderRadius: BorderRadius.circular(AppSizes.radiusLG),
                boxShadow: AppShadows.shadowSM,
              ),
              child: Text(
                '-${widget.product.discountPercentage?.toInt()}%',
                style: AppTextStyles.labelSmall.copyWith(
                  color: AppColors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),

        // Bouton favori moderne
        Positioned(
          top: AppSizes.space3,
          right: AppSizes.space3,
          child: GestureDetector(
            onTap: () async {
              // Animation du cœur
              _animationController.forward().then((_) {
                _animationController.reverse();
              });
              
              // Toggle favori
              if (widget.onFavorite != null) {
                widget.onFavorite!();
              } else {
                await favoritesProvider.toggleFavorite(widget.product.id);
              }
            },
            child: AnimatedBuilder(
              animation: _favoriteAnimation,
              builder: (context, child) {
                return Transform.scale(
                  scale: 1.0 + (_favoriteAnimation.value * 0.2),
                  child: Container(
                    padding: const EdgeInsets.all(AppSizes.space2),
                    decoration: BoxDecoration(
                      color: AppColors.white.withOpacity(0.9),
                      shape: BoxShape.circle,
                      boxShadow: AppShadows.shadowMD,
                    ),
                    child: Icon(
                      isFavorite ? Icons.favorite : Icons.favorite_border,
                      size: AppSizes.iconSM,
                      color: isFavorite ? AppColors.error : AppColors.grey500,
                    ),
                  ),
                );
              },
            ),
          ),
        ),

        // Overlay hover moderne
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppSizes.radiusXL),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.primary.withOpacity(0.05),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProductName() {
    return Text(
      widget.product.name,
      style: AppTextStyles.titleMedium.copyWith(
        fontWeight: FontWeight.w600,
        height: 1.3,
      ),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildRating() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.space2,
            vertical: AppSizes.space1,
          ),
          decoration: BoxDecoration(
            color: AppColors.warningLight,
            borderRadius: BorderRadius.circular(AppSizes.radiusSM),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.star_rounded,
                color: AppColors.warning,
                size: AppSizes.iconXS,
              ),
              const SizedBox(width: AppSizes.space1),
              Text(
                widget.product.rating.toStringAsFixed(1),
                style: AppTextStyles.labelSmall.copyWith(
                  color: AppColors.warning,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSizes.space2),
        Text(
          '(${widget.product.reviewsCount})',
          style: AppTextStyles.labelSmall.copyWith(
            color: AppColors.textMuted,
          ),
        ),
      ],
    );
  }

  Widget _buildPrice() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                Helpers.formatPrice(widget.product.price),
                style: AppTextStyles.titleLarge.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (widget.product.hasDiscount) ...[
              const SizedBox(width: AppSizes.space2),
              Flexible(
                child: Text(
                  Helpers.formatPrice(widget.product.oldPrice!),
                  style: AppTextStyles.bodySmall.copyWith(
                    decoration: TextDecoration.lineThrough,
                    color: AppColors.textMuted,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

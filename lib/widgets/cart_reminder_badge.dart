import 'package:flutter/material.dart';
import '../services/cart_reminder_service.dart';
import '../utils/constants.dart';

/// Badge qui affiche un indicateur si le panier n'a pas été validé depuis longtemps
class CartReminderBadge extends StatefulWidget {
  final Widget child;
  final int itemCount;

  const CartReminderBadge({
    super.key,
    required this.child,
    required this.itemCount,
  });

  @override
  State<CartReminderBadge> createState() => _CartReminderBadgeState();
}

class _CartReminderBadgeState extends State<CartReminderBadge> {
  bool _shouldShowReminder = false;

  @override
  void initState() {
    super.initState();
    _checkReminder();
  }

  @override
  void didUpdateWidget(CartReminderBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.itemCount != widget.itemCount) {
      _checkReminder();
    }
  }

  Future<void> _checkReminder() async {
    if (widget.itemCount > 0) {
      final shouldShow = await CartReminderService().shouldShowReminder();
      if (mounted) {
        setState(() {
          _shouldShowReminder = shouldShow;
        });
      }
    } else {
      setState(() {
        _shouldShowReminder = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        widget.child,
        
        // Badge de rappel animé
        if (_shouldShowReminder && widget.itemCount > 0)
          Positioned(
            top: -4,
            right: -4,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.warning,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white,
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.warning.withOpacity(0.5),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.priority_high,
                color: Colors.white,
                size: 12,
              ),
            ),
          ),
      ],
    );
  }
}


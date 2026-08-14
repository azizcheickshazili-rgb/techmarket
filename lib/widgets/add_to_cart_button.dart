import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// BONUS : bouton d'ajout au panier animé.
///
/// Au tap : le bouton fait un "rebond" élastique, son icône se transforme
/// brièvement en coche de confirmation, et un petit badge "+1" s'envole
/// vers le haut en s'estompant (inséré dans l'Overlay, donc visible
/// au-dessus de tout le reste sans perturber la mise en page).
class AddToCartButton extends StatefulWidget {
  final VoidCallback onAdd;
  final bool expanded;

  const AddToCartButton({
    super.key,
    required this.onAdd,
    this.expanded = true,
  });

  @override
  State<AddToCartButton> createState() => _AddToCartButtonState();
}

class _AddToCartButtonState extends State<AddToCartButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bounceController;
  late final Animation<double> _scaleAnimation;
  bool _justAdded = false;
  final GlobalKey _buttonKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    );
    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.88), weight: 40),
      TweenSequenceItem(
        tween: Tween(begin: 0.88, end: 1.06)
            .chain(CurveTween(curve: Curves.easeOutBack)),
        weight: 60,
      ),
    ]).animate(_bounceController);
  }

  @override
  void dispose() {
    _bounceController.dispose();
    super.dispose();
  }

  Future<void> _handleTap() async {
    widget.onAdd();
    _bounceController.forward(from: 0);
    _spawnFloatingBadge();

    setState(() => _justAdded = true);
    await Future.delayed(const Duration(milliseconds: 900));
    if (mounted) setState(() => _justAdded = false);
  }

  void _spawnFloatingBadge() {
    final renderBox =
        _buttonKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) return;

    final overlay = Overlay.of(context, rootOverlay: true);
    final origin = renderBox.localToGlobal(
      renderBox.size.center(Offset.zero),
    );

    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (context) => _FloatingPlusOne(
        origin: origin,
        onComplete: () => entry.remove(),
      ),
    );
    overlay.insert(entry);
  }

  @override
  Widget build(BuildContext context) {
    final child = AnimatedBuilder(
      key: _buttonKey,
      animation: _scaleAnimation,
      builder: (context, _) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: ElevatedButton.icon(
            onPressed: _handleTap,
            icon: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              transitionBuilder: (child, anim) =>
                  ScaleTransition(scale: anim, child: child),
              child: Icon(
                _justAdded ? Icons.check_rounded : Icons.add_shopping_cart_rounded,
                key: ValueKey(_justAdded),
                size: 20,
              ),
            ),
            label: Text(_justAdded ? 'Ajouté !' : 'Ajouter au panier'),
          ),
        );
      },
    );

    return widget.expanded
        ? SizedBox(width: double.infinity, child: child)
        : child;
  }
}

class _FloatingPlusOne extends StatefulWidget {
  final Offset origin;
  final VoidCallback onComplete;

  const _FloatingPlusOne({required this.origin, required this.onComplete});

  @override
  State<_FloatingPlusOne> createState() => _FloatingPlusOneState();
}

class _FloatingPlusOneState extends State<_FloatingPlusOne>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _dy;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();

    _dy = Tween<double>(begin: 0, end: -56)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _opacity = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 15),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.0), weight: 55),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 30),
    ]).animate(_controller);

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) widget.onComplete();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Positioned(
          left: widget.origin.dx - 20,
          top: widget.origin.dy + _dy.value - 20,
          child: Opacity(
            opacity: _opacity.value,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.cyan,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                '+1',
                style: TextStyle(
                  color: AppColors.darkBackground,
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

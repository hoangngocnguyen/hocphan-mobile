import 'package:flutter/material.dart';

class ProductCartSkeleton extends StatefulWidget {
  const ProductCartSkeleton({super.key});

  @override
  State<ProductCartSkeleton> createState() => _ProductCartSkeletonState();
}

class _ProductCartSkeletonState extends State<ProductCartSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    )..repeat(reverse: true);

    _fadeAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final boneColor = scheme.onSurface.withValues(alpha: 0.10);

    Widget bar({double? width, double height = 12, double? radius}) =>
        Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: boneColor,
            borderRadius: BorderRadius.circular(radius ?? height / 2),
          ),
        );

    return Card(
      color: scheme.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 1.18,
              child: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: boneColor,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 6, 10, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    bar(width: double.infinity, height: 12),
                    const SizedBox(height: 6),
                    bar(width: 96, height: 12),
                    const SizedBox(height: 10),
                    bar(width: 52, height: 10),
                    const Spacer(),
                    bar(width: 68, height: 16),
                    const SizedBox(height: 8),
                    bar(width: double.infinity, height: 32, radius: 8),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
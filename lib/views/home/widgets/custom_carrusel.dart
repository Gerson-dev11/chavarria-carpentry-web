import 'dart:async';
import 'package:flutter/material.dart';

class SlideCarousel extends StatefulWidget {
  final List<String> imageUrls;
  final double height;

  const SlideCarousel({
    super.key,
    required this.imageUrls,
    this.height = 400,
  });

  @override
  State<SlideCarousel> createState() => _SlideCarouselState();
}

class _SlideCarouselState extends State<SlideCarousel> {
  late final PageController _controller;
  late final Timer _timer;

  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _controller = PageController(viewportFraction: 0.85);

    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (_controller.hasClients && widget.imageUrls.isNotEmpty) {
        _currentPage++;
        _controller.animateToPage(
          _currentPage,
          duration: const Duration(milliseconds: 1200),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.imageUrls.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: widget.height,
      child: PageView.builder(
        controller: _controller,
        itemBuilder: (context, index) {
          final image = widget.imageUrls[index % widget.imageUrls.length];
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                image,
                fit: BoxFit.cover,
                width: double.infinity,
                errorBuilder: (_, __, ___) => const ColoredBox(
                  color: Color(0xFFE0E0E0),
                  child: Center(child: Icon(Icons.image_not_supported)),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class FadingImageCarousel extends StatefulWidget {
  final List<String> imagePaths;
  final bool useNetwork;

  const FadingImageCarousel({
    super.key,
    required this.imagePaths,
    this.useNetwork = false,
  });

  @override
  State<FadingImageCarousel> createState() => _FadingImageCarouselState();
}

class _FadingImageCarouselState extends State<FadingImageCarousel>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;

  int _currentImageIndex = 0;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(_controller);

    _controller.forward();
    _startImageLoop();
  }

  Future<void> _startImageLoop() async {
    while (mounted && widget.imagePaths.length > 1) {
      await Future.delayed(const Duration(seconds: 4));
      if (!mounted) break;

      await _controller.reverse();
      if (!mounted) break;

      setState(() {
        _currentImageIndex =
            (_currentImageIndex + 1) % widget.imagePaths.length;
      });
      await _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.imagePaths.isEmpty) return const SizedBox.shrink();

    return FadeTransition(
      opacity: _fadeAnimation,
      child: widget.useNetwork
          ? Image.network(
              widget.imagePaths[_currentImageIndex],
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              errorBuilder: (_, __, ___) => const Icon(Icons.error),
            )
          : Image.asset(
              widget.imagePaths[_currentImageIndex],
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
            ),
    );
  }
}

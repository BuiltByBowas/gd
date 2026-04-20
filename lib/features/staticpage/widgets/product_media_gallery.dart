import 'package:flutter/material.dart';
import '../constants.dart';

class ProductMediaGallery extends StatefulWidget {
  final List<String> mediaUrls;
  const ProductMediaGallery({super.key, required this.mediaUrls});

  @override
  State<ProductMediaGallery> createState() => _ProductMediaGalleryState();
}

class _ProductMediaGalleryState extends State<ProductMediaGallery> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    // Enforce max 4 items
    final displayMedia = widget.mediaUrls.take(4).toList();

    return Stack(
      children: [
        PageView.builder(
          onPageChanged: (index) => setState(() => _currentIndex = index),
          itemCount: displayMedia.length,
          itemBuilder: (context, index) {
            String url = displayMedia[index];
            bool isVideo = url.contains('video') || url.endsWith('.mp4');

            return Container(
              width: double.infinity,
              color: const Color(0xFFf1f5f9),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Image
                  isVideo
                      ? const Center(child: Icon(Icons.videocam, size: 48, color: mutedColor)) // Placeholder for actual video thumbnail
                      : Image.network(url, fit: BoxFit.contain),

                  // Play Button Overlay for Videos
                  if (isVideo)
                    Center(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: Colors.black54, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
                        child: const Icon(Icons.play_arrow, color: Colors.white, size: 32),
                      ),
                    ),
                ],
              ),
            );
          },
        ),

        // Indicator Dots
        if (displayMedia.length > 1)
          Positioned(
            bottom: 8, left: 0, right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(displayMedia.length, (index) {
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: _currentIndex == index ? 16 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: _currentIndex == index ? accentColor : Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(4),
                  ),
                );
              }),
            ),
          )
      ],
    );
  }
}
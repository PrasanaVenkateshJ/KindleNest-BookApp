import 'package:flutter/material.dart';

class BookCard extends StatelessWidget {
  final String title;
  final String owner;
  final String location;
  final String image;
  final bool free;
  final bool isHorizontal;

  const BookCard({
    super.key,
    required this.title,
    required this.owner,
    required this.location,
    required this.image,
    this.free = false,
    this.isHorizontal = false,
  });

  // ✅ Helper to handle both local and backend images safely
  Widget _buildBookImage(String? imagePath, double width, double height) {
    if (imagePath == null || imagePath.isEmpty) {
      return _placeholderImage(width, height);
    }

    // If image is from backend (`/uploads/...`), add base URL prefix
    final imageUrl = imagePath.startsWith('/uploads')
        ? 'http://ANAND.local:5000$imagePath'
        : imagePath;

    return Image.network(
      imageUrl,
      width: width == double.infinity ? null : width,
      height: height == double.infinity ? null : height,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) =>
          _placeholderImage(width, height),
    );
  }

  Widget _placeholderImage(double width, double height) => Container(
    width: width == double.infinity ? null : width,
    height: height == double.infinity ? null : height,
    color: Colors.grey[300],
    child: const Icon(Icons.broken_image, size: 40, color: Colors.grey),
  );

  @override
  Widget build(BuildContext context) {
    final freeTag = free
        ? Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.15),
              borderRadius: BorderRadius.circular(100),
            ),
            child: Text(
              'FREE',
              style: TextStyle(
                color: Colors.green[800],
                fontWeight: FontWeight.bold,
              ),
            ),
          )
        : const SizedBox.shrink();

    // ------------------ Horizontal Layout ------------------
    if (isHorizontal) {
      return Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 2,
        child: Container(
          padding: const EdgeInsets.all(12),
          height: 120,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: _buildBookImage(image, 80, double.infinity),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text(
                          'by $owner',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                        const Spacer(),
                        freeTag,
                      ],
                    ),
                    Text(
                      location,
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }
    // ------------------ Vertical Layout ------------------
    else {
      return Card(
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(14),
                ),
                child: _buildBookImage(image, double.infinity, double.infinity),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'by $owner',
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      freeTag,
                    ],
                  ),
                  Text(
                    location,
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }
  }
}

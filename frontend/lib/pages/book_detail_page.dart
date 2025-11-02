import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class BookDetailPage extends StatelessWidget {
  final Map<String, dynamic> book;
  final Map<String, dynamic>? currentUser;

  const BookDetailPage({Key? key, required this.book, this.currentUser})
    : super(key: key);

  Widget _buildBookImage(String? image) {
    if (image == null || image.isEmpty) {
      return _placeholderImage(180, 260);
    }

    final imageUrl = image.startsWith('/uploads')
        ? 'http://ANAND.local:5000$image'
        : image;

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Image.network(
        imageUrl,
        width: double.infinity,
        height: 340,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) =>
            _placeholderImage(180, 260),
      ),
    );
  }

  Widget _placeholderImage(double width, double height) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: Colors.grey[300],
      borderRadius: BorderRadius.circular(16),
    ),
    child: const Icon(Icons.broken_image, size: 60, color: Colors.grey),
  );

  @override
  Widget build(BuildContext context) {
    final ownerName = book['ownerName'] ?? book['owner'] ?? 'Unknown';
    final screenWidth = MediaQuery.of(context).size.width;
    final isWide = screenWidth > 700;
    final bool isFree = book['free'] == true;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          currentUser != null
              ? 'Hi, ${currentUser!['name'] ?? 'Reader'} 👋'
              : book['title'] ?? 'Book Details',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: isWide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Book image
                        Expanded(
                          flex: 4,
                          child: _buildBookImage(book['image']),
                        ),
                        const SizedBox(width: 32),
                        // Details
                        Expanded(
                          flex: 6,
                          child: _buildDetailsSection(ownerName, isFree),
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildBookImage(book['image']),
                        const SizedBox(height: 20),
                        _buildDetailsSection(ownerName, isFree),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailsSection(String ownerName, bool isFree) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Book Title
        Text(
          book['title'] ?? 'Untitled Book',
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 12),

        // Free Tag and Author
        Row(
          children: [
            if (isFree)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: Colors.green.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'FREE',
                  style: TextStyle(
                    color: Colors.green.shade800,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            if (isFree) const SizedBox(width: 10),
            Text(
              'By $ownerName',
              style: const TextStyle(fontSize: 16, color: Colors.black87),
            ),
          ],
        ),

        const SizedBox(height: 20),
        _infoRow(
          Icons.location_on_outlined,
          book['location'] ?? 'Unknown location',
        ),
        const SizedBox(height: 8),
        _infoRow(Icons.phone_outlined, book['contactNumber'] ?? 'N/A'),

        const SizedBox(height: 24),
        const Text(
          'Description',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        const SizedBox(height: 8),
        Text(
          book['description']?.isNotEmpty == true
              ? book['description']
              : 'No description available for this book.',
          style: const TextStyle(
            fontSize: 16,
            height: 1.5,
            color: Colors.black87,
          ),
        ),

        const SizedBox(height: 40),
        Center(
          child: ElevatedButton.icon(
            onPressed: () => _launchDialer(book['contactNumber']),
            icon: const Icon(Icons.phone),
            label: const Text('Contact Owner', style: TextStyle(fontSize: 16)),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// 📞 Opens phone dialer with owner's number
  void _launchDialer(String? phoneNumber) async {
    if (phoneNumber == null || phoneNumber.isEmpty) {
      debugPrint("No phone number available");
      return;
    }

    final Uri uri = Uri(scheme: 'tel', path: phoneNumber);

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      debugPrint('Could not launch $uri');
    }
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey[700]),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 15, color: Colors.black87),
          ),
        ),
      ],
    );
  }
}

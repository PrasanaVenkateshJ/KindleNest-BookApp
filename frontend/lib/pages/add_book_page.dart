import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;

class AddBookPage extends StatefulWidget {
  final Map<String, dynamic> currentUser;
  final VoidCallback? onBookAdded;

  const AddBookPage({super.key, required this.currentUser, this.onBookAdded});

  @override
  State<AddBookPage> createState() => _AddBookPageState();
}

class _Photo {
  XFile? file;
  Uint8List? bytes;
  String? url;

  bool get isRemote => url != null && url!.isNotEmpty;

  _Photo({this.file, this.bytes, this.url});
}

class _AddBookPageState extends State<AddBookPage> {
  static const String HOST = "http://ANAND.local:5000";

  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();
  final List<_Photo> _photos = [];

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _pickupAddressController =
      TextEditingController();
  final TextEditingController _contactNumberController =
      TextEditingController();
  final ScrollController _scrollController = ScrollController();

  bool _uploading = false;
  bool _sharing = false;
  final Duration _httpTimeout = const Duration(seconds: 20);

  // ---------- IMAGE UPLOAD ----------
  Future<String?> _uploadImageToServer(XFile imageFile) async {
    try {
      final bytes = await imageFile.readAsBytes();
      final mime = imageFile.mimeType ?? 'image/png';
      final base64Image = 'data:$mime;base64,${base64Encode(bytes)}';
      final uri = Uri.parse('$HOST/api/books/upload');

      final response = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'base64Image': base64Image}),
          )
          .timeout(_httpTimeout);

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['url'] as String?;
      } else {
        debugPrint('Upload failed: ${response.statusCode} - ${response.body}');
      }
      return null;
    } catch (e) {
      debugPrint('Image upload error: $e');
      return null;
    }
  }

  Future<void> _uploadPhotos() async {
    final picked = await _picker.pickMultiImage();
    if (picked.isEmpty) return;
    final img = picked.first;
    setState(() => _uploading = true);

    final url = await _uploadImageToServer(img);
    if (url != null) {
      final bytes = kIsWeb ? await img.readAsBytes() : null;
      setState(() {
        _photos
          ..clear()
          ..add(_Photo(file: img, bytes: bytes, url: url));
      });
    }
    setState(() => _uploading = false);
  }

  Future<void> _takePhoto() async {
    final photo = await _picker.pickImage(source: ImageSource.camera);
    if (photo == null) return;
    setState(() => _uploading = true);

    final url = await _uploadImageToServer(photo);
    if (url != null) {
      final bytes = kIsWeb ? await photo.readAsBytes() : null;
      setState(() {
        _photos
          ..clear()
          ..add(_Photo(file: photo, bytes: bytes, url: url));
      });
    }
    setState(() => _uploading = false);
  }

  void _removePhoto(int index) {
    if (index < 0 || index >= _photos.length) return;
    setState(() => _photos.removeAt(index));
  }

  // ---------- SHARE BOOK ----------
  Future<void> _shareBook() async {
    if (_uploading || _sharing) return;

    final ownerId = widget.currentUser['_id']?.toString();
    final ownerEmail = widget.currentUser['email']?.toString();

    if (ownerId == null || ownerId.length != 24) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid user. Please log in again.')),
      );
      debugPrint('⚠️ Invalid ownerId: $ownerId');
      return;
    }

    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_photos.isEmpty || _photos.first.url == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please upload an image of the book.')),
      );
      return;
    }

    setState(() => _sharing = true);
    try {
      final uri = Uri.parse('$HOST/api/books/add');
      debugPrint('📤 Sending book with ownerId=$ownerId and email=$ownerEmail');

      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "ownerId": ownerId,
          "email": ownerEmail,
          "title": _titleController.text.trim(),
          "description": _descriptionController.text.trim(),
          "location": _pickupAddressController.text.trim(),
          "contactNumber": _contactNumberController.text.trim(),
          "free": true,
          "image": _photos.first.url,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Book uploaded successfully!')),
        );
        widget.onBookAdded?.call();
        _titleController.clear();
        _descriptionController.clear();
        _pickupAddressController.clear();
        _contactNumberController.clear();
        setState(() => _photos.clear());
      } else {
        debugPrint(
          '❌ Book upload failed: ${response.statusCode} - ${response.body}',
        );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed: ${response.statusCode}')),
        );
      }
    } catch (e) {
      debugPrint('Upload error: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Unexpected error: $e')));
    } finally {
      setState(() => _sharing = false);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _pickupAddressController.dispose();
    _contactNumberController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final totalPhotos = _photos.length;
    return Scaffold(
      appBar: AppBar(title: const Text('Share Your Book'), centerTitle: true),
      body: _uploading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const Text(
                    'Book Photos',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  const SizedBox(height: 10),
                  if (totalPhotos == 0)
                    OutlinedButton.icon(
                      icon: const Icon(Icons.upload_file_outlined),
                      label: const Text('Upload Book Image'),
                      onPressed: _uploadPhotos,
                    )
                  else
                    _buildImagePreview(),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      labelText: 'Book Title *',
                    ),
                    validator: (v) =>
                        (v?.isEmpty ?? true) ? 'Enter title' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _descriptionController,
                    decoration: const InputDecoration(labelText: 'Description'),
                    minLines: 3,
                    maxLines: 5,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _pickupAddressController,
                    decoration: const InputDecoration(
                      labelText: 'Pickup Address *',
                    ),
                    validator: (v) =>
                        (v?.isEmpty ?? true) ? 'Enter address' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _contactNumberController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Contact Number *',
                    ),
                    validator: (v) =>
                        (v?.isEmpty ?? true) ? 'Enter number' : null,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _sharing ? null : _shareBook,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: _sharing
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text('Share Book'),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildImagePreview() {
    return SizedBox(
      height: 120,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _photos.length,
        itemBuilder: (context, index) {
          final photo = _photos[index];
          final imageUrl = photo.isRemote
              ? (photo.url!.startsWith('http')
                    ? photo.url!
                    : '$HOST${photo.url!}')
              : null;
          return Stack(
            children: [
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 8),
                width: 100,
                height: 100,
                child: imageUrl != null
                    ? Image.network(imageUrl, fit: BoxFit.cover)
                    : Image.file(File(photo.file!.path), fit: BoxFit.cover),
              ),
              Positioned(
                top: 4,
                right: 4,
                child: GestureDetector(
                  onTap: () => _removePhoto(index),
                  child: const CircleAvatar(
                    radius: 12,
                    backgroundColor: Colors.black54,
                    child: Icon(Icons.close, color: Colors.white, size: 16),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

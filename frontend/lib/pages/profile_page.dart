// frontend/lib/pages/profile_page.dart
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'auth_page.dart';

class ProfilePage extends StatefulWidget {
  final Map<String, dynamic> currentUser;

  const ProfilePage({super.key, required this.currentUser});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  Map<String, dynamic>? currentUser;
  List<Map<String, dynamic>> myBooks = [];
  int booksGiven = 0;
  String memberSince = '';

  @override
  void initState() {
    super.initState();
    _loadCurrentUser();
  }

  Future<void> _loadCurrentUser() async {
    try {
      final uri = Uri.parse('http://127.0.0.1:5000/api/users/current');
      final response = await http.get(uri);

      if (response.statusCode != 200) throw Exception('Failed to load user');
      final userData = jsonDecode(response.body);

      if (!mounted) return;
      setState(() {
        currentUser = Map<String, dynamic>.from(userData as Map);
        booksGiven = userData['booksGiven'] ?? 0;
        memberSince = userData['memberSince'] ?? 'N/A';
      });

      await _loadMyBooks();
    } catch (e) {
      debugPrint('Error loading current user: $e');
    }
  }

  Future<void> _loadMyBooks() async {
    if (currentUser == null) return;

    try {
      final ownerId = currentUser!['_id']?.toString() ?? '';
      final currentUserName = currentUser!['name']?.toString() ?? '';
      final uri = Uri.parse('http://127.0.0.1:5000/api/books');
      final response = await http.get(uri);

      if (response.statusCode != 200) throw Exception('Failed to fetch books');
      final List<dynamic> booksData = jsonDecode(response.body);

      final userBooks = booksData.where((book) {
        final bookOwnerId = (book['ownerId']?.toString() ?? '');
        final bookOwnerName = (book['owner']?.toString() ?? '');
        return (bookOwnerId == ownerId) || (bookOwnerName == currentUserName);
      }).toList();

      setState(() {
        myBooks = userBooks
            .map((e) => Map<String, dynamic>.from(e as Map<String, dynamic>))
            .toList();
        booksGiven = myBooks.length;
      });
    } catch (e) {
      debugPrint('Error loading books: $e');
    }
  }

  Future<void> _deleteBook(String? bookId, String? title) async {
    debugPrint('attempting delete — computed id: $bookId, title: $title');

    if (bookId == null || bookId.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Invalid book id')));
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Confirm delete'),
        content: Text('Delete "$title"? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm != true) {
      debugPrint('Delete cancelled by user.');
      return;
    }

    try {
      final uri = Uri.parse('http://127.0.0.1:5000/api/books/$bookId');
      debugPrint('Sending DELETE to $uri');
      final response = await http
          .delete(uri)
          .timeout(const Duration(seconds: 10));
      debugPrint('Delete response: ${response.statusCode} ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 204) {
        setState(() {
          myBooks.removeWhere((b) {
            final localId = (b['id'] ?? b['_id'])?.toString() ?? '';
            return localId == bookId;
          });
          booksGiven = myBooks.length;
        });
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Deleted "$title"')));
      } else {
        // show server message if available
        String serverMsg = response.body;
        try {
          final decoded = jsonDecode(response.body);
          if (decoded is Map && decoded['message'] != null)
            serverMsg = decoded['message'];
        } catch (_) {}
        debugPrint(
          'Delete failed on server: ${response.statusCode} - $serverMsg',
        );
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to delete: $serverMsg')));
      }
    } catch (e, st) {
      debugPrint('Delete error: $e\n$st');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  Future<void> _editProfile() async {
    final nameController = TextEditingController(
      text: currentUser?['name'] ?? '',
    );
    final phoneController = TextEditingController(
      text: currentUser?['phone'] ?? '',
    );

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit Profile'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            TextField(
              controller: phoneController,
              decoration: const InputDecoration(labelText: 'Phone'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                // compute id robustly
                final id = (currentUser?['id'] ?? currentUser?['_id'])
                    ?.toString();
                if (id == null || id.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Invalid user id')),
                  );
                  return;
                }
                final uri = Uri.parse('http://127.0.0.1:5000/api/users/$id');
                final response = await http.put(
                  uri,
                  headers: {'Content-Type': 'application/json'},
                  body: jsonEncode({
                    'name': nameController.text,
                    'phone': phoneController.text,
                  }),
                );

                if (response.statusCode == 200) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Profile updated')),
                  );
                  await _loadCurrentUser();
                } else {
                  String serverMsg = response.body;
                  try {
                    final decoded = jsonDecode(response.body);
                    if (decoded is Map && decoded['message'] != null)
                      serverMsg = decoded['message'];
                  } catch (_) {}
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text('Failed: $serverMsg')));
                }
              } catch (e) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text('Error: $e')));
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _signOut() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const AuthPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final userName =
        currentUser?['name'] ?? widget.currentUser['name'] ?? 'User';
    final userEmail =
        currentUser?['email'] ?? widget.currentUser['email'] ?? 'No email';
    final initials = userName
        .toString()
        .split(' ')
        .where((e) => e.trim().isNotEmpty)
        .map((e) => e[0].toUpperCase())
        .join();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        centerTitle: true,
        actions: [
          IconButton(icon: const Icon(Icons.edit), onPressed: _editProfile),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadCurrentUser,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 35,
                  backgroundColor: Colors.black,
                  child: Text(
                    initials,
                    style: const TextStyle(color: Colors.white, fontSize: 22),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        userName,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        userEmail,
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                      Text(
                        'Phone: ${currentUser?['phone'] ?? 'N/A'}',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                      Text(
                        'Member since $memberSince',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Books Given',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '$booksGiven',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Your Books',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            myBooks.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(40),
                      child: Text('No books uploaded yet.'),
                    ),
                  )
                : Column(
                    children: myBooks.map((book) {
                      final imageUrl =
                          (book['image'] != null &&
                              book['image'].toString().isNotEmpty)
                          ? (book['image'].toString().startsWith('http')
                                ? book['image']
                                : 'http://127.0.0.1:5000${book['image']}')
                          : 'https://via.placeholder.com/100';

                      final computedId = (book['id'] ?? book['_id'])
                          ?.toString();
                      debugPrint(
                        'Book row id: $computedId title: ${book['title']}',
                      );

                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              imageUrl,
                              width: 50,
                              fit: BoxFit.cover,
                            ),
                          ),
                          title: Text(book['title'] ?? 'Untitled'),
                          subtitle: Text(book['location'] ?? 'No location'),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () =>
                                _deleteBook(computedId, book['title']),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
            const SizedBox(height: 20),
            Center(
              child: ElevatedButton.icon(
                onPressed: _signOut,
                icon: const Icon(Icons.logout),
                label: const Text('Sign Out'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 30,
                    vertical: 12,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

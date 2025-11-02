import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../widgets/book_card.dart';
import 'book_detail_page.dart';
import 'add_book_page.dart';

class HomePage extends StatefulWidget {
  final Map<String, dynamic> currentUser;
  const HomePage({super.key, required this.currentUser});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Map<String, dynamic>> books = [];
  bool _loading = true;
  String? _error;

  bool _isFetchingMore = false;
  bool _hasMore = true;

  @override
  void initState() {
    super.initState();
    fetchBooks(initialLoad: true);
  }

  Future<void> fetchBooks({bool initialLoad = false}) async {
    if (initialLoad) {
      setState(() {
        _loading = true;
        _error = null;
        _hasMore = true;
      });
    } else {
      if (!_hasMore || _isFetchingMore) return;
      setState(() => _isFetchingMore = true);
    }

    try {
      final uri = Uri.parse('http://ANAND.local:5000/api/books');
      final response = await http.get(uri);

      if (response.statusCode != 200) {
        throw Exception('Failed to fetch books: ${response.body}');
      }

      final List<dynamic> dataList = jsonDecode(response.body);
      const host = 'http://ANAND.local:5000';
      final data = dataList.map<Map<String, dynamic>>((bookData) {
        return {
          'id': bookData['_id'] ?? '',
          'title': bookData['title'] ?? 'Untitled',
          'owner': bookData['owner'] ?? 'Unknown',
          'ownerId': bookData['ownerId'] ?? '',
          'location': bookData['location'] ?? 'Unknown location',
          'image': (bookData['image'] != null && bookData['image'].isNotEmpty)
              ? (bookData['image'].startsWith('http')
                    ? bookData['image']
                    : '$host${bookData['image']}')
              : 'assets/default_img.jpg',
          'contactNumber': bookData['contactNumber'] ?? '',
          'free': bookData['free'] ?? true,
          'description': bookData['description'] ?? '',
        };
      }).toList();

      setState(() {
        books = data;
        _loading = false;
        _isFetchingMore = false;
        _hasMore = data.isNotEmpty;
      });
    } catch (e) {
      setState(() {
        _error = 'Error: $e';
        _loading = false;
        _isFetchingMore = false;
      });
    }
  }

  Future<void> _refresh() async => fetchBooks(initialLoad: true);

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final crossAxisCount = screenWidth < 600
        ? 2
        : screenWidth < 900
        ? 3
        : 4; // responsive layout
    final gridSpacing = screenWidth < 600 ? 12.0 : 18.0;

    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_error != null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text(
            'KindleNest',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _error!,
                style: const TextStyle(color: Colors.red, fontSize: 16),
              ),
              const SizedBox(height: 12),
              ElevatedButton(onPressed: _refresh, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Welcome, ${widget.currentUser['name'] ?? 'Reader'}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refresh,
          child: CustomScrollView(
            slivers: [
              const SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                sliver: SliverToBoxAdapter(
                  child: Text(
                    'Available Books',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.symmetric(
                  horizontal: gridSpacing,
                  vertical: 8,
                ),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    crossAxisSpacing: gridSpacing,
                    mainAxisSpacing: gridSpacing,
                    childAspectRatio: 0.7, // slightly taller for better balance
                  ),
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final book = books[index];
                    return GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BookDetailPage(book: book),
                        ),
                      ),
                      child: BookCard(
                        title: book['title'],
                        owner: book['owner'],
                        location: book['location'],
                        image: book['image'],
                        free: book['free'],
                      ),
                    );
                  }, childCount: books.length),
                ),
              ),
              if (_hasMore)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Center(
                      child: _isFetchingMore
                          ? const CircularProgressIndicator()
                          : OutlinedButton.icon(
                              onPressed: () => fetchBooks(),
                              icon: const Icon(Icons.refresh),
                              label: const Text('Load More'),
                            ),
                    ),
                  ),
                ),
              const SliverPadding(padding: EdgeInsets.only(bottom: 20)),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.black,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AddBookPage(
                currentUser: widget.currentUser,
                onBookAdded: _refresh,
              ),
            ),
          );
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}

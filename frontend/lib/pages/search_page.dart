import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../widgets/book_card.dart';
import 'book_detail_page.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});
  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  List<Map<String, dynamic>> allBooks = [];
  List<Map<String, dynamic>> _filteredBooks = [];
  final TextEditingController _searchController = TextEditingController();
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    fetchBooks();
    _searchController.addListener(_filterBooks);
  }

  @override
  void dispose() {
    _searchController.removeListener(_filterBooks);
    _searchController.dispose();
    super.dispose();
  }

  Future<void> fetchBooks() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      // Replace with your backend endpoint
      final uri = Uri.parse('http://ANAND.local:5000/api/books');
      final response = await http.get(uri);

      if (response.statusCode != 200) {
        throw Exception('Failed to fetch books');
      }

      final List<dynamic> data = jsonDecode(response.body);
      final books = data
          .map((book) => Map<String, dynamic>.from(book))
          .toList();

      setState(() {
        allBooks = books;
        _filteredBooks = List<Map<String, dynamic>>.from(allBooks);
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _loading = false;
        _error = 'Error fetching books: $e';
      });
    }
  }

  void _filterBooks() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filteredBooks = List<Map<String, dynamic>>.from(allBooks);
      } else {
        _filteredBooks = allBooks.where((book) {
          final title = (book['title'] ?? '').toString().toLowerCase();
          final owner = (book['owner'] ?? '').toString().toLowerCase();
          return title.contains(query) || owner.contains(query);
        }).toList();
      }
    });
  }

  Future<void> _pullToRefresh() async {
    await fetchBooks();
  }

  @override
  Widget build(BuildContext context) {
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
          elevation: 0,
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
              ElevatedButton(onPressed: fetchBooks, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'KindleNest',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search by title or owner...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.filter_list),
                  onPressed: () {
                    // optional filter menu
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 16,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '${_filteredBooks.length} books available for exchange',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: _filteredBooks.isEmpty
                  ? const Center(
                      child: Text(
                        'No books found matching your search.',
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _pullToRefresh,
                      child: ListView.separated(
                        itemCount: _filteredBooks.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final book = _filteredBooks[index];
                          return GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      SearchBookDetailPage(book: book),
                                ),
                              );
                            },
                            child: BookCard(
                              title: book['title'] ?? 'Untitled',
                              owner: book['owner'] ?? 'Unknown',
                              location: book['location'] ?? 'Unknown location',
                              image:
                                  book['image'] ?? 'assets/default_image.jpg',
                              free: book['free'] ?? true,
                              isHorizontal: true,
                            ),
                          );
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class SearchBookDetailPage extends StatelessWidget {
  final Map<String, dynamic> book;

  const SearchBookDetailPage({Key? key, required this.book}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BookDetailPage(book: book);
  }
}

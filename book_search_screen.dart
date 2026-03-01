/*
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'main.dart'; // for onBookTap
import 'package:url_launcher/url_launcher.dart';
import 'pdf_viewer_screen.dart';

class BookSearchScreen extends StatefulWidget {
  @override
  _BookSearchScreenState createState() => _BookSearchScreenState();
}

class _BookSearchScreenState extends State<BookSearchScreen> {
  final TextEditingController _controller = TextEditingController();
  List<Map<String, dynamic>> _books = [];
  bool _loading = false;


Future<void> _searchBooks(String query) async {
    setState(() {
      _loading = true;
      _books = [];
    });

    final url = Uri.parse('https://www.googleapis.com/books/v1/volumes?q=${Uri.encodeComponent(query)}');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final items = data['items'] as List?;

      if (items != null) {
        _books = items.map<Map<String, dynamic>>((item) {
          final volumeInfo = item['volumeInfo'] ?? {};
          final accessInfo = item['accessInfo'] ?? {};
          final saleInfo = item['saleInfo'] ?? {};

          return {
            'title': volumeInfo['title'] ?? 'No Title',
            'authors': (volumeInfo['authors'] as List?)?.join(', ') ?? 'Unknown Author',
            'pdfAvailable': accessInfo['pdf']?['isAvailable'] ?? false,
            'epubAvailable': accessInfo['epub']?['isAvailable'] ?? false,
            'webReaderLink': accessInfo['webReaderLink'],
            'buyLink': saleInfo['buyLink'],
            'pdfLink': accessInfo['pdf']?['acsTokenLink'],
          };
        }).toList();
      }
    } else {
      print("❌ Failed to fetch books. Status: \${response.statusCode}");
    }

    setState(() => _loading = false);
  }
  void _onBookTap(Map<String, dynamic> book) async {
    if (book['pdfAvailable'] && book['pdfLink'] != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PDFViewerScreen(url: book['pdfLink'], filename: book['title']),
        ),
      );
    } else if (book['webReaderLink'] != null) {
      final uri = Uri.parse(book['webReaderLink']);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.inAppWebView);
      }
    } else if (book['buyLink'] != null) {
      final uri = Uri.parse(book['buyLink']);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('📄 No available view or purchase link for this book.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Search Books")),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(12),
            child: TextField(
              controller: _controller,
              onSubmitted: _searchBooks,
              decoration: InputDecoration(
                hintText: "Enter book name...",
                suffixIcon: IconButton(
                  icon: Icon(Icons.search),
                  onPressed: () => _searchBooks(_controller.text),
                ),
              ),
            ),
          ),
          if (_loading)
            CircularProgressIndicator()
          else if (_books.isEmpty)
            Padding(
              padding: EdgeInsets.all(20),
              child: Text('📭 No valid books found. Try another title.'),
            )
          else
            Expanded(
              child: ListView.builder(
                itemCount: _books.length,
                itemBuilder: (_, index) {
                  final book = _books[index];
                  return ListTile(
                    title: Text(book['title'] ?? 'No Title'),
                    subtitle: Text(book['authors'] ?? 'Unknown Author'),
                    onTap: () {
                      final book = _books[index];

                      if (book['pdfUrl'] != null) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => PDFViewerScreen(
                              url: book['pdfUrl'],
                              filename: book['title'],
                            ),
                          ),
                        );
                      } else if (book['previewLink'] != null) {
                        // Open preview in WebView or browser
                        launchUrl(Uri.parse(book['previewLink']));
                      } else if (book['buyLink'] != null) {
                        launchUrl(Uri.parse(book['buyLink']));
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('No readable or purchasable version available.')),
                        );
                      }
                    }
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

*/


import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'book_utils.dart'; // for onBookTap
/*
class BookSearchScreen extends StatefulWidget {
  @override
  _BookSearchScreenState createState() => _BookSearchScreenState();
}

class _BookSearchScreenState extends State<BookSearchScreen> {
  final TextEditingController _controller = TextEditingController();
  List<Map<String, dynamic>> _books = [];
  bool _loading = false;

  Future<void> _searchBooks(String query) async {
    setState(() {
      _loading = true;
      _books = [];
    });

    final url = Uri.parse(
        'https://openlibrary.org/search.json?q=${Uri.encodeComponent(query)}&has_fulltext=true&mode=everything');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final docs = data['docs'] as List;

      final validBooks = docs
          .where((book) =>
              book['title'] != null &&
              book['author_name'] != null &&
              book['ia'] != null)
          .map<Map<String, dynamic>>((book) => {
                'title': book['title'],
                'author': (book['author_name'] as List).join(', '),
                'iaId': (book['ia'] as List)[0], // get first IA ID
          }).toList();

      setState(() {
        _books = validBooks;
        _loading = false;
      });

      print("✅ Found valid books: ${_books.length}");
      if (_books.isNotEmpty) {
        print("🧾 Sample book: title=${_books[0]['title']},author=${_books[0]['author']},iaId=${_books[0]['iaId']}");
      }
    } else {
      print("❌ Failed to fetch books. Status: ${response.statusCode}");
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Search Books")),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(12),
            child: TextField(
              controller: _controller,
              onSubmitted: _searchBooks,
              decoration: InputDecoration(
                hintText: "Enter book name...",
                suffixIcon: IconButton(
                  icon: Icon(Icons.search),
                  onPressed: () => _searchBooks(_controller.text),
                ),
              ),
            ),
          ),
          if (_loading)
            CircularProgressIndicator()
          else if (_books.isEmpty)
            Padding(
              padding: EdgeInsets.all(20),
              child: Text('📭 No valid free books found. Try another title.'),
            )
          else
            Expanded(
              child: ListView.builder(
                itemCount: _books.length,
                itemBuilder: (_, index) {
                  final book = _books[index];
                  return ListTile(
                    title: Text(book['title']),
                    subtitle: Text(book['author']),
                    onTap: () => onBookTap(
                      context,
                      book['iaId'],
                      book['title'],
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
*/


// book_search_screen.dart
import 'package:flutter/material.dart';
import 'book_utils.dart';
import 'main.dart';

class BookSearchScreen extends StatefulWidget {
  @override
  _BookSearchScreenState createState() => _BookSearchScreenState();
}

class _BookSearchScreenState extends State<BookSearchScreen> {
  final TextEditingController _controller = TextEditingController();
  List<BookMetadata> _books = [];
  bool _loading = false;

  Future<void> _searchBooks(String query) async {
    setState(() {
      _loading = true;
      _books = [];
    });

    final results = await fetchBooks(query);
    setState(() {
      _books = results;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Search Books")),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(12),
            child: TextField(
              controller: _controller,
              onSubmitted: _searchBooks,
              decoration: InputDecoration(
                hintText: "Enter book name...",
                suffixIcon: IconButton(
                  icon: Icon(Icons.search),
                  onPressed: () => _searchBooks(_controller.text),
                ),
              ),
            ),
          ),
          if (_loading)
            CircularProgressIndicator()
          else if (_books.isEmpty)
            Padding(
              padding: EdgeInsets.all(20),
              child: Text('📭 No results found.'),
            )
          else
            Expanded(
              child: ListView.builder(
                itemCount: _books.length,
                itemBuilder: (_, index) {
                  final book = _books[index];
                  return ListTile(
                    title: Text(book.title),
                    subtitle: Text(book.author),
                    trailing: book.isFree
                        ? Icon(Icons.picture_as_pdf, color: Colors.green)
                        : Icon(Icons.shopping_cart, color: Colors.orange),
                    onTap: () {
                      if (book.isFree) {
                        onBookTap(context, book.iaId, book.title);
                      } else if (book.purchaseUrl != null) {
                        launchPurchase(book.purchaseUrl!);
                      }
                    },
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}


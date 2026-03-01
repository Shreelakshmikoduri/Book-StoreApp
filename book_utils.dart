// book_utils.dart
/*
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'pdf_viewer_screen.dart';

void onBookTap(BuildContext context, String iaId, String title) async {
  final metadataUrl = Uri.parse('https://archive.org/metadata/$iaId');

  try {
    final response = await http.get(metadataUrl);
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final files = data['files'] as List;

      final pdfFile = files.firstWhere(
        (file) =>
            file['name'] != null &&
            file['name'].toString().toLowerCase().endsWith('.pdf') &&
            !(file['name'].toString().toLowerCase().contains('_abbyy')),
        orElse: () => null,
      );

      if (pdfFile != null) {
        final fileName = pdfFile['name'];
        final pdfUrl = 'https://archive.org/download/$iaId/$fileName';

        final headCheck = await http.head(Uri.parse(pdfUrl));
        if (headCheck.statusCode == 200) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => PDFViewerScreen(
                url: pdfUrl,
                filename: title,
              ),
            ),
          );
        } else {
          _showSnackbar(context, '📄 File not downloadable: $fileName');
        }
      } else {
        _showSnackbar(context, '❌ No PDF available for this book.');
      }
    } else {
      _showSnackbar(context, '❌ Failed to fetch book metadata.');
    }
  } catch (e) {
    _showSnackbar(context, '❌ Error fetching metadata: $e');
  }
}

void _showSnackbar(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}
*/


// book_utils.dart
import 'dart:convert';
import 'package:http/http.dart' as http;

class BookMetadata {
  final String title;
  final String author;
  final String iaId;
  final bool isFree;
  final String? purchaseUrl;

  BookMetadata({
    required this.title,
    required this.author,
    required this.iaId,
    required this.isFree,
    this.purchaseUrl,
  });
}

Future<List<BookMetadata>> fetchBooks(String query) async {
  final searchUrl = Uri.parse(
    'https://openlibrary.org/search.json?q=${Uri.encodeComponent(query)}&has_fulltext=true');
  final searchRes = await http.get(searchUrl);
  final docs = (json.decode(searchRes.body)['docs'] as List<dynamic>)
      .cast<Map<String, dynamic>>();

  final List<BookMetadata> books = [];

  for (final book in docs) {
    final iaList = (book['ia'] as List?) ?? [];
    if (iaList.isEmpty) continue;
    final iaId = iaList.first as String;
    final title = book['title'] ?? 'No Title';
    final author = (book['author_name'] as List?)?.join(', ') ?? 'Unknown';

    final metaRes = await http.get(Uri.parse('https://archive.org/metadata/$iaId'));
    if (metaRes.statusCode != 200) continue;
    final meta = json.decode(metaRes.body) as Map<String, dynamic>;
    final files = (meta['files'] as List<dynamic>).cast<Map<String, dynamic>>();

    final pdf = files.firstWhere(
      (f) {
        final name = (f['name'] as String?)?.toLowerCase() ?? '';
        return name.endsWith('.pdf') && !name.contains('abbyy');
      },
      orElse: () => null,
    );

    if (pdf != null) {
      books.add(BookMetadata(
        title: title,
        author: author,
        iaId: iaId,
        isFree: true,
        purchaseUrl: null,
      ));
    } else {
      final olLink = book['key'] != null ? 'https://openlibrary.org${book['key']}' : null;
      books.add(BookMetadata(
        title: title,
        author: author,
        iaId: iaId,
        isFree: false,
        purchaseUrl: olLink,
      ));
    }
  }
  return books;
}


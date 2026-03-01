
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'pdf_viewer_screen.dart';
import 'book_search_screen.dart'; // or wherever your home screen is
import 'dart:convert';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bookstore App',
      debugShowCheckedModeBanner: false,
      home: BookSearchScreen(),
    );
  }
}
/*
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

        // ✅ Check if URL is downloadable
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
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('📄 File not downloadable: $fileName')),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ No PDF available for this book.')),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Failed to fetch book metadata.')),
      );
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('❌ Error fetching metadata: $e')),
    );
  }
}
*/



/*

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

        // ✅ Check if URL is downloadable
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
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('📄 File not downloadable: $fileName')),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ No PDF available for this book.')),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Failed to fetch book metadata.')),
      );
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('❌ Error fetching metadata: $e')),
    );
  }
}

*/
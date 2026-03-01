
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:path_provider/path_provider.dart';
import 'package:dio/dio.dart';

class PDFViewerScreen extends StatefulWidget {
  final String url;
  final String filename;

  const PDFViewerScreen({required this.url, required this.filename, super.key});

  @override
  State<PDFViewerScreen> createState() => _PDFViewerScreenState();
}

class _PDFViewerScreenState extends State<PDFViewerScreen> {
  String? localPath;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    downloadPdf();
  }

  Future<void> downloadPdf() async {
    final dir = await getApplicationDocumentsDirectory();
    final filePath = '${dir.path}/${widget.filename}.pdf';

    try {
      await Dio().download(widget.url, filePath);
      setState(() {
        localPath = filePath;
        isLoading = false;
      });
    } catch (e) {
      print("Error downloading PDF: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to download PDF")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.filename)),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : PDFView(
              filePath: localPath!,
              enableSwipe: true,
              swipeHorizontal: false,
              autoSpacing: true,
              pageFling: true,
            ),
    );
  }
}



/*
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:path_provider/path_provider.dart';
import 'package:dio/dio.dart';

class PDFViewerScreen extends StatefulWidget {
  final String url;
  final String filename;

  const PDFViewerScreen({required this.url, required this.filename, super.key});

  @override
  State<PDFViewerScreen> createState() => _PDFViewerScreenState();
}

class _PDFViewerScreenState extends State<PDFViewerScreen> {
  String? localPath;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    downloadPdf();
  }
Future<void> downloadPdf() async {
  final dir = await getApplicationDocumentsDirectory();
  final filePath = '${dir.path}/${widget.filename}.pdf';

  try {
    final dio = Dio();
    dio.options.headers = {
      'User-Agent': 'Mozilla/5.0', // ✅ Add this
    };

    await dio.download(
      widget.url,
      filePath,
      options: Options(
        followRedirects: true,
        validateStatus: (status) => status! < 500,
      ),
    );

    setState(() {
      localPath = filePath;
      isLoading = false;
    });
  } catch (e) {
    print("❌ Error downloading PDF from ${widget.url}: $e");
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("❌ Failed to download PDF")),
    );
  }
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.filename)),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : PDFView(
              filePath: localPath!,
              enableSwipe: true,
              swipeHorizontal: false,
              autoSpacing: true,
              pageFling: true,
            ),
    );
  }
}

*/
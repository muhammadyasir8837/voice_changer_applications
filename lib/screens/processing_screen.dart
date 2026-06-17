import 'package:animated_sidebar_menu/services/ocr_services.dart';
import 'package:flutter/material.dart';

import '../models/scan_model.dart';
import 'result_screen.dart';

class ProcessingScreen extends StatefulWidget {
  final String imagePath;

  const ProcessingScreen({super.key, required this.imagePath});

  @override
  State<ProcessingScreen> createState() => _ProcessingScreenState();
}

class _ProcessingScreenState extends State<ProcessingScreen> {
  final OCRService _ocrService = OCRService();

  @override
  void initState() {
    super.initState();
    _processImage();
  }

  Future<void> _processImage() async {
    try {
      final String extractedText = await _ocrService.extractText(
        widget.imagePath,
      );

      final ScanModel scan = ScanModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        text: extractedText,
        imagePath: widget.imagePath,
        scanDate: DateTime.now(),
      );

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) =>
              ResultScreen(extractedText: extractedText, scan: scan),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('OCR Error: $e')));

      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF7F8FC),

      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30),

          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,

            children: [
              Container(
                height: 120,
                width: 120,

                decoration: BoxDecoration(
                  color: Colors.deepPurple.withOpacity(0.1),

                  shape: BoxShape.circle,
                ),

                child: const Icon(
                  Icons.document_scanner,
                  size: 60,
                  color: Colors.deepPurple,
                ),
              ),

              const SizedBox(height: 40),

              const Text(
                "Processing...",
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 10),

              const Text(
                "Extracting text from image",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),

              const SizedBox(height: 40),

              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: const LinearProgressIndicator(minHeight: 8),
              ),

              const SizedBox(height: 20),

              const Text(
                "Please wait...",
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

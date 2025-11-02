// features/dashbord/domain/model/pdf_model.dart
import 'dart:typed_data';

class PdfRectangle {
  final int page;
  final double x, y, width, height;

  const PdfRectangle({
    required this.page,
    required this.x,
    required this.y,
    required this.width,
    required this.height,
  });

  Map<String, dynamic> toJson() => {
        'x1': x,
        'y1': y,
        'x2': x + width,
        'y2': y + height,
      };

  @override
  String toString() => 'Page $page: ($x,$y) ${width *height}';
}

class PdfModel {
  final String? fileName;
  final Uint8List? pdfFile;
  final PdfRectangle? selectedRect;

  PdfModel({
    this.fileName,
    this.pdfFile,
    this.selectedRect,
  });

  PdfModel copyWith({
    String? fileName,
    Uint8List? pdfFile,
    PdfRectangle? selectedRect,
  }) {
    return PdfModel(
      fileName: fileName ?? this.fileName,
      pdfFile: pdfFile ?? this.pdfFile,
      selectedRect: selectedRect ?? this.selectedRect,
    );
  }
}
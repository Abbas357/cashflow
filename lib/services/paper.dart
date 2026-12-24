import 'dart:typed_data';

enum PaperSize { a4, a5, roll }

/// One drawn page as its bare pixels, so no picture has to be packed and unpacked on its way into a PDF.
typedef DrawnPage = ({Uint8List rgba, int width, int height});

import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../l10n/shared_texts.dart';
import '../../state/how_to_pay.dart';

/// A payment code drawn from its text, black on white in both themes, with the white around it that a scanner needs.
class PayCode extends StatelessWidget {
  final String code;
  final double size;

  const PayCode(this.code, {super.key, required this.size});

  /// Too long for one code leaves nothing to draw.
  static bool draws(String code) =>
      QrValidator.validate(data: code, version: QrVersions.auto, errorCorrectionLevel: QrErrorCorrectLevel.L).isValid;

  @override
  Widget build(BuildContext context) => QrImageView(
    data: code,
    size: size,
    padding: EdgeInsets.all(size / 16),
    backgroundColor: Colors.white,
    eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: Colors.black),
    dataModuleStyle: const QrDataModuleStyle(dataModuleShape: QrDataModuleShape.square, color: Colors.black),
  );
}

/// "How to pay" on a paper that is drawn on the screen: the lines with the code [beside] them, or under them where there is no room.
class PayBlock extends StatelessWidget {
  final PayDetails pay;
  final SharedTexts texts;
  final double size;
  final bool beside;
  final TextStyle? title;
  final TextStyle? body;

  const PayBlock(this.pay, {super.key, required this.texts, required this.size, this.beside = true, this.title, this.body});

  @override
  Widget build(BuildContext context) {
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(texts.howToPay, style: title),
        if (pay.lines.isNotEmpty) ...[const SizedBox(height: 4), Text(pay.details, style: body)],
      ],
    );
    if (pay.code.isEmpty) return words;
    final code = PayCode(pay.code, size: size);
    return beside
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: words),
              const SizedBox(width: 12),
              code,
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [words, const SizedBox(height: 8), Center(child: code)],
          );
  }
}

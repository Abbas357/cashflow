import 'gen/shop_texts.dart';
import 'gen/shop_texts_en.dart';
import 'text_group.dart';

export 'gen/shop_texts.dart' show ShopTexts;

final shopTexts = TextGroup<ShopTexts>(ShopTextsEn());

/// The texts of Shop, in the language of the app.
ShopTexts get shopWords => shopTexts.now;

import 'gen/grocery_texts.dart';
import 'gen/grocery_texts_en.dart';
import 'text_group.dart';

final groceryTexts = TextGroup<GroceryTexts>(GroceryTextsEn());

/// The texts of Grocery and Ration, in the language of the app.
GroceryTexts get groceryWords => groceryTexts.now;

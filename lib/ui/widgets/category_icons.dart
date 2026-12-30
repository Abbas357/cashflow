import 'package:flutter/material.dart';

/// The pictures a category can have, by the word that is saved. A word never changes its meaning.
const categoryIcons = {
  'tag': Icons.sell_outlined,
  'food': Icons.restaurant_outlined,
  'groceries': Icons.shopping_basket_outlined,
  'tea': Icons.local_cafe_outlined,
  'transport': Icons.directions_bus_outlined,
  'car': Icons.directions_car_outlined,
  'fuel': Icons.local_gas_station_outlined,
  'travel': Icons.flight_takeoff_rounded,
  'bills': Icons.receipt_long_outlined,
  'electricity': Icons.bolt_rounded,
  'water': Icons.water_drop_outlined,
  'internet': Icons.wifi_rounded,
  'phone': Icons.phone_outlined,
  'home': Icons.home_outlined,
  'repair': Icons.build_outlined,
  'health': Icons.medical_services_outlined,
  'school': Icons.school_outlined,
  'clothes': Icons.checkroom_outlined,
  'shopping': Icons.shopping_bag_outlined,
  'hair': Icons.content_cut_rounded,
  'family': Icons.family_restroom_outlined,
  'child': Icons.child_care_outlined,
  'charity': Icons.volunteer_activism_outlined,
  'gift': Icons.card_giftcard_outlined,
  'work': Icons.work_outline_rounded,
  'savings': Icons.savings_outlined,
  'farm': Icons.agriculture_outlined,
  'animals': Icons.pets_outlined,
  'sport': Icons.sports_cricket_outlined,
  'film': Icons.movie_outlined,
  'other': Icons.category_outlined,
};

IconData categoryIcon(String word) => categoryIcons[word] ?? Icons.sell_outlined;

import 'package:flutter/material.dart';

enum PlaceCategory {
  parks,
  cinema,
  restaurants,
  cafes,
  museums,
  entertainment,
}

extension PlaceCategoryX on PlaceCategory {
  String get label {
    switch (this) {
      case PlaceCategory.parks:
        return 'Парки';
      case PlaceCategory.cinema:
        return 'Кино';
      case PlaceCategory.restaurants:
        return 'Рестораны';
      case PlaceCategory.cafes:
        return 'Кафе';
      case PlaceCategory.museums:
        return 'Музеи';
      case PlaceCategory.entertainment:
        return 'Развлечения';
    }
  }

  IconData get icon {
    switch (this) {
      case PlaceCategory.parks:
        return Icons.park_rounded;
      case PlaceCategory.cinema:
        return Icons.local_movies_rounded;
      case PlaceCategory.restaurants:
        return Icons.restaurant_rounded;
      case PlaceCategory.cafes:
        return Icons.coffee_rounded;
      case PlaceCategory.museums:
        return Icons.museum_rounded;
      case PlaceCategory.entertainment:
        return Icons.celebration_rounded;
    }
  }

  String get slug {
    switch (this) {
      case PlaceCategory.parks:
        return 'parks';
      case PlaceCategory.cinema:
        return 'cinema';
      case PlaceCategory.restaurants:
        return 'restaurants';
      case PlaceCategory.cafes:
        return 'cafes';
      case PlaceCategory.museums:
        return 'museums';
      case PlaceCategory.entertainment:
        return 'entertainment';
    }
  }
}

PlaceCategory? placeCategoryFromSlug(String? value) {
  for (final category in PlaceCategory.values) {
    if (category.slug == value) {
      return category;
    }
  }
  return null;
}

enum PriceLevel {
  free,
  cheap,
  medium,
  expensive,
}

extension PriceLevelX on PriceLevel {
  String get label {
    switch (this) {
      case PriceLevel.free:
        return 'Бесплатно';
      case PriceLevel.cheap:
        return 'Недорого';
      case PriceLevel.medium:
        return 'Средне';
      case PriceLevel.expensive:
        return 'Дорого';
    }
  }
}

PriceLevel? priceLevelFromName(String? value) {
  for (final level in PriceLevel.values) {
    if (level.name == value) {
      return level;
    }
  }
  return null;
}

enum VisitFormat {
  walk,
  food,
  cinema,
  active,
}

extension VisitFormatX on VisitFormat {
  String get label {
    switch (this) {
      case VisitFormat.walk:
        return 'Прогулка';
      case VisitFormat.food:
        return 'Еда';
      case VisitFormat.cinema:
        return 'Кино';
      case VisitFormat.active:
        return 'Активный отдых';
    }
  }
}

VisitFormat? visitFormatFromName(String? value) {
  for (final format in VisitFormat.values) {
    if (format.name == value) {
      return format;
    }
  }
  return null;
}

class Place {
  const Place({
    required this.id,
    required this.name,
    required this.category,
    required this.district,
    required this.address,
    required this.rating,
    required this.priceLevel,
    required this.priceLabel,
    required this.description,
    required this.isOpen,
    required this.format,
    required this.isNearby,
  });

  final String id;
  final String name;
  final PlaceCategory category;
  final String district;
  final String address;
  final double rating;
  final PriceLevel priceLevel;
  final String priceLabel;
  final String description;
  final bool isOpen;
  final VisitFormat format;
  final bool isNearby;
}

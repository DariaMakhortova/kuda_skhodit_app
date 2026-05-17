import 'place.dart';

const Object _unset = Object();

class PlaceFilter {
  const PlaceFilter({
    this.category,
    this.priceLevel,
    this.minimumRating = 0,
    this.district,
    this.openNowOnly = false,
    this.format,
    this.nearbyOnly = false,
    this.highRatingOnly = false,
  });

  final PlaceCategory? category;
  final PriceLevel? priceLevel;
  final double minimumRating;
  final String? district;
  final bool openNowOnly;
  final VisitFormat? format;
  final bool nearbyOnly;
  final bool highRatingOnly;

  bool get hasActiveFilters {
    return category != null ||
        priceLevel != null ||
        minimumRating > 0 ||
        (district?.isNotEmpty ?? false) ||
        openNowOnly ||
        format != null ||
        nearbyOnly ||
        highRatingOnly;
  }

  PlaceFilter copyWith({
    Object? category = _unset,
    Object? priceLevel = _unset,
    double? minimumRating,
    Object? district = _unset,
    bool? openNowOnly,
    Object? format = _unset,
    bool? nearbyOnly,
    bool? highRatingOnly,
  }) {
    return PlaceFilter(
      category:
          category == _unset ? this.category : category as PlaceCategory?,
      priceLevel:
          priceLevel == _unset ? this.priceLevel : priceLevel as PriceLevel?,
      minimumRating: minimumRating ?? this.minimumRating,
      district: district == _unset ? this.district : district as String?,
      openNowOnly: openNowOnly ?? this.openNowOnly,
      format: format == _unset ? this.format : format as VisitFormat?,
      nearbyOnly: nearbyOnly ?? this.nearbyOnly,
      highRatingOnly: highRatingOnly ?? this.highRatingOnly,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'category': category?.slug,
      'priceLevel': priceLevel?.name,
      'minimumRating': minimumRating,
      'district': district,
      'openNowOnly': openNowOnly,
      'format': format?.name,
      'nearbyOnly': nearbyOnly,
      'highRatingOnly': highRatingOnly,
    };
  }

  factory PlaceFilter.fromMap(Map<String, dynamic> map) {
    return PlaceFilter(
      category: placeCategoryFromSlug(map['category'] as String?),
      priceLevel: priceLevelFromName(map['priceLevel'] as String?),
      minimumRating: (map['minimumRating'] as num?)?.toDouble() ?? 0,
      district: _normalizeNullableString(map['district'] as String?),
      openNowOnly: map['openNowOnly'] as bool? ?? false,
      format: visitFormatFromName(map['format'] as String?),
      nearbyOnly: map['nearbyOnly'] as bool? ?? false,
      highRatingOnly: map['highRatingOnly'] as bool? ?? false,
    );
  }
}

String? _normalizeNullableString(String? value) {
  final normalized = value?.trim();
  if (normalized == null || normalized.isEmpty) {
    return null;
  }
  return normalized;
}

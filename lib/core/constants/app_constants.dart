/// News categories shown as tabs in the app.
enum NewsCategory {
  world,
  politics,
  business,
  technology,
  finance,
  trading,
  health,
  science,
  sports,
}

extension NewsCategoryExt on NewsCategory {
  String get label {
    switch (this) {
      case NewsCategory.world:
        return 'World';
      case NewsCategory.politics:
        return 'Politics';
      case NewsCategory.business:
        return 'Business';
      case NewsCategory.technology:
        return 'Technology';
      case NewsCategory.finance:
        return 'Finance';
      case NewsCategory.trading:
        return 'Trading';
      case NewsCategory.health:
        return 'Health';
      case NewsCategory.science:
        return 'Science';
      case NewsCategory.sports:
        return 'Sports';
    }
  }

  /// Mapped to GNews API topic param.
  /// Topics: world, nation, business, technology, sports, science, health.
  String get gNewsCategory {
    switch (this) {
      case NewsCategory.world:
        return 'world';
      case NewsCategory.politics:
        return 'nation';
      case NewsCategory.business:
      case NewsCategory.finance:
      case NewsCategory.trading:
        return 'business';
      case NewsCategory.technology:
        return 'technology';
      case NewsCategory.health:
        return 'health';
      case NewsCategory.science:
        return 'science';
      case NewsCategory.sports:
        return 'sports';
    }
  }

  /// Mapped to The Guardian section.
  String get guardianSection {
    switch (this) {
      case NewsCategory.world:
        return 'world';
      case NewsCategory.politics:
        return 'politics';
      case NewsCategory.business:
        return 'business';
      case NewsCategory.technology:
        return 'technology';
      case NewsCategory.finance:
        return 'money';
      case NewsCategory.trading:
        return 'business/stock-markets';
      case NewsCategory.health:
        return 'healthcare-network';
      case NewsCategory.science:
        return 'science';
      case NewsCategory.sports:
        return 'sport';
    }
  }
}

/// Geographic subcategory filter.
enum NewsSubcategory {
  all,
  singapore,
  india,
  us,
  uk,
  tamilnadu,
}

extension NewsSubcategoryExt on NewsSubcategory {
  String get label {
    switch (this) {
      case NewsSubcategory.all:
        return 'All';
      case NewsSubcategory.singapore:
        return 'Singapore';
      case NewsSubcategory.india:
        return 'India';
      case NewsSubcategory.us:
        return 'US';
      case NewsSubcategory.uk:
        return 'UK';
      case NewsSubcategory.tamilnadu:
        return 'Tamilnadu';
    }
  }

  /// Country code for GNews API (null = no filter).
  /// GNews uses ISO 3166-1 alpha-2 codes.
  String? get gNewsCountry {
    switch (this) {
      case NewsSubcategory.all:
        return null;
      case NewsSubcategory.singapore:
        return 'sg';
      case NewsSubcategory.india:
      case NewsSubcategory.tamilnadu:
        return 'in';
      case NewsSubcategory.us:
        return 'us';
      case NewsSubcategory.uk:
        return 'gb';
    }
  }

  /// Extra query for Tamilnadu to narrow results.
  String? get extraQuery {
    if (this == NewsSubcategory.tamilnadu) return 'Tamil Nadu OR Chennai OR Tamil';
    return null;
  }
}

class AppConstants {
  static const String gNewsBaseUrl = 'https://gnews.io/api/v4';
  static const String guardianBaseUrl = 'https://content.guardianapis.com';
  static const Duration autoRefreshInterval = Duration(hours: 1);
  static const int newsPageSize = 20;
}

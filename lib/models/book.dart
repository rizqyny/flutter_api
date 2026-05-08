class Book {
  final String id;
  final String title;
  final String author;
  final String isbn;
  final String publisher;
  final int? publishYear;
  final String category;
  final String? description;
  final String? coverImage;
  final int? pages;
  final int? totalCopies;
  final int? availableCopies;
  final String location;
  final double? rating;
  final int? totalReviews;
  final bool isActive;
  final DateTime createdAt;

  Book({
    required this.id,
    required this.title,
    required this.author,
    required this.isbn,
    required this.publisher,
    this.publishYear,
    required this.category,
    this.description,
    this.coverImage,
    this.pages,
    this.totalCopies,
    this.availableCopies,
    required this.location,
    this.rating,
    this.totalReviews,
    required this.isActive,
    required this.createdAt,
  });

  factory Book.fromJson(Map<String, dynamic> json) {
    // Helper function untuk konversi safe ke int
    int? toInt(dynamic value) {
      if (value == null) return null;
      if (value is int) return value;
      if (value is String) return int.tryParse(value);
      return null;
    }

    double? toDouble(dynamic value) {
      if (value == null) return null;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) return double.tryParse(value);
      return null;
    }

    return Book(
      id: json['_id'] ?? '',
      title: json['title'] ?? '',
      author: json['author'] ?? '',
      isbn: json['isbn'] ?? '',
      publisher: json['publisher'] ?? '',
      publishYear: toInt(json['publishYear']),
      category: json['category'] ?? '',
      description: json['description'],
      coverImage: json['coverImage'],
      pages: toInt(json['pages']),
      totalCopies: toInt(json['totalCopies']),
      availableCopies: toInt(json['availableCopies']),
      location: json['location'] ?? '',
      rating: toDouble(json['rating']),
      totalReviews: toInt(json['totalReviews']),
      isActive: json['isActive'] ?? true,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'author': author,
      'isbn': isbn,
      'publisher': publisher,
      if (publishYear != null) 'publishYear': publishYear,
      'category': category,
      if (description != null) 'description': description,
      if (coverImage != null) 'coverImage': coverImage,
      if (pages != null) 'pages': pages,
      if (totalCopies != null) 'totalCopies': totalCopies,
      'location': location,
    };
  }
}

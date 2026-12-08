import 'dart:convert';
import 'dart:typed_data';

/// A piece of jewelry sold by the boutique.
class Product {
  final String id;
  final String name;
  final String category; // Rings, Bracelets, Necklaces, Earrings
  final double price; // in TND
  final String description;

  /// Asset path (built-in items) or local file path (admin-added items).
  final String imagePath;

  /// In-memory photo bytes used on web or right after picking from camera/gallery.
  final Uint8List? imageBytes;
  final int karat; // Gold purity (e.g. 14, 18, 21, 24)
  final double weightGrams;

  /// True for products created through the Admin screen (editable & removable).
  final bool isCustom;

  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.description,
    required this.imagePath,
    this.imageBytes,
    this.karat = 18,
    this.weightGrams = 0,
    this.isCustom = false,
  });

  /// Returns a modified copy of this product (useful when editing in Admin).
  Product copyWith({
    String? id,
    String? name,
    String? category,
    double? price,
    String? description,
    String? imagePath,
    Uint8List? imageBytes,
    int? karat,
    double? weightGrams,
    bool? isCustom,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      price: price ?? this.price,
      description: description ?? this.description,
      imagePath: imagePath ?? this.imagePath,
      imageBytes: imageBytes ?? this.imageBytes,
      karat: karat ?? this.karat,
      weightGrams: weightGrams ?? this.weightGrams,
      isCustom: isCustom ?? this.isCustom,
    );
  }

  /// Serializes this product into JSON for SharedPreferences persistence.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'price': price,
      'description': description,
      'imagePath': imagePath,
      // Store base64 bytes only when no local file path is available (e.g. web).
      if (imagePath.isEmpty && imageBytes != null)
        'imageBase64': base64Encode(imageBytes!),
      'karat': karat,
      'weightGrams': weightGrams,
      'isCustom': isCustom,
    };
  }

  /// Reconstructs a [Product] from stored JSON data.
  factory Product.fromJson(Map<String, dynamic> json) {
    final base64Str = json['imageBase64'] as String?;
    return Product(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      price: (json['price'] as num).toDouble(),
      description: json['description'] as String,
      imagePath: (json['imagePath'] as String?) ?? '',
      imageBytes:
          base64Str != null && base64Str.isNotEmpty ? base64Decode(base64Str) : null,
      karat: (json['karat'] as num?)?.toInt() ?? 18,
      weightGrams: (json['weightGrams'] as num?)?.toDouble() ?? 0,
      isCustom: (json['isCustom'] as bool?) ?? true,
    );
  }
}

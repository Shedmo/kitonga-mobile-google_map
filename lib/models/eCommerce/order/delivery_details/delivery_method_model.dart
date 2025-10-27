
class ProductDetails {
  final String status;
  final ProductData data;

  ProductDetails({
    required this.status,
    required this.data,
  });

  factory ProductDetails.fromJson(Map<String, dynamic> json) {
    return ProductDetails(
      status: json['status'],
      data: ProductData.fromJson(json['data']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'data': data.toJson(),
    };
  }
}

class ProductData {
  final int id;
  final String name;
  final String? nameAr;
  final String? slug;
  final String? code;
  final int shopId;
  final int mediaId;
  final int brandId;
  final double price;
  final double buyPrice;
  final int quantity;
  final int minOrderQuantity;
  final double discountPrice;
  final String shortDescription;
  final String? shortDescriptionAr;
  final String description;
  final String? descriptionAr;
  final int isActive;
  final int isNew;
  final int isFeatured;
  final int isApprove;
  final String createdAt;
  final String updatedAt;
  final int unitId;
  final String? metaTitle;
  final String? metaDescription;
  final String? metaKeywords;
  final double weight;
  final String thumbnail;
  final Media media;

  ProductData({
    required this.id,
    required this.name,
    this.nameAr,
    this.slug,
    this.code,
    required this.shopId,
    required this.mediaId,
    required this.brandId,
    required this.price,
    required this.buyPrice,
    required this.quantity,
    required this.minOrderQuantity,
    required this.discountPrice,
    required this.shortDescription,
    this.shortDescriptionAr,
    required this.description,
    this.descriptionAr,
    required this.isActive,
    required this.isNew,
    required this.isFeatured,
    required this.isApprove,
    required this.createdAt,
    required this.updatedAt,
    required this.unitId,
    this.metaTitle,
    this.metaDescription,
    this.metaKeywords,
    required this.weight,
    required this.thumbnail,
    required this.media,
  });

  factory ProductData.fromJson(Map<String, dynamic> json) {
    return ProductData(
      id: json['id'],
      name: json['name'],
      nameAr: json['name_ar'],
      slug: json['slug'],
      code: json['code'],
      shopId: json['shop_id'],
      mediaId: json['media_id'],
      brandId: json['brand_id'],
      price: json['price'].toDouble(),
      buyPrice: json['buy_price'].toDouble(),
      quantity: json['quantity'],
      minOrderQuantity: json['min_order_quantity'],
      discountPrice: json['discount_price'].toDouble(),
      shortDescription: json['short_description'],
      shortDescriptionAr: json['short_description_ar'],
      description: json['description'],
      descriptionAr: json['description_ar'],
      isActive: json['is_active'],
      isNew: json['is_new'],
      isFeatured: json['is_featured'],
      isApprove: json['is_approve'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      unitId: json['unit_id'],
      metaTitle: json['meta_title'],
      metaDescription: json['meta_description'],
      metaKeywords: json['meta_keywords'],
      weight: json['weight'].toDouble(),
      thumbnail: json['thumbnail'],
      media: Media.fromJson(json['media']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'name_ar': nameAr,
      'slug': slug,
      'code': code,
      'shop_id': shopId,
      'media_id': mediaId,
      'brand_id': brandId,
      'price': price,
      'buy_price': buyPrice,
      'quantity': quantity,
      'min_order_quantity': minOrderQuantity,
      'discount_price': discountPrice,
      'short_description': shortDescription,
      'short_description_ar': shortDescriptionAr,
      'description': description,
      'description_ar': descriptionAr,
      'is_active': isActive,
      'is_new': isNew,
      'is_featured': isFeatured,
      'is_approve': isApprove,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'unit_id': unitId,
      'meta_title': metaTitle,
      'meta_description': metaDescription,
      'meta_keywords': metaKeywords,
      'weight': weight,
      'thumbnail': thumbnail,
      'media': media.toJson(),
    };
  }
}

class Media {
  final int id;
  final String type;
  final String name;
  final String? originalName;
  final String src;
  final String extention;
  final String createdAt;
  final String updatedAt;

  Media({
    required this.id,
    required this.type,
    required this.name,
    this.originalName,
    required this.src,
    required this.extention,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Media.fromJson(Map<String, dynamic> json) {
    return Media(
      id: json['id'],
      type: json['type'],
      name: json['name'],
      originalName: json['original_name'],
      src: json['src'],
      extention: json['extention'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'name': name,
      'original_name': originalName,
      'src': src,
      'extention': extention,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}


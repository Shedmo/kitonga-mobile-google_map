class ShopDetails {
  final int id;
  final String name;
  final int userId;
  final int logoId;
  final int bannerId;
  final double deliveryCharge;
  final double minOrderAmount;
  final String prefix;
  final String address;
  final String latitude;
  final String longitude;
  final String openingTime;
  final String closingTime;
  final String? offDay;
  final int estimatedDeliveryTime;
  final int status;
  final String description;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int region;
  final String? district;
  final String? licenceId;
  final MediaDetails? mediaLogo;
  final MediaDetails? mediaBanner;

  ShopDetails({
    required this.id,
    required this.name,
    required this.userId,
    required this.logoId,
    required this.bannerId,
    required this.deliveryCharge,
    required this.minOrderAmount,
    required this.prefix,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.openingTime,
    required this.closingTime,
    this.offDay,
    required this.estimatedDeliveryTime,
    required this.status,
    required this.description,
    required this.createdAt,
    required this.updatedAt,
    required this.region,
    this.district,
    this.licenceId,
    this.mediaLogo,
    this.mediaBanner,
  });

  factory ShopDetails.fromJson(Map<String, dynamic> json) {
    return ShopDetails(
      id: json['id'],
      name: json['name'],
      userId: json['user_id'],
      logoId: json['logo_id'],
      bannerId: json['banner_id'],
      deliveryCharge: (json['delivery_charge'] ?? 0).toDouble(),
      minOrderAmount: (json['min_order_amount'] ?? 0).toDouble(),
      prefix: json['prefix'],
      address: json['address'],
      latitude: json['latitude'],
      longitude: json['longitude'],
      openingTime: json['opening_time'],
      closingTime: json['closing_time'],
      offDay: json['off_day'],
      estimatedDeliveryTime: json['estimated_delivery_time'],
      status: json['status'],
      description: json['description'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      region: json['region'],
      district: json['district'],
      licenceId: json['licence_id'],
      mediaLogo: json['media_logo'] != null
          ? MediaDetails.fromJson(json['media_logo'])
          : null,
      mediaBanner: json['media_banner'] != null
          ? MediaDetails.fromJson(json['media_banner'])
          : null,
    );
  }
}

class MediaDetails {
  final int id;
  final String type;
  final String name;
  final String? originalName;
  final String src;
  final String extension;
  final DateTime createdAt;
  final DateTime updatedAt;

  MediaDetails({
    required this.id,
    required this.type,
    required this.name,
    this.originalName,
    required this.src,
    required this.extension,
    required this.createdAt,
    required this.updatedAt,
  });

  factory MediaDetails.fromJson(Map<String, dynamic> json) {
    return MediaDetails(
      id: json['id'],
      type: json['type'],
      name: json['name'],
      originalName: json['original_name'],
      src: json['src'],
      extension: json['extention'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }
}

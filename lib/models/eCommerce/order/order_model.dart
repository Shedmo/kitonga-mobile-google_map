class OrderModel {
  OrderModel({
    required this.id,
    required this.orderCode,
    required this.quantity,
    required this.amount,
    required this.orderStatus,
    required this.createdAt,
    this.gift,
    this.address,  
  });

  final int id;
  final String orderCode;
  final int quantity;
  final double amount;
  final String orderStatus;
  final String createdAt;
  final String? gift; 
  final Address? address;  

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'] as int? ?? 0,
      orderCode: json['order_code'] as String? ?? '',
      quantity: json['quantity'] as int? ?? 0,
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      orderStatus: json['order_status'] as String? ?? 'Unknown',
      createdAt: json['created_at'] as String? ?? '',
      gift: json['gift'] as String?,
      address: json['address'] != null ? Address.fromJson(json['address']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_code': orderCode,
      'quantity': quantity,
      'amount': amount,
      'order_status': orderStatus,
      'created_at': createdAt,
      'gift': gift,
      'address': address?.toJson(),
    };
  }
}

class Address {
  Address({
    required this.id,
    required this.name,
    required this.phone,
    required this.area,
    required this.flatNo,
    required this.addressType,
    required this.addressLine,
    this.addressLine2,
    required this.postCode,
    required this.isDefault,
    this.longitude,
    this.latitude,
  });

  final int id;
  final String name;
  final String phone;
  final String area;
  final String flatNo;
  final String addressType;
  final String addressLine;
  final String? addressLine2;
  final String postCode;
  final bool isDefault;
  final double? longitude;
  final double? latitude;

  factory Address.fromJson(Map<String, dynamic> json) {
    return Address(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      area: json['area'] as String? ?? '',
      flatNo: json['flat_no'] as String? ?? '',
      addressType: json['address_type'] as String? ?? '',
      addressLine: json['address_line'] as String? ?? '',
      addressLine2: json['address_line2'] as String?,
      postCode: json['post_code'] as String? ?? '',
      isDefault: json['is_default'] as bool? ?? false,
      longitude: (json['longitude'] != null) ? double.tryParse(json['longitude'].toString()) : null,
      latitude: (json['latitude'] != null) ? double.tryParse(json['latitude'].toString()) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'area': area,
      'flat_no': flatNo,
      'address_type': addressType,
      'address_line': addressLine,
      'address_line2': addressLine2,
      'post_code': postCode,
      'is_default': isDefault,
      'longitude': longitude,
      'latitude': latitude,
    };
  }
}

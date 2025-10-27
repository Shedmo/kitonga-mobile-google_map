import 'dart:convert';
class AddAddress {
  final int? addressId;
  final String name;
  final String phone;
  final String area;
  final String district; // ✅ Added
  final String flatNo;
  final String postCode;
  final String addressLine;
  final String addressLine2;
  final String addressType;
  final String? latitude;
  final String? longitude;
  final bool isDefault;

  AddAddress({
    this.addressId,
    required this.name,
    required this.phone,
    required this.area,
    required this.district, // ✅ Added
    required this.flatNo,
    required this.postCode,
    required this.addressLine,
    required this.addressLine2,
    required this.addressType,
    this.latitude,
    this.longitude,
    required this.isDefault,
  });

  Map<String, dynamic> toMap() {
    final map = {
      'id': addressId,
      'name': name,
      'phone': phone,
      'area': area,
      'district': district, // ✅ Added
      'flat_no': flatNo,
      'post_code': postCode,
      'address_line': addressLine,
      'address_line2': addressLine2,
      'address_type': addressType,
      'latitude': latitude,
      'longitude': longitude,
      'is_default': isDefault ? 1 : 0,
    };
    return map;
  }

  factory AddAddress.fromMap(Map<String, dynamic> map) {
    return AddAddress(
      addressId: map['id'] as int?,
      name: map['name'] ?? '',
      phone: map['phone'] ?? '',
      area: map['area'] ?? '',
      district: map['district'] ?? '', // ✅ Added
      flatNo: map['flat_no'] ?? '',
      postCode: map['post_code'] ?? '',
      addressLine: map['address_line'] ?? '',
      addressLine2: map['address_line2'] ?? '',
      addressType: map['address_type'] ?? '',
      latitude: map['latitude'] as String?,
      longitude: map['longitude'] as String?,
      isDefault: (map['is_default'] ?? 0) == 1,
    );
  }

  String toJson() => json.encode(toMap());

  factory AddAddress.fromJson(String source) =>
      AddAddress.fromMap(json.decode(source) as Map<String, dynamic>);
}


class DefaultAddressModel {
  final int? addressId;
  final String name;
  final String phone;
  final String area;
  final String district; // ✅ Added
  final String flatNo;
  final String postCode;
  final String addressLine;
  final String addressLine2;
  final String addressType;
  final String? latitude;
  final String? longitude;
  final bool isDefault;

  DefaultAddressModel({
    this.addressId,
    required this.name,
    required this.phone,
    required this.area,
    required this.district, // ✅ Added
    required this.flatNo,
    required this.postCode,
    required this.addressLine,
    required this.addressLine2,
    required this.addressType,
    this.latitude,
    this.longitude,
    required this.isDefault,
  });

  Map<String, dynamic> toMap() {
    final map = {
      'id': addressId,
      'name': name,
      'phone': phone,
      'area': area,
      'district': district, // ✅ Added
      'flat_no': flatNo,
      'post_code': postCode,
      'address_line': addressLine,
      'address_line2': addressLine2,
      'address_type': addressType,
      'latitude': latitude,
      'longitude': longitude,
      'is_default': isDefault,
    };
    return map;
  }

  factory DefaultAddressModel.fromMap(Map<String, dynamic> map) {
    return DefaultAddressModel(
      addressId: map['id'] as int?,
      name: map['name'] ?? '',
      phone: map['phone'] ?? '',
      area: map['area'] ?? '',
      district: map['district'] ?? '', // ✅ Added
      flatNo: map['flat_no'] ?? '',
      postCode: map['post_code'] ?? '',
      addressLine: map['address_line'] ?? '',
      addressLine2: map['address_line2'] ?? '',
      addressType: map['address_type'] ?? '',
      latitude: map['latitude'] as String?,
      longitude: map['longitude'] as String?,
      isDefault: map['is_default'] is bool
          ? map['is_default']
          : (map['is_default'] ?? 0) == 1,
    );
  }

  String toJson() => json.encode(toMap());

  factory DefaultAddressModel.fromJson(String source) =>
      DefaultAddressModel.fromMap(json.decode(source) as Map<String, dynamic>);
}


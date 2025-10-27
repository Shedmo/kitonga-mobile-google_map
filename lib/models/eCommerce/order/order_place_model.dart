// ignore_for_file: non_constant_identifier_names

import 'dart:convert';

class OrderPlaceModel {
  final int? addressId;
  final String? couponId;
  final String? note;
  final String paymentMethod;
  final String phoneNumber;
  final int? shipment_amount;
  final String shipment_method;
  final int? payable_amount;
  final List<Map<String, dynamic>> deliveryCharges;
  List<int> shopIds;
  final int isBuyNow;
  OrderPlaceModel( {
    required this.phoneNumber,
    required this.addressId,
    required this.couponId,
    required this.note,
    required this.paymentMethod,
    required this.shopIds,
    required this.isBuyNow,
    required this.shipment_amount,
    required this.shipment_method,
    required this.deliveryCharges,
    required this.payable_amount,
  });

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'address_id': addressId,
      'coupon_code': couponId,
      'note': note,
      'payment_method': paymentMethod,
      'shop_ids': shopIds,
      'is_buy_now': isBuyNow,
      'phone_number': phoneNumber,
      'shipment_amount': shipment_amount,
      'shipment_method': shipment_method,
      'list_of_deliveryCharge': deliveryCharges,
      'payable_amount':payable_amount,
    };
  }

  factory OrderPlaceModel.fromMap(Map<String, dynamic> map) {
    return OrderPlaceModel(
      shipment_method: map['shipment_method'] as String,
      payable_amount : map['payable_amount'],
      isBuyNow: map['is_buy_now'],
      addressId: map['address_id'] != null ? map['address_id'] as int : null,
      couponId:
          map['coupon_code'] != null ? map['coupon_code'] as String : null,
      note: map['note'] != null ? map['note'] as String : null,
      paymentMethod: map['payment_method'] as String,
      phoneNumber: map['phone_number'] as String,
      shopIds: List<int>.from(
        (map['shop_ids'] as List<int>),
      ),
      shipment_amount: map['shipment_amount'],
      deliveryCharges: map['list_of_deliveryCharge'],
    );
  }

  String toJson() => json.encode(toMap());

  factory OrderPlaceModel.fromJson(String source) =>
      OrderPlaceModel.fromMap(json.decode(source) as Map<String, dynamic>);
}

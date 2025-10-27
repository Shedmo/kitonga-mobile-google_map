import 'package:ready_ecommerce/models/eCommerce/address/add_address.dart';
import 'package:intl/intl.dart';

String formatPrice(num price) {
  final formatter = NumberFormat('#,##0', 'en_US');
  return formatter.format(price);
}

class OrderDetails {
  OrderDetails({
    required this.message,
    required this.data,
  });
  late final String message;
  late final Data data;

  OrderDetails.fromJson(Map<String, dynamic> json)
      : message = json['message'] ?? '',
        data = Data.fromJson(json['data'] ?? {});

  Map<String, dynamic> toJson() => {
        'message': message,
        'data': data.toJson(),
      };
}

class Data {
  Data({required this.order});
  late final Order order;

  Data.fromJson(Map<String, dynamic> json)
      : order = Order.fromJson(json['order'] ?? {});

  Map<String, dynamic> toJson() => {'order': order.toJson()};
}

class Order {
  Order({
    required this.id,
    required this.orderCode,
    required this.orderStatus,
    required this.createdAt,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.totalAmount,
    required this.discount,
    required this.phoneNumber,
    required this.couponDiscount,
    required this.payableAmount,
    required this.quantity,
    required this.deliveryCharge,
    required this.shop,
    required this.products,
    this.invoiceUrl,
    this.address,
  });

  late final int id;
  late final String orderCode;
  late final String orderStatus;
  late final String createdAt;
  late final String paymentMethod;
  late final String paymentStatus;
  late final double totalAmount;
  late final double discount;
  late final double couponDiscount;
  late final double payableAmount;
  late final int quantity;
  late final String phoneNumber;
  late final double deliveryCharge;
  late final Shop shop;
  late final List<Products> products;
  late final String? invoiceUrl;
  late final AddAddress? address;

  Order.fromJson(Map<String, dynamic> json)
      : id = json['id'] ?? 0,
        orderCode = json['order_code'] ?? '',
        orderStatus = json['order_status'] ?? '',
        createdAt = json['created_at'] ?? '',
        paymentMethod = json['payment_method'] ?? '',
        paymentStatus = json['payment_status'] ?? '',
        phoneNumber = json['phone_number'] ?? '',
        totalAmount = (json['total_amount'] as num?)?.toDouble() ?? 0.0,
        discount = (json['discount'] as num?)?.toDouble() ?? 0.0,
        couponDiscount = (json['coupon_discount'] as num?)?.toDouble() ?? 0.0,
        payableAmount = (json['payable_amount'] as num?)?.toDouble() ?? 0.0,
        deliveryCharge = (json['delivery_charge'] as num?)?.toDouble() ?? 0.0,
        quantity = json['quantity'] ?? 0,
        shop = Shop.fromJson(json['shop'] ?? {}),
        products = (json['products'] as List?)?.map((e) => Products.fromJson(e)).toList() ?? [],
        invoiceUrl = json['invoice_url'],
        address = json['address'] != null ? AddAddress.fromMap(json['address']) : null;

  Map<String, dynamic> toJson() => {
        'id': id,
        'order_code': orderCode,
        'order_status': orderStatus,
        'created_at': createdAt,
        'payment_method': paymentMethod,
        'payment_status': paymentStatus,
        'phone_number': phoneNumber,
        'total_amount': totalAmount,
        'discount': discount,
        'coupon_discount': couponDiscount,
        'payable_amount': payableAmount,
        'quantity': quantity,
        'delivery_charge': deliveryCharge,
        'shop': shop.toJson(),
        'products': products.map((e) => e.toJson()).toList(),
        'invoice_url': invoiceUrl,
        'address': address?.toJson(),
      };
}

class Shop {
  Shop({
    required this.id,
    required this.name,
    required this.logo,
    required this.banner,
    required this.totalProducts,
    required this.totalCategories,
    required this.rating,
    required this.shopStatus,
    required this.totalReviews,
  });

  late final int id;
  late final String name;
  late final String logo;
  late final String banner;
  late final int totalProducts;
  late final int totalCategories;
  late final double rating;
  late final String shopStatus;
  late final String totalReviews;

  Shop.fromJson(Map<String, dynamic> json)
      : id = json['id'] ?? 0,
        name = json['name'] ?? '',
        logo = json['logo'] ?? '',
        banner = json['banner'] ?? '',
        totalProducts = json['total_products'] ?? 0,
        totalCategories = json['total_categories'] ?? 0,
        rating = (json['rating'] as num?)?.toDouble() ?? 0.0,
        shopStatus = json['shop_status'] ?? '',
        totalReviews = json['total_reviews'] ?? '';

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'logo': logo,
        'banner': banner,
        'total_products': totalProducts,
        'total_categories': totalCategories,
        'rating': rating,
        'shop_status': shopStatus,
        'total_reviews': totalReviews,
      };
}

class Products {
  Products({
    required this.id,
    required this.name,
    required this.brand,
    required this.thumbnail,
    required this.price,
    required this.orderQty,
    required this.color,
    required this.size,
    required this.discountPrice,
    required this.rating,
  });

  late final int id;
  late final String name;
  late final String? brand;
  late final String thumbnail;
  late final double price;
  late final int orderQty;
  late final String? color;
  late final String? size;
  late final double discountPrice;
  late final double? rating;

  Products.fromJson(Map<String, dynamic> json)
      : id = json['id'] ?? 0,
        name = json['name'] ?? '',
        brand = json['brand'] as String?,
        thumbnail = json['thumbnail'] ?? '',
        price = (json['price'] as num?)?.toDouble() ?? 0.0,
        discountPrice = (json['discount_price'] as num?)?.toDouble() ?? 0.0,
        rating = (json['rating'] as num?)?.toDouble(),
        orderQty = json['order_qty'] ?? 0,
        color = json['color'] as String?,
        size = json['size'] as String?;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'brand': brand,
        'thumbnail': thumbnail,
        'price': price,
        'order_qty': orderQty,
        'color': color,
        'size': size,
        'discount_price': discountPrice,
        'rating': rating,
      };
}

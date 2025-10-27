import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:ready_ecommerce/config/app_constants.dart';
import 'package:ready_ecommerce/controllers/eCommerce/delivery_method/regional_details.dart';
import 'package:ready_ecommerce/controllers/eCommerce/delivery_method/shop_details.dart';
import 'package:ready_ecommerce/models/eCommerce/order/delivery_details/shopDetails_model.dart';
import '../../../models/eCommerce/order/delivery_details/delivery_method_model.dart';

class ProductProvider with ChangeNotifier {
  bool _isLoading = false;
  ProductDetails? _product;
  ShopDetails? _shopDetails;

  bool get isLoading => _isLoading;
  ProductDetails? get product => _product;

  Future<void> fetchProductDetails(int productId, RegionController regionalProvider, ShopProvider shopProvider) async {
    _isLoading = true;
    notifyListeners();

    final url = '${AppConstants.productsDetails}/$productId';
    print('Fetching product details from URL: $url');

    try {
      final response = await http.get(Uri.parse(url));

      print('Response Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);

        // Parse ProductDetails from the response
        _product = ProductDetails.fromJson(responseData);
        print('Parsed Product: $_product');

        // Fetch shop details using shop_id from the product
        int shopId = _product!.data.shopId;
        await shopProvider.fetchShopDetails(shopId);

        _shopDetails = shopProvider.shop; 
        int region = _shopDetails!.region; 
         double weight = _product!.data.weight;
        await regionalProvider.fetchRegionDetails(region); 
          print('Parsed Region iii: $region');
           print('Parsed Region weight: $weight');
      } else {
        _product = null;
        print('Failed to fetch product details. Status Code: ${response.statusCode}');
      }
    } catch (e) {
      _product = null;
      print('Error fetching product details: $e');
    }

    _isLoading = false;
    notifyListeners();
  }
}

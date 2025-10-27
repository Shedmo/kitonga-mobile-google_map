// add_update_address_controller.dart
import 'package:get/get.dart';

class AddUpdateAddressController extends GetxController {
  var latitude = 0.0.obs;
  var longitude = 0.0.obs;

  void setLocation(double lat, double lng) {
    latitude.value = lat;
    longitude.value = lng;
  }
}

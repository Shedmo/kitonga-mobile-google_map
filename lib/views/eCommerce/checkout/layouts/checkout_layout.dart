// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import 'package:ready_ecommerce/components/ecommerce/confirmation_dialog.dart';
import 'package:ready_ecommerce/components/ecommerce/custom_button.dart';
import 'package:ready_ecommerce/config/app_color.dart';
import 'package:ready_ecommerce/config/app_text_style.dart';
import 'package:ready_ecommerce/config/theme.dart';
import 'package:ready_ecommerce/controllers/common/master_controller.dart';
import 'package:ready_ecommerce/controllers/eCommerce/cart/cart_controller.dart';
import 'package:ready_ecommerce/controllers/eCommerce/delivery_method/delivery_details.dart'
    as deliverymodel;
import 'package:ready_ecommerce/controllers/eCommerce/delivery_method/product_details.dart';
import 'package:ready_ecommerce/controllers/eCommerce/delivery_method/regional_details.dart';
import 'package:ready_ecommerce/controllers/eCommerce/delivery_method/shop_details.dart';
import 'package:ready_ecommerce/controllers/eCommerce/order/order_controller.dart';
import 'package:ready_ecommerce/controllers/misc/misc_controller.dart';
import 'package:ready_ecommerce/gen/assets.gen.dart';
import 'package:ready_ecommerce/generated/l10n.dart';
import 'package:ready_ecommerce/models/eCommerce/cart/cart_product.dart';
import 'package:ready_ecommerce/models/eCommerce/order/order_place_model.dart';
import 'package:ready_ecommerce/routes.dart';
import 'package:ready_ecommerce/services/common/hive_service_provider.dart';
import 'package:ready_ecommerce/utils/context_less_navigation.dart';
import 'package:ready_ecommerce/utils/global_function.dart';
import 'package:ready_ecommerce/views/eCommerce/checkout/components/add_address_button.dart';
import 'package:ready_ecommerce/views/eCommerce/checkout/components/address_card.dart';
import 'package:ready_ecommerce/views/eCommerce/checkout/components/address_modal_bottom_sheet.dart';
import 'package:ready_ecommerce/views/eCommerce/checkout/components/order_placed_dialog.dart';
import 'package:ready_ecommerce/views/eCommerce/checkout/components/pay_card.dart';
import 'package:ready_ecommerce/views/eCommerce/checkout/layouts/web_payment_page.dart';

class EcommerceCheckoutLayout extends ConsumerStatefulWidget {
  final bool? isBuyNow;
 
  final double payableAmount;
  final String? couponCode;
  final List<CartItem> cart;

  const EcommerceCheckoutLayout({
    super.key,
    required this.payableAmount,
    required this.couponCode,
    this.isBuyNow = false,
    required this.cart,
  });

  @override
  ConsumerState<EcommerceCheckoutLayout> createState() =>
      _EcommerceCheckoutLayoutState();
}

class _EcommerceCheckoutLayoutState
    extends ConsumerState<EcommerceCheckoutLayout> {
  final TextEditingController additionalTextEditingController =
      TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final deliveryTypeProvider = StateProvider<String>((ref) => "");
  final ProductProvider productProvider = ProductProvider();
  final RegionController regionalController = RegionController();
  final ShopProvider shopProvider = ShopProvider();
  final deliverymodel.DeliveryProvider deliveryProvider =
      deliverymodel.DeliveryProvider();
  final deliveryProvider1 =
      ChangeNotifierProvider<deliverymodel.DeliveryProvider>(
          (ref) => deliverymodel.DeliveryProvider());
  deliverymodel.Delivery? _deliveryResponse;
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _phoneInputKey = GlobalKey();
  List<Map<String, dynamic>> listOfDeliveryCharges = [];

  void _scrollToTop() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollController.animateTo(
        0, // Scroll to the top
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  PaymentType selectedPaymentType = PaymentType.none;
  String _selectedPaymentMethod = '';
 
String? _calculateLatestArrivalDate() {
  if (listOfDeliveryCharges.isEmpty) return null;

  DateTime? latestDate;
  String? latestNumOfDays;
  for (var deliveryCharge in listOfDeliveryCharges) {
    final arrivalDateStr = deliveryCharge['arrival_date'];
    if (arrivalDateStr != null && arrivalDateStr.isNotEmpty) {
      final arrivalDate = DateTime.tryParse(arrivalDateStr);
      if (arrivalDate != null && (latestDate == null || arrivalDate.isAfter(latestDate))) {
        latestDate = arrivalDate;
        latestNumOfDays = deliveryCharge['num_of_days']; // Get the number of days for the latest arrival date
      }
    }
  }

  return latestDate?.toIso8601String().split('T').first; // Format as YYYY-MM-DD
}
  String _networkName = '';
   bool _isLoading = false;
  final Map<String, String> _networkProviders = {
    '065': 'Yas',
    '071': 'Yas',
    '067': 'Yas',
    '075': 'Vodacom',
    '074': 'Vodacom',
    '076': 'Vodacom',
    '078': 'Airtel',
    '068': 'Airtel',
    '077': 'Halotel',
    '062': 'Halotel',
    '073': 'TTCL',
  };

  
String? _calculateLatestNumOfDays() {
  if (listOfDeliveryCharges.isEmpty) return null;

  DateTime? latestDate;
  String? latestNumOfDays;
  for (var deliveryCharge in listOfDeliveryCharges) {
    final arrivalDateStr = deliveryCharge['arrival_date'];
    if (arrivalDateStr != null && arrivalDateStr.isNotEmpty) {
      final arrivalDate = DateTime.tryParse(arrivalDateStr);
      if (arrivalDate != null && (latestDate == null || arrivalDate.isAfter(latestDate))) {
        latestDate = arrivalDate;
        latestNumOfDays = deliveryCharge['num_of_days']; // Get the number of days for the latest arrival date
      }
    }
  }

  return latestNumOfDays; // Return the number of days
}
  Future<deliverymodel.Delivery?>? response;

  String? _validatePhoneNumber(String phoneNumber) {
    if (phoneNumber.isEmpty) {
      return 'Phone number is required';
    }

    // Check if the phone number is 10 digits long
    if (phoneNumber.length != 10) {
      return 'Phone number must be 10 digits';
    }

    // Check if the phone number starts with a valid Tanzanian prefix
    final validPrefixes = [
      '065',
      '071',
      '067',
      '075',
      '074',
      '076',
      '078',
      '068',
      '077',
      '062',
      '073',
    ];
    final prefix = phoneNumber.substring(0, 3);
    if (!validPrefixes.contains(prefix)) {
      return 'Invalid phone number prefix';
    }

    return null; // No error
  }

  void _updateNetworkName(String phoneNumber) {
    if (phoneNumber.length >= 3) {
      String prefix = phoneNumber.substring(0, 3);
      String network = _networkProviders[prefix] ?? 'Unknown Network';
      setState(() {
        _networkName = network;
      });
    } else {
      setState(() {
        _networkName = '';
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      init();
    });
    super.initState();
     _scrollToTop();
  }

  void init() {
    ref.watch(hiveServiceProvider).getDefaultAddress().then((address) {
      ref.read(selectedDeliveryAddress.notifier).state = address;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colors(context).accentColor,
      appBar: AppBar(
        surfaceTintColor: Theme.of(context).scaffoldBackgroundColor,
        title: Text(S.of(context).checkout),
        centerTitle: true,
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
      body: Container(
        margin: EdgeInsets.only(top: 10.h),
        color: GlobalFunction.getContainerColor(),
        width: double.infinity,
        padding: EdgeInsets.symmetric(
          horizontal: 20.w,
          vertical: 20.h,
        ),
        child: SingleChildScrollView(
          controller: _scrollController,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildAddressWidget(),
              Gap(20.h),
              _buildAdditionalInfoTextField(),
              Gap(20.h),
              _builddeliveryCostWidget(),
              _buildGradientDivider(),
              _buildSummaryWidget(context: context),
              Gap(20.h),
              _buildToBePaidWidget(),
              if (selectedPaymentType == PaymentType.online) ...[
                _buildPaymentMethodsWidget()
              ]
            ],
          ),
        ),
      ),
    );
  }

  double _calculateTotalWeight() {
    double totalWeight = 0.0;

    for (var cartItem in widget.cart) {
      for (var product in cartItem.cartProduct) {
        totalWeight +=
            product.weight * product.quantity; // Multiply weight by quantity
      }
    }

    return totalWeight;
  }

Widget _buildSummaryWidget({required BuildContext context}) {
  double totalWeight = _calculateTotalWeight();
  final latestArrivalDate = _calculateLatestArrivalDate(); // Get the latest arrival date
  final latestNumOfDays = _calculateLatestNumOfDays();

  return Container(
    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
    decoration: ShapeDecoration(
      color: GlobalFunction.getContainerColor(),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10.r),
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          S.of(context).orderSummary,
          style: AppTextStyle(context).bodyText.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        Gap(8.h),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
          decoration: ShapeDecoration(
            color: colors(context).accentColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10.r),
            ),
          ),
          child: Column(
            children: [
              _buildSummaryRow(
                context: context,
                title: 'Total Weight',
                value: totalWeight,
              ),
              Gap(1.h),
              _buildSummaryRow(
                context: context,
                title: S.of(context).subTotal,
                value: ref.watch(cartSummeryController)['totalAmount'],
              ),
              Gap(1.h),
              _buildSummaryRow(
                context: context,
                title: S.of(context).deliveryCharge,
                value: _deliveryResponse?.totalPrice ?? 0.0,
              ),
              Gap(5.h),
              // Display Latest Arrival Date
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Arrival Date",
                    style: AppTextStyle(context).bodyText.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                  Text(
                    latestArrivalDate ?? "N/A", // Display the latest arrival date
                    style: AppTextStyle(context).bodyText.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                ],
              ),
              Gap(5.h),
              // Display Number of Days
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Number of Days",
                    style: AppTextStyle(context).bodyText.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                  Text(
                    latestNumOfDays ?? "N/A", // Display the number of days
                    style: AppTextStyle(context).bodyText.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                ],
              ),
              Gap(5.h),
              _buildGradientDivider(),
              Gap(5.h),
              _buildSummaryRow(
                context: context,
                title: S.of(context).payableAmount,
                value: (ref.watch(cartSummeryController)['payableAmount'] ?? 0.0) +
                    (_deliveryResponse?.totalPrice ?? 0.0),
                isPayable: true,
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
  
  Widget _buildSummaryRow({
    required String title,
    required double value,
    required BuildContext context,
    bool isDiscount = false,
    bool isPayable = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: AppTextStyle(context).bodyText.copyWith(
                fontWeight: isPayable ? FontWeight.bold : FontWeight.w500,
              ),
        ),
        Text(
          // Format the value (weight or price)
          title == "Total Weight"
              ? "${value.toStringAsFixed(1)} g" // Display weight in grams
              : "${isDiscount ? '-' : ''}${GlobalFunction.price(
                  currency: ref
                      .read(masterControllerProvider.notifier)
                      .materModel
                      .data
                      .currency
                      .symbol,
                  position: ref
                      .read(masterControllerProvider.notifier)
                      .materModel
                      .data
                      .currency
                      .position,
                  price: value.toString(),
                )}",
          style: AppTextStyle(context).bodyText.copyWith(
                fontWeight: isPayable ? FontWeight.bold : FontWeight.w500,
                color: isDiscount ? EcommerceAppColor.primary : null,
              ),
        ),
      ],
    );
  }

  Widget _buildGradientDivider() {
    return Container(
      height: 1.0,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.transparent,
            Colors.red,
            Colors.transparent,
          ],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
      ),
    );
  }

  Widget _buildAddressWidget() {
    return Consumer(builder: (context, ref, _) {
      return Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                S.of(context).deliveryAddress,
                style: AppTextStyle(context).subTitle,
              ),
              ref.watch(selectedDeliveryAddress) != null
                  ? GestureDetector(
                      onTap: () {
                        showModalBottomSheet(
                          isScrollControlled: true,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(12.r),
                              topRight: Radius.circular(12.r),
                            ),
                          ),
                          context: context,
                          builder: (context) {
                            return const AddressModalBottomSheet();
                          },
                        );
                      },
                      child: Text(
                        S.of(context).change,
                        style: AppTextStyle(context).bodyTextSmall.copyWith(
                              color: colors(context).primaryColor,
                            ),
                      ),
                    )
                  : const SizedBox()
            ],
          ),
          Gap(10.h),
          ref.watch(selectedDeliveryAddress) != null
              ? AddressCard(
                  address: ref.watch(selectedDeliveryAddress.notifier).state,
                )
              : _buildAddAddressCardWidget(),
        ],
      );
    });
  }

  Widget _buildAddAddressCardWidget() {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 14.w,
        vertical: 14.h,
      ),
      decoration: ShapeDecoration(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10.r),
          side: const BorderSide(color: EcommerceAppColor.offWhite),
        ),
      ),
      child: Row(
        children: [
          SvgPicture.asset(
            Assets.svg.locationPurple,
            width: 20.w,
          ),
          Gap(10.w),
          Expanded(
            child: AddAddressButton(
              onTap: () {
                showModalBottomSheet(
                  isScrollControlled: true,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(12.r),
                      topRight: Radius.circular(12.r),
                    ),
                  ),
                  context: context,
                  builder: (context) {
                    return const AddressModalBottomSheet();
                  },
                );
              },
            ),
          )
        ],
      ),
    );
  }

  Widget _buildAdditionalInfoTextField() {
    return FormBuilderTextField(
      textAlign: TextAlign.start,
      name: 'additionalInfo',
      controller: additionalTextEditingController,
      style: AppTextStyle(context).bodyText.copyWith(
            fontWeight: FontWeight.w600,
          ),
      cursorColor: colors(context).primaryColor,
      maxLines: 5,
      minLines: 3,
      decoration: InputDecoration(
        contentPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16),
        alignLabelWithHint: true,
        hintText: 'Write here any additional info',
        hintStyle: AppTextStyle(context).bodyText.copyWith(
              fontWeight: FontWeight.w500,
              color: colors(context).hintTextColor,
            ),
        floatingLabelStyle: AppTextStyle(context).bodyText.copyWith(
              fontWeight: FontWeight.w400,
              color: colors(context).primaryColor,
            ),
        filled: true,
        fillColor: colors(context).accentColor,
        errorStyle: AppTextStyle(context).bodyTextSmall.copyWith(
              fontWeight: FontWeight.w400,
              color: colors(context).errorColor,
            ),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.r),
            borderSide: BorderSide.none),
      ),
      keyboardType: TextInputType.text,
      textInputAction: TextInputAction.done,
    );
  }

  Widget _buildToBePaidWidget() {
    double payableAmount =
        ref.read(cartSummeryController)['payableAmount'] ?? 0.0;
    double deliveryCharge = _deliveryResponse?.totalPrice ?? 0.0;
    double totalToBePaid = payableAmount + deliveryCharge;
    _scrollToPhoneInput();

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            SizedBox(
              child: Row(  
                children: [
                  SvgPicture.asset(Assets.svg.receipt),
                  Gap(8.w),
                  Text(
                    S.of(context).toBePaid,
                    style: AppTextStyle(context).subTitle,
                  )
                ],
              ),
            ),
            Text(
              GlobalFunction.price(
                currency: ref
                    .read(masterControllerProvider.notifier)
                    .materModel
                    .data
                    .currency
                    .symbol,
                position: ref
                    .read(masterControllerProvider.notifier)
                    .materModel
                    .data
                    .currency
                    .position,
                price: totalToBePaid.toString(),
              ),
              style: AppTextStyle(context).subTitle,
            )
          ],
        ),
        Gap(10.h),
        Row(
          children: [
            Flexible(
              flex: 1,
              child: PayCard(
                isActive: selectedPaymentType == PaymentType.online,
                type: S.of(context).creditOrDebitCard,
                image: Assets.png.card.image(),
                onTap: () {
                  if (selectedPaymentType != PaymentType.online) {
                    setState(() {
                      selectedPaymentType = PaymentType.online;
                    });
                  }
                },
              ),
            )
          ],
        ),
      ],
    );
  }

  Widget _builddeliveryCostWidget() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                SvgPicture.asset(Assets.svg.receipt),
                Gap(8.w),
                Text(
                  S.of(context).deliveryTitle,
                  style: AppTextStyle(context).subTitle,
                ),
              ],
            ),
          ],
        ),
        Gap(10.h),
        Row(
          children: [
            Expanded(
              child: RadioListTile<String>(
                value: "EMS",
                groupValue: ref.watch(deliveryTypeProvider),
                onChanged: _isLoading
                    ? null // Disable while loading
                    : (value) async {
                        setState(() => _isLoading = true); // Start loading
                        ref.read(deliveryTypeProvider.notifier).state = value!;
                        try {
                          final totalDeliveryCharges =
                              await _calculateTotalDeliveryCharges();
                          setState(() {
                            _deliveryResponse = deliverymodel.Delivery(
                              totalPrice: totalDeliveryCharges,
                              message: '',
                              arrival_date: '2025-03-04',
                              num_of_days: '1',
                            );
                          });
                        } catch (e) {
                          setState(() {
                            _deliveryResponse = null; // Reset data
                            ref.read(deliveryTypeProvider.notifier).state =
                                ''; // Clear selection
                          });
                          print('Error fetching delivery details: $e');
                        } finally {
                          setState(() => _isLoading = false); // Stop loading
                        }
                        _scrollToPhoneInput();
                      },
                title: Text(
                  S.of(context).fast,
                  style: AppTextStyle(context).bodyText,
                ),
              ),
            ),
            Expanded(
              child: RadioListTile<String>(
                value: "Fast",
                groupValue: ref.watch(deliveryTypeProvider),
                onChanged: _isLoading
                    ? null // Disable while loading
                    : (value) async {
                        setState(() => _isLoading = true);
                        ref.read(deliveryTypeProvider.notifier).state = value!;
                        try {
                          final totalDeliveryCharges =
                              await _calculateTotalKitongaDeliveryCharges();
                          setState(() {
                            _deliveryResponse = deliverymodel.Delivery(
                              totalPrice: totalDeliveryCharges,
                              message: '',
                              arrival_date: '2025-03-04',
                              num_of_days: '1',
                            );
                          });
                        } catch (e) {
                          setState(() {
                            _deliveryResponse = null; 
                            ref.read(deliveryTypeProvider.notifier).state =
                                ''; // Clear selection
                          });
                          print('Error fetching delivery details: $e');
                        } finally {
                          setState(() => _isLoading = false); 
                        }
                        _scrollToPhoneInput();
                      },
                title: Text(
                  S.of(context).normal,
                  style: AppTextStyle(context).bodyText,
                ),
              ),
            ),
          ],
        ),
        if (_isLoading)
          Center(
              child: CircularProgressIndicator()),

        if (listOfDeliveryCharges.isNotEmpty)
          Column(
            children: listOfDeliveryCharges.map((deliveryCharge) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ListTile(
                    title:
                        Text("Shop Address: ${deliveryCharge["shop_address"]}"),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                            "Total Weight: ${deliveryCharge["total_weight"]} g"),
                        Text(
                            "Delivery Charge: ${deliveryCharge["delivery_charge"]}"),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16.0, vertical: 4.0),
                    child: Text(
                      "Days: ${deliveryCharge['num_of_days'] ?? 'N/A'}",
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16.0, vertical: 4.0),
                    child: Text(
                      "Arrival Date: ${deliveryCharge['arrival_date'] ?? ''}",
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
      ],
    );
  }

Future<double> _calculateTotalDeliveryCharges() async {
  double totalDeliveryCharges = 0.0;
  listOfDeliveryCharges.clear();
  final selectedAddress = ref.watch(selectedDeliveryAddress);

  if (selectedAddress != null) {
    for (var cartItem in widget.cart) {
      double totalWeightForShop = 0.0;

      for (var product in cartItem.cartProduct) {
        totalWeightForShop += product.weight * product.quantity;
      }

      Map<String, dynamic> requestData = {
        'destination': selectedAddress.area != 'Tanzania'
            ? selectedAddress.flatNo
            : selectedAddress.area,
        'weight': totalWeightForShop.toString(),
        'locality': selectedAddress.area == 'Tanzania' ? 'Domestic' : 'International',
        'service': ref.watch(deliveryTypeProvider),
        'origin': cartItem.shop_address,
      };

      final deliveryResponse = await deliveryProvider.fetchDeliveryDetails(requestData);

      if (deliveryResponse != null) {
        listOfDeliveryCharges.add({
          "shop_address": cartItem.shop_address,
          "total_weight": totalWeightForShop,
          "delivery_charge": deliveryResponse.totalPrice,
          "arrival_date": deliveryResponse.arrival_date,
          "num_of_days": deliveryResponse.num_of_days, 
        });

        totalDeliveryCharges += deliveryResponse.totalPrice;
      } else {
        print('Failed to fetch delivery details for shop at ${cartItem.shop_address}.');
      }
    }
  } else {
    GlobalFunction.showCustomSnackbar(
      message: 'Please select a delivery address!',
      isSuccess: false,
    );
  }

  return totalDeliveryCharges;
}
  // kitonga delivery 

 Future<double> _calculateTotalKitongaDeliveryCharges() async {
  double totalDeliveryCharges = 0.0;
  listOfDeliveryCharges.clear();

  final selectedAddress = ref.watch(selectedDeliveryAddress);

  if (selectedAddress == null) {
    GlobalFunction.showCustomSnackbar(
      message: 'Please select a delivery address!',
      isSuccess: false,
    );
    return totalDeliveryCharges;
  }

  for (var cartItem in widget.cart) {
    double totalWeightForShop = 0.0;

    for (var product in cartItem.cartProduct) {
      totalWeightForShop += product.weight * product.quantity;
    }

    // 🟡 Normalize address comparison: lowercase and trimmed
    final shopRegion = cartItem.shop_address.toLowerCase().trim();
    final deliveryRegion = selectedAddress.area.toLowerCase().trim(); // assuming region is available

    if (shopRegion == deliveryRegion) {
      print('🟢 Shop and delivery address are in the same region: $shopRegion');
      
      listOfDeliveryCharges.add({
        "shop_address": cartItem.shop_address,
        "total_weight": totalWeightForShop,
        "delivery_charge": 0.0, // No charge if same region
        "arrival_date": "Same Day", // Or adjust as needed
        "num_of_days": 0,
      });

      continue; // Skip API call
    }

    Map<String, dynamic> requestData = {
      'destination': selectedAddress.area != 'Tanzania'
          ? selectedAddress.flatNo
          : selectedAddress.area,
      'weight': totalWeightForShop.toString(),
      'locality': selectedAddress.area == 'Tanzania' ? 'Domestic' : 'International',
      'service': ref.watch(deliveryTypeProvider),
      'origin': cartItem.shop_address,
    };

    final deliveryResponse = await deliveryProvider.fetchDeliveryOptions();

    if (deliveryResponse != null) {
      listOfDeliveryCharges.add({
        "shop_address": cartItem.shop_address,
        "total_weight": totalWeightForShop,
      });

      totalDeliveryCharges;
    } else {
      print('🔴 Failed to fetch delivery details for shop at ${cartItem.shop_address}.');
    }
  }

  return totalDeliveryCharges;
}


  // 
  Widget _buildBottomNavigationBar() {
    final selectedDeliveryType = ref.watch(deliveryTypeProvider);
    return Container(
      height: 75.h,
      color: Theme.of(context).scaffoldBackgroundColor,
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 14.h),
      child: ref.watch(orderControllerProvider)
          ? const Center(child: CircularProgressIndicator())
          : AbsorbPointer(
              absorbing: selectedPaymentType == PaymentType.none,
              child: CustomButton(
                buttonColor: selectedPaymentType == PaymentType.none ||
                        selectedDeliveryType.isEmpty
                    ? ColorTween(
                        begin: colors(context).primaryColor,
                        end: colors(context).light,
                      ).lerp(0.5)
                    : colors(context).primaryColor,
                buttonText: S.of(context).placeOrder,
                onPressed: () {
                  // Check if delivery method is selected
                  if (selectedDeliveryType.isEmpty) {
                    GlobalFunction.showCustomSnackbar(
                      message: 'Please select a delivery method!',
                      isSuccess: false,
                    );
                    return;
                  }
                  // Check if a delivery address is selected
                  if (ref.watch(selectedDeliveryAddress) == null) {
                    GlobalFunction.showCustomSnackbar(
                      message: 'Please add your delivery address!',
                      isSuccess: false,
                    );
                    return;
                  }

                  // Check if a payment method is selected
                  if (selectedPaymentType == PaymentType.none) {
                    GlobalFunction.showCustomSnackbar(
                      message: 'Please select your payment method!',
                      isSuccess: false,
                    );
                    return;
                  }

                  // Validate the phone number
                  final phoneNumber = _phoneController.text;
                  final validationError = _validatePhoneNumber(phoneNumber);

                  if (validationError != null) {
                    GlobalFunction.showCustomSnackbar(
                      message: validationError,
                      isSuccess: false,
                    );
                    return;
                  }

                  // Proceed with placing the order
                  if (selectedPaymentType == PaymentType.cash) {
                    showDialog(
                      context: context,
                      barrierColor:
                          colors(context).accentColor!.withOpacity(0.8),
                      builder: (context) => ConfirmationDialog(
                        title: S.of(context).pyment,
                        des: S.of(context).cashPaymentDes,
                        confirmButtonText: S.of(context).yes,
                        cancelButtonText: S.of(context).no,
                        confirmationButtonColor: colors(context).primaryColor,
                        onPressed: () {
                          context.nav.pop();
                          _placeOrder();
                        },
                      ),
                    );
                  } else {
                    _placeOrder();
                  }
                },
              ),
            ),
    );
  }

  Widget _buildPaymentMethodsWidget() {
    return Column(
      key: _phoneInputKey,
      children: [
        SizedBox(
          height: 100.h,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            itemCount: ref
                .read(masterControllerProvider.notifier)
                .materModel
                .data
                .paymentGateways
                .length,
            itemBuilder: (context, index) {
              final paymentMethod = ref
                  .read(masterControllerProvider.notifier)
                  .materModel
                  .data
                  .paymentGateways[index];
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedPaymentMethod = paymentMethod.name;
                  });
                  // Scroll to the phone input field
                  _scrollToPhoneInput();
                },
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8.w),
                  child: Column(
                    mainAxisSize: MainAxisSize.max,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor:
                            _selectedPaymentMethod == paymentMethod.name
                                ? Colors.yellowAccent
                                : Colors.white,
                        child: ClipOval(
                          child: SizedBox(
                            width: 60,
                            height: 60,
                            child: FittedBox(
                              fit: BoxFit.contain,
                              child: Image.network(
                                paymentMethod.logo,
                                errorBuilder: (context, error, stackTrace) =>
                                    const Icon(
                                  Icons.error,
                                  color: Colors.red,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        if (_selectedPaymentMethod.isNotEmpty)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: double.infinity,
                child: TextField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    _TanzanianPhoneNumberFormatter(),
                  ],
                  decoration: const InputDecoration(
                    labelText: 'Phone Number',
                    hintText: '(065) xxx-xxx',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) {
                    if (value.length >= 3) {
                      _updateNetworkName(value);
                    } else {
                      setState(() {
                        _networkName = '';
                      });
                    }
                  },
                ),
              ),
              const SizedBox(height: 16),
              if (_networkName.isNotEmpty)
                Align(
                  alignment: Alignment.topLeft,
                  child: Text(
                    _networkName,
                    textAlign: TextAlign.left,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
      ],
    );
  }

  void _placeOrder() {
    final phoneNumber = _phoneController.text;
    final validationError = _validatePhoneNumber(phoneNumber);
    final selectedDeliveryType = ref.read(deliveryTypeProvider);

    // Check if delivery method is selected
    if (selectedDeliveryType.isEmpty) {
      GlobalFunction.showCustomSnackbar(
        message: 'Please select a delivery method!',
        isSuccess: false,
      );
      return;
    }

    if (validationError != null) {
      GlobalFunction.showCustomSnackbar(
        message: validationError,
        isSuccess: false,
      );
      return;
    }

    // Calculate the total amount to be paid
    double payableAmount =
        ref.read(cartSummeryController)['payableAmount'] ?? 0.0;
    double deliveryCharge = _deliveryResponse?.totalPrice ?? 0.0;
    double totalToBePaid = payableAmount + deliveryCharge;

     double paidAmount = payableAmount + deliveryCharge;
    print("ttrttrttrtrt: ${listOfDeliveryCharges}");

    // Create the OrderPlaceModel with the calculated shipment amount
    final OrderPlaceModel order = OrderPlaceModel(
      addressId: ref.watch(selectedDeliveryAddress)!.addressId,
      couponId: widget.couponCode,
      note: additionalTextEditingController.text,
      phoneNumber: phoneNumber,
      paymentMethod: 'AzamPay',
      shopIds: ref.read(shopIdsProvider).toList(),
      isBuyNow: 0,
      shipment_amount: totalToBePaid.toInt(),
      shipment_method: selectedDeliveryType,
      deliveryCharges: listOfDeliveryCharges, payable_amount: paidAmount.toInt(),
    );

    ref
        .read(orderControllerProvider.notifier)
        .placeOrder(orderPlaceModel: order)
        .then((response) {
      if (response.isSuccess == false) {
        ref.read(cartController.notifier).getAllCarts();
        ref.refresh(selectedTabIndexProvider.notifier).state;

        // Show the OrderPlacedDialog
        showDialog(
          barrierDismissible: false,
          context: context,
          builder: (context) => const OrderPlacedDialog(),
        );
      } else {
        // Handle failure (e.g., show an error message)
        GlobalFunction.showCustomSnackbar(
          message: 'Failed to place the order. Please try again.',
          isSuccess: false,
        );
      }
    });
  }

  void _scrollToPhoneInput() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_phoneInputKey.currentContext != null) {
        final RenderBox renderBox =
            _phoneInputKey.currentContext!.findRenderObject() as RenderBox;
        final offset = renderBox.localToGlobal(Offset.zero);
        _scrollController.animateTo(
          offset.dy - 100,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
    });
  }
}

class OrderNowArguments {
  final int productId;
  final int quantity;
  final String? color;
  final String? size;
  OrderNowArguments({
    required this.productId,
    required this.quantity,
    this.color,
    this.size,
  });
}

enum PaymentType { cash, online, none }

class _TanzanianPhoneNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    final text = newValue.text;

    // Remove non-digit characters
    final digits = text.replaceAll(RegExp(r'[^\d]'), '');

    // Limit to 10 digits
    final limitedDigits = digits.length > 10 ? digits.substring(0, 10) : digits;

    final buffer = StringBuffer();
    for (int i = 0; i < limitedDigits.length; i++) {
      if (i == 4 || i == 7)
        buffer.write(''); // Add space after 4th and 7th digits
      buffer.write(limitedDigits[i]);
    }

    return TextEditingValue(
      text: buffer.toString(),
      selection: TextSelection.collapsed(offset: buffer.length),
    );
  }
}

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:ready_ecommerce/components/ecommerce/confirmation_dialog.dart';
import 'package:ready_ecommerce/components/ecommerce/custom_button.dart';
import 'package:ready_ecommerce/components/ecommerce/custom_transparent_button.dart';
import 'package:ready_ecommerce/config/app_color.dart';
import 'package:ready_ecommerce/config/app_text_style.dart';
import 'package:ready_ecommerce/config/theme.dart';
import 'package:ready_ecommerce/controllers/common/master_controller.dart';
import 'package:ready_ecommerce/controllers/eCommerce/delivery_method/delivery_details.dart';
import 'package:ready_ecommerce/controllers/eCommerce/order/order_controller.dart';
import 'package:ready_ecommerce/controllers/eCommerce/payment/payment_controller.dart';
import 'package:ready_ecommerce/controllers/misc/misc_controller.dart';
import 'package:ready_ecommerce/generated/l10n.dart';
import 'package:ready_ecommerce/models/eCommerce/order/order_details_model.dart';
import 'package:ready_ecommerce/routes.dart';
import 'package:ready_ecommerce/utils/context_less_navigation.dart';
import 'package:ready_ecommerce/utils/global_function.dart';
import 'package:ready_ecommerce/views/eCommerce/checkout/components/address_card.dart';
import 'package:ready_ecommerce/views/eCommerce/checkout/components/build_payment_card.dart';
import 'package:ready_ecommerce/views/eCommerce/checkout/components/order_placed_dialog.dart';
import 'package:ready_ecommerce/views/eCommerce/checkout/layouts/web_payment_page.dart';
import 'package:ready_ecommerce/views/eCommerce/order_details/components/order_details_card.dart';
import 'package:ready_ecommerce/views/eCommerce/order_details/components/order_product_card.dart';
import 'package:ready_ecommerce/views/eCommerce/order_details/components/seller_review_dialog.dart';
import 'package:ready_ecommerce/views/eCommerce/products/layouts/product_details_layout.dart';
import 'package:tuple/tuple.dart';
import 'package:flutter_riverpod/src/consumer.dart';
import 'package:flutter/src/widgets/framework.dart';

final deliveryTypeProvider = StateProvider<String>((ref) => "");

class OrderDetailsLayout extends ConsumerStatefulWidget {
  final int orderId;

  const OrderDetailsLayout({super.key, required this.orderId});

  @override
  // ignore: library_private_types_in_public_api
  _OrderDetailsLayoutState createState() => _OrderDetailsLayoutState();
}

class _OrderDetailsLayoutState extends ConsumerState<OrderDetailsLayout> {
  final TextEditingController _phoneController = TextEditingController();
  // late  OrderDetails orderDetails;
  String _networkName = '';
  String _selectedPaymentMethod = '';

  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colors(context).accentColor,
      appBar: AppBar(
        title: Text(S.of(context).orderDetails),
        surfaceTintColor: Theme.of(context).scaffoldBackgroundColor,
        centerTitle: true,
      ),
      bottomNavigationBar:
          ref.watch(orderDetailsControllerProvider(widget.orderId)).when(
                data: (orderDetails) =>
                    orderDetails.data.order.orderStatus.toLowerCase() !=
                                'cancelled' &&
                            orderDetails.data.order.orderStatus.toLowerCase() !=
                                'confirm' &&
                            orderDetails.data.order.orderStatus.toLowerCase() !=
                                'processing' &&
                            orderDetails.data.order.orderStatus.toLowerCase() !=
                                'on the way'
                        ? _buildBottomNavigationWidget(
                            context: context,
                            orderId: orderDetails.data.order.id,
                            orderStatus: orderDetails.data.order.orderStatus,
                          )
                        : null,
                error: (error, s) => null,
                loading: () => const SizedBox(),
              ),
      body: Consumer(
        builder: (context, ref, _) {
          final asyncValue =
              ref.watch(orderDetailsControllerProvider(widget.orderId));
          return asyncValue.when(
            data: (orderDetails) => SingleChildScrollView(
              child: Column(
                children: [
                  Gap(8.h),
                  _buildServiceItemsWidget(
                    context,
                    orderDetails.data.order.products,
                    orderDetails.data.order.orderStatus,
                  ),
                  Gap(8.h),
                  _buildShopCardWidget(
                    context: context,
                    orderDetails: orderDetails,
                  ),
                  Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
                    child: AddressCard(
                      address: orderDetails.data.order.address,
                      cardColor: GlobalFunction.getContainerColor(),
                    ),
                  ),
                  OrderDetailsCard(
                    orderDetails: orderDetails,
                  ),
                  Gap(8.h),
                  Visibility(
                    visible:
                        orderDetails.data.order.paymentStatus == 'Pending' &&
                            orderDetails.data.order.paymentMethod ==
                                'Online Payment',
                    child: Column(
                      children: [
                        // Padding(
                        //   padding: EdgeInsets.symmetric(horizontal: 16.w),
                        //   child: CustomTransparentButton(
                        //     buttonTextColor: colors(context).primaryColor,
                        //     borderColor: colors(context).primaryColor,
                        //     buttonText: 'Pay Now',
                        //     onTap: () {
                        //       showModalBottomSheet(
                        //         showDragHandle: true,
                        //         isScrollControlled: true,
                        //         backgroundColor: EcommerceAppColor.white,
                        //         shape: RoundedRectangleBorder(
                        //           borderRadius: BorderRadius.only(
                        //             topLeft: Radius.circular(12.r),
                        //             topRight: Radius.circular(12.r),
                        //           ),
                        //         ),
                        //         barrierColor: colors(context)
                        //             .accentColor!
                        //             .withOpacity(0.8),
                        //         context: context,
                        //         builder: (context) {
                        //           return _buildPaymentBottomSheet();
                        //         },
                        //       );
                        //     },
                        //   ),
                        // ),
                        // Gap(8.h),
                      ],
                    ),
                  )
                ],
              ),
            ),
            error: ((error, stackTrace) => Center(
                  child: Text(error.toString()),
                )),
            loading: () => const Center(
              child: CircularProgressIndicator(),
            ),
          );
        },
      ),
    );
  }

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

  Future<Delivery?>? response;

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

  Widget _buildServiceItemsWidget(
      BuildContext context, List<Products> products, String orderStatus) {
    return Container(
      padding: EdgeInsets.symmetric(
        vertical: 14.h,
      ),
      color: GlobalFunction.getContainerColor(),
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: Text(
              '${S.of(context).serviceItem} (${products.length})',
              style: AppTextStyle(context).subTitle.copyWith(fontSize: 16.sp),
            ),
          ),
          Gap(14.h),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: products.length,
            itemBuilder: (context, index) => OrderProductCard(
              orderId: widget.orderId,
              product: products[index],
              orderStatus: orderStatus,
              index: index,
            ),
          )
        ],
      ),
    );
  }

  Widget _buildShopCardWidget({
    required BuildContext context,
    required OrderDetails orderDetails,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 14.h),
      color: GlobalFunction.getContainerColor(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(S.of(context).shoppingFrom,
              style: AppTextStyle(context).bodyTextSmall),
          Gap(10.h),
          Material(
            borderRadius: BorderRadius.circular(8.r),
            color: EcommerceAppColor.offWhite,
            child: InkWell(
              borderRadius: BorderRadius.circular(8.r),
              onTap: () {
                showDialog(
                  context: context,
                  builder: (context) => SellerReviewDialog(
                    arugument: Tuple2(orderDetails.data.order.products.first.id,
                        orderDetails.data.order.products.first.id),
                  ),
                );
              },
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
                decoration: BoxDecoration(
                  color: colors(context).accentColor,
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Row(
                  // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      flex: 7,
                      child: SizedBox(
                        child: Row(
                          children: [
                            Flexible(
                              flex: 2,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(5.r),
                                child: CachedNetworkImage(
                                  imageUrl: orderDetails.data.order.shop.logo,
                                  height: 24.h,
                                  width: 24.w,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            Gap(10.w),
                            Flexible(
                              flex: 5,
                              child: Text(
                                orderDetails.data.order.shop.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyle(context)
                                    .bodyTextSmall
                                    .copyWith(fontWeight: FontWeight.w600),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Spacer(),
                    Flexible(
                      flex: 2,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Icon(
                            Icons.star_rounded,
                            color: EcommerceAppColor.carrotOrange,
                            size: 20.sp,
                          ),
                          Gap(5.w),
                          Text(
                            orderDetails.data.order.shop.rating.toString(),
                            style: AppTextStyle(context)
                                .bodyTextSmall
                                .copyWith(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    )
                  ],
                ),
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildBottomNavigationWidget({
    required BuildContext context,
    required int orderId,
    required String orderStatus,
  }) {
    return Consumer(
      builder: (context, ref, _) {
        return Container(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
          height: 80.h,
          color: Theme.of(context).scaffoldBackgroundColor,
          child: orderStatus.toLowerCase() == 'pending'
              ? Row(
                  children: [
                    Expanded(
                      child: CustomTransparentButton(
                        buttonText: S.of(context).cancelOrder,
                        borderColor: colors(context).accentColor,
                        onTap: () {
                          showDialog(
                            context: context,
                            builder: (context) => ConfirmationDialog(
                              title: S.of(context).areYouSureWantToCancelOrder,
                              confirmButtonText: S.of(context).confirm,
                              isLoading: ref.watch(orderControllerProvider),
                              onPressed: () {
                                ref
                                    .read(orderControllerProvider.notifier)
                                    .cancelOrder(orderId: orderId)
                                    .then((response) {
                                  ref.refresh(
                                      orderDetailsControllerProvider(orderId));
                                  return context.nav.pop();
                                });
                              },
                            ),
                          );
                        },
                      ),
                    ),
                    Gap(10.w),
                    Expanded(
                      child: Consumer(
                        builder: (context, ref, _) {
                          final orderDetails = ref
                              .watch(orderDetailsControllerProvider(orderId));
                          final isLoading = ref.watch(orderControllerProvider);

                          // Ensure orderDetails is not null
                          final isPaid =
                              orderDetails.value?.data.order.paymentStatus ==
                                  "Paid";
                          debugPrint("isPaid: $isPaid, isLoading: $isLoading");

                          return CustomButton(
                            buttonText: 'Repay Order',
                            onPressed: (isPaid || isLoading)
                                ? null
                                : () {
                                    final phoneNumber =
                                        _phoneController.text.trim();

                                    showDialog(
                                      context: context,
                                      builder: (context) => Dialog(
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12.r),
                                        ),
                                        child: Padding(
                                          padding: EdgeInsets.all(16.w),
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                S
                                                    .of(context)
                                                    .areYouSureWantToRepayOrder,
                                                textAlign: TextAlign.center,
                                                style: TextStyle(
                                                  fontSize: 18.sp,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              Gap(16.h),
                                              _buildPaymentMethodsWidget(
                                                  context: context),
                                              Gap(16.h),
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.end,
                                                children: [
                                                  TextButton(
                                                    onPressed: () =>
                                                        Navigator.pop(context),
                                                    child: Text("Cancel"),
                                                  ),
                                                  Consumer(
                                                    builder: (context, ref, _) {
                                                      return ElevatedButton(
                                                        onPressed: () async {
                                                          // Show a success message before proceeding with payment
                                                          GlobalFunction
                                                              .showCustomSnackbar(
                                                            message:
                                                                'Wait, push to pay',
                                                            isSuccess: true,
                                                          );

                                                          await ref
                                                              .read(
                                                                  orderControllerProvider
                                                                      .notifier)
                                                              .repayOrder(
                                                                orderId:
                                                                    orderId,
                                                                phone_number:
                                                                    phoneNumber, // Phone number is trimmed
                                                              );

                                                          ref.refresh(
                                                              orderDetailsControllerProvider(
                                                                  orderId));

                                                          Navigator.pop(
                                                              context);
                                                        },
                                                        child: isLoading
                                                            ? CircularProgressIndicator()
                                                            : Text("Confirm"),
                                                      );
                                                    },
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                          );
                        },
                      ),
                    ),
                  ],
                )
              : orderStatus.toLowerCase() == 'delivered'
                  ? ref.watch(orderControllerProvider)
                      ? const Center(child: CircularProgressIndicator())
                      : CustomButton(
                          buttonText: S.of(context).orderAgain,
                          onPressed: () => showDialog(
                            context: context,
                            barrierColor:
                                colors(context).accentColor!.withOpacity(0.8),
                            builder: (context) => ConfirmationDialog(
                              title: S.of(context).orderAgain,
                              des: S.of(context).areYouWantOrderAgain,
                              confirmButtonText: S.of(context).confirm,
                              confirmationButtonColor:
                                  colors(context).primaryColor,
                              onPressed: () {
                                context.nav.pop();
                                ref
                                    .read(orderControllerProvider.notifier)
                                    .orderAgain(orderId: orderId)
                                    .then(
                                      (response) => response.isSuccess == true
                                          ? showDialog(
                                              context: GlobalFunction
                                                  .navigatorKey.currentContext!,
                                              barrierColor: colors(context)
                                                  .accentColor!
                                                  .withOpacity(0.8),
                                              builder: (context) =>
                                                  const OrderPlacedDialog(),
                                            )
                                          : null,
                                    );
                              },
                            ),
                          ),
                        )
                  : const SizedBox.shrink(),
        );
      },
    );
  }

  Widget _buildPaymentMethodsWidget({
    required BuildContext context,
  }) {
    return ref.watch(orderDetailsControllerProvider(widget.orderId)).when(
          data: (orderDetails) {
            String phoneNumber = orderDetails.data.order.phoneNumber;

            Future.delayed(Duration(microseconds: 1));

            return Column(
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
                                        errorBuilder:
                                            (context, error, stackTrace) =>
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
                if (_selectedPaymentMethod.isEmpty)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: 100.h,
                        child: TextField(
                          controller: _phoneController
                            ..text = phoneNumber.trim(),
                          style: TextStyle(fontWeight: FontWeight.bold),
                          keyboardType: TextInputType.phone,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            _TanzanianPhoneNumberFormatter(),
                          ],
                          decoration: InputDecoration(
                            labelText: 'Phone Number',
                            hintText: 'Enter Phone Number',
                            border: OutlineInputBorder(),
                          ),
                          onChanged: (value) {
                            _phoneController.text = value.trim();
                            _phoneController.selection =
                                TextSelection.fromPosition(
                              TextPosition(
                                  offset: _phoneController.text.length),
                            );

                            if (value.trim().length >= 3) {
                              _updateNetworkName(value.trim());
                            } else {
                              setState(() {
                                _networkName = '';
                              });
                            }
                          },
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (_networkName.isEmpty)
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
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => Center(child: Text('Error: $error')),
        );
  }

  Widget _buildPaymentBottomSheet() {
    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Consumer(builder: (context, ref, _) {
            return ListView.builder(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              shrinkWrap: true,
              itemCount: ref
                  .read(masterControllerProvider.notifier)
                  .materModel
                  .data
                  .paymentGateways
                  .length,
              itemBuilder: ((context, index) {
                final paymentGateway = ref
                    .read(masterControllerProvider.notifier)
                    .materModel
                    .data
                    .paymentGateways[index];
                return Padding(
                  padding: EdgeInsets.only(bottom: 7.h),
                  child: PaymentCard(
                    paymentGateways: paymentGateway,
                    isActive: ref.watch(selectedPayment) == paymentGateway.name,
                    onTap: () {
                      showDialog(
                        context: context,
                        barrierColor:
                            colors(context).accentColor!.withOpacity(0.8),
                        builder: (_) => LoadingWrapperWidget(
                          isLoading: ref.watch(paymentControllerProvider),
                          child: Container(),
                        ),
                      );
                      ref.read(selectedPayment.notifier).state =
                          paymentGateway.name;

                      ref
                          .read(paymentControllerProvider.notifier)
                          .orderPayment(
                            orderId: widget.orderId,
                            paymentMethod: ref.read(selectedPayment),
                          )
                          .then((paymentUrl) {
                        ref.refresh(selectedPayment.notifier).state;
                        if (paymentUrl != null) {
                          context.nav.pop();
                          context.nav.popAndPushNamed(
                            Routes.webPaymentScreen,
                            arguments: WebPaymentScreenArg(
                              paymentUrl: paymentUrl,
                              orderId: widget.orderId,
                            ),
                          );
                        } else {
                          Navigator.of(context)
                            ..pop()
                            ..pop();
                          GlobalFunction.showCustomSnackbar(
                            message: 'Something went wrong!',
                            isSuccess: false,
                          );
                        }
                      });
                    },
                  ),
                );
              }),
            );
          }),
        ],
      ),
    );
  }
}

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

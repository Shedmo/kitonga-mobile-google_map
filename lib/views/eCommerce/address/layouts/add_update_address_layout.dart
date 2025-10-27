// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:gap/gap.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_place/google_place.dart';
import 'package:ready_ecommerce/components/ecommerce/custom_button.dart';
import 'package:ready_ecommerce/components/ecommerce/custom_text_field.dart';
import 'package:ready_ecommerce/config/app_color.dart';
import 'package:ready_ecommerce/config/app_text_style.dart';
import 'package:ready_ecommerce/config/theme.dart';
import 'package:ready_ecommerce/controllers/eCommerce/address/address_controller.dart';
import 'package:ready_ecommerce/generated/l10n.dart';
import 'package:ready_ecommerce/models/eCommerce/address/add_address.dart';
import 'package:ready_ecommerce/utils/context_less_navigation.dart';
import 'package:ready_ecommerce/utils/global_function.dart';
import 'package:ready_ecommerce/views/common/authentication/components/country_model_bottom_sheet.dart';
import 'package:ready_ecommerce/views/common/authentication/components/regions_model_boom_sheet.dart';
import 'package:ready_ecommerce/views/eCommerce/address/layouts/district_model_bottom_sheet.dart';


class AddUpdateAddressLayout extends ConsumerStatefulWidget {
  final AddAddress? address;
  const AddUpdateAddressLayout({
    super.key,
    required this.address,
  });

  @override
  ConsumerState<AddUpdateAddressLayout> createState() =>
      _AddUpdateAddressLayoutState();
}

class _AddUpdateAddressLayoutState
    extends ConsumerState<AddUpdateAddressLayout> {
  final GlobalKey<FormBuilderState> _formkey = GlobalKey<FormBuilderState>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneNumController = TextEditingController();
  final TextEditingController areaController = TextEditingController();
  final TextEditingController flatNumController = TextEditingController();
  final TextEditingController postalCodeController = TextEditingController();
  final TextEditingController districtController = TextEditingController();
  final TextEditingController addressLine1Controller = TextEditingController();
  final TextEditingController addressLine2Controller = TextEditingController();

  int activeIndex = 0;
  String? countryCode;
  String selectedCountry = "";
  String selectedDistrict = "";
  LatLng? _selectedLatLng;


  List<String> addressTags = ['Home', 'Office', 'Other'];
  String addressTag = '';
  bool isDefaultAddress = false;

  late GoogleMapController _mapController;
  late GooglePlace googlePlace;
  List<AutocompletePrediction> predictions = [];

  final TextEditingController searchController = TextEditingController();

  final CameraPosition _initialPosition = CameraPosition(
    target: LatLng(-6.792169461898838, 39.20835539664271),
    zoom: 12,
  );

  void autoCompleteSearch(String value) async {
    if (value.isNotEmpty) {
      var result = await googlePlace.autocomplete.get(value);
      if (result != null && result.predictions != null && mounted) {
        setState(() {
          predictions = result.predictions!;
        });
      }
    } else {
      setState(() {
        predictions = [];
      });
    }
  }

  void _moveCameraToPrediction(AutocompletePrediction p) async {
    var details = await googlePlace.details.get(p.placeId!);
    if (details != null && details.result != null && details.result!.geometry != null) {
      final lat = details.result!.geometry!.location!.lat;
      final lng = details.result!.geometry!.location!.lng;

      _mapController.animateCamera(
        CameraUpdate.newLatLngZoom(LatLng(lat!, lng!), 15),
      );

      setState(() {
        searchController.text = p.description!;
        predictions = [];
      });
    }
  }

  final homeScaffoldKey = GlobalKey<ScaffoldState>();
  final String? _apiKey = dotenv.env['GOOGLE_MAPS_API_KEY'];


  // Individual FocusNode instances for each field
  final FocusNode nameFocusNode = FocusNode();
  final FocusNode phoneFocusNode = FocusNode();
  final FocusNode countryFocusNode = FocusNode();
  final FocusNode regionFocusNode = FocusNode();
  final FocusNode postalCodeFocusNode = FocusNode();
  final FocusNode districtFocusNode = FocusNode();
  final FocusNode addressLine1FocusNode = FocusNode();
  final FocusNode addressLine2FocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    final apiKey = dotenv.env['GOOGLE_MAPS_API_KEY'];
    googlePlace = GooglePlace(apiKey!);

    if (widget.address != null) {
      nameController.text = widget.address!.name;
      phoneNumController.text = widget.address!.phone;
      areaController.text = widget.address!.area;
      flatNumController.text = widget.address!.flatNo;
      districtController.text = widget.address!.district;
      postalCodeController.text = widget.address!.postCode.toString();
      addressLine1Controller.text = widget.address!.addressLine;
      addressLine2Controller.text = widget.address!.addressLine2;
      addressTag = widget.address!.addressType;
      isDefaultAddress = widget.address!.isDefault;
      activeIndex = addressTags.indexOf(widget.address!.addressType);
    } else {
      addressTag = addressTags.first;
    }
  }

  @override
  void dispose() {
    // Dispose all controllers and focus nodes
    nameController.dispose();
    phoneNumController.dispose();
    areaController.dispose();
    flatNumController.dispose();
    postalCodeController.dispose();
    addressLine1Controller.dispose();
    addressLine2Controller.dispose();

    nameFocusNode.dispose();
    phoneFocusNode.dispose();
    countryFocusNode.dispose();
    regionFocusNode.dispose();
    postalCodeFocusNode.dispose();
    addressLine1FocusNode.dispose();
    addressLine2FocusNode.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(S.of(context).addNewAddress),
          surfaceTintColor: Theme.of(context).scaffoldBackgroundColor,
        ),
        body: FormBuilder(
          key: _formkey,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 14.w),
            child: SingleChildScrollView(
              child: AnimationLimiter(
                child: Column(
                  children: AnimationConfiguration.toStaggeredList(
                    duration: const Duration(milliseconds: 375),
                    childAnimationBuilder: (widget) => SlideAnimation(
                      horizontalOffset: 50.0,
                      child: FadeInAnimation(child: widget),
                    ),
                    children: [
                      SizedBox(height: 10.h),
                      CustomTextFormField(
                        name: S.of(context).name,
                        hintText: S.of(context).name,
                        textInputType: TextInputType.text,
                        controller: nameController,
                        focusNode: nameFocusNode,
                        textInputAction: TextInputAction.next,
                        validator: (value) => GlobalFunction.commonValidator(
                          context: context,
                          value: value!,
                          hintText: S.of(context).name,
                        ),
                      ),
                      Gap(14.h),
                      CustomTextFormField(
                        name: S.of(context).phone,
                        hintText: S.of(context).phone,
                        textInputType: TextInputType.number,
                        controller: phoneNumController,
                        focusNode: phoneFocusNode,
                        textInputAction: TextInputAction.next,
                        validator: (value) => GlobalFunction.phoneValidator(
                          context: context,
                          value: value!,
                          hintText: S.of(context).phone,
                        ),
                      ),
                      Gap(14.h),
                      GestureDetector(
                        onTap: () {
                          showModalBottomSheet(
                            context: context,
                            builder: (context) => CountryModelBottomSheet(
                              onChangeCountry: (country) {
                                setState(() {
                                  selectedCountry = country['name'];
                                  countryCode = country['phone_code'];
                                  areaController.text = country['name'];
                                });
                              },
                            ),
                          );
                        },
                        child: CustomTextFormField(
                          name: 'Country',
                          hintText: 'Country',
                          textInputType: TextInputType.text,
                          controller: areaController,
                          focusNode: countryFocusNode,
                          textInputAction: TextInputAction.next,
                          validator: (value) => GlobalFunction.commonValidator(
                            value: value!,
                            hintText: 'Country',
                            context: context,
                          ),
                          widget: const Icon(
                            Icons.keyboard_arrow_down,
                            color: Colors.grey,
                          ),
                          readOnly: true,
                        ),
                      ),
                      Gap(14.h),
                      if (selectedCountry == "Tanzania")
                        GestureDetector(
                          onTap: () {
                            showModalBottomSheet(
                              context: context,
                              builder: (context) => RegionModelBottomSheet(
                                onChangeRegion: (region) {
                                  setState(() {
                                    flatNumController.text =
                                    region['region_name'];
                                  });
                                },
                              ),
                            );
                          },
                          child: CustomTextFormField(
                            name: 'Region',
                            hintText: 'Region',
                            textInputType: TextInputType.text,
                            controller: flatNumController,
                            focusNode: regionFocusNode,
                            textInputAction: TextInputAction.next,
                            validator: (value) =>
                                GlobalFunction.commonValidator(
                                  value: value!,
                                  hintText: 'Region',
                                  context: context,
                                ),
                            widget: const Icon(
                              Icons.keyboard_arrow_down,
                              color: Colors.grey,
                            ),
                            readOnly: true,
                          ),
                        ),
                      // Gap(14.h),
                      // CustomTextFormField(
                      //   name: 'Region',
                      //   hintText: 'Region',
                      //   textInputType: TextInputType.number,
                      //   controller: flatNumController,
                      //   textInputAction: TextInputAction.next,
                      //   validator: (value) => GlobalFunction.phoneValidator(
                      //     context: context,
                      //     value: value!,
                      //     hintText: S.of(context).phone,
                      //   ),
                      // ),
                      Gap(14.h),
                      GestureDetector(
                        onTap: () {
                          if (flatNumController.text != null) {
                            showModalBottomSheet(
                              context: context,
                              builder: (context) => DistrictModelBottomSheet(
                                region: flatNumController.text,
                                onChangeDistrict: (district) {
                                  setState(() {
                                    selectedDistrict = district['branch_name'];
                                    districtController.text = district['branch_name'];
                                  });
                                },
                              ),
                            );
                          } else {
                            // Optionally show a message
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Please select a region first')),
                            );
                          }
                        },
                        child: CustomTextFormField(
                          name: 'District',
                          hintText: 'Ubungo',
                          textInputType: TextInputType.text,
                          controller: districtController,
                          focusNode: districtFocusNode,
                          textInputAction: TextInputAction.next,
                          validator: (value) => GlobalFunction.commonValidator(
                            context: context,
                            value: value!,
                            hintText: 'Ubungo',
                          ),
                          readOnly: true,
                        ),
                      ),
                      Gap(14.h),
                      TextField(
                        controller: searchController,
                        onChanged: autoCompleteSearch,
                        decoration: InputDecoration(
                          hintText: "Search location...",
                          prefixIcon: Icon(Icons.search),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                        ),
                      ),
                      Gap(14.h),
                      if (predictions.isNotEmpty)
                        SizedBox(
                          height: 200.h,
                          child: ListView.builder(
                            itemCount: predictions.length,
                            itemBuilder: (context, index) {
                              return ListTile(
                                leading: Icon(Icons.location_on),
                                title: Text(predictions[index].description!),
                                onTap: () => _moveCameraToPrediction(predictions[index]),
                              );
                            },
                          ),
                        )
                      else
                        SizedBox(
                          height: 200.h,
                          child: GoogleMap(
                            initialCameraPosition: _initialPosition,
                            onMapCreated: (controller) {
                              _mapController = controller;
                            },
                            myLocationEnabled: true,
                            myLocationButtonEnabled: true,
                            onCameraMove: (CameraPosition position){
                              _selectedLatLng = position.target;
                            },
                          ),
                        ),
                      Row(
                        children: [
                          Center(
                            child: SizedBox(
                              height: 100.h,
                              width: 360.w,
                              child: GoogleMap(
                                initialCameraPosition: _initialPosition,
                                onMapCreated: (GoogleMapController controller) {
                                  _mapController = controller;
                                },
                                myLocationEnabled: true,
                                myLocationButtonEnabled: true,
                                onCameraMove: (CameraPosition position){
                                  _selectedLatLng = position.target;
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                      Gap(14.h),
                      buildAddressTag(),
                      Gap(14.h),
                      Row(
                        children: [
                          Checkbox(
                            materialTapTargetSize:
                            MaterialTapTargetSize.shrinkWrap,
                            activeColor: colors(context).primaryColor,
                            value: isDefaultAddress,
                            onChanged: (defaultValue) {
                              setState(() {
                                isDefaultAddress = defaultValue!;
                              });
                            },
                          ),
                          Text(S.of(context).makeItDefault,
                              style: AppTextStyle(context).bodyTextSmall),
                          const Spacer(),
                          if (widget.address?.addressId != null)
                            TextButton(
                              onPressed: () {
                                ref
                                    .read(addressControllerProvider.notifier)
                                    .deleteAddress(
                                  addressId: widget.address?.addressId ?? 0,
                                )
                                    .then((response) {
                                  if (response.isSuccess) {
                                    GlobalFunction.showCustomSnackbar(
                                      message: response.message,
                                      isSuccess: response.isSuccess,
                                    );
                                    ref
                                        .read(
                                        addressControllerProvider.notifier)
                                        .getAddress();
                                    context.nav.pop();
                                  }
                                });
                              },
                              child: Text(
                                S.of(context).deleteThis,
                                style: AppTextStyle(context)
                                    .bodyText
                                    .copyWith(color: EcommerceAppColor.red),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        bottomNavigationBar: SizedBox(
          height: 85.h,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20),
            child: ref.watch(addressControllerProvider)
                ? const Center(
              child: CircularProgressIndicator(),
            )
                : CustomButton(
              buttonText: S.of(context).save,
              onPressed: () {
                if (_formkey.currentState!.validate()) {
                  final AddAddress address = AddAddress(
                    addressId: widget.address?.addressId,
                    name: nameController.text,
                    phone: phoneNumController.text,
                    area: areaController.text,
                    flatNo: flatNumController.text,
                    postCode: postalCodeController.text,
                    addressLine: addressLine1Controller.text,
                    addressLine2: addressLine2Controller.text,
                    addressType: addressTag,
                    isDefault: isDefaultAddress,
                    district: districtController.text,
                    latitude: _selectedLatLng?.latitude.toString(),
                    longitude: _selectedLatLng?.longitude.toString(),
                  );
                  if (widget.address != null) {
                    ref
                        .read(addressControllerProvider.notifier)
                        .updateAddress(addAddress: address)
                        .then((response) {
                      if (response.isSuccess) {
                        GlobalFunction.showCustomSnackbar(
                          message: response.message,
                          isSuccess: response.isSuccess,
                        );
                        ref
                            .read(addressControllerProvider.notifier)
                            .getAddress();
                        context.nav.pop();
                      }
                    });
                  } else {
                    ref
                        .read(addressControllerProvider.notifier)
                        .addAddress(addAddress: address)
                        .then((response) {
                      if (response.isSuccess) {
                        GlobalFunction.showCustomSnackbar(
                          message: response.message,
                          isSuccess: response.isSuccess,
                        );
                        ref
                            .read(addressControllerProvider.notifier)
                            .getAddress();
                        context.nav.pop();
                      }
                    });
                  }
                }
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget buildMapOrPredictions() {
    if (predictions.isNotEmpty) {
      return SizedBox(
        height: 200.h,
        child: ListView.builder(
          itemCount: predictions.length,
          itemBuilder: (context, index) {
            return ListTile(
              leading: Icon(Icons.location_on),
              title: Text(predictions[index].description!),
              onTap: () => _moveCameraToPrediction(predictions[index]),
            );
          },
        ),
      );
    }

    return SizedBox(
      height: 200.h,
      child: GoogleMap(
        initialCameraPosition: _initialPosition,
        onMapCreated: (controller) {
          _mapController = controller;
        },
        myLocationEnabled: true,
        myLocationButtonEnabled: true,
        onCameraMove: (CameraPosition position){
          _selectedLatLng = position.target;
        },
      ),
    );
  }


  Widget buildAddressTag() {
    final textStyle = AppTextStyle(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          S.of(context).addressTag,
          style: AppTextStyle(context)
              .bodyTextSmall
              .copyWith(fontWeight: FontWeight.w500),
        ),
        Gap(14.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: addressTags.asMap().entries.map((entry) {
            int index = entry.key;
            String tag = entry.value;
            return InkWell(
              borderRadius: BorderRadius.circular(8.sp),
              onTap: () {
                setState(() {
                  activeIndex = index;
                  addressTag = tag;
                });
              },
              child: Container(
                height: 50.h,
                width: 110.w,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8.sp),
                  border: Border.all(
                    color: activeIndex == index
                        ? colors(context).primaryColor ??
                        EcommerceAppColor.primary
                        : colors(context).bodyTextColor!.withOpacity(0.5),
                  ),
                ),
                child: Center(
                  child: Text(
                    getTagTranslation(tag: tag),
                    style: textStyle.bodyTextSmall.copyWith(
                      color: activeIndex == index
                          ? colors(context).primaryColor ??
                          EcommerceAppColor.primary
                          : colors(context).bodyTextColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  String getTagTranslation({required String tag}) {
    switch (tag.toUpperCase()) {
      case 'HOME':
        return S.of(context).home;
      case 'OFFICE':
        return S.of(context).office;
      default:
        return S.of(context).other;
    }
  }
}


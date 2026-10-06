import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:flutter_sixvalley_ecommerce/data/model/response/service_model.dart';
import 'package:flutter_sixvalley_ecommerce/helper/price_converter.dart';
import 'package:flutter_sixvalley_ecommerce/helper/service_booking_price_helper.dart';
import 'package:flutter_sixvalley_ecommerce/main.dart';
import 'package:flutter_sixvalley_ecommerce/provider/profile_provider.dart';
import 'package:flutter_sixvalley_ecommerce/provider/splash_provider.dart';
import 'package:flutter_sixvalley_ecommerce/provider/wallet_transaction_provider.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_colors.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/amount_widget.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/animated_custom_dialog.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/app_card.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/button/custom_button.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/section_header.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/textfield/custom_textfield.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/show_custom_snakbar.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/checkout/widget/wallet_payment.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/payment/payment_screen.dart';
import 'package:flutter_sixvalley_ecommerce/helper/map_location_helper.dart';
import 'package:flutter_sixvalley_ecommerce/helper/image_pick_helper.dart';
// import 'package:google_maps_place_picker_mb/google_maps_place_picker.dart';
import 'package:flutter_sixvalley_ecommerce/provider/coupon_provider.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../data/model/response/time_slot_model.dart';
import '../../../localization/language_constrants.dart';
import '../../../provider/order_provider.dart';
import '../../../provider/plan_provider.dart';
import '../dashboard/dashboard_screen.dart';
import '../../../provider/theme_provider.dart';
import '../../../utill/app_constants.dart';
import '../../../utill/custom_themes.dart';
import '../../../utill/dimensions.dart';
import '../../../utill/images.dart';
import '../checkout/widget/custom_check_box.dart';
import '../home/home_screens.dart';

class ServiceFromScreen extends StatefulWidget {
  String? serviceId;
  String? sellerId;

  ServiceData? productModel;
  final bool onlyDigital;
  ServiceFromScreen(
      {Key? key,
      this.serviceId,
      this.sellerId,
      this.productModel,
      this.onlyDigital = false})
      : super(key: key);

  @override
  State<ServiceFromScreen> createState() => _ServiceFromScreenState();
}

class _ServiceFromScreenState extends State<ServiceFromScreen> {
  late Razorpay _razorpay;
  bool paymentSucess = false;

  final LayerLink _couponLayerLink = LayerLink();
  OverlayEntry? _couponOverlayEntry;
  bool _isCouponDropdownOpen = false;

  void _openCouponDropdown() {
    if (_isCouponDropdownOpen) {
      _closeCouponDropdown();
      return;
    }
    final couponList =
        Provider.of<CouponProvider>(context, listen: false).couponList;
    if (couponList.isEmpty) return;

    _isCouponDropdownOpen = true;
    _couponOverlayEntry = OverlayEntry(
      builder: (ctx) => GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: _closeCouponDropdown,
        child: Stack(
          children: [
            Positioned.fill(child: Container(color: Colors.transparent)),
            CompositedTransformFollower(
              link: _couponLayerLink,
              showWhenUnlinked: false,
              offset: const Offset(0, 52),
              child: Material(
                elevation: 6,
                borderRadius: BorderRadius.circular(8),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 220),
                  child: ListView.separated(
                    padding: EdgeInsets.zero,
                    shrinkWrap: true,
                    itemCount: couponList.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (_, i) {
                      final c = couponList[i];
                      final code = c['code']?.toString() ?? '';
                      final title = c['title']?.toString() ?? '';
                      final discount = c['discount'];
                      final discountType = c['discount_type']?.toString() ?? '';
                      final minPurchase = c['min_purchase'];
                      final discountStr = discountType == 'percent'
                          ? '$discount%'
                          : '₹$discount';
                      return InkWell(
                        onTap: () {
                          _controller.text = code;
                          _closeCouponDropdown();
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                          child: Row(
                            children: [
                              const Icon(Icons.local_offer,
                                  size: 18, color: Color(0xffFF3030)),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '$title  •  $code',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 13),
                                    ),
                                    Text(
                                      'Discount: $discountStr   Min: ₹$minPurchase',
                                      style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.grey[600]),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    Overlay.of(context).insert(_couponOverlayEntry!);
  }

  void _closeCouponDropdown() {
    _couponOverlayEntry?.remove();
    _couponOverlayEntry = null;
    _isCouponDropdownOpen = false;
  }

  @override
  void initState() {
    super.initState();
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<CouponProvider>(context, listen: false)
          .removePrevCouponData();
      Provider.of<CouponProvider>(context, listen: false).fetchCouponList();
      _prefillAddressFromProfile();
    });
  }

  void _prefillAddressFromProfile() {
    final user =
        Provider.of<ProfileProvider>(context, listen: false).userInfoModel;
    if (user == null || addressController.text.isNotEmpty) return;

    if (user.address?.isNotEmpty == true) {
      addressController.text = user.address!;
    }
    state = user.state;
    city = user.city;
    area = user.area;
    pincode = user.zipcode;
    lat = double.tryParse(user.lat ?? '');
    long = double.tryParse(user.long ?? '');
    if (mounted) setState(() {});
  }

  Future<void> _openAddressMapPicker() async {
    FocusScope.of(context).unfocus();
    await MapLocationHelper.openPicker(
      context,
      lat: lat,
      lng: long,
      existingAddress: addressController.text,
      autoFillIfEmpty: false,
      onPicked: (picked) {
        setState(() {
          state = picked.state;
          city = picked.city;
          area = picked.area;
          pincode = picked.pincode;
          addressController.text = picked.formattedAddress;
          lat = picked.lat;
          long = picked.lng;
        });
        _addressFieldKey.currentState?.didChange(picked.formattedAddress);
      },
    );
  }

  @override
  void dispose() {
    _closeCouponDropdown();
    _razorpay.clear();
    super.dispose();
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    log('Success Response:  $response');
    Fluttertoast.showToast(
        msg: "SUCCESS: ${response.paymentId}", toastLength: Toast.LENGTH_SHORT);
    paymentSucess = true;

    setState(() {});
    bookServiceApi(
      isPaid: true,
      paymentMethod: 'razor_pay',
      transaction_id: response.paymentId.toString(),
      paidAmount: _formatPayableAmount(),
    );
    print("anjali plan id__________}");
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    log('Error Response: ${response.code} - ${response.message}');
    paymentSucess = false;
    Fluttertoast.showToast(
      msg: "ERROR: ${response.code} - ${response.message}",
      toastLength: Toast.LENGTH_SHORT,
    );
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    log('External SDK Response:  $response');
    Fluttertoast.showToast(
        msg: "EXTERNAL_WALLET: ${response.walletName}",
        toastLength: Toast.LENGTH_SHORT);
  }

  Future<void> openRazorpay(String? amount) async {
    final payable = double.tryParse(amount ?? '') ?? _totalPayable;
    var options = {
      'key': 'rzp_test_UUBtmcArqOLqIY',
      'amount': (payable * 100).round(),
      'description': 'EJY',
      'prefill': {'contact': '8888888888', 'email': 'test@razorpay.com'},
    };
    try {
      _razorpay.open(options);
    } catch (e) {
      debugPrint('Error--------: ${e}');
    }
  }

  TimeSlotData? timeSlot;
  double? lat;
  double? long;
  String? state;
  String? city;
  String? area;
  String? pincode;
  final TextEditingController _controller = TextEditingController();
  double _order = 0;
  double? _couponDiscount;
  bool? _digitalPayment;
  bool? _cod;

  DateTime? selectedDate;
  TimeOfDay? selectedTime;

  DateTime? alternateSelectedDate;
  TimeOfDay? alternateSelectedTime;
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
      });
      getSlots();
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: selectedTime ?? TimeOfDay.now(),
    );
    if (picked != null && picked != selectedTime) {
      setState(() {
        selectedTime = picked;
      });
    }
  }

  String _formatDate() {
    if (selectedDate == null) return 'Select Date';
    return DateFormat('yyyy-MM-dd').format(selectedDate!);
  }

  String _formatTime() {
    if (selectedTime == null) return 'Select Time';
    final now = DateTime.now();
    final dt = DateTime(
      now.year,
      now.month,
      now.day,
      selectedTime!.hour,
      selectedTime!.minute,
    );
    return DateFormat('HH:mm:ss').format(dt);
  }

  List<XFile> _images = [];
  final ImagePicker _picker = ImagePicker();

  Future<void> _selectImages() async {
    try {
      final List<XFile> selectedImages = await ImagePickHelper.pickMultiImage(
          maxWidth: 400, maxHeight: 400, imageQuality: 100);
      setState(() {
        _images.addAll(selectedImages);
      });
    } catch (e) {
      print('Error picking images: $e');
    }
  }

  void _removeImage(int index) {
    setState(() {
      _images.removeAt(index);
    });
  }

  TextEditingController noteController = TextEditingController();
  TextEditingController nameController = TextEditingController();
  TextEditingController mobileController = TextEditingController();
  TextEditingController alternateMobileController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController addressController = TextEditingController();
  final _formKey = GlobalKey<FormState>(); // Form key for validation
  final _addressFieldKey = GlobalKey<FormFieldState<String>>();

  @override
  Widget build(BuildContext context) {
    print(
        "jhgjjjjjfhj${PaymentMethod} ddassss ${_digitalPayment} asadad ${_cod} asddsdadwqdw ${widget.onlyDigital}");
    List<PaymentMethod> paymentMethods = [
      // if ((_cod ?? false) && !widget.onlyDigital)
      PaymentMethod('cash_on_delivery', Images.cod),
      // if ((_digitalPayment ?? false) &&
      //     (Provider.of<SplashProvider>(context, listen: false)
      //             .configModel
      //             ?.paymentMethods
      //             ?.razorPay ??
      //         false))
      PaymentMethod('razor_pay', Images.razorpay),
      // if ((_digitalPayment ?? false) &&
      //     (Provider.of<SplashProvider>(context, listen: false)
      //             .configModel
      //             ?.walletStatus ==
      //         1))
      PaymentMethod('wallet', Images.walletPay),
    ];

    return SafeArea(
      top: false,
      bottom: true,
      child: Scaffold(
        backgroundColor: AppColors.background(context),
        appBar: AppBar(
          titleSpacing: 0,
          title: Row(children: [
            IconButton(
              tooltip: 'Home',
              onPressed: () {
                Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => HomePage(),
                    ));
              },
              icon: const Icon(Icons.home_rounded, color: Colors.white, size: 22),
            ),
            Text(
              'Book Service',
              style: AppTextStyles.titleLarge.copyWith(color: Colors.white),
            ),
          ]),
          automaticallyImplyLeading: false,
          elevation: 0,
          backgroundColor: Theme.of(context).primaryColor,
          foregroundColor: Colors.white,
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SectionHeader(
                    title: 'Contact Details',
                    padding: EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
                  ),
                  // Name Field
                  TextFormField(
                    controller: nameController,
                    maxLines: 1,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter your name';
                      }
                      return null;
                    },
                    decoration: appInputDecoration(
                      context,
                      hintText: 'Name',
                      prefixIcon: const Icon(Icons.person_outline_rounded),
                    ),
                  ),
                  const SizedBox(height: 15),

                  // Email Field
                  TextFormField(
                    controller: emailController,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter your email';
                      }
                      final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
                      if (!emailRegex.hasMatch(value)) {
                        return 'Please enter a valid email';
                      }
                      return null;
                    },
                    decoration: appInputDecoration(
                      context,
                      hintText: 'Email',
                      prefixIcon: const Icon(Icons.email_outlined),
                    ),
                  ),
                  const SizedBox(height: 15),

                  // Mobile Field
                  TextFormField(
                    maxLength: 10,
                    keyboardType: TextInputType.number,
                    controller: mobileController,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter your mobile number';
                      }
                      if (value.length != 10) {
                        return 'Mobile number must be 10 digits';
                      }
                      return null;
                    },
                    decoration: appInputDecoration(
                      context,
                      hintText: 'Mobile',
                      prefixIcon: const Icon(Icons.phone_outlined),
                    ).copyWith(counterText: ''),
                  ),
                  const SizedBox(height: 15),

                  // Alternate Mobile Field
                  TextFormField(
                    maxLength: 10,
                    keyboardType: TextInputType.number,
                    controller: alternateMobileController,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter your mobile number';
                      }
                      if (value.length != 10) {
                        return 'Mobile number must be 10 digits';
                      }
                      return null;
                    },
                    decoration: appInputDecoration(
                      context,
                      hintText: 'Alternate Mobile No.',
                      prefixIcon: const Icon(Icons.phone_iphone_rounded),
                    ).copyWith(counterText: ''),
                  ),
                  const SizedBox(height: 15),

                  // Address Field (tap opens map picker)
                  FormField<String>(
                    key: _addressFieldKey,
                    initialValue: addressController.text,
                    validator: (_) {
                      if (addressController.text.trim().isEmpty) {
                        return 'Please enter your address';
                      }
                      return null;
                    },
                    builder: (field) {
                      final addressText = addressController.text.trim();
                      return InkWell(
                        onTap: _openAddressMapPicker,
                        borderRadius:
                            BorderRadius.circular(Dimensions.radiusDefault),
                        child: InputDecorator(
                          isEmpty: addressText.isEmpty,
                          decoration: appInputDecoration(
                            context,
                            hintText: 'Address',
                            prefixIcon: const Icon(Icons.location_on_outlined),
                            suffixIcon: Icon(Icons.map_outlined,
                                color: Theme.of(context).primaryColor),
                          ).copyWith(errorText: field.errorText),
                          child: Text(
                            addressText,
                            style: AppTextStyles.bodyLarge.copyWith(
                              color: AppColors.textPrimary(context),
                            ),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: Dimensions.paddingSizeDefault),
                  const SectionHeader(
                    title: 'Select Time Slot',
                    padding: EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
                  ),

                  Material(
                    color: AppColors.surfaceVariant(context),
                    borderRadius:
                        BorderRadius.circular(Dimensions.radiusDefault),
                    child: InkWell(
                      borderRadius:
                          BorderRadius.circular(Dimensions.radiusDefault),
                      onTap: () {
                        _selectDate(context);
                      },
                      child: Container(
                        height: 52,
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(
                                Dimensions.radiusDefault),
                            border:
                                Border.all(color: AppColors.outline(context))),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Row(
                          children: [
                            Icon(Icons.calendar_month_outlined,
                                color: Theme.of(context).primaryColor),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                  selectedDate == null
                                      ? 'Select Date'
                                      : _formatDate(),
                                  style: AppTextStyles.bodyLarge.copyWith(
                                    color: selectedDate == null
                                        ? AppColors.textMuted(context)
                                        : AppColors.textPrimary(context),
                                    fontWeight: FontWeight.w500,
                                  )),
                            ),
                            Icon(Icons.keyboard_arrow_down_rounded,
                                color: AppColors.textMuted(context)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  timeSlotList.isEmpty
                      ? Container(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppColors.surface(context),
                            borderRadius: BorderRadius.circular(
                                Dimensions.radiusDefault),
                            border:
                                Border.all(color: AppColors.outline(context)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.schedule_rounded,
                                  size: 18,
                                  color: AppColors.textMuted(context)),
                              const SizedBox(width: 6),
                              Text(
                                'No Slot',
                                style: AppTextStyles.bodyMedium.copyWith(
                                    color: AppColors.textSecondary(context)),
                              ),
                            ],
                          ),
                        )
                      : SizedBox(
                          height: 72,
                          child: ListView.separated(
                            shrinkWrap: true,
                            scrollDirection: Axis.horizontal,
                            itemCount: timeSlotList?.length ?? 0,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 10),
                            itemBuilder: (context, index) {
                              final isBooked = timeSlotList?[index]
                                      .isBooked
                                      .toString() ==
                                  '1';
                              final isSelected = !isBooked &&
                                  timeSlot?.slotId.toString() ==
                                      timeSlotList?[index].slotId.toString();
                              final Color fg = isBooked
                                  ? AppColors.textMuted(context)
                                  : isSelected
                                      ? Colors.white
                                      : AppColors.textPrimary(context);
                              return InkWell(
                                  borderRadius: BorderRadius.circular(
                                      Dimensions.radiusDefault),
                                  onTap: () {
                                    if (isBooked) {
                                      Fluttertoast.showToast(
                                          msg: 'Slot Already Booked');
                                    } else {
                                      timeSlot = timeSlotList?[index];
                                      setState(() {});
                                    }
                                  },
                                  child: AnimatedContainer(
                                    duration:
                                        const Duration(milliseconds: 200),
                                    width: 104,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(
                                          Dimensions.radiusDefault),
                                      color: isBooked
                                          ? AppColors.surfaceVariant(context)
                                          : isSelected
                                              ? Theme.of(context).primaryColor
                                              : AppColors.surface(context),
                                      border: Border.all(
                                        color: isSelected
                                            ? Theme.of(context).primaryColor
                                            : AppColors.outline(context),
                                      ),
                                    ),
                                    child: Center(
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            timeSlotList[index]
                                                    .fromTimeDisplay ??
                                                timeSlotList[index].fromTime ??
                                                '',
                                            style: AppTextStyles.labelMedium
                                                .copyWith(
                                              color: fg,
                                              decoration: isBooked
                                                  ? TextDecoration.lineThrough
                                                  : null,
                                            ),
                                          ),
                                          Text('To',
                                              style: AppTextStyles.caption
                                                  .copyWith(color: fg)),
                                          Text(
                                            timeSlotList[index]
                                                    .toTimeDisplay ??
                                                timeSlotList[index].toTime ??
                                                '',
                                            style: AppTextStyles.labelMedium
                                                .copyWith(
                                              color: fg,
                                              decoration: isBooked
                                                  ? TextDecoration.lineThrough
                                                  : null,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ));
                            },
                          ),
                        ),
                  const SizedBox(
                    height: 20,
                  ),
                  // InkWell(
                  //   onTap: () {
                  //     _selectTime(context);
                  //   },
                  //   child: Container(
                  //     height: 50,
                  //     decoration: BoxDecoration(
                  //         color: ColorResources.lightSkyBlue.withOpacity(.3),
                  //         borderRadius: BorderRadius.circular(10),
                  //         border: Border.all(color: ColorResources.black)),
                  //     width: MediaQuery.sizeOf(context).width,
                  //     child: Row(
                  //       children: [
                  //         const SizedBox(
                  //           width: 10,
                  //         ),
                  //         Icon(Icons.access_time_outlined),
                  //         const SizedBox(
                  //           width: 10,
                  //         ),
                  //         Text(
                  //           selectedTime == null
                  //               ? 'Select Time'
                  //               : _formatTime(),
                  //           style: TextStyle(
                  //               color: Colors.grey,
                  //               fontWeight: FontWeight.bold),
                  //         ),
                  //       ],
                  //     ),
                  //   ),
                  // ),
                  const SizedBox(height: Dimensions.paddingSizeDefault),
                  const SectionHeader(
                    title: 'Note',
                    padding: EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
                  ),
                  TextFormField(
                    controller: noteController,
                    maxLines: 4,
                    decoration: appInputDecoration(
                      context,
                      hintText: 'Enter Note',
                    ),
                  ),
                  const SizedBox(height: Dimensions.paddingSizeLarge),

                  Padding(
                    padding: const EdgeInsets.only(
                        bottom: Dimensions.paddingSizeDefault),
                    child: Container(
                      height: 52,
                      width: MediaQuery.of(context).size.width,
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                          color: AppColors.primarySoft(context),
                          borderRadius: BorderRadius.circular(
                              Dimensions.radiusDefault),
                          border: Border.all(
                              color: Theme.of(context)
                                  .primaryColor
                                  .withValues(alpha: 0.35))),
                      child: Row(children: [
                        Expanded(
                          child: CompositedTransformTarget(
                            link: _couponLayerLink,
                            child: SizedBox(
                              height: 50,
                              child: Padding(
                                padding: const EdgeInsets.only(
                                    left: Dimensions.paddingSizeSmall,
                                    bottom: 5),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: TextField(
                                        controller: _controller,
                                        decoration: InputDecoration(
                                          hintText: 'Have a coupon?',
                                          hintStyle: titilliumRegular.copyWith(
                                              color: AppColors.textMuted(
                                                  context),
                                              fontSize:
                                                  Dimensions.fontSizeDefault),
                                          filled: false,
                                          border: InputBorder.none,
                                          enabledBorder: InputBorder.none,
                                          focusedBorder: InputBorder.none,
                                          icon: Icon(
                                              Icons.local_offer_outlined,
                                              size: 20,
                                              color: Theme.of(context)
                                                  .primaryColor),
                                        ),
                                      ),
                                    ),
                                    Consumer<CouponProvider>(
                                      builder: (_, cp, __) => cp.isListLoading
                                          ? const Padding(
                                              padding:
                                                  EdgeInsets.only(right: 8),
                                              child: SizedBox(
                                                  width: 16,
                                                  height: 16,
                                                  child:
                                                      CircularProgressIndicator(
                                                          strokeWidth: 2)),
                                            )
                                          : cp.couponList.isEmpty
                                              ? const SizedBox.shrink()
                                              : GestureDetector(
                                                  onTap: _openCouponDropdown,
                                                  child: Padding(
                                                    padding:
                                                        const EdgeInsets.only(
                                                            right: 8),
                                                    child: Icon(
                                                      _isCouponDropdownOpen
                                                          ? Icons.arrow_drop_up
                                                          : Icons
                                                              .arrow_drop_down,
                                                      color: Theme.of(context)
                                                          .primaryColor,
                                                    ),
                                                  ),
                                                ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: Dimensions.paddingSizeSmall),
                        !Provider.of<CouponProvider>(context).isLoading
                            ? InkWell(
                                onTap: () {
                                  if (_controller.text.isNotEmpty) {
                                    Provider.of<CouponProvider>(context,
                                            listen: false)
                                        .initCoupon(
                                            context,
                                            _controller.text,
                                            _servicePrice);
                                  }
                                },
                                child: Container(
                                    width: 96,
                                    height: 52,
                                    color: Theme.of(context).primaryColor,
                                    child: Center(
                                        child: Text(
                                      getTranslated('APPLY', context)!,
                                      style: AppTextStyles.labelLarge
                                          .copyWith(color: Colors.white),
                                    ))),
                              )
                            : Padding(
                                padding: const EdgeInsets.all(
                                    Dimensions.paddingSizeSmall),
                                child: SizedBox(
                                    width: 30,
                                    height: 30,
                                    child: CircularProgressIndicator(
                                        valueColor: AlwaysStoppedAnimation<
                                                Color>(
                                            Theme.of(context).primaryColor))),
                              ),
                      ]),
                    ),
                  ),

                  const SizedBox(
                    height: Dimensions.paddingSizeSmall,
                  ),

                  SectionHeader(
                    title: getTranslated('order_summary', context)!,
                    padding: const EdgeInsets.only(
                        bottom: Dimensions.paddingSizeSmall),
                  ),
                  // Total bill
                  AppCard(
                    padding: const EdgeInsets.symmetric(
                        horizontal: Dimensions.paddingSizeDefault,
                        vertical: Dimensions.paddingSizeSmall),
                    child: Consumer<OrderProvider>(
                      builder: (context, order, child) {
                        _couponDiscount =
                            Provider.of<CouponProvider>(context).discount ?? 0;

                        final summary = _priceSummary();
                        final subTotal = summary.subTotal;
                        final productDiscount = summary.discount;
                        final taxAmount = summary.tax;
                        final totalPayable = summary.totalPayable;

                        return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AmountWidget(
                                  title: getTranslated('sub_total', context),
                                  amount: PriceConverter.convertPrice(
                                      context, subTotal)),
                              AmountWidget(
                                  title: getTranslated('DISCOUNT', context),
                                  amount: PriceConverter.convertPrice(
                                      context, productDiscount)),
                              AmountWidget(
                                  title: summary.taxLineTitle(context),
                                  amount: PriceConverter.convertPrice(
                                      context, taxAmount)),
                              AmountWidget(
                                  title:
                                      getTranslated('coupon_voucher', context),
                                  amount: PriceConverter.convertPrice(
                                      context, _couponDiscount)),
                              Divider(
                                  height: 12,
                                  color: AppColors.outline(context)),
                              AmountWidget(
                                  title:
                                      getTranslated('TOTAL_PAYABLE', context),
                                  amount: PriceConverter.convertPrice(
                                      context, totalPayable)),
                            ]);
                      },
                    ),
                  ),

                  const SizedBox(
                    height: Dimensions.paddingSizeSmall,
                  ),
                  // Payment Method — COD, Razorpay, Wallet (vertical, no scroll)
                  SectionHeader(
                    title: getTranslated('payment_method', context)!,
                    padding: const EdgeInsets.only(
                        top: Dimensions.paddingSizeSmall,
                        bottom: Dimensions.paddingSizeSmall),
                  ),
                  AppCard(
                    padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ...List.generate(paymentMethods.length, (index) {
                          return CustomCheckBox(
                            index: index,
                            icon: paymentMethods[index].image,
                            fullWidth: true,
                          );
                        }),
                      ],
                    ),
                  ),

                  SizedBox(
                    height: 20,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () {
                          _selectImages();
                        },
                        icon: const Icon(Icons.add_photo_alternate_outlined,
                            size: 20),
                        label: const Text('Add Images'),
                      ),
                    ],
                  ),
                  if (_images.isNotEmpty)
                    SizedBox(
                      height: 130,
                      child: ListView.builder(
                        shrinkWrap: true,
                        scrollDirection: Axis.horizontal,
                        itemCount: _images.length,
                        itemBuilder: (context, index) {
                          return Stack(
                            alignment: Alignment.topRight,
                            children: [
                              Container(
                                margin: const EdgeInsets.all(8.0),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(
                                      Dimensions.radiusDefault),
                                  child: Image.file(
                                    File(_images[index].path),
                                    width: 150,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                              IconButton(
                                icon: Container(
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.cancel,
                                    color: AppColors.error,
                                  ),
                                ),
                                onPressed: () => _removeImage(index),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  const SizedBox(
                    height: 28,
                  ),
                  Consumer<OrderProvider>(builder: (context, order, child) {
                    return CustomButton(
                        buttonText: 'Book Now',
                        radius: Dimensions.radiusDefault,
                        isLoading: isLoading,
                        onTap: () async {
                          if (_formKey.currentState!.validate()) {
                            if (selectedDate == null) {
                              Fluttertoast.showToast(msg: 'Please Select Date');
                            } else if (timeSlot == null) {
                              Fluttertoast.showToast(
                                  msg: 'Please Select TimeSlot');
                            } else if (noteController.text.trim().isEmpty) {
                              Fluttertoast.showToast(msg: 'Please Enter Note');
                            } else {
                              if (paymentMethods[order.paymentMethodIndex]
                                      .name ==
                                  'cash_on_delivery') {
                                bookServiceApi(
                                  isPaid: false,
                                  paymentMethod: 'cash_on_delivery',
                                  paidAmount: _formatPayableAmount(),
                                );
                              } else if (paymentMethods[
                                          order.paymentMethodIndex]
                                      .name ==
                                  'wallet') {
                                await Provider.of<WalletTransactionProvider>(
                                        context,
                                        listen: false)
                                    .getTransactionList(context, 1,
                                        reload: true);
                                if (!context.mounted) return;
                                showAnimatedDialog(
                                  context,
                                  Consumer<WalletTransactionProvider>(
                                    builder: (context, walletTransaction, _) {
                                      return WalletPayment(
                                        currentBalance: walletTransaction
                                            .displayWalletBalance,
                                        orderAmount: _totalPayable,
                                        onTap: () {
                                          final walletBal = walletTransaction
                                              .displayWalletBalance;

                                          if (walletBal < _totalPayable) {
                                            showCustomSnackBar(
                                              getTranslated(
                                                  'insufficient_balance',
                                                  context),
                                              context,
                                              isToaster: true,
                                            );
                                          } else {
                                            Navigator.pop(context);

                                            bookServiceApi(
                                              isPaid: true,
                                              paymentMethod: 'wallet',
                                              walletAmount:
                                                  _formatPayableAmount(),
                                              paidAmount:
                                                  _formatPayableAmount(),
                                            );
                                          }
                                        },
                                      );
                                    },
                                  ),
                                  dismissible: false,
                                  isFlip: true,
                                );
                              } else {
                                String userID =
                                    await Provider.of<ProfileProvider>(
                                  context,
                                  listen: false,
                                ).getUserInfo(context);

                                openRazorpay(_formatPayableAmount());
                              }
                            }
                          }
                        });
                  }),
                  SizedBox(
                    height: 20,
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  bool isLoading = false;

  ServiceBookingPriceSummary _priceSummary() {
    return ServiceBookingPriceSummary.fromServiceData(
      context,
      widget.productModel,
      couponDiscount: _couponDiscount ?? 0,
    );
  }

  double get _servicePrice => _priceSummary().priceAfterDiscount;

  double get _totalPayable => _priceSummary().totalPayable;

  String _formatPayableAmount() {
    final decimals = Provider.of<SplashProvider>(context, listen: false)
            .configModel
            ?.decimalPointSetting ??
        2;
    return _totalPayable.toStringAsFixed(decimals);
  }

  Future<void> bookServiceApi(
      {required bool isPaid,
      required String paymentMethod,
      String? walletAmount,
      String? transaction_id,
      required String paidAmount}) async {
    isLoading = true;
    setState(() {});

    final sharedPreferences = await SharedPreferences.getInstance();
    String? token = sharedPreferences.getString(AppConstants.token);

    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse(
          '${AppConstants.baseUrl}/api/v1/customer/booking/services-booking',
        ),
      );
      request.headers.addAll({
        'Authorization': 'Bearer $token',
      });
      request.fields.addAll({
        'service_id': widget.serviceId ?? '',
        'seller_id': widget.sellerId ?? '',
        'booking_name': nameController.text,
        'booking_email': emailController.text,
        'booking_mobile': mobileController.text,
        'alternate_mobile': alternateMobileController.text,
        'booking_address': addressController.text,
        'pincode': pincode.toString(),
        'area': area.toString(),
        'city': city.toString(),
        'state': state.toString(),
        'comment': noteController.text,
        'booking_datetime': _formatDate().toString(),
        // 'alternate_datetime': '${_formatDate()} ${_formatTime()}',
        'paid_amount': paidAmount,
        'latitude': lat.toString(),
        'longitude': long.toString(),
        'is_paid': isPaid ? '1' : '0',
        'slot_id': timeSlot?.slotId.toString() ?? '',
        'coupon_code': (_couponDiscount != null && _couponDiscount! > 0)
            ? _controller.text
            : '',
        'coupon_amount': (_couponDiscount ?? 0).toString(),
        'payment_method': paymentMethod,
        'wallet_amount': walletAmount ?? '0',
      });

      if (transaction_id != null) {
        request.fields['transaction_id'] = transaction_id;
      }
      for (int i = 0; i < _images.length; i++) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'images[]',
            _images[i].path,
          ),
        );
      }
      print("servicebooking____________${request.fields}");
      final response = await request.send();

      if (response.statusCode == 200) {
        final responseBody = await response.stream.bytesToString();
        final responseJson = jsonDecode(responseBody);

        if (responseJson['status'] == true) {
          Fluttertoast.showToast(msg: responseJson['message']);
          await Provider.of<PlanProvider>(context, listen: false)
              .initServiceHistoryList(context);
          if (!mounted) return;
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (_) => const DashBoardScreen(
                initialPageIndex: DashBoardScreen.servicesTabIndex,
              ),
            ),
            (route) => false,
          );
        } else {
          Fluttertoast.showToast(msg: responseJson['message']);
        }
      } else {
        print('Error: ${response.reasonPhrase}');
      }
    } catch (e) {
      print('Exception: $e');
    } finally {
      isLoading = false;
      setState(() {});
    }
  }

  List<TimeSlotData> timeSlotList = [];
  Future<void> getSlots() async {
    timeSlot = null;
    timeSlotList = []; // CLEAR FIRST
    isLoading = true;
    setState(() {});

    final sharedPreferences = await SharedPreferences.getInstance();
    String? token = sharedPreferences.getString(AppConstants.token);

    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse(
            '${AppConstants.baseUrl}/api/v1/customer/booking/get_timeslots'),
      );

      request.headers.addAll({
        'Authorization': 'Bearer $token',
      });

      request.fields.addAll({
        'service_id': widget.serviceId ?? '',
        'date':
            _formatDate(), // selectedDate null nahi hoga kyunki getSlots date select ke baad call hota hai
      });

      print('SLOTS REQUEST: ${request.fields}'); // DEBUG

      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      print('SLOTS RESPONSE: $responseBody'); // DEBUG

      if (response.statusCode == 200) {
        final responseJson = jsonDecode(responseBody);

        if (responseJson['status'] == true) {
          timeSlotList = (responseJson['data'] as List)
              .map((e) => TimeSlotData.fromJson(e))
              .toList();

          print('SLOTS COUNT: ${timeSlotList.length}'); // DEBUG
          setState(() {});
        } else {
          Fluttertoast.showToast(msg: responseJson['message']);
        }
      } else {
        print('SLOTS ERROR: ${response.reasonPhrase}');
      }
    } catch (e) {
      print('SLOTS EXCEPTION: $e');
    } finally {
      isLoading = false;
      setState(() {});
    }
  }
}

class PaymentMethod {
  String name;
  String image;
  PaymentMethod(this.name, this.image);
}

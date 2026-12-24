import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
// import 'package:flutter_html_to_pdf/flutter_html_to_pdf.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/response/user_info_model.dart';

import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/main.dart';
import 'package:flutter_sixvalley_ecommerce/provider/auth_provider.dart';
import 'package:flutter_sixvalley_ecommerce/provider/profile_provider.dart';
import 'package:flutter_sixvalley_ecommerce/provider/splash_provider.dart';
import 'package:flutter_sixvalley_ecommerce/provider/theme_provider.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_colors.dart';
import 'package:flutter_sixvalley_ecommerce/utill/color_resources.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/app_state_views.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/utill/images.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/animated_custom_dialog.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/button/custom_button.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/textfield/custom_password_textfield.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/textfield/custom_textfield.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/more/widget/sign_out_confirmation_dialog.dart';
import 'package:flutter_sixvalley_ecommerce/helper/map_location_helper.dart';
import 'package:flutter_sixvalley_ecommerce/helper/image_pick_helper.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
// import 'package:google_maps_place_picker_mb/google_maps_place_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
// import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
// import 'package:share/share.dart';

import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../data/model/response/restricted_zip_model.dart';
import '../../../downloads_path_provider_28.dart';
import '../../../provider/location_provider.dart';
import '../../basewidget/show_custom_snakbar.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  ProfileScreenState createState() => ProfileScreenState();
}

class ProfileScreenState extends State<ProfileScreen> {
  final FocusNode _fNameFocus = FocusNode();
  final FocusNode _lNameFocus = FocusNode();
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _referalFocus = FocusNode();
  final FocusNode _phoneFocus = FocusNode();
  final FocusNode _zipNode = FocusNode();
  final FocusNode _addressFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();
  final FocusNode _confirmPasswordFocus = FocusNode();
  bool _isProgress = false;
  final ScrollController _scrollController = ScrollController();
  String? _fNameError;
  String? _lNameError;
  String? _addressError;
  String? _passwordError;
  String? _confirmPasswordError;
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _referalController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final TextEditingController _zipCodeController = TextEditingController();
  final TextEditingController _latController = TextEditingController();
  final TextEditingController _longController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _areaController = TextEditingController();

  final TextEditingController _stateController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();

  String? lat;
  String? long;
  File? file;
  final picker = ImagePicker();
  final GlobalKey<ScaffoldMessengerState> _scaffoldKey =
      GlobalKey<ScaffoldMessengerState>();

  void _choose() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(Dimensions.radiusExtraLarge)),
      ),
      builder: (BuildContext ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.outline(ctx),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                leading:
                    const Icon(Icons.photo_camera, color: Color(0xffFF3030)),
                title: const Text('Camera'),
                onTap: () {
                  Navigator.of(ctx).pop();
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading:
                    const Icon(Icons.photo_library, color: Color(0xffFF3030)),
                title: const Text('Gallery'),
                onTap: () {
                  Navigator.of(ctx).pop();
                  _pickImage(ImageSource.gallery);
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await ImagePickHelper.pickImage(
        source: source, imageQuality: 50, maxHeight: 500, maxWidth: 500);
    if (pickedFile != null) {
      setState(() {
        file = File(pickedFile.path);
      });
    } else {
      if (kDebugMode) print('No image selected.');
    }
  }

  static final RegExp _nameRegex = RegExp(r"^[a-zA-Z][a-zA-Z .'-]*$");

  String? _validateName(String value, String label) {
    if (value.isEmpty) return '$label is required';
    if (value.length < 2) return '$label must be at least 2 characters';
    if (value.length > 50) return '$label must be at most 50 characters';
    if (!_nameRegex.hasMatch(value)) {
      return '$label can contain only letters';
    }
    return null;
  }

  bool _validateForm() {
    final password = _passwordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();
    setState(() {
      _fNameError =
          _validateName(_firstNameController.text.trim(), 'First name');
      _lNameError = _validateName(_lastNameController.text.trim(), 'Last name');
      _addressError = _addressController.text.trim().isEmpty
          ? 'Please select your address'
          : null;
      _passwordError = password.isNotEmpty && password.length < 6
          ? 'Password must be at least 6 characters'
          : null;
      _confirmPasswordError = password.isEmpty && confirmPassword.isEmpty
          ? null
          : confirmPassword.isEmpty
              ? 'Please re-enter your password'
              : password != confirmPassword
                  ? 'Passwords do not match'
                  : null;
    });

    final topError =
        _fNameError != null || _lNameError != null || _addressError != null;
    final bottomError = _passwordError != null || _confirmPasswordError != null;
    if (topError || bottomError) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          topError ? 0 : _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
      return false;
    }
    return true;
  }

  Widget _fieldLabel(IconData icon, String text, {bool required = false}) {
    return Row(
      children: [
        Icon(icon, color: Theme.of(context).primaryColor, size: 20),
        const SizedBox(width: Dimensions.marginSizeExtraSmall),
        Flexible(
          child: Text.rich(
            TextSpan(
              text: text,
              children: [
                if (required)
                  TextSpan(
                    text: ' *',
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                        fontWeight: FontWeight.bold),
                  ),
              ],
            ),
            style: titilliumRegular,
          ),
        ),
      ],
    );
  }

  _updateUserAccount() async {
    FocusScope.of(context).unfocus();
    if (!_validateForm()) return;

    UserInfoModel updateUserInfoModel =
        Provider.of<ProfileProvider>(context, listen: false).userInfoModel!;
    updateUserInfoModel.method = 'put';
    updateUserInfoModel.fName = _firstNameController.text.trim();
    updateUserInfoModel.lName = _lastNameController.text.trim();
    updateUserInfoModel.phone = _phoneController.text;
    updateUserInfoModel.zipcode = _zipCodeController.text;
    updateUserInfoModel.state = _stateController.text;
    updateUserInfoModel.city = _cityController.text;
    updateUserInfoModel.area = _areaController.text;
    updateUserInfoModel.address = _addressController.text;
    updateUserInfoModel.lat = _latController.text;
    updateUserInfoModel.long = _longController.text;
    String pass = _passwordController.text.trim();

    final response = await Provider.of<ProfileProvider>(context, listen: false)
        .updateUserInfo(
      updateUserInfoModel,
      pass,
      file,
      Provider.of<AuthProvider>(context, listen: false).getUserToken(),
    );
    if (!mounted) return;
    if (response.isSuccess) {
      await Provider.of<ProfileProvider>(context, listen: false)
          .getUserInfo(context);
      if (!mounted) return;
      showCustomSnackBarTop('Profile updated successfully', context,
          isError: false);
      Navigator.of(context).pop();
    } else {
      showCustomSnackBarTop(response.message, context);
    }
  }

  @override
  void initState() {
    super.initState();
    // Immediately fill controllers from already-loaded userInfoModel
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fillControllersFromProfile();
      // Also load zip list and select the matched zip
      Provider.of<LocationProvider>(context, listen: false)
          .getRestrictedZipCode(context)
          .then((_) {
        if (!mounted) return;
        try {
          final zipList = Provider.of<LocationProvider>(context, listen: false)
              .registerZipList;
          final userZip = Provider.of<ProfileProvider>(context, listen: false)
              .userInfoModel
              ?.zipcode;
          final registerZipModel = zipList.firstWhere(
            (element) => element.zipcode == userZip,
            orElse: () => RegisterZipModel(),
          );
          if (registerZipModel.zipcode != null) {
            Provider.of<LocationProvider>(context, listen: false)
                .setZipCodeSelected(registerZipModel);
          }
        } catch (_) {}
      });
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _fillControllersFromProfile() {
    final data = Provider.of<ProfileProvider>(context, listen: false);
    if (data.userInfoModel == null) return;
    _firstNameController.text = data.userInfoModel!.fName ?? '';
    _lastNameController.text = data.userInfoModel!.lName ?? '';
    _emailController.text = data.userInfoModel!.email ?? '';
    _referalController.text = data.userInfoModel!.referral_code ?? '';
    _phoneController.text = data.userInfoModel!.phone ?? '';
    _zipCodeController.text = data.userInfoModel!.zipcode ?? '';
    _stateController.text = data.userInfoModel!.state ?? '';
    _cityController.text = data.userInfoModel!.city ?? '';
    _addressController.text = data.userInfoModel!.address ?? '';
    _latController.text = data.userInfoModel!.lat ?? '';
    _longController.text = data.userInfoModel!.long ?? '';
    _areaController.text = data.userInfoModel!.area ?? '';
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      bottom: true,
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: AppColors.background(context),
        body: Consumer<ProfileProvider>(
          builder: (context, profile, child) {
            // Provider.of<
            //     LocationProvider>(
            //     context,
            //     listen: false)
            //     .setZipCodeSelected(registerZipModel)
            if (kDebugMode) {
              print('wallet amount===>${profile.userInfoModel!.walletBalance}');
            }
            print(
                'jjjjjjjjjjjjjjjjjjjjjjjjjj:_____${Provider.of<SplashProvider>(context, listen: false).baseUrls!.customerImageUrl}/${profile.userInfoModel!.image}______');

            return Stack(
              clipBehavior: Clip.none,
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 100),
                  child: Image.asset(
                    Images.toolbarBackground,
                    fit: BoxFit.fill,
                    height: 500,
                    color: Provider.of<ThemeProvider>(context).darkTheme
                        ? AppColors.darkSurface
                        : Theme.of(context).primaryColor,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.only(top: 35, left: 15),
                  child: Row(children: [
                    CupertinoNavigationBarBackButton(
                      onPressed: () => Navigator.of(context).pop(),
                      color: Colors.white,
                    ),
                    const SizedBox(width: 10),
                    Text(getTranslated('PROFILE', context)!,
                        style: AppTextStyles.titleLarge
                            .copyWith(color: Colors.white),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                  ]),
                ),
                Container(
                  padding: const EdgeInsets.only(top: 55),
                  child: Column(
                    children: [
                      Column(
                        children: [
                          Container(
                            margin: const EdgeInsets.only(
                                top: Dimensions.marginSizeExtraLarge),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: Theme.of(context).cardColor,
                              border: Border.all(color: Colors.white, width: 3),
                              shape: BoxShape.circle,
                            ),
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(50),
                                  child: file == null
                                      ? FadeInImage.assetNetwork(
                                          placeholder: Images.placeholder,
                                          width: Dimensions.profileImageSize,
                                          height: Dimensions.profileImageSize,
                                          fit: BoxFit.cover,
                                          image:
                                              '${Provider.of<SplashProvider>(context, listen: false).baseUrls!.customerImageUrl}/${profile.userInfoModel!.image}',
                                          imageErrorBuilder: (c, o, s) =>
                                              Image.asset(Images.placeholder,
                                                  width: Dimensions
                                                      .profileImageSize,
                                                  height: Dimensions
                                                      .profileImageSize,
                                                  fit: BoxFit.cover),
                                        )
                                      : Image.file(file!,
                                          width: Dimensions.profileImageSize,
                                          height: Dimensions.profileImageSize,
                                          fit: BoxFit.fill),
                                ),
                                Positioned(
                                  bottom: 0,
                                  right: -10,
                                  child: CircleAvatar(
                                    backgroundColor:
                                        Theme.of(context).primaryColor,
                                    radius: 14,
                                    child: IconButton(
                                      onPressed: _choose,
                                      padding: const EdgeInsets.all(0),
                                      icon: const Icon(Icons.edit,
                                          color: ColorResources.white,
                                          size: 18),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: Dimensions.paddingSizeDefault),
                            child: Text(
                              '${profile.userInfoModel!.fName} ${profile.userInfoModel!.lName ?? ''}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: AppTextStyles.titleLarge
                                  .copyWith(color: ColorResources.white),
                            ),
                          )
                        ],
                      ),
                      const SizedBox(height: Dimensions.marginSizeDefault),
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                              color: AppColors.background(context),
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(
                                    Dimensions.radiusExtraLarge),
                                topRight: Radius.circular(
                                    Dimensions.radiusExtraLarge),
                              )),
                          child: ListView(
                            controller: _scrollController,
                            physics: const BouncingScrollPhysics(),
                            children: [
                              Container(
                                margin: const EdgeInsets.only(
                                    left: Dimensions.marginSizeDefault,
                                    right: Dimensions.marginSizeDefault),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                        child: Column(
                                      children: [
                                        _fieldLabel(
                                            Icons.person,
                                            getTranslated(
                                                'FIRST_NAME', context)!,
                                            required: true),
                                        const SizedBox(
                                            height: Dimensions.marginSizeSmall),
                                        CustomTextField(
                                          textInputType: TextInputType.name,
                                          capitalization:
                                              TextCapitalization.words,
                                          focusNode: _fNameFocus,
                                          nextNode: _lNameFocus,
                                          hintText: 'First name',
                                          controller: _firstNameController,
                                          errorText: _fNameError,
                                          onChanged: (_) {
                                            if (_fNameError != null) {
                                              setState(
                                                  () => _fNameError = null);
                                            }
                                          },
                                        ),
                                      ],
                                    )),
                                    const SizedBox(
                                        width: Dimensions.paddingSizeDefault),
                                    Expanded(
                                        child: Column(
                                      children: [
                                        _fieldLabel(
                                            Icons.person,
                                            getTranslated(
                                                'LAST_NAME', context)!,
                                            required: true),
                                        const SizedBox(
                                            height: Dimensions.marginSizeSmall),
                                        CustomTextField(
                                          textInputType: TextInputType.name,
                                          capitalization:
                                              TextCapitalization.words,
                                          focusNode: _lNameFocus,
                                          nextNode: _emailFocus,
                                          hintText: 'Last name',
                                          controller: _lastNameController,
                                          errorText: _lNameError,
                                          onChanged: (_) {
                                            if (_lNameError != null) {
                                              setState(
                                                  () => _lNameError = null);
                                            }
                                          },
                                        ),
                                      ],
                                    )),
                                  ],
                                ),
                              ),

                              Container(
                                margin: const EdgeInsets.only(
                                    top: Dimensions.marginSizeDefault,
                                    left: Dimensions.marginSizeDefault,
                                    right: Dimensions.marginSizeDefault),
                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        Icon(Icons.alternate_email,
                                            color:
                                                Theme.of(context).primaryColor,
                                            size: 20),
                                        const SizedBox(
                                          width:
                                              Dimensions.marginSizeExtraSmall,
                                        ),
                                        Text(getTranslated('EMAIL', context)!,
                                            style: titilliumRegular)
                                      ],
                                    ),
                                    const SizedBox(
                                        height: Dimensions.marginSizeSmall),
                                    CustomTextField(
                                      textInputType: TextInputType.emailAddress,
                                      focusNode: _emailFocus,
                                      isEnable: false,
                                      nextNode: _referalFocus,
                                      fillColor: Theme.of(context)
                                          .hintColor
                                          .withOpacity(.12),
                                      hintText:
                                          profile.userInfoModel!.email ?? '',
                                      controller: _emailController,
                                    ),
                                  ],
                                ),
                              ),

                              // Container(
                              //   margin: const EdgeInsets.only(
                              //     top: Dimensions.marginSizeDefault,
                              //     left: Dimensions.marginSizeDefault,
                              //     right: Dimensions.marginSizeDefault),
                              //   child: Column(children: [
                              //     InkWell(
                              //       onTap: (){
                              //         Share.share("Your referral code is ${profile.userInfoModel!.referral_code}");
                              //       },
                              //       child: Row(children: [
                              //           const SizedBox(width: Dimensions.marginSizeExtraSmall,),
                              //           Text(getTranslated('referral_code', context)!, style: titilliumRegular)
                              //         ],
                              //       ),
                              //     ),
                              //     const SizedBox(height: Dimensions.marginSizeSmall),
                              //
                              //     InkWell(
                              //       onTap: (){
                              //         Share.share("Your referral code is ${profile.userInfoModel!.referral_code}");
                              //       },
                              //       child: CustomTextField(textInputType: TextInputType.emailAddress,
                              //         focusNode: _referalFocus,
                              //         isEnable : false,
                              //         nextNode: _phoneFocus,
                              //         fillColor: Theme.of(context).hintColor.withOpacity(.12),
                              //         hintText: profile.userInfoModel!.referral_code ?? '',
                              //         controller: _referalController,
                              //       ),
                              //     ),
                              //   ],
                              //   ),
                              // ),

                              Container(
                                margin: const EdgeInsets.only(
                                    top: Dimensions.marginSizeDefault,
                                    left: Dimensions.marginSizeDefault,
                                    right: Dimensions.marginSizeDefault),
                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        Icon(Icons.dialpad,
                                            color:
                                                Theme.of(context).primaryColor,
                                            size: 20),
                                        const SizedBox(
                                            width: Dimensions
                                                .marginSizeExtraSmall),
                                        Text(
                                            getTranslated('PHONE_NO', context)!,
                                            style: titilliumRegular)
                                      ],
                                    ),
                                    const SizedBox(
                                        height: Dimensions.marginSizeSmall),
                                    CustomTextField(
                                      isReadOnly: true,
                                      textInputType: TextInputType.phone,
                                      focusNode: _phoneFocus,
                                      hintText:
                                          profile.userInfoModel!.phone ?? "",
                                      nextNode: _addressFocus,
                                      controller: _phoneController,
                                      isPhoneNumber: true,
                                    ),
                                  ],
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(
                                    top: Dimensions.marginSizeDefault,
                                    left: Dimensions.marginSizeDefault,
                                    right: Dimensions.marginSizeDefault,
                                    bottom: Dimensions.marginSizeSmall),
                                child: _fieldLabel(
                                    Icons.location_on_outlined, 'Address',
                                    required: true),
                              ),
                              InkWell(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: Dimensions.marginSizeDefault),
                                  child: Material(
                                    color: Colors.transparent,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12),
                                      decoration: BoxDecoration(
                                        color: Theme.of(context).highlightColor,
                                        border: Border.all(
                                            color: _addressError != null
                                                ? Theme.of(context)
                                                    .colorScheme
                                                    .error
                                                : AppColors.outline(context)),
                                        borderRadius: BorderRadius.circular(
                                            Dimensions.radiusDefault),
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.location_on_outlined,
                                            size: 20,
                                          ),
                                          SizedBox(
                                            width: 15,
                                          ),
                                          Expanded(
                                              child: Text(
                                            _addressController.text == ''
                                                ? 'Address'
                                                : _addressController.text,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppTextStyles
                                                .bodyMedium
                                                .copyWith(
                                                    color: _addressController
                                                                .text ==
                                                            ''
                                                        ? AppColors.textMuted(
                                                            context)
                                                        : AppColors.textPrimary(
                                                            context)),
                                          )),
                                        ],
                                      ),
                                      width: MediaQuery.sizeOf(context).width,
                                      height: 50,
                                      // CustomTextField(
                                      //   hintText:'Address',
                                      //   isReadOnly: true,
                                      //   prefixIcon: const Icon(Icons.location_on_outlined),
                                      //   // focusNode: _emailFocus,
                                      //   // nextNode: _phoneFocus,
                                      //   textInputType: TextInputType.text,
                                      //   controller: _addressController,
                                      // ),
                                    ),
                                  ),
                                ),
                                onTap: () {
                                  MapLocationHelper.openPicker(
                                    context,
                                    lat: double.tryParse(lat ?? ''),
                                    lng: double.tryParse(long ?? ''),
                                    existingAddress: _addressController.text,
                                    autoFillIfEmpty: true,
                                    onPicked: (picked) {
                                      setState(() {
                                        _addressError = null;
                                        _addressController.text =
                                            picked.formattedAddress;
                                        if (picked.state != null) {
                                          _stateController.text = picked.state!;
                                        }
                                        if (picked.city != null) {
                                          _cityController.text = picked.city!;
                                        }
                                        if (picked.area != null) {
                                          _areaController.text = picked.area!;
                                        }
                                        if (picked.pincode != null) {
                                          _zipCodeController.text =
                                              picked.pincode!;
                                        }
                                        lat = picked.lat.toString();
                                        long = picked.lng.toString();
                                        _latController.text =
                                            picked.lat.toString();
                                        _longController.text =
                                            picked.lng.toString();
                                      });
                                    },
                                  );
                                  // Navigator.push(
                                  //   context,
                                  //   MaterialPageRoute(
                                  //     builder: (context) => PlacePicker(
                                  //       apiKey: Platform.isAndroid
                                  //           ? "AIzaSyDOKnbHXplvh0mDZ9yEIq-W9zp-VkoXmqQ"
                                  //           : "AIzaSyDOKnbHXplvh0mDZ9yEIq-W9zp-VkoXmqQ",
                                  //       onPlacePicked: (result) {
                                  //         _addressController.text =
                                  //             result.formattedAddress ?? '';
                                  //         print(
                                  //             'Full Address: ${result.formattedAddress}');
                                  //
                                  //         // Extract components from address
                                  //         for (var component
                                  //             in result.addressComponents!) {
                                  //           if (component.types.contains(
                                  //               'administrative_area_level_1')) {
                                  //             _stateController.text =
                                  //                 component.longName; // State
                                  //           } else if (component.types
                                  //               .contains('locality')) {
                                  //             _cityController.text =
                                  //                 component.longName; // City
                                  //           } else if (component.types.contains(
                                  //                   'sublocality_level_1') ||
                                  //               component.types
                                  //                   .contains('neighborhood')) {
                                  //             _areaController.text =
                                  //                 component.longName; // Area
                                  //           } else if (component.types
                                  //               .contains('postal_code')) {
                                  //             _zipCodeController.text =
                                  //                 component.longName; // Pincode
                                  //           }
                                  //         }
                                  //
                                  //         print(
                                  //             'State: ${_stateController.text}');
                                  //         print('City: ${_cityController.text}');
                                  //         print('Area: ${_areaController.text}');
                                  //         print(
                                  //             'Pincode: ${_zipCodeController.text}');
                                  //         // _addressController.text = result.formattedAddress.toString();
                                  //         // lat = result.geometry!.location.lat;
                                  //         _latController.text = result
                                  //             .geometry!.location.lat
                                  //             .toString();
                                  //         _longController.text = result
                                  //             .geometry!.location.lng
                                  //             .toString();
                                  //         // setState(() {
                                  //         //
                                  //         // });
                                  //         Navigator.of(context).pop();
                                  //       },
                                  //       initialPosition:
                                  //           const LatLng(22.719568, 75.857727),
                                  //       useCurrentLocation: true,
                                  //     ),
                                  //   ),
                                  // );
                                },
                              ),
                              if (_addressError != null)
                                Padding(
                                  padding: const EdgeInsets.only(
                                      left: Dimensions.marginSizeDefault + 12,
                                      right: Dimensions.marginSizeDefault,
                                      top: 6),
                                  child: Text(
                                    _addressError!,
                                    style: TextStyle(
                                        color:
                                            Theme.of(context).colorScheme.error,
                                        fontSize: Dimensions.fontSizeSmall,
                                        height: 1.3),
                                  ),
                                ),
                              // Consumer<LocationProvider>(
                              //     builder: (context, locationProvider, child) {
                              //   return Container(
                              //     margin: const EdgeInsets.only(
                              //         left: Dimensions.marginSizeDefault,
                              //         right: Dimensions.marginSizeDefault,
                              //         top: Dimensions.marginSizeSmall),
                              //     decoration: BoxDecoration(
                              //       border: null,
                              //       color: Theme.of(context).highlightColor,
                              //       borderRadius: BorderRadius.circular(6),
                              //       boxShadow: [
                              //         BoxShadow(
                              //             color: Colors.grey.withOpacity(0.1),
                              //             spreadRadius: 1,
                              //             blurRadius: 3,
                              //             offset: const Offset(
                              //                 0, 1)) // changes position of shadow
                              //       ],
                              //     ),
                              //     child: Column(
                              //       children: [
                              //         Provider.of<LocationProvider>(context,
                              //                         listen: false)
                              //                     .registerZipList
                              //                     .length ==
                              //                 0
                              //             ? CustomTextField(
                              //                 hintText:
                              //                     getTranslated('zip', context),
                              //                 textInputAction:
                              //                     TextInputAction.next,
                              //                 focusNode: _zipNode,
                              //                 nextNode: _passwordFocus,
                              //                 controller: _zipCodeController,
                              //               )
                              //             : Padding(
                              //                 padding: const EdgeInsets.symmetric(
                              //                     horizontal: 8.0),
                              //                 child: DropdownSearch<
                              //                     RegisterZipModel>(
                              //                   selectedItem:
                              //                       locationProvider.zipSelected,
                              //                   items: locationProvider
                              //                       .registerZipList,
                              //                   itemAsString:
                              //                       (RegisterZipModel u) =>
                              //                           u.zipcode!,
                              //                   onChanged: (value) async {
                              //                     _zipCodeController.text =
                              //                         value!.zipcode!;
                              //                     print('fsafsafsafasf${_zipCodeController.text}');
                              //                     await Provider.of<
                              //                                 LocationProvider>(
                              //                             context,
                              //                             listen: false)
                              //                         .getDeliveryRestrictedCityByZip(
                              //                             context, value!.id!);
                              //
                              //                     if (Provider.of<LocationProvider>(
                              //                                 context,
                              //                                 listen: false)
                              //                             .stateCityData !=
                              //                         null) {
                              //                       _stateController
                              //                           .text = Provider.of<
                              //                                   LocationProvider>(
                              //                               context,
                              //                               listen: false)
                              //                           .stateCityData!
                              //                           .data!
                              //                           .state
                              //                           .toString()!;
                              //                       _cityController
                              //                           .text = Provider.of<
                              //                                   LocationProvider>(
                              //                               context,
                              //                               listen: false)
                              //                           .stateCityData!
                              //                           .data!
                              //                           .city
                              //                           .toString()!;
                              //                     }
                              //                   },
                              //                   dropdownDecoratorProps:
                              //                       const DropDownDecoratorProps(
                              //                     dropdownSearchDecoration:
                              //                         InputDecoration(
                              //                             labelText: "Zip",
                              //                             border:
                              //                                 InputBorder.none),
                              //                   ),
                              //                 ),
                              //               ),
                              //       ],
                              //     ),
                              //   );
                              // }),

                              Container(
                                margin: const EdgeInsets.only(
                                    left: Dimensions.marginSizeDefault,
                                    right: Dimensions.marginSizeDefault,
                                    top: Dimensions.marginSizeSmall),
                                child: CustomTextField(
                                  hintText: getTranslated(
                                      'ENTER_YOUR_STATE', context),
                                  isReadOnly: true,
                                  prefixIcon: const Icon(Icons.location_city),
                                  // focusNode: _emailFocus,
                                  // nextNode: _phoneFocus,
                                  textInputType: TextInputType.text,
                                  controller: _stateController,
                                ),
                              ),

                              Container(
                                margin: const EdgeInsets.only(
                                    left: Dimensions.marginSizeDefault,
                                    right: Dimensions.marginSizeDefault,
                                    top: Dimensions.marginSizeSmall),
                                child: CustomTextField(
                                  isReadOnly: true,
                                  hintText:
                                      getTranslated('ENTER_YOUR_CITY', context),
                                  prefixIcon: const Icon(Icons.location_city),
                                  // focusNode: _emailFocus,
                                  // nextNode: _phoneFocus,
                                  textInputType: TextInputType.text,
                                  controller: _cityController,
                                ),
                              ),

                              Container(
                                margin: const EdgeInsets.only(
                                    top: Dimensions.marginSizeDefault,
                                    left: Dimensions.marginSizeDefault,
                                    right: Dimensions.marginSizeDefault),
                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        Icon(Icons.lock_open,
                                            color: ColorResources.getPrimary(
                                                context),
                                            size: 20),
                                        const SizedBox(
                                            width: Dimensions
                                                .marginSizeExtraSmall),
                                        Text(
                                            getTranslated('PASSWORD', context)!,
                                            style: titilliumRegular)
                                      ],
                                    ),
                                    const SizedBox(
                                        height: Dimensions.marginSizeSmall),
                                    CustomPasswordTextField(
                                      controller: _passwordController,
                                      focusNode: _passwordFocus,
                                      nextNode: _confirmPasswordFocus,
                                      hintTxt: 'Leave blank to keep current',
                                      textInputAction: TextInputAction.next,
                                      errorText: _passwordError,
                                      onChanged: (_) {
                                        if (_passwordError != null ||
                                            _confirmPasswordError != null) {
                                          setState(() {
                                            _passwordError = null;
                                            _confirmPasswordError = null;
                                          });
                                        }
                                      },
                                    ),
                                  ],
                                ),
                              ),

                              Container(
                                margin: const EdgeInsets.only(
                                    top: Dimensions.marginSizeDefault,
                                    left: Dimensions.marginSizeDefault,
                                    right: Dimensions.marginSizeDefault),
                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        Icon(Icons.lock_open,
                                            color: ColorResources.getPrimary(
                                                context),
                                            size: 20),
                                        const SizedBox(
                                            width: Dimensions
                                                .marginSizeExtraSmall),
                                        Text(
                                            getTranslated(
                                                'RE_ENTER_PASSWORD', context)!,
                                            style: titilliumRegular)
                                      ],
                                    ),
                                    const SizedBox(
                                        height: Dimensions.marginSizeSmall),
                                    CustomPasswordTextField(
                                      controller: _confirmPasswordController,
                                      focusNode: _confirmPasswordFocus,
                                      hintTxt: 'Re-enter new password',
                                      textInputAction: TextInputAction.done,
                                      errorText: _confirmPasswordError,
                                      onChanged: (_) {
                                        if (_confirmPasswordError != null) {
                                          setState(() =>
                                              _confirmPasswordError = null);
                                        }
                                      },
                                    ),
                                    const SizedBox(
                                        height: Dimensions.marginSizeSmall),
                                    // downloadInvoice(profile),
                                    const SizedBox(
                                        height: Dimensions.paddingSizeLarge),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Container(
                        margin: const EdgeInsets.symmetric(
                            horizontal: Dimensions.marginSizeLarge,
                            vertical: Dimensions.marginSizeSmall),
                        child: !Provider.of<ProfileProvider>(context).isLoading
                            ? CustomButton(
                                onTap: _updateUserAccount,
                                buttonText:
                                    getTranslated('UPDATE_ACCOUNT', context))
                            : const AppLoadingView(),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  downloadInvoice(ProfileProvider profile) {
    return Card(
      elevation: 0,
      child: InkWell(
          child: ListTile(
            dense: true,
            trailing: Icon(
              Icons.keyboard_arrow_right,
              color: Theme.of(context).primaryColor,
            ),
            leading: Icon(
              Icons.receipt,
              color: Theme.of(context).primaryColor,
            ),
            title: Text(
              "Download Id Card",
              style: Theme.of(context)
                  .textTheme
                  .titleSmall!
                  .copyWith(color: Theme.of(context).primaryColor),
            ),
          ),
          onTap: () async {
            try {
              DateTime date = DateFormat('yyyy-MM-dd')
                  .parse(profile.userInfoModel!.plan_expire_date!);
              if (date.isBefore(DateTime.now())) {
                showCustomSnackBar("Please purchase plan", Get.context!);
              } else {
                _launchUrl(Uri.parse(profile.userInfoModel!.certificate!));
              }
            } catch (e) {
              showCustomSnackBar("Please purchase plan", Get.context!);
              print(e);
            }

//             final plugin = DeviceInfoPlugin();
//             final android = await plugin.androidInfo;
//             print("++++++++++++");
//             var status = android.version.sdkInt! < 33
//                 ? await Permission.storage.request()
//                 : PermissionStatus.granted;
//
//             // status = await Permission.storage.request();
//             //await Permission.storage.request();
//             print("++++++++++++${status}");
//             if (status == PermissionStatus.granted) {
//               if (mounted) {
//                 setState(() {
//                   _isProgress = true;
//                 });
//               }
//               var targetPath;
//
//               if (Platform.isIOS) {
//                 var target = await getApplicationDocumentsDirectory();
//                 targetPath = target.path.toString();
//               } else {
//                 var downloadsDirectory =
//                     await getApplicationDocumentsDirectory();
//                 // = await DownloadsPathProvider.downloadsDirectory;
//                 targetPath = downloadsDirectory!.path.toString();
//               }
//
//               var targetFileName = "Invoice_${"widget.model!.id"}";
//               var generatedPdfFile, filePath;
//
//               try {
//                 generatedPdfFile =
//                     await FlutterHtmlToPdf.convertFromHtmlContent("""
// <!DOCTYPE html>
// <html>
// <head>
//   <style>
//   table, th, td {
//     border: 1px solid black;
//     border-collapse: collapse;
//   }
//   th, td, p {
//     padding: 5px;
//     text-align: left;
//   }
//   </style>
// </head>
//   <body>
//     <h2>PDF Generated with flutter_html_to_pdf plugin</h2>
//     <table style="width:100%">
//       <caption>Sample HTML Table</caption>
//       <tr>
//         <th>Month</th>
//         <th>Savings</th>
//       </tr>
//       <tr>
//         <td>January</td>
//         <td>100</td>
//       </tr>
//       <tr>
//         <td>February</td>
//         <td>50</td>
//       </tr>
//     </table>
//     <p>Image loaded from web</p>
//     <img src="https://i.imgur.com/wxaJsXF.png" alt="web-img">
//   </body>
// </html>
// """, targetPath, targetFileName);
//                 filePath = generatedPdfFile.path;
//               } on Exception {
//                 //  filePath = targetPath + "/" + targetFileName + ".html";
//                 generatedPdfFile =
//                     await FlutterHtmlToPdf.convertFromHtmlContent("""
// <!DOCTYPE html>
// <html>
// <head>
//   <style>
//   table, th, td {
//     border: 1px solid black;
//     border-collapse: collapse;
//   }
//   th, td, p {
//     padding: 5px;
//     text-align: left;
//   }
//   </style>
// </head>
//   <body>
//     <h2>PDF Generated with flutter_html_to_pdf plugin</h2>
//     <table style="width:100%">
//       <caption>Sample HTML Table</caption>
//       <tr>
//         <th>Month</th>
//         <th>Savings</th>
//       </tr>
//       <tr>
//         <td>January</td>
//         <td>100</td>
//       </tr>
//       <tr>
//         <td>February</td>
//         <td>50</td>
//       </tr>
//     </table>
//     <p>Image loaded from web</p>
//     <img src="https://i.imgur.com/wxaJsXF.png" alt="web-img">
//   </body>
// </html>
// """, targetPath, targetFileName);
//                 filePath = generatedPdfFile.path;
//               }
//
//               if (mounted) {
//                 setState(() {
//                   _isProgress = false;
//                 });
//               }
//               ScaffoldMessenger.of(context).showSnackBar(SnackBar(
//                 content: Text(
//                   "Invoice Path $targetFileName",
//                   textAlign: TextAlign.center,
//                   style:
//                       TextStyle(color: Theme.of(context).colorScheme.onError),
//                 ),
//                 action: SnackBarAction(
//                     label: "View",
//                     textColor: Theme.of(context).colorScheme.primary,
//                     onPressed: () async {
//                       final result = await OpenFilex.open(filePath);
//                       print("object${result.message}");
//                     }),
//                 backgroundColor:
//                     Theme.of(context).colorScheme.onSecondaryContainer,
//                 elevation: 1.0,
//               ));
//             }
          }),
    );
  }

  Future<void> _launchUrl(Uri url) async {
    print("object $url");
    await canLaunchUrl(url)
        ? await launchUrl(url)
        : throw 'Could not launch $url';
  }

  Future<void> getUserCurrentLocation() async {
    LocationPermission permission;
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      print("checking permission here $permission");
      if (permission == LocationPermission.deniedForever) {
        return Future.error('Location Not Available');
      }
    }
    Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);
    lat = position.latitude.toString();
    long = position.longitude.toString();

    List<Placemark> placemark = await placemarkFromCoordinates(
      double.parse(lat.toString()), double.parse(long.toString()),
      // localeIdentifier: "en",
    );
    if (mounted) {
      setState(() {
        lat = position.latitude.toString();
        long = position.longitude.toString();
      });
    }
  }
}

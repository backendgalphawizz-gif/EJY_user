import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/body/service_review_body.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/provider/service_review_provider.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_colors.dart';
import 'package:flutter_sixvalley_ecommerce/utill/color_resources.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/button/custom_button.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/textfield/custom_textfield.dart';
import 'package:flutter_sixvalley_ecommerce/helper/image_pick_helper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

class ServiceReviewBottomSheet extends StatefulWidget {
  final String serviceId;
  final String? bookingId;
  final VoidCallback? onSubmitted;

  const ServiceReviewBottomSheet({
    Key? key,
    required this.serviceId,
    this.bookingId,
    this.onSubmitted,
  }) : super(key: key);

  @override
  State<ServiceReviewBottomSheet> createState() =>
      _ServiceReviewBottomSheetState();
}

class _ServiceReviewBottomSheetState extends State<ServiceReviewBottomSheet> {
  final TextEditingController _controller = TextEditingController();
  final List<File?> _files = [null, null, null];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ServiceReviewProvider>(context, listen: false).clearForm();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<File> _selectedFiles() {
    return _files.whereType<File>().toList();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final maxHeight = MediaQuery.of(context).size.height * 0.88;

    return Material(
      color: Colors.transparent,
      child: Container(
        constraints: BoxConstraints(maxHeight: maxHeight),
        decoration: BoxDecoration(
          color: AppColors.surface(context),
          borderRadius: const BorderRadius.vertical(
              top: Radius.circular(Dimensions.radiusExtraLarge)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.only(bottom: bottomInset),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.outline(context),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          getTranslated('review_your_experience', context) ??
                              'Review your experience',
                          style: AppTextStyles.titleLarge.copyWith(
                              color: AppColors.textPrimary(context)),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: Icon(
                          Icons.close_rounded,
                          color: AppColors.textSecondary(context),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          getTranslated('your_rating', context) ??
                              'Your rating',
                          style: robotoBold.copyWith(fontSize: 14),
                        ),
                        const SizedBox(height: 8),
                        Consumer<ServiceReviewProvider>(
                          builder: (context, provider, _) {
                            return Row(
                              children: List.generate(5, (index) {
                                final filled = provider.rating >= index + 1;
                                return IconButton(
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(
                                    minWidth: 36,
                                    minHeight: 36,
                                  ),
                                  onPressed: () => provider.setRating(index + 1),
                                  icon: Icon(
                                    filled
                                        ? Icons.star_rounded
                                        : Icons.star_outline_rounded,
                                    color: filled
                                        ? const Color(0xFFFFB800)
                                        : AppColors.textMuted(context),
                                    size: 32,
                                  ),
                                );
                              }),
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        CustomTextField(
                          maxLine: 4,
                          hintText: getTranslated(
                              'write_your_experience_here', context),
                          controller: _controller,
                          textInputAction: TextInputAction.done,
                          fillColor: AppColors.surfaceVariant(context),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          getTranslated('upload_images', context) ??
                              'Upload images',
                          style: robotoBold.copyWith(fontSize: 14),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: List.generate(3, (index) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 10),
                              child: _buildImageSlot(context, index),
                            );
                          }),
                        ),
                        Consumer<ServiceReviewProvider>(
                          builder: (context, provider, _) {
                            if (provider.errorText == null ||
                                provider.errorText!.isEmpty) {
                              return const SizedBox.shrink();
                            }
                            return Padding(
                              padding: const EdgeInsets.only(top: 12),
                              child: Text(
                                provider.errorText!,
                                style: robotoRegular.copyWith(
                                  color: ColorResources.red,
                                  fontSize: 13,
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  decoration: BoxDecoration(
                    color: AppColors.surface(context),
                    border: Border(
                        top: BorderSide(color: AppColors.outline(context))),
                  ),
                  child: Consumer<ServiceReviewProvider>(
                    builder: (context, provider, _) {
                      return CustomButton(
                        onTap: () => _submit(context),
                        buttonText:
                            getTranslated('submit', context) ?? 'Submit',
                        radius: Dimensions.radiusDefault,
                        isLoading: provider.isSubmitting,
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImageSlot(BuildContext context, int index) {
    final file = _files[index];
    return InkWell(
      onTap: () => _pickImage(index),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant(context),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.outline(context)),
        ),
        child: file != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.file(file, fit: BoxFit.cover),
                    Positioned(
                      top: 2,
                      right: 2,
                      child: GestureDetector(
                        onTap: () => setState(() => _files[index] = null),
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: const BoxDecoration(
                            color: Colors.black54,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.close,
                            size: 14,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              )
            : Icon(
                Icons.add_photo_alternate_outlined,
                color: Theme.of(context).primaryColor,
                size: 28,
              ),
      ),
    );
  }

  Future<void> _pickImage(int index) async {
    final picked = await ImagePickHelper.pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 70,
    );
    if (picked != null) {
      setState(() => _files[index] = File(picked.path));
    }
  }

  void _submit(BuildContext context) {
    final provider =
        Provider.of<ServiceReviewProvider>(context, listen: false);
    if (provider.rating == 0) {
      provider.setErrorText('Add a rating');
      return;
    }
    if (_controller.text.trim().isEmpty) {
      provider.setErrorText('Write something');
      return;
    }
    provider.setErrorText('');
    final body = ServiceReviewBody(
      serviceId: widget.serviceId,
      rating: provider.rating.toString(),
      comment: _controller.text.trim(),
      bookingId: widget.bookingId,
    );
    provider.submitReview(body, _selectedFiles()).then((value) {
      if (!context.mounted) return;
      if (value.isSuccess) {
        Navigator.pop(context);
        widget.onSubmitted?.call();
        _controller.clear();
      } else {
        provider.setErrorText(
          value.message ?? 'Could not submit review',
        );
      }
    });
  }
}

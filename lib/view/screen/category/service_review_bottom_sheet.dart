import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/body/service_review_body.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/provider/service_review_provider.dart';
import 'package:flutter_sixvalley_ecommerce/utill/color_resources.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/view/ServiceHistory/service_history_ui.dart';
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
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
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
                    color: Colors.grey.shade300,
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
                          style: robotoBold.copyWith(fontSize: 18),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: Icon(
                          Icons.close,
                          color: ColorResources.getRed(context),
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
                                        : Colors.grey.shade400,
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
                          fillColor: const Color(0xFFF4F5F8),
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
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 8,
                        offset: const Offset(0, -2),
                      ),
                    ],
                  ),
                  child: Consumer<ServiceReviewProvider>(
                    builder: (context, provider, _) {
                      if (provider.isSubmitting) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }
                      return SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: () => _submit(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: ServiceHistoryUi.primary,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            getTranslated('submit', context) ?? 'Submit',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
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
          color: const Color(0xFFF4F5F8),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey.shade300),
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

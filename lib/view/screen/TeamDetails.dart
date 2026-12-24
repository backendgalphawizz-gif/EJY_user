import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../data/model/response/MyTeamModel.dart';
import '../../utill/app_colors.dart';
import '../../utill/custom_themes.dart';
import '../../utill/dimensions.dart';
import '../basewidget/app_card.dart';
import '../basewidget/app_state_views.dart';
import '../basewidget/custom_app_bar.dart';

class TeamDetails extends StatefulWidget {
  final Level? model;
  final String? LevalName;
  TeamDetails({Key? key, this.model, this.LevalName}) : super(key: key);

  @override
  State<TeamDetails> createState() => _TeamDetailsState();
}

class _TeamDetailsState extends State<TeamDetails> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background(context),
      appBar: PreferredSize(
          preferredSize: Size.fromHeight(80.0),
          child: CustomAppBar(
            title: "${widget.LevalName} Team Details",
            isBackButtonExist: true,
            // level: true,
            // levelText: widget.LevalName,
          )),
      body: widget.model?.userData.length == null ||
              widget.model?.userData.length == "" ||
              widget.model?.userData.length == 0
          ? const AppEmptyView(
              icon: Icons.groups_outlined,
              title: "No Data Found",
            )
          : ListView.separated(
              padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
              itemCount: widget.model?.userData.length ?? 0,
              shrinkWrap: true,
              physics: const AlwaysScrollableScrollPhysics(),
              separatorBuilder: (_, __) =>
                  const SizedBox(height: Dimensions.paddingSizeSmall),
              itemBuilder: (c, i) {
                final bool isActive = widget.model?.userData[i].status == 0;
                final Color statusColor =
                    isActive ? AppColors.success : AppColors.error;
                return AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: AppColors.primarySoft(context),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.person_rounded,
                              color: Theme.of(context).primaryColor,
                            ),
                          ),
                          const SizedBox(width: Dimensions.paddingSizeSmall),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "${widget.model!.userData[i].firstName} ${widget.model?.userData[i].lastName}",
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.titleMedium.copyWith(
                                      color: AppColors.textPrimary(context)),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${widget.model?.userData[i].phone}',
                                  style: AppTextStyles.bodySmall.copyWith(
                                      color: AppColors.textSecondary(context)),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: statusColor.withValues(alpha: .12),
                              borderRadius:
                                  BorderRadius.circular(Dimensions.radiusPill),
                            ),
                            child: Text(
                              isActive ? "Active" : "InActive",
                              style: AppTextStyles.labelMedium
                                  .copyWith(color: statusColor),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: Dimensions.paddingSizeSmall),
                      Divider(height: 1, color: AppColors.outline(context)),
                      const SizedBox(height: Dimensions.paddingSizeSmall),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Registration Date',
                            style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.textSecondary(context)),
                          ),
                          Text(
                            '${DateFormat('dd/MM/yyyy').format(DateTime.parse(widget.model?.userData[i].registeredDate ?? ''))}',
                            style: AppTextStyles.bodyMedium.copyWith(
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary(context)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Daily Bonus',
                            style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.textSecondary(context)),
                          ),
                          Text(
                            isActive ? "Active" : "InActive",
                            style: AppTextStyles.bodyMedium.copyWith(
                                fontWeight: FontWeight.w600,
                                color: statusColor),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }),
    );
  }
}

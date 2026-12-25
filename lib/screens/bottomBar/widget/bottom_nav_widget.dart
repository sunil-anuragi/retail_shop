import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:retail_shop/custom_widget.dart';
import 'package:retail_shop/screens/bottomBar/module/billing/viewModel/billing_view_model.dart';
import 'package:retail_shop/util/app_constant.dart';

typedef NavTab = (String label, IconData icon, IconData activeIcon);

/// Bottom bar of a phone. The middle tab is empty but for its label: the
/// [NewBillButton] sits above it, in the notch.
class BottomNavWidget extends StatelessWidget {
  static const double height = 64;

  final List<NavTab> tabs;
  final int selectedIndex;
  final int raisedIndex;
  final ValueChanged<int> onSelected;

  const BottomNavWidget({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.raisedIndex,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return BottomAppBar(
      height: height,
      padding: EdgeInsets.zero,
      color: AppColors.whiteColor,
      surfaceTintColor: Colors.transparent,
      shadowColor: AppColors.inkColor,
      elevation: 12,
      notchMargin: 6,
      shape: const _RoundedNotch(),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          for (int i = 0; i < tabs.length; i++) Expanded(child: _tab(i)),
        ],
      ),
    );
  }

  Widget _tab(int index) {
    final (label, icon, activeIcon) = tabs[index];
    final bool isRaised = index == raisedIndex;
    final bool isSelected = index == selectedIndex;
    return Semantics(
      button: true,
      selected: isSelected,
      child: InkResponse(
        onTap: () => onSelected(index),
        radius: 40,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(2, 6, 2, 8),
          child: Column(
            children: [
              Expanded(
                child:
                    isRaised
                        ? const SizedBox.shrink()
                        : _icon(isSelected ? activeIcon : icon, isSelected),
              ),
              const SizedBox(height: 2),
              SizedBox(
                height: 16,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: CustomWidget.text(
                    label,
                    fontSize: AppFontSize.caption,
                    fontWeight:
                        isSelected || isRaised
                            ? FontWeight.w700
                            : FontWeight.w500,
                    color:
                        isSelected || isRaised
                            ? AppColors.primaryColor
                            : AppColors.mutedTextColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _icon(IconData icon, bool isSelected) {
    return Center(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        width: isSelected ? 52 : 36,
        height: 30,
        decoration: BoxDecoration(
          color:
              isSelected
                  ? AppColors.primaryLightColor
                  : AppColors.primaryLightColor.withValues(alpha: 0),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Icon(
          icon,
          size: 23,
          color: isSelected ? AppColors.primaryColor : AppColors.mutedTextColor,
        ),
      ),
    );
  }
}

/// Billing is what the app is for, so it has the one raised button. While a
/// bill is open it shows how many items are on it.
class NewBillButton extends StatelessWidget {
  static const double size = 58;

  /// How far it stands above the bar. The label below needs the rest.
  static const double raise = 25;

  /// The button stays in the tree while hidden: Scaffold shows a removed one
  /// for a moment longer, over the screen that opened.
  final bool isShown;

  final IconData icon;
  final VoidCallback onTap;

  const NewBillButton({
    super.key,
    required this.isShown,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (!isShown) return const SizedBox.shrink();
    // The tab below has the same action and the label.
    return ExcludeSemantics(
      child: Obx(() {
        final int count = Get.find<BillingViewModel>().cart.length;
        return Badge(
          isLabelVisible: count > 0,
          label: Text('$count'),
          backgroundColor: AppColors.primaryColor,
          textColor: AppColors.whiteColor,
          largeSize: 20,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Material(
            elevation: 6,
            shadowColor: AppColors.turmericDarkColor,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: Ink(
              width: size,
              height: size,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFFFD269), AppColors.turmericColor],
                ),
              ),
              child: InkWell(
                onTap: onTap,
                child: Icon(icon, size: 36, color: AppColors.inkColor),
              ),
            ),
          ),
        );
      }),
    );
  }
}

/// In the middle of the bar, [NewBillButton.raise] above its top edge.
class NewBillButtonLocation extends FloatingActionButtonLocation {
  const NewBillButtonLocation();

  @override
  Offset getOffset(ScaffoldPrelayoutGeometry geometry) {
    final Size button = geometry.floatingActionButtonSize;
    return Offset(
      (geometry.scaffoldSize.width - button.width) / 2,
      geometry.contentBottom - NewBillButton.raise,
    );
  }
}

class _RoundedNotch extends NotchedShape {
  const _RoundedNotch();

  @override
  Path getOuterPath(Rect host, Rect? guest) {
    return Path.combine(
      PathOperation.intersect,
      const CircularNotchedRectangle().getOuterPath(host, guest),
      Path()..addRRect(
        RRect.fromRectAndCorners(
          host,
          topLeft: const Radius.circular(20),
          topRight: const Radius.circular(20),
        ),
      ),
    );
  }
}

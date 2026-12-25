import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:retail_shop/util/app_constant.dart';

/// The Retail Billing mark: an R whose stem ends in a torn receipt.
/// Same shape as `assets/logo/icon.svg` of the landing page.
class BrandMark extends StatelessWidget {
  final double size;

  /// White tile with a violet R, for violet and ink backgrounds.
  final bool isOnDark;

  const BrandMark({super.key, required this.size, this.isOnDark = true});

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size.square(size),
        painter: BrandMarkPainter(
          tile: isOnDark ? AppColors.whiteColor : AppColors.primaryColor,
          letter: isOnDark ? AppColors.primaryColor : AppColors.whiteColor,
        ),
      ),
    );
  }
}

/// Mark and name side by side, in the proportions of the landing page logo.
class BrandLogo extends StatelessWidget {
  final double height;

  const BrandLogo({super.key, required this.height});

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          BrandMark(size: height),
          (height * 0.22).sizeBoxFromWidth(),
          Text(
            AppString.appName,
            // Part of the logo, so it does not grow with the text size.
            textScaler: TextScaler.noScaling,
            style: TextStyle(
              fontFamily: AppString.headingFontFamily,
              fontSize: height * 0.5625,
              height: 1,
              letterSpacing: height * -0.0056,
              fontWeight: FontWeight.w800,
              color: AppColors.whiteColor,
            ),
          ),
        ],
      ),
    );
  }
}

/// The turmeric shop counter that violet headers stand on.
class CounterEdge extends StatelessWidget {
  const CounterEdge({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(height: 8.h, color: AppColors.turmericColor),
        Container(height: 4.h, color: AppColors.turmericDarkColor),
      ],
    );
  }
}

class BrandMarkPainter extends CustomPainter {
  /// Null paints the letter alone, as the launcher icon foreground needs.
  final Color? tile;
  final Color letter;

  const BrandMarkPainter({required this.tile, required this.letter});

  static Path _counter() =>
      Path()
        ..moveTo(28, 21)
        ..lineTo(35.5, 21)
        ..arcToPoint(const Offset(35.5, 29), radius: const Radius.circular(4))
        ..lineTo(28, 29)
        ..close();

  static Path _letter() =>
      Path()
        ..fillType = PathFillType.evenOdd
        ..moveTo(16, 12)
        ..lineTo(36, 12)
        ..arcToPoint(
          const Offset(41.5, 36.78),
          radius: const Radius.circular(13),
        )
        ..lineTo(50, 50)
        ..lineTo(38, 50)
        ..lineTo(30.5, 38)
        ..lineTo(28, 38)
        ..lineTo(28, 49)
        ..lineTo(25, 53)
        ..lineTo(22, 49)
        ..lineTo(19, 53)
        ..lineTo(16, 49)
        ..close()
        ..addPath(_counter(), Offset.zero);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 64, size.height / 64);
    if (tile != null) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(0, 0, 64, 64),
          const Radius.circular(15),
        ),
        Paint()..color = tile!,
      );
    }
    canvas.drawPath(_letter(), Paint()..color = letter);
    canvas.drawPath(_counter(), Paint()..color = AppColors.turmericColor);
    canvas.restore();
  }

  @override
  bool shouldRepaint(BrandMarkPainter old) =>
      old.tile != tile || old.letter != letter;
}

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lottie/lottie.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/font_enum.dart';

class SuccessDialog extends StatefulWidget {
  const SuccessDialog({super.key});

  @override
  State<SuccessDialog> createState() => _SuccessDialogState();
}

class _SuccessDialogState extends State<SuccessDialog> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        Navigator.pop(context);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 100.w,
              height: 100.h,
              child: Lottie.asset('assets/lottie/Done.json', repeat: false, fit: BoxFit.contain),
            ),
            SizedBox(height: 20.h),
            Text('All Done!', style: AppTextStyles.heading2.copyWith(fontWeight: CustomFontWeight.bold.weight)),
            SizedBox(height: 8.h),
            Text('New contact saved 🎉', style: AppTextStyles.bodyLarge),
          ],
        ),
      ),
    );
  }
}

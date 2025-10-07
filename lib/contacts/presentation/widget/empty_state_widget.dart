import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/font_enum.dart';

class EmptyStateWidget extends StatelessWidget {
  final bool isSearchResult;
  final VoidCallback? onCreateContact;

  const EmptyStateWidget({super.key, required this.isSearchResult, this.onCreateContact});

  @override
  Widget build(BuildContext context) {
    if (isSearchResult) {
      return _buildNoSearchResults();
    } else {
      return _buildNoContacts();
    }
  }

  Widget _buildNoSearchResults() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 140.w,
            height: 140.h,
            decoration: const BoxDecoration(color: Color(0xFFD1D1D1), shape: BoxShape.circle),
            child: Center(
              child: SvgPicture.asset(
                'assets/icon/notFound.svg',
                width: 90.w,
                height: 90.h,
                colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
              ),
            ),
          ),
          SizedBox(height: 24.h),
          Text('No Results', style: AppTextStyles.heading2.copyWith(fontWeight: CustomFontWeight.bold.weight)),
          SizedBox(height: 8.h),
          Text(
            'The user you are looking for could not be\nfound.',
            style: AppTextStyles.bodyLarge.copyWith(color: const Color(0xFF3D3D3D)),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildNoContacts() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120.w,
            height: 120.h,
            decoration: BoxDecoration(color: Colors.grey[300], shape: BoxShape.circle),
            child: Icon(Icons.person_outline, size: 60.sp, color: Colors.grey[400]),
          ),
          SizedBox(height: 24.h),
          Text('No Contacts', style: AppTextStyles.heading2.copyWith(fontWeight: CustomFontWeight.bold.weight)),
          SizedBox(height: 8.h),
          Text(
            'Contacts you\'ve added will appear here.',
            style: AppTextStyles.bodyLarge.copyWith(color: const Color(0xFF3D3D3D)),
          ),
          if (onCreateContact != null) ...[
            SizedBox(height: 24.h),
            TextButton(
              onPressed: onCreateContact,
              child: Text(
                'Create New Contact',
                style: AppTextStyles.bodyLarge.copyWith(
                  color: const Color(0xFF0075FF),
                  fontWeight: CustomFontWeight.bold.weight,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/font_enum.dart';
import '../provider/contact_provider.dart';

class SearchHistoryList extends ConsumerWidget {
  final Function(String) onQuerySelected;

  const SearchHistoryList({super.key, required this.onQuerySelected});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final searchHistory = ref.watch(searchHistoryProvider);

    if (searchHistory.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      color: const Color(0xFFF6F6F6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('SEARCH HISTORY', style: AppTextStyles.bodyMedium.copyWith(color: const Color(0xFFB0B0B0))),
                TextButton(
                  onPressed: () => ref.read(searchHistoryProvider.notifier).clearAll(),
                  child: Text(
                    'Clear All',
                    style: AppTextStyles.caption.copyWith(
                      color: const Color(0xFF0075FF),
                      fontWeight: CustomFontWeight.regular.weight,
                      decoration: TextDecoration.underline,
                      decorationColor: const Color(0xFF0075FF),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: searchHistory.length,
              itemBuilder: (context, index) {
                final query = searchHistory[index];
                return Container(
                  color: Colors.white,
                  margin: EdgeInsets.only(bottom: 1.h, right: 16.w, left: 16.w),
                  child: ListTile(
                    leading: IconButton(
                      icon: Icon(Icons.close, color: const Color(0xFF4F4F4F), size: 16.sp),
                      onPressed: () => ref.read(searchHistoryProvider.notifier).removeQuery(query),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                    title: Text(
                      query,
                      style: AppTextStyles.bodyMedium.copyWith(
                        fontWeight: CustomFontWeight.regular.weight,
                        color: const Color(0xFF4F4F4F),
                      ),
                    ),
                    onTap: () => onQuerySelected(query),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

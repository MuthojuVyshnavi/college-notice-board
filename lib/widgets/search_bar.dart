import 'package:flutter/material.dart';
import '../core/theme.dart';

class NoticeSearchBar extends StatelessWidget {
  final ValueChanged<String> onChanged;
  const NoticeSearchBar({super.key, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color color) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: color),
        );

    return TextField(
      onChanged: onChanged,
      decoration: InputDecoration(
        prefixIcon: const Icon(Icons.search),
        hintText: 'Search notices...',
        filled: true,
        fillColor: Colors.white,
        contentPadding: EdgeInsets.zero,
        border: border(AppColors.border),
        enabledBorder: border(AppColors.border),
        focusedBorder: border(AppColors.accent),
      ),
    );
  }
}
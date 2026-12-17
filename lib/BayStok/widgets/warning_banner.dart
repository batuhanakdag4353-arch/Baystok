import 'package:flutter/material.dart';
import '../app_colors.dart';

/// Kırmızı uyarı bandı (ürün listesi ve ürün detayında kullanılır)
class WarningBanner extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;
  final bool showClose;

  const WarningBanner({
    super.key,
    required this.text,
    this.onTap,
    this.showClose = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.warnBg,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
          child: Row(
            children: [
              const Icon(Icons.warning_rounded,
                  color: AppColors.warnIcon, size: 36),
              const SizedBox(width: 14),
              Expanded(child: Text(text, style: const TextStyle(fontSize: 16))),
              if (showClose) const Icon(Icons.close),
            ],
          ),
        ),
      ),
    );
  }
}

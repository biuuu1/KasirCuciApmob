// Komponen UI bersama Admin (konversi dari frontend/src/admin/components/ui.jsx).
import 'package:flutter/material.dart';

class AdminColors {
  static const Color indigo = Color(0xFF4F46E5);
  static const Color slate900 = Color(0xFF0F172A);
  static const Color slate500 = Color(0xFF64748B);
  static const Color bg = Color(0xFFF8FAFC);
}

class SectionHeader extends StatelessWidget {
  final int number;
  final String title;
  final String subtitle;

  const SectionHeader({
    super.key,
    required this.number,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AdminColors.indigo.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '$number',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: AdminColors.indigo,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AdminColors.slate900,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 12, color: AdminColors.slate500),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class AdminCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const AdminCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}

void showAdminToast(BuildContext context, String message, {bool isError = false}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: isError ? Colors.red.shade700 : AdminColors.slate900,
      behavior: SnackBarBehavior.floating,
    ),
  );
}

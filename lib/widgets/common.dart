import '../core/locale.dart';
import 'package:flutter/material.dart';
import '../core/app_theme.dart';

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing, this.onTap});
  final String text;
  final String? trailing;
  final VoidCallback? onTap;
  @override Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(children: [
      Expanded(child: Text(text, style: Theme.of(context).textTheme.titleLarge)),
      if (trailing != null) TextButton(onPressed: onTap, child: Text(trailing!)),
    ]),
  );
}

class ContentCard extends StatelessWidget {
  const ContentCard({required this.child, super.key, this.onTap, this.padding = const EdgeInsets.all(16)});
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;
  @override Widget build(BuildContext context) => Card(child: InkWell(borderRadius: BorderRadius.circular(20), onTap: onTap, child: Padding(padding: padding, child: child)));
}

class EmptyState extends StatelessWidget {
  const EmptyState({required this.title, required this.icon, super.key, this.subtitle});
  final String title;
  final String? subtitle;
  final IconData icon;
  @override Widget build(BuildContext context) => Center(
    child: Padding(padding: const EdgeInsets.all(40), child: Column(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 64, color: AppColors.muted), const SizedBox(height: 16),
      Text(title, style: Theme.of(context).textTheme.titleMedium, textAlign: TextAlign.center),
      if (subtitle != null) Padding(padding: const EdgeInsets.only(top: 6), child: Text(subtitle!, textAlign: TextAlign.center)),
    ])),
  );
}

class ColorDot extends StatelessWidget {
  const ColorDot(this.color, {super.key, this.size = 11});
  final Color color;
  final double size;
  @override Widget build(BuildContext context) => Container(width: size, height: size, decoration: BoxDecoration(color: color, shape: BoxShape.circle));
}

Future<bool> confirmDelete(BuildContext context, String subject) async {
  final answer = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
    title: Text(tr('حذف مورد', "Delete item")), content: Text(tr('«$subject» حذف شود؟', "Delete \"$subject\"?")),
    actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(tr('انصراف', "Cancel"))),
      TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(tr('حذف', "Delete")))],
  ));
  return answer ?? false;
}

Widget pagePadding({required Widget child}) => Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: child);

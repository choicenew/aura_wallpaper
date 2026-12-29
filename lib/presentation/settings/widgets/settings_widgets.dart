import 'package:flutter/material.dart';

// 辅助组件：标�?
class SectionTitle extends StatelessWidget {
  final String text;
  final Color color;
  const SectionTitle(this.text, this.color, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12, left: 4),
        child: Text(text,
            style: TextStyle(color: color, fontSize: 12, letterSpacing: 1.2)),
      );
}

// 辅助组件：信息卡�?
Widget buildInfoCard(BuildContext context, String text, IconData icon) {
  final colorScheme = Theme.of(context).colorScheme;
  return Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8)),
    child: Row(children: [
      Icon(icon, color: colorScheme.onSurfaceVariant, size: 16),
      const SizedBox(width: 10),
      Expanded(
          child: Text(text,
              style: TextStyle(
                  color: colorScheme.onSurface,
                  fontFamily: "Monospace",
                  fontSize: 12))),
    ]),
  );
}

// 辅助组件：开�?
class ThemeSwitchTile extends StatelessWidget {
  final String title, subtitle;
  final bool value;
  final Function(bool) onChanged;
  final Color accentColor;

  const ThemeSwitchTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      activeColor: accentColor,
      title: Text(title,
          style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
      subtitle: Text(subtitle,
          style: TextStyle(
              fontSize: 11,
              color: Theme.of(context).textTheme.bodySmall?.color)),
      value: value,
      onChanged: onChanged,
    );
  }
}

// 辅助组件：下拉菜�?
class ThemeDropdownTile extends StatelessWidget {
  final String label;
  final String value;
  final Map<String, String> items;
  final Function(String?) onChanged;
  final Color accentColor;

  const ThemeDropdownTile({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(8)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: colorScheme.onSurface)),
          DropdownButton<String>(
            value: value,
            dropdownColor: colorScheme.surface,
            underline: const SizedBox(),
            icon: Icon(Icons.arrow_drop_down, color: accentColor),
            style: TextStyle(color: colorScheme.onSurface),
            items: items.entries
                .map(
                    (e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
                .toList(),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

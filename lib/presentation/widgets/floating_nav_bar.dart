import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class NavItem {
  final String label;
  final IconData icon;
  final IconData selectedIcon;
  const NavItem(this.label, this.icon, this.selectedIcon);
}

/// Rounded white bottom bar with a soft shadow. The selected item gets a tinted icon
/// background, a bold label and a short underline.
class FloatingNavBar extends StatelessWidget {
  final List<NavItem> items;
  final int index;
  final ValueChanged<int> onChanged;

  const FloatingNavBar({super.key, required this.items, required this.index, required this.onChanged});

  static const _accent = Color(0xFF3730A3); // deep indigo from the mockup

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 4, 16, 12),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(color: _accent.withOpacity(0.12), blurRadius: 24, offset: const Offset(0, 8)),
          ],
        ),
        child: Row(
          children: List.generate(items.length, (i) {
            final item = items[i];
            final selected = i == index;

            return Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => onChanged(i),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: 44,
                      height: 34,
                      decoration: BoxDecoration(
                        color: selected ? const Color(0xFFE8E6FA) : Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        selected ? item.selectedIcon : item.icon,
                        size: 24,
                        color: selected ? _accent : Colors.grey.shade700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.label,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                        color: selected ? _accent : Colors.grey.shade800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: selected ? 28 : 0,
                      height: 3,
                      decoration: BoxDecoration(color: _accent, borderRadius: BorderRadius.circular(3)),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
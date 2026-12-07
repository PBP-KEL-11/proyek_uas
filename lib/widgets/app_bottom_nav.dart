import 'package:flutter/material.dart';

/// Data satu item pada bottom nav bar.
class BottomNavItem {
  final String label;
  final IconData icon;

  const BottomNavItem({required this.label, required this.icon});
}

/// Bottom nav bar custom: background hijau tua, item aktif punya
/// pill hijau muda di belakang icon dan label menjadi bold.
class CustomBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<BottomNavItem> items;

  const CustomBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.items = defaultItems,
  });

  // ====== WARNA (ubah di sini kalau perlu) ======
  static const Color backgroundColor = Color(0xFF264D38);
  static const Color activePillColor = Color(0xFF5F8F5E);
  static const Color contentColor = Colors.white;

  // ====== ITEM DEFAULT (ganti icon di sini kalau mau) ======
  static const List<BottomNavItem> defaultItems = [
    BottomNavItem(label: 'Home', icon: Icons.home_outlined),
    BottomNavItem(label: 'Journal', icon: Icons.assignment_outlined),
    BottomNavItem(label: 'Schedule', icon: Icons.calendar_month_outlined),
    BottomNavItem(label: 'Plants', icon: Icons.eco_outlined), // approx, lihat catatan
    BottomNavItem(label: 'Greentrack', icon: Icons.table_chart_outlined), // approx
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      color: backgroundColor,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 14, 8, 10),
          child: Row(
            children: List.generate(items.length, (i) {
              return Expanded(
                child: _NavItemView(
                  item: items[i],
                  isSelected: i == currentIndex,
                  onTap: () => onTap(i),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _NavItemView extends StatelessWidget {
  final BottomNavItem item;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavItemView({
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            width: 64,
            height: 36,
            decoration: BoxDecoration(
              color: isSelected
                  ? CustomBottomNavBar.activePillColor
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(18),
            ),
            alignment: Alignment.center,
            child: Icon(
              item.icon,
              size: 26,
              color: CustomBottomNavBar.contentColor,
            ),
          ),
          const SizedBox(height: 8),
          AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 200),
            style: TextStyle(
              fontSize: 13,
              color: CustomBottomNavBar.contentColor,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
            ),
            child: Text(
              item.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

/* ============ CONTOH PEMAKAIAN ============

Scaffold(
  body: pages[_index],
  bottomNavigationBar: CustomBottomNavBar(
    currentIndex: _index,
    onTap: (i) => setState(() => _index = i),
  ),
);

*/
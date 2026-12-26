import 'package:flutter/material.dart';

import '../../core/brand.dart';
import '../community/community_screen.dart';
import '../discover/discover_screen.dart';
import '../join/join_tacia_screen.dart';
import '../profile/profile_screen.dart';
import '../programmes/programmes_screen.dart';
import 'home_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int index = 0;
  late final List<Widget> pages;

  @override
  void initState() {
    super.initState();

    pages = [
      HomeScreen(
        onOpenProfile: () => _selectPage(4),
        onOpenJoin: _openJoin,
        onOpenExplore: () => _selectPage(1),
        onOpenProgrammes: () => _selectPage(2),
        onOpenCommunity: () => _selectPage(3),
      ),
      const DiscoverScreen(),
      const ProgrammesScreen(),
      const CommunityScreen(),
      const ProfileScreen(),
    ];
  }

  void _selectPage(int value) {
    setState(() => index = value);
  }

  void _openJoin() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const JoinTaciaScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: index,
        children: pages,
      ),
      floatingActionButton: index == 4
          ? null
          : FloatingActionButton.extended(
              heroTag: 'join-tacia-main-action',
              onPressed: _openJoin,
              backgroundColor: Brand.purple,
              foregroundColor: Colors.white,
              elevation: 3,
              icon: const Icon(Icons.diversity_3_outlined),
              label: const Text(
                'JOIN TACIA',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  letterSpacing: .35,
                ),
              ),
            ),
      bottomNavigationBar: _TaciaNavigationDock(
        selectedIndex: index,
        onSelected: _selectPage,
      ),
    );
  }
}

class _TaciaNavigationDock extends StatelessWidget {
  const _TaciaNavigationDock({
    required this.selectedIndex,
    required this.onSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  static const Color _dock = Color(0xFF090711);
  static const Color _border = Color(0xFF292235);
  static const Color _selected = Color(0xFF9A72C7);
  static const Color _inactive = Color(0xFF898493);

  static const List<_DockItem> _items = [
    _DockItem(Icons.home_outlined, Icons.home_rounded, 'HOME'),
    _DockItem(Icons.explore_outlined, Icons.explore_rounded, 'EXPLORE'),
    _DockItem(Icons.grid_view_outlined, Icons.grid_view_rounded, 'PROGRAMMES'),
    _DockItem(Icons.groups_outlined, Icons.groups_rounded, 'COMMUNITY'),
    _DockItem(
      Icons.account_circle_outlined,
      Icons.account_circle_rounded,
      'PROFILE',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF21182D),
            Color(0xFF100D18),
            Color(0xFF08070D),
          ],
        ),
        border: const Border(
          top: BorderSide(color: _border, width: 0.8),
        ),
        boxShadow: [
          BoxShadow(
            color: Brand.purple.withValues(alpha: .10),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(5, 9, 5, 7),
          child: Row(
            children: List.generate(_items.length, (position) {
              final item = _items[position];
              final selected = selectedIndex == position;

              return Expanded(
                child: _DockButton(
                  item: item,
                  selected: selected,
                  selectedColor: _selected,
                  inactiveColor: _inactive,
                  onTap: () => onSelected(position),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _DockItem {
  const _DockItem(this.icon, this.activeIcon, this.label);

  final IconData icon;
  final IconData activeIcon;
  final String label;
}

class _DockButton extends StatelessWidget {
  const _DockButton({
    required this.item,
    required this.selected,
    required this.selectedColor,
    required this.inactiveColor,
    required this.onTap,
  });

  final _DockItem item;
  final bool selected;
  final Color selectedColor;
  final Color inactiveColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? selectedColor : inactiveColor;

    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(13),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          margin: const EdgeInsets.symmetric(horizontal: 2),
          padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 2),
          decoration: BoxDecoration(
            gradient: selected
                ? LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      selectedColor.withValues(alpha: .23),
                      selectedColor.withValues(alpha: .07),
                    ],
                  )
                : null,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: selected
                  ? selectedColor.withValues(alpha: .38)
                  : Colors.transparent,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: selectedColor.withValues(alpha: .10),
                      blurRadius: 10,
                      spreadRadius: -4,
                    ),
                  ]
                : null,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                selected ? item.activeIcon : item.icon,
                color: color,
                size: 21,
              ),
              const SizedBox(height: 5),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  item.label,
                  maxLines: 1,
                  style: TextStyle(
                    color: color,
                    fontSize: 8.5,
                    fontWeight: selected ? FontWeight.w900 : FontWeight.w700,
                    letterSpacing: .25,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

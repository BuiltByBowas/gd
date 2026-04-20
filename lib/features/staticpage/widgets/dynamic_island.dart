import 'package:flutter/material.dart';

enum IslandMode { collapsed, search }

class DynamicIsland extends StatefulWidget {
  final Color accentColor;
  final String currentCat;
  final Function(String) onCategoryChanged;
  final Function(String) onSearchChanged;

  const DynamicIsland({
    super.key,
    required this.accentColor,
    required this.currentCat,
    required this.onCategoryChanged,
    required this.onSearchChanged,
  });

  @override
  State<DynamicIsland> createState() => _DynamicIslandState();
}

class _DynamicIslandState extends State<DynamicIsland> {
  IslandMode islandMode = IslandMode.collapsed;

  final categories = [
    {'id': 'all', 'icon': Icons.space_dashboard_rounded, 'label': 'Home'},
    {'id': 'electronics', 'icon': Icons.electrical_services_rounded, 'label': 'Electronics'},
    {'id': 'software', 'icon': Icons.terminal_rounded, 'label': 'Software'},
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(40),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 24, offset: const Offset(0, 10))
        ],
      ),
      child: AnimatedSize(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
        child: Container(
          height: 56.0,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: _buildIslandContent(),
        ),
      ),
    );
  }

  Widget _buildIslandContent() {
    if (islandMode == IslandMode.search) {
      return Row(
        key: const ValueKey('search'),
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(width: 8),
          const Icon(Icons.search, color: Colors.grey),
          const SizedBox(width: 8),
          SizedBox(
            width: MediaQuery.of(context).size.width * 0.5,
            child: TextField(
              autofocus: true,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
              decoration: const InputDecoration(
                hintText: 'Search products...',
                hintStyle: TextStyle(color: Colors.grey),
                border: InputBorder.none,
                isDense: true,
              ),
              onChanged: widget.onSearchChanged,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, color: Colors.white),
            onPressed: () {
              setState(() => islandMode = IslandMode.collapsed);
              widget.onSearchChanged(''); // Clear search
            },
          )
        ],
      );
    }

    return Row(
      key: const ValueKey('collapsed'),
      mainAxisSize: MainAxisSize.min,
      children: [
        Tooltip(
          message: 'Search Products',
          preferBelow: false,
          verticalOffset: 20,
          child: GestureDetector(
            onTap: () => setState(() => islandMode = IslandMode.search),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF1C1C1E),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: Colors.blueAccent.withOpacity(0.5), blurRadius: 10, spreadRadius: 1, offset: const Offset(-2, 0)),
                  BoxShadow(color: Colors.purpleAccent.withOpacity(0.5), blurRadius: 10, spreadRadius: 1, offset: const Offset(2, 0)),
                ],
              ),
              child: const Icon(Icons.search, color: Colors.white, size: 18),
            ),
          ),
        ),
        const SizedBox(width: 4),
        ...categories.map((cat) {
          bool isSelected = widget.currentCat == cat['id'];
          return Tooltip(
            message: cat['label'] as String,
            preferBelow: false,
            verticalOffset: 24,
            child: GestureDetector(
              onTap: () => widget.onCategoryChanged(cat['id'] as String),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeOutCubic,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                padding: EdgeInsets.symmetric(horizontal: isSelected ? 16 : 10, vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? widget.accentColor : Colors.transparent,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: isSelected ? [BoxShadow(color: widget.accentColor.withOpacity(0.5), blurRadius: 12, spreadRadius: 1)] : [],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(cat['icon'] as IconData, color: isSelected ? Colors.white : Colors.grey.shade500, size: 20),
                    ClipRect(
                      child: AnimatedAlign(
                        duration: const Duration(milliseconds: 350),
                        curve: Curves.easeOutCubic,
                        alignment: Alignment.centerLeft,
                        widthFactor: isSelected ? 1.0 : 0.0,
                        child: Padding(
                          padding: const EdgeInsets.only(left: 8.0),
                          child: Text(
                            cat['label'] as String,
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14, letterSpacing: 0.2),
                            maxLines: 1,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ],
    );
  }
}
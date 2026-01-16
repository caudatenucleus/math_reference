import 'package:flutter/material.dart';

class JetBrainsMenu<T> extends StatefulWidget {
  final T value;
  final List<JetBrainsMenuItem<T>> items;
  final ValueChanged<T> onChanged;
  final Widget? icon;

  const JetBrainsMenu({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
    this.icon,
  });

  @override
  State<JetBrainsMenu<T>> createState() => _JetBrainsMenuState<T>();
}

class JetBrainsMenuItem<T> {
  final T value;
  final String label;
  final IconData? icon;

  const JetBrainsMenuItem({
    required this.value,
    required this.label,
    this.icon,
  });
}

class _JetBrainsMenuState<T> extends State<JetBrainsMenu<T>> {
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;
  bool _isOpen = false;

  void _toggleMenu() {
    if (_isOpen) {
      _closeMenu();
    } else {
      _openMenu();
    }
  }

  void _openMenu() {
    _overlayEntry = _createOverlayEntry();
    Overlay.of(context).insert(_overlayEntry!);
    setState(() => _isOpen = true);
  }

  void _closeMenu() {
    _overlayEntry?.remove();
    _overlayEntry = null;
    setState(() => _isOpen = false);
  }

  OverlayEntry _createOverlayEntry() {
    final renderBox = context.findRenderObject() as RenderBox;
    final size = renderBox.size;

    return OverlayEntry(
      builder: (context) => Stack(
        children: [
          // Click outside to close
          Positioned.fill(
            child: GestureDetector(
              onTap: _closeMenu,
              behavior: HitTestBehavior.translucent,
              child: Container(color: Colors.transparent),
            ),
          ),
          Positioned(
            width: 160, // Fixed width for menu
            child: CompositedTransformFollower(
              link: _layerLink,
              showWhenUnlinked: false,
              offset: Offset(0, size.height + 4),
              child: Material(
                elevation: 4,
                color: const Color(0xFF3C3F41),
                shadowColor: Colors.black.withValues(alpha: 0.5),
                shape: RoundedRectangleBorder(
                  side: const BorderSide(
                    color: Color(0xFF555555),
                    width: 1,
                  ), // Lighter border
                  borderRadius: BorderRadius.circular(2), // Sharper corners
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: widget.items.map((item) {
                    final isSelected = item.value == widget.value;
                    return _MenuItemWidget(
                      item: item,
                      isSelected: isSelected,
                      onTap: () {
                        widget.onChanged(item.value);
                        _closeMenu();
                      },
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: InkWell(
        onTap: _toggleMenu,
        borderRadius: BorderRadius.circular(4),
        hoverColor: Colors.white.withValues(alpha: 0.05),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              widget.icon ?? const SizedBox(),
              if (widget.icon != null) const SizedBox(width: 8),
              Text(
                widget.items.firstWhere((i) => i.value == widget.value).label,
                style: const TextStyle(fontSize: 12, color: Colors.white),
              ),
              const SizedBox(width: 4),
              Icon(
                _isOpen ? Icons.arrow_drop_up : Icons.arrow_drop_down,
                size: 16,
                color: Colors.white54,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuItemWidget<T> extends StatefulWidget {
  final JetBrainsMenuItem<T> item;
  final bool isSelected;
  final VoidCallback onTap;

  const _MenuItemWidget({
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_MenuItemWidget<T>> createState() => _MenuItemWidgetState<T>();
}

class _MenuItemWidgetState<T> extends State<_MenuItemWidget<T>> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          color: _isHovered
              ? const Color(0xFF4B6EAF) // Standard Selection Blue
              : widget.isSelected
              ? const Color(0xFF2D2F35)
              : Colors.transparent,
          child: Row(
            children: [
              if (widget.item.icon != null) ...[
                Icon(widget.item.icon, size: 14, color: Colors.white70),
                const SizedBox(width: 8),
              ],
              Text(
                widget.item.label,
                style: const TextStyle(fontSize: 12, color: Colors.white70),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

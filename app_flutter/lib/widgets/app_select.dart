import 'package:flutter/material.dart';

import '../core/theme.dart';

class AppSelectItem<T> {
  const AppSelectItem({required this.value, required this.label});

  final T value;
  final String label;
}

/// Selector propio (no el DropdownButton de Material): mismo estilo "glass"
/// del resto de la app y una animacion de apertura suave (fundido + escala),
/// en vez del rectangulo rigido que trae Material por defecto.
class AppSelect<T> extends StatefulWidget {
  const AppSelect({
    super.key,
    required this.hint,
    required this.items,
    required this.value,
    required this.onChanged,
    this.width,
  });

  final String hint;
  final List<AppSelectItem<T>> items;
  final T? value;
  final ValueChanged<T?> onChanged;
  final double? width;

  @override
  State<AppSelect<T>> createState() => _AppSelectState<T>();
}

class _AppSelectState<T> extends State<AppSelect<T>>
    with SingleTickerProviderStateMixin {
  final LayerLink _link = LayerLink();
  OverlayEntry? _entry;
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
    );
  }

  @override
  void dispose() {
    _removeOverlay();
    _controller.dispose();
    super.dispose();
  }

  String get _label {
    final match = widget.items.where((i) => i.value == widget.value);
    return match.isEmpty ? widget.hint : match.first.label;
  }

  void _toggle() => _entry != null ? _close() : _open();

  void _open() {
    final box = context.findRenderObject() as RenderBox;
    final size = box.size;

    _entry = OverlayEntry(
      builder: (context) => Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: _close,
            ),
          ),
          CompositedTransformFollower(
            link: _link,
            showWhenUnlinked: false,
            offset: Offset(0, size.height + 8),
            child: FadeTransition(
              opacity: _controller,
              child: ScaleTransition(
                scale: Tween(begin: 0.94, end: 1.0).animate(
                  CurvedAnimation(
                    parent: _controller,
                    curve: Curves.easeOutCubic,
                  ),
                ),
                alignment: Alignment.topCenter,
                child: Material(
                  color: Colors.transparent,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minWidth: size.width,
                      maxWidth: size.width < 220 ? 220 : size.width,
                      maxHeight: 280,
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF23232F),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.glassBorder),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black45,
                            blurRadius: 24,
                            offset: Offset(0, 12),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: widget.items.map((item) {
                            final selected = item.value == widget.value;
                            return InkWell(
                              onTap: () {
                                widget.onChanged(item.value);
                                _close();
                              },
                              hoverColor: AppColors.washTeal.withValues(
                                alpha: 0.14,
                              ),
                              splashColor: AppColors.washTeal.withValues(
                                alpha: 0.24,
                              ),
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 14,
                                ),
                                color: selected
                                    ? AppColors.washTeal.withValues(alpha: 0.18)
                                    : Colors.transparent,
                                child: Text(
                                  item.label,
                                  style: TextStyle(
                                    fontSize: 15,
                                    color: selected
                                        ? AppColors.washTeal
                                        : AppColors.textPrimary,
                                    fontWeight: selected
                                        ? FontWeight.w600
                                        : FontWeight.normal,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );

    Overlay.of(context).insert(_entry!);
    _controller.forward(from: 0);
    setState(() {});
  }

  void _close() {
    _controller.reverse().then((_) {
      _removeOverlay();
      if (mounted) setState(() {});
    });
  }

  void _removeOverlay() {
    _entry?.remove();
    _entry = null;
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _link,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: _toggle,
        hoverColor: AppColors.glassFill,
        child: Container(
          width: widget.width,
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  _label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16,
                    color: widget.value == null
                        ? AppColors.textSecondary
                        : AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              AnimatedRotation(
                turns: _entry != null ? 0.5 : 0,
                duration: const Duration(milliseconds: 180),
                child: const Icon(
                  Icons.keyboard_arrow_down,
                  size: 22,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Version de [AppSelect] integrada a un [Form], para los campos
/// obligatorios del formulario de crear pedido (zona, metodo de pago).
class AppSelectFormField<T> extends FormField<T> {
  AppSelectFormField({
    super.key,
    required String label,
    required List<AppSelectItem<T>> items,
    super.initialValue,
    super.validator,
    required ValueChanged<T?> onChanged,
  }) : super(
         builder: (state) {
           return Column(
             crossAxisAlignment: CrossAxisAlignment.stretch,
             children: [
               Text(
                 label,
                 style: const TextStyle(
                   color: AppColors.textSecondary,
                   fontSize: 13,
                 ),
               ),
               const SizedBox(height: 6),
               Container(
                 padding: const EdgeInsets.symmetric(
                   horizontal: 16,
                   vertical: 6,
                 ),
                 decoration: BoxDecoration(
                   color: AppColors.glassFill,
                   borderRadius: BorderRadius.circular(14),
                   border: Border.all(color: AppColors.glassBorder),
                 ),
                 child: AppSelect<T>(
                   hint: label,
                   items: items,
                   value: state.value,
                   width: double.infinity,
                   onChanged: (v) {
                     state.didChange(v);
                     onChanged(v);
                   },
                 ),
               ),
               if (state.hasError) ...[
                 const SizedBox(height: 4),
                 Text(
                   state.errorText!,
                   style: const TextStyle(
                     color: Color(0xFFF87171),
                     fontSize: 12,
                   ),
                 ),
               ],
             ],
           );
         },
       );
}

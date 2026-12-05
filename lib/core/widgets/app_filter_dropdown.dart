import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/l10n/app_localizations.dart';
import '../theme/app_theme.dart';
import '../../features/profile/providers/settings_provider.dart';

/// Один пункт кастомного випадаючого списку фільтра.
class AppFilterItem<T> {
  const AppFilterItem({
    required this.value,
    required this.label,
    this.detail,
  });

  /// Значення, яке потрапить у `onChanged` при виборі пункту.
  final T value;
  /// Текст пункту у списку.
  final String label;
  /// Додатковий рядок під назвою.
  final String? detail;
}

/// Кастомний випадаючий список для фільтрів: водойми, типи водойм,
/// види риби, періоди тощо.
///
/// Простий список під полем — без модального вікна, без іконок і без анімацій.
/// Відкривається при натисканні на поле, закривається при виборі пункту або
/// дотику поза списком.
class AppFilterDropdown<T> extends StatefulWidget {
  const AppFilterDropdown({
    super.key,
    this.label,
    required this.hint,
    required this.items,
    this.value,
    required this.onChanged,
    this.allOptionLabel,
    this.searchable = false,
    this.enabled = true,
    this.forceActiveColor = false,
    this.width,
  });

  /// Підпис над полем (наприклад, 'Водойма', 'Вид риби').
  final String? label;
  /// Текст-заглушка, коли нічого не обрано.
  final String hint;
  /// Доступні варіанти.
  final List<AppFilterItem<T>> items;
  /// Поточне обране значення (`null` — нічого / "Усі").
  final T? value;
  /// Викликається з новим значенням (або `null` при виборі "Усі").
  final ValueChanged<T?> onChanged;
  /// Якщо задано — додається перший рядок із таким текстом; вибір скидає значення у `null`.
  final String? allOptionLabel;
  /// Показувати поле пошуку всередині списку (для довгих переліків).
  final bool searchable;
  /// Чи дозволено відкривати список.
  final bool enabled;
  /// Примусово показувати текст і стрілку активним кольором, навіть якщо
  /// value == null (наприклад, коли обрано кастомний діапазон дат).
  final bool forceActiveColor;
  final double? width;

  @override
  State<AppFilterDropdown<T>> createState() => _AppFilterDropdownState<T>();
}

class _AppFilterDropdownState<T> extends State<AppFilterDropdown<T>> {
  OverlayEntry? _overlayEntry;
  String _query = '';

  /// Чи показувати поле пошуку всередині списку: якщо явно ввімкнено або
  /// список довгий — шукування убере відчуття "забаганого" списку.
  bool get _showSearch => widget.searchable || widget.items.length > 6;

  AppFilterItem<T>? _selectedItem() {
    for (final item in widget.items) {
      if (item.value == widget.value) {
        return item;
      }
    }
    return null;
  }

  /// Чи відкрито зараз випадаючий список.
  bool get _isOpen => _overlayEntry != null;

  List<AppFilterItem<T>> _filteredItems() {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return widget.items;
    return widget.items.where((item) {
      return item.label.toLowerCase().contains(q) ||
          (item.detail != null && item.detail!.toLowerCase().contains(q));
    }).toList();
  }

  String _displayText() {
    final selected = _selectedItem();
    if (selected != null) return selected.label;
    if (widget.value != null) return widget.value.toString();
    return widget.hint;
  }

  void _toggle() {
    if (!widget.enabled) return;
    if (_overlayEntry != null) {
      _close();
    } else {
      _open();
    }
  }

  void _open() {
    final renderBox = context.findRenderObject() as RenderBox;
    final size = renderBox.size;
    final offset = renderBox.localToGlobal(Offset.zero);
    _query = '';

    // Середня висота списку, щоб розрахувати, куди йому виїхати: вниз або вгору.
    final itemHeight = 44.0;
    final maxVisible = 7;
    final filtered = _filteredItems();
    final total = filtered.length + (widget.allOptionLabel != null ? 1 : 0);
    final visibleRows = total.clamp(0, maxVisible);
    final searchHeight = _showSearch ? 52.0 : 0.0;
    final dropdownHeight = searchHeight + visibleRows.toDouble() * itemHeight + 16.0;

    final fieldBottom = offset.dy + size.height + 6;
    final screenHeight = MediaQuery.of(context).size.height;
    final opensBelow = fieldBottom + dropdownHeight <= screenHeight;

    _overlayEntry = OverlayEntry(
      builder: (context) => StatefulBuilder(
        builder: (context, setDropdownState) => Stack(
          children: [
            // Дотік поза списком закриває його
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: _close,
                child: Container(color: Colors.transparent),
              ),
            ),
            Positioned(
              left: offset.dx,
              top: opensBelow ? fieldBottom : offset.dy - dropdownHeight - 6,
              width: widget.width ?? size.width,
              child: _buildDropdown(context, setDropdownState),
            ),
          ],
        ),
      ),
    );
    Overlay.of(context).insert(_overlayEntry!);
  }

  void _close() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  Widget _buildDropdown(BuildContext context, StateSetter setDropdownState) {
    final settings = context.watch<SettingsProvider>();
    final filtered = _filteredItems();
    final hasAll = widget.allOptionLabel != null;
    final total = filtered.length + (hasAll ? 1 : 0);
    final maxVisible = 4;
    final itemHeight = 44.0;

    return Material(
      color: settings.isDarkTheme ? AppColors.cardBackgroundDark : AppColors.cardBackground,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      elevation: 8,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_showSearch)
            Container(
              height: 52,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: TextField(
                autofocus: true,
                style: TextStyle(fontSize: 14, color: settings.isDarkTheme ? AppColors.textPrimaryDark : AppColors.textPrimary),
                decoration: InputDecoration(
                  hintText: AppLocalizations.of(context).t('search'),
                  hintStyle: TextStyle(
                    fontSize: 13,
                    color: settings.isDarkTheme ? AppColors.textSecondaryDark : AppColors.textSecondary,
                  ),
                  filled: true,
                  fillColor: settings.isDarkTheme ? const Color(0xFF1B2A28) : const Color(0xFFF5F9F8),
                  contentPadding: const EdgeInsets.symmetric(vertical: 2),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: settings.isDarkTheme ? AppColors.cardBorderDark : AppColors.cardBorder, width: 1),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(
                      color: settings.isDarkTheme ? AppColors.primaryTealDark : AppColors.primaryTeal,
                      width: 1.5,
                    ),
                  ),
                  isDense: true,
                ),
                onChanged: (value) {
                  _query = value;
                  setDropdownState(() {});
                },
              ),
            ),
          if (total == 0)
            SizedBox(
              height: 44,
              child: Center(
                child: Text(
                  AppLocalizations.of(context).t('no_options'),
                  style: TextStyle(fontSize: 13, color: settings.isDarkTheme ? AppColors.textSecondaryDark : AppColors.textSecondary),
                ),
              ),
            )
          else
            SizedBox(
              height: (total < maxVisible ? total : maxVisible).toDouble() * itemHeight + 16,
              child: ScrollbarTheme(
                data: ScrollbarThemeData(
                  thickness: WidgetStateProperty.all(5.0),
                  radius: const Radius.circular(4),
                  thumbColor: WidgetStateProperty.all(AppColors.primaryTeal),
                  trackColor: WidgetStateProperty.all(
                    AppColors.cardBorder.withValues(alpha: 0.25),
                  ),
                ),
                child: Scrollbar(
                  thumbVisibility: true,
                  trackVisibility: true,
                  radius: const Radius.circular(4),
                  child: ListView.builder(
                    shrinkWrap: true,
                    physics: const ClampingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    itemCount: total,
                    itemBuilder: (context, index) {
                  final isAll = hasAll && index == 0;
                  final item = isAll
                      ? null
                      : filtered[index - (hasAll ? 1 : 0)];
                  final selected = isAll
                      ? widget.value == null
                      : item != null && item.value == widget.value;
                  return InkWell(
                    borderRadius: BorderRadius.circular(selected ? 12 : 0),
                    onTap: () {
                      _close();
                      widget.onChanged(isAll ? null : item!.value);
                    },
                    child: Container(
                      height: itemHeight,
                      decoration: BoxDecoration(
                        color: selected ? AppColors.lightTealBg : (settings.isDarkTheme ? AppColors.cardBackgroundDark : Colors.white),
                        borderRadius: BorderRadius.circular(selected ? 12 : 0),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      alignment: Alignment.centerLeft,
                      child: Row(
                        children: [
                          if (selected) ...[
                            Icon(
                              Icons.check,
                              size: 16,
                              color: settings.isDarkTheme ? AppColors.primaryTealDark : AppColors.primaryTeal,
                            ),
                            const SizedBox(width: 8),
                          ],
                          Expanded(
                            child: Text(
                              isAll ? widget.allOptionLabel! : item!.label,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight:
                                    selected ? FontWeight.w700 : FontWeight.w600,
                                color: selected
                                    ? AppColors.primaryTeal
                                    : (settings.isDarkTheme ? AppColors.textPrimaryDark : AppColors.textPrimary),
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _overlayEntry?.remove();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.label != null) ...[
          Text(
            widget.label!,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: settings.isDarkTheme ? AppColors.textSecondaryDark : AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
        ],
        SizedBox(
          width: widget.width,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: widget.enabled ? _toggle : null,
            child: Container(
              height: 50,
              decoration: BoxDecoration(
                color: settings.isDarkTheme ? AppColors.cardBackgroundDark : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: _isOpen ? AppColors.primaryTeal : (settings.isDarkTheme ? AppColors.cardBorderDark : AppColors.cardBorder),
                  width: 1.2,
                ),
                boxShadow: _isOpen
                    ? [
                        BoxShadow(
                          color: settings.isDarkTheme
                              ? AppColors.primaryTealDark.withValues(alpha: 0.15)
                              : AppColors.primaryTeal.withValues(alpha: 0.15),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : null,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14.5,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _displayText(),
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: widget.forceActiveColor ||
                              _selectedItem() != null || widget.value != null
                              ? (settings.isDarkTheme ? AppColors.textPrimaryDark : AppColors.textPrimary)
                              : (settings.isDarkTheme ? const Color(0xFF6B7A78) : const Color(0xFF9AA8A7)),
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      Icons.keyboard_arrow_down,
                      color:
                          _isOpen || widget.forceActiveColor ||
                              _selectedItem() != null || widget.value != null
                              ? AppColors.primaryTeal
                              : (settings.isDarkTheme ? AppColors.textSecondaryDark : AppColors.textSecondary),
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/models/trip.dart';
import '../../../core/models/water_body.dart';
import '../../../core/models/catch_item.dart';
import '../../../core/repositories/storage_repository.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/widgets/tackle_card.dart';
import '../../../core/widgets/water_body_card.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/trips_provider.dart';
import '../../water_bodies/providers/water_bodies_provider.dart';
import '../../tackle/providers/tackle_provider.dart';
import '../../profile/providers/settings_provider.dart';
import '../widgets/basic_info_step.dart';
import '../widgets/catch_step.dart';
import '../widgets/notes_step.dart';
import '../widgets/tackle_step.dart';
import '../widgets/weather_step.dart';

class AddTripScreen extends StatefulWidget {
  final Trip? trip;

  const AddTripScreen({super.key, this.trip});

  @override
  State<AddTripScreen> createState() => _AddTripScreenState();
}

class _AddTripScreenState extends State<AddTripScreen> {
  String _selectedWaterBody = '';
  String _selectedWeather = 'Сонячно';

  // Вибрані снасті — порожньо за замовчуванням. При редагуванні виїзду
  // заповнюється з даних виїзду (initState), нічого не хардкодиться.
  final Set<String> _selectedTackle = {};

  final List<CatchItem> _catchItems = [];
  bool _catchStepExpanded = false;
  String _durationText = '';

  late final TextEditingController _dateCtrl;
  late final TextEditingController _startTimeCtrl;
  late final TextEditingController _endTimeCtrl;
  late final TextEditingController _temperatureCtrl;
  late final TextEditingController _windCtrl;
  late final TextEditingController _pressureCtrl;
  late final TextEditingController _notesCtrl;

  @override
  void initState() {
    super.initState();
    if (widget.trip == null) {
      final bodies = context.read<WaterBodiesProvider>().waterBodies;
      _selectedWaterBody = bodies.isNotEmpty ? bodies.last.name : '';
    } else {
      _selectedWaterBody = widget.trip?.waterBodyName ?? '';
    }
    _selectedWeather = widget.trip?.weather ?? 'Сонячно';
    _selectedTackle
      ..clear()
      ..addAll(widget.trip?.tackle ?? const <String>[]);
    _catchItems.clear();
    if (widget.trip != null) {
      _loadExistingCatches();
    }

    final tripDate = widget.trip?.date;
    final now = DateTime.now();
    final defaultDate = now.hour < 6 ? now.subtract(const Duration(days: 1)) : now;
    _dateCtrl = TextEditingController(
      text: tripDate != null
          ? '${tripDate.day.toString().padLeft(2, '0')}.${tripDate.month.toString().padLeft(2, '0')}.${tripDate.year}'
          : '${defaultDate.day.toString().padLeft(2, '0')}.${defaultDate.month.toString().padLeft(2, '0')}.${defaultDate.year}',
    );
    _startTimeCtrl = TextEditingController(text: widget.trip?.startTime ?? '06:00');
    _endTimeCtrl = TextEditingController(text: widget.trip?.endTime ?? '12:00');
    _temperatureCtrl = TextEditingController(text: widget.trip?.temperature ?? '+18°C');
    _windCtrl = TextEditingController(text: widget.trip?.wind ?? '3 м/с Пн-Зх');
    _pressureCtrl = TextEditingController(text: widget.trip?.pressure ?? '752 мм');
    _notesCtrl = TextEditingController(text: widget.trip?.notes ?? '');

    _startTimeCtrl.addListener(_recomputeDuration);
    _endTimeCtrl.addListener(_recomputeDuration);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _durationText = widget.trip?.duration ?? _computeDuration(_startTimeCtrl.text, _endTimeCtrl.text);
  }

  Future<void> _loadExistingCatches() async {
    if (widget.trip == null) return;
    final catches = await context.read<TripsProvider>().getCatches(widget.trip!.id);
    if (mounted) {
      setState(() => _catchItems..clear()..addAll(catches));
    }
  }

  @override
  void dispose() {
    _startTimeCtrl.removeListener(_recomputeDuration);
    _endTimeCtrl.removeListener(_recomputeDuration);
    _dateCtrl.dispose();
    _startTimeCtrl.dispose();
    _endTimeCtrl.dispose();
    _temperatureCtrl.dispose();
    _windCtrl.dispose();
    _pressureCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _recomputeDuration() {
    setState(() {
      _durationText = _computeDuration(_startTimeCtrl.text, _endTimeCtrl.text);
    });
  }

  void _toggleTackle(String item) {
    setState(() {
      if (_selectedTackle.contains(item)) {
        _selectedTackle.remove(item);
      } else {
        _selectedTackle.add(item);
      }
    });
  }

  DateTime _parseDate(String text) {
    try {
      final parts = text.trim().split('.');
      if (parts.length == 3) {
        return DateTime(int.parse(parts[2]), int.parse(parts[1]), int.parse(parts[0]));
      }
    } catch (_) {}
    return DateTime.now();
  }

  String _computeDuration(String start, String end) {
    final l10n = AppLocalizations.of(context);
    try {
      final s = start.trim().split(':');
      final e = end.trim().split(':');
      if (s.length == 2 && e.length == 2) {
        final startMins = int.parse(s[0]) * 60 + int.parse(s[1]);
        final endMins = int.parse(e[0]) * 60 + int.parse(e[1]);
        final diff = endMins - startMins;
        if (diff > 0) {
          final h = diff ~/ 60;
          final m = diff % 60;
          return '$h ${l10n.t('duration.hour')} $m ${l10n.t('duration.minute')}';
        }
      }
    } catch (_) {}
    return '0 ${l10n.t('duration.hour')} 0 ${l10n.t('duration.minute')}';
  }

  Future<void> _saveTrip() async {
    final l10n = AppLocalizations.of(context);
    if (_selectedWaterBody.isEmpty) {
      showAppSnackBar(
        context,
        message: l10n.t('trips.add.water_body_hint'),
        isError: true,
      );
      return;
    }

    final date = _parseDate(_dateCtrl.text);
    final start = _startTimeCtrl.text.trim();
    final end = _endTimeCtrl.text.trim();
    final userId = context.read<AuthProvider>().user?.uid ?? '';

    // Склеюємо обрану дату з часом початку виїзду, щоб у trip.date був reaisний час,
    // а не північ (00:00), який залишається якщо брати тільки дату.
    final startParts = start.trim().split(':');
    final tripDate = DateTime(
      date.year,
      date.month,
      date.day,
      int.parse(startParts[0]),
      int.parse(startParts[1]),
    );

    // Перевірка: час закінчення має бути пізніше за час початку.
    final endParts = end.trim().split(':');
    if (endParts.length == 2) {
      final startMins = int.parse(startParts[0]) * 60 + int.parse(startParts[1]);
      final endMins = int.parse(endParts[0]) * 60 + int.parse(endParts[1]);
      if (endMins <= startMins) {
        showAppSnackBar(
          context,
          message: l10n.t('trips.error.end_time_after_start'),
          isError: true,
        );
        return;
      }
    }

    // Перевірка: дата та час початку не можуть бути в майбутньому.
    final now = DateTime.now();
    if (tripDate.isAfter(now)) {
      showAppSnackBar(
        context,
        message: l10n.t('trips.error.date_not_future'),
        isError: true,
      );
      return;
    }

    // Локація береться з обраної водойми, щоб не зберігати захардкожені дані.
    // Фото виїзду є власною істоюю — НЕ копіюється з водойми, вони незалежні.
    final waterBody = context.read<WaterBodiesProvider>().allWaterBodies.firstWhere(
      (wb) => wb.name == _selectedWaterBody,
      orElse: () => WaterBody(
        id: '',
        userId: userId,
        name: _selectedWaterBody,
        type: '',
        location: '',
        notes: '',
        imageUrl: '',
      ),
    );
    final location =
        waterBody.location.isNotEmpty
            ? waterBody.location
            : _selectedWaterBody;

    // Найвагоміша риба для попереднього перегляду картки виїзду.
    final heaviestCatch = CatchItem.maxByWeight(_catchItems);

    final trip = Trip(
      id: widget.trip?.id ?? const Uuid().v4(),
      userId: userId,
      waterBodyName: _selectedWaterBody,
      location: location,
      date: tripDate,
      startTime: start,
      endTime: end,
      duration: _durationText,
      temperature: _temperatureCtrl.text.trim(),
      weather: _selectedWeather,
      wind: _windCtrl.text.trim(),
      pressure: _pressureCtrl.text.trim(),
      // Фото виїзду — власна істоюя. При створенні копіюємо фото водойми
      // як початкове значення; при редагуванні зберігаємо існуюче фото виїзду,
      // щоб подальші зміни фото водойми на нього не впливали.
      imageUrl: widget.trip?.imageUrl ?? waterBody.imageUrl,
      tackle: _selectedTackle.toList(),
      fishNames: _catchItems
          .map((c) => c.fishName.trim())
          .where((name) => name.isNotEmpty)
          .toSet()
          .toList(),
      // Найвагоміша риба для попереднього перегляду картки виїзду.
      maxWeightFishName: heaviestCatch?.fishName.trim() ?? '',
      maxWeight: heaviestCatch != null ? CatchItem.formatWeight(heaviestCatch.weight, unit: l10n.t('unit.kg')) : '',
      notes: _notesCtrl.text.trim(),
    );

    final tripsProvider = context.read<TripsProvider>();
    final waterBodiesProvider = context.read<WaterBodiesProvider>();
    final tackleProvider = context.read<TackleProvider>();
    final storage = context.read<StorageRepository>();
    final errors = <String>[];

    try {
      // Завантажуємо нові фото улову у Supabase Storage перед збереженням виїзду.
      // Фото вантажиться лише коли користувач фактично зберігає виїзд (створити або оновити),
      // а не одразу при виборі з галереї.
      for (var i = 0; i < _catchItems.length; i++) {
        final c = _catchItems[i];
        if (c.imageFile != null) {
          // Спочатку завантажуємо нове фото, і лише після успіху видаляємо старе,
          // щоб при помилці завантаження не втратити попереднє фото.
          final path =
              '$userId/catch_photos/${DateTime.now().millisecondsSinceEpoch}.jpg';
          final url = await storage.uploadFile(c.imageFile!, path);
          if (c.imageUrl.isNotEmpty) {
            final oldPath = TripsProvider.storagePathFromUrl(c.imageUrl);
            if (oldPath != null) {
              try {
                await storage.deleteFile(oldPath);
              } catch (_) {
                // Фото вже видалене або недоступне — продовжуємо.
              }
            }
          }
          _catchItems[i] = c.copyWith(imageUrl: url, imageFile: null);
        }
      }

      if (widget.trip != null) {
        // Редагування: якщо водойма змінилась — зменшуємо лічильник старої та збільшуємо нову.
        // Виклики очікуємо, щоб помилки оновлення лічильників не збігали tíхо.
        final oldWaterBody = widget.trip?.waterBodyName;
        if (oldWaterBody != null && oldWaterBody != _selectedWaterBody) {
          try {
            await waterBodiesProvider.decrementTripsCount(oldWaterBody);
          } catch (e) {
            errors.add('водойми (декремент): $e');
          }
          if (_selectedWaterBody.isNotEmpty) {
            try {
              await waterBodiesProvider.incrementTripsCount(_selectedWaterBody);
            } catch (e) {
              errors.add('водойми (інкремент): $e');
            }
          }
        }

        // Синхронізуємо лічильники виїздів для снастей: зменшуємо ті, що випали з виїзду,
        // та збільшуємо нові.
        final oldTackle = widget.trip?.tackle ?? const <String>[];
        final newTackle = trip.tackle;
        for (final name in oldTackle) {
          if (!newTackle.contains(name)) {
            try {
              await tackleProvider.decrementTripsCount(name);
            } catch (e) {
              errors.add('снасті «$name» (декремент): $e');
            }
          }
        }
        for (final name in newTackle) {
          if (!oldTackle.contains(name)) {
            try {
              await tackleProvider.incrementTripsCount(name);
            } catch (e) {
              errors.add('снасті «$name» (інкремент): $e');
            }
          }
        }

        await tripsProvider.updateTrip(trip.id, trip);

        // Синхронізуємо улов у підколекції `trips/{tripId}/catches`.
        final existing = await tripsProvider.getCatches(trip.id);
        final existingIds = existing.map((c) => c.id).toSet();
        final newIds = _catchItems.map((c) => c.id).toSet();

        // Видаляємо лише улови, що більше не входять у виїзд (і їх фото зі сховища).
        for (final c in existing) {
          if (!newIds.contains(c.id) && c.imageUrl.isNotEmpty) {
            final path = TripsProvider.storagePathFromUrl(c.imageUrl);
            if (path != null) {
              try {
                await storage.deleteFile(path);
              } catch (_) {
                // Фото вже видалене або недоступне — продовжуємо.
              }
            }
          }
          if (!newIds.contains(c.id)) {
            await tripsProvider.deleteCatch(trip.id, c.id);
          }
        }

        // Додаємо нові улова та оновлюємо збережені (без видалення їх фото).
        for (final c in _catchItems) {
          if (existingIds.contains(c.id)) {
            await tripsProvider.updateCatch(trip.id, c.copyWith(tripId: trip.id));
          } else {
            await tripsProvider.addCatch(trip.id, c.copyWith(tripId: trip.id));
          }
        }

        if (!mounted) return;
        showAppSnackBar(
          context,
          message: l10n.t('snack.success.updated'),
          isError: false,
        );
        if (errors.isNotEmpty && mounted) {
          showAppSnackBar(
            context,
            message: 'Зміни збережено, але деякі лічильники не оновились: ${errors.join('; ')}',
            isError: true,
          );
        }
      } else {
        await tripsProvider.addTrip(trip);

        // Оновлюємо лічильники виїздів для обраної водойми та кожної обраної снасті.
        // Очікуємо кожен виклик: раніше вони запускались «у тлі» без await, тому
        // будь-яка помилка оновлення лічильника збігала тихо — виїзд додавався,
        // а лічильник заличався на 0 і користувач про це ніколи не дізнається.
        if (_selectedWaterBody.isNotEmpty) {
          try {
            await waterBodiesProvider.incrementTripsCount(_selectedWaterBody);
          } catch (e) {
            errors.add('водойми: $e');
          }
        }
        // Кожна обрана снасть отримує +1 до лічильника виїздів.
        for (final name in trip.tackle) {
          try {
            await tackleProvider.incrementTripsCount(name);
          } catch (e) {
            errors.add('снасті «$name»: $e');
          }
        }

        // Зберігаємо позиції улову у підколекції виїзду.
        for (final c in _catchItems) {
          await tripsProvider.addCatch(trip.id, c.copyWith(tripId: trip.id));
        }
        if (!mounted) return;
        showAppSnackBar(
          context,
          message: l10n.t('snack.success.added'),
          isError: false,
        );
        if (errors.isNotEmpty && mounted) {
          showAppSnackBar(
            context,
            message: 'Деякі лічильники не оновились: ${errors.join('; ')}',
            isError: true,
          );
        }
      }
    } catch (e) {
      if (mounted) {
        showAppSnackBar(
          context,
          message: l10n.t('trips.error.save_failed', {'error': e.toString()}),
          isError: true,
        );
      }
      return;
    }
    if (mounted) Navigator.pop(context);
  }

  /// Додати нову водойму через форму та обрти нею виїзд.
  Future<void> _onAddWaterBody() async {
    await showWaterBodyFormSheet(
      context,
      onSave: (body) {
        context.read<WaterBodiesProvider>().addWaterBody(body);
        setState(() => _selectedWaterBody = body.name);
      },
    );
  }

  /// Додати нову снасть через форму та відмітити її вибраною.
  Future<void> _onAddTackle() async {
    await showTackleFormSheet(
      context,
      onSave: (item) async {
        await context.read<TackleProvider>().addTackle(item);
        setState(() => _selectedTackle.add(item.name));
      },
    );
  }

  /// Додати рибу до улову: одразу форма додання позиції (модальний bottom sheet),
  /// фото вибирається всередині форми за бажанням.
  Future<void> _addFish() async {
    final item = await showModalBottomSheet<CatchItem?>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => FishItemFormDialog(
        startTime: _startTimeCtrl.text.trim(),
        endTime: _endTimeCtrl.text.trim(),
      ),
    );
    if (mounted && item != null) {
      setState(() {
        _catchItems.add(item);
        _catchStepExpanded = true;
      });
    }
  }

  void _removeFish(int index) {
    setState(() => _catchItems.removeAt(index));
  }

  /// Редагувати існуючу позицію улову: відкривається та сама форма, що й для
  /// створення улову, але попередньо заповнена даними обраної позиції.
  Future<void> _editFish(int index) async {
    final item = await showModalBottomSheet<CatchItem?>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => FishItemFormDialog(
        item: _catchItems[index],
        startTime: _startTimeCtrl.text.trim(),
        endTime: _endTimeCtrl.text.trim(),
      ),
    );
    if (mounted && item != null) {
      setState(() => _catchItems[index] = item);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final waterBodies = context.watch<WaterBodiesProvider>();
    final tackles = context.watch<TackleProvider>();
    final settings = context.watch<SettingsProvider>();
    final isDark = settings.isDarkTheme;
    final waterBodyNames = waterBodies.waterBodies.map((wb) => wb.name).toList();

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundBottomDark : AppColors.backgroundBottom,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              isDark ? AppColors.backgroundTopDark : AppColors.backgroundTop,
              isDark ? AppColors.backgroundBottomDark : AppColors.backgroundBottom,
            ],
            stops: [0.0, 0.25],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // Основний скрол форми
              SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Кнопка "< До списку виїздів"
                    InkWell(
                      onTap: () => Navigator.pop(context),
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.chevron_left,
                              color: isDark ? AppColors.primaryTealDark : AppColors.primaryTeal,
                              size: 20,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              l10n.t('trips.back_to_list'),
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: isDark ? AppColors.primaryTealDark : AppColors.primaryTeal,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),

                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.trip != null
                                    ? l10n.t('trips.edit_trip')
                                    : l10n.t('trips.add.title'),
                                style: TextStyle(
                                  fontSize: 30,
                                  fontWeight: FontWeight.w800,
                                color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimary,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              SizedBox(height: 6),
                              Text(
                                l10n.t('trips.add_trip_desc'),
                                style: TextStyle(
                                  fontSize: 14,
                                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary,
                                  height: 1.35,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Картка 1: Основна інформація
                    BasicInfoStep(
                      selectedWaterBody: _selectedWaterBody,
                      waterBodyNames: waterBodyNames,
                      onWaterBodyChanged: (val) =>
                          setState(() => _selectedWaterBody = val),
                      dateCtrl: _dateCtrl,
                      startTimeCtrl: _startTimeCtrl,
                      endTimeCtrl: _endTimeCtrl,
                      durationText: _durationText,
                      onAddWaterBody: _onAddWaterBody,
                    ),
                    const SizedBox(height: 16),

                    // Картка 2: Погода
                    WeatherStep(
                      selectedWeather: _selectedWeather,
                      onWeatherChanged: (val) =>
                          setState(() => _selectedWeather = val),
                      temperatureCtrl: _temperatureCtrl,
                      windCtrl: _windCtrl,
                      pressureCtrl: _pressureCtrl,
                    ),
                    const SizedBox(height: 16),

                    // Картка 3: Спорядження
                    TackleStep(
                      selectedTackle: _selectedTackle,
                      onTackleToggle: _toggleTackle,
                      onAddTackle: _onAddTackle,
                      tackles: tackles.allTackles,
                    ),
                    const SizedBox(height: 16),

                    // Картка 4: Улов
                    CatchStep(
                      catchItems: _catchItems,
                      expanded: _catchStepExpanded,
                      onToggle: () =>
                          setState(() => _catchStepExpanded = !_catchStepExpanded),
                      onAddFish: _addFish,
                      onRemoveFish: _removeFish,
                      onEditFish: _editFish,
                    ),
                    const SizedBox(height: 16),

                    // Картка 5: Нотатки
                    NotesStep(
                      notesCtrl: _notesCtrl,
                    ),
                  ],
                ),
              ),

              // Фіксована кнопка "Зберегти виїзд" знизу
              Positioned(
                left: 20,
                right: 20,
                bottom: 16,
                child: SizedBox(
                  height: 54,
                  child: ElevatedButton.icon(
                    onPressed: _saveTrip,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isDark ? AppColors.primaryTealDark : AppColors.primaryTeal,
                      foregroundColor: Colors.white,
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    icon: const Icon(Icons.set_meal_outlined, size: 20),
                    label: Text(
                      widget.trip != null
                          ? l10n.t('trips.add.save_changes')
                          : l10n.t('trips.add.save_trip'),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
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

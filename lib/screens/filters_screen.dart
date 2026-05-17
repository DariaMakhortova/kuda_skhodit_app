import 'package:flutter/material.dart';

import '../models/place.dart';
import '../models/place_filter.dart';
import '../state/app_controller.dart';

class FiltersScreen extends StatefulWidget {
  const FiltersScreen({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  State<FiltersScreen> createState() => _FiltersScreenState();
}

class _FiltersScreenState extends State<FiltersScreen> {
  late PlaceFilter _draft;

  @override
  void initState() {
    super.initState();
    _draft = widget.controller.filters;
  }

  Future<void> _apply() async {
    await widget.controller.updateFilters(_draft);
    if (!mounted) {
      return;
    }
    Navigator.of(context).pop();
  }

  Future<void> _reset() async {
    setState(() {
      _draft = const PlaceFilter();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Фильтры'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _SectionTitle(title: 'Категория', theme: theme),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: PlaceCategory.values
                  .map(
                    (category) => ChoiceChip(
                      label: Text(category.label),
                      selected: _draft.category == category,
                      onSelected: (_) {
                        setState(() {
                          _draft = _draft.copyWith(
                            category: _draft.category == category
                                ? null
                                : category,
                          );
                        });
                      },
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 24),
            _SectionTitle(title: 'Цена', theme: theme),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: PriceLevel.values
                  .map(
                    (level) => ChoiceChip(
                      label: Text(level.label),
                      selected: _draft.priceLevel == level,
                      onSelected: (_) {
                        setState(() {
                          _draft = _draft.copyWith(
                            priceLevel: _draft.priceLevel == level
                                ? null
                                : level,
                          );
                        });
                      },
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 24),
            _SectionTitle(title: 'Минимальный рейтинг', theme: theme),
            Text(
              _draft.minimumRating == 0
                  ? 'Любой рейтинг'
                  : 'От ${_draft.minimumRating.toStringAsFixed(1)}',
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            Slider(
              value: _draft.minimumRating.clamp(0, 5).toDouble(),
              min: 0,
              max: 5,
              divisions: 10,
              label: _draft.minimumRating == 0
                  ? 'Любой'
                  : _draft.minimumRating.toStringAsFixed(1),
              onChanged: (value) {
                setState(() {
                  _draft = _draft.copyWith(minimumRating: value);
                });
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String?>(
              value: _draft.district,
              decoration: const InputDecoration(
                labelText: 'Район',
              ),
              items: <DropdownMenuItem<String?>>[
                const DropdownMenuItem<String?>(
                  value: null,
                  child: Text('Любой район'),
                ),
                ...widget.controller.districts.map(
                  (district) => DropdownMenuItem<String?>(
                    value: district,
                    child: Text(district),
                  ),
                ),
              ],
              onChanged: (value) {
                setState(() {
                  _draft = _draft.copyWith(district: value);
                });
              },
            ),
            const SizedBox(height: 24),
            SwitchListTile(
              value: _draft.openNowOnly,
              title: const Text('Открыто сейчас'),
              subtitle: const Text('Показывать только открытые места'),
              contentPadding: EdgeInsets.zero,
              onChanged: (value) {
                setState(() {
                  _draft = _draft.copyWith(openNowOnly: value);
                });
              },
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              value: _draft.nearbyOnly,
              title: const Text('Рядом'),
              subtitle: const Text('Только места с быстрой доступностью'),
              contentPadding: EdgeInsets.zero,
              onChanged: (value) {
                setState(() {
                  _draft = _draft.copyWith(nearbyOnly: value);
                });
              },
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              value: _draft.highRatingOnly,
              title: const Text('Высокий рейтинг'),
              subtitle: const Text('Автоматически поднимает планку до 4.6'),
              contentPadding: EdgeInsets.zero,
              onChanged: (value) {
                setState(() {
                  _draft = _draft.copyWith(highRatingOnly: value);
                });
              },
            ),
            const SizedBox(height: 24),
            _SectionTitle(title: 'Формат', theme: theme),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: VisitFormat.values
                  .map(
                    (format) => ChoiceChip(
                      label: Text(format.label),
                      selected: _draft.format == format,
                      onSelected: (_) {
                        setState(() {
                          _draft = _draft.copyWith(
                            format: _draft.format == format ? null : format,
                          );
                        });
                      },
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 28),
            Row(
              children: <Widget>[
                Expanded(
                  child: OutlinedButton(
                    onPressed: _reset,
                    child: const Text('Сбросить'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: _apply,
                    child: const Text('Применить'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.title,
    required this.theme,
  });

  final String title;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

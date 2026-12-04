import 'package:flutter/material.dart';
import '../language.dart';

class TimeSliceStrip extends StatelessWidget {
  const TimeSliceStrip({
    super.key,
    required this.slices,
    this.totalAp = 8,
    this.abbreviations = const {},
  }) : assert(totalAp > 0);

  final List<(String, Color)> slices;
  final int totalAp;
  final Map<String, String> abbreviations;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final assigned = slices.length.clamp(0, totalAp);
    final remaining = totalAp - assigned;
    return Semantics(
      container: true,
      label: context.choose(
        'CPU slices: $totalAp total, $assigned assigned, $remaining free',
        'CPU 时间片，共 $totalAp 格，已分配 $assigned 格，剩余 $remaining 格',
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(
            child: Wrap(
              spacing: 14,
              runSpacing: 4,
              children: [
                Text(
                    context.choose('$assigned / $totalAp AP assigned',
                        '已分配 $assigned / $totalAp AP'),
                    style: theme.textTheme.labelLarge),
                Text(context.choose('$remaining AP free', '剩余 $remaining AP'),
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: remaining > 0
                          ? colors.primary
                          : colors.onSurfaceVariant,
                    )),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (var i = 0; i < totalAp; i++)
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: i == totalAp - 1 ? 0 : 4),
                    child: _TimeSliceSlot(
                      index: i,
                      slice: i < assigned ? slices[i] : null,
                      abbreviations: abbreviations,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TimeSliceSlot extends StatelessWidget {
  const _TimeSliceSlot(
      {required this.index, required this.slice, required this.abbreviations});
  final int index;
  final (String, Color)? slice;
  final Map<String, String> abbreviations;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final value = slice;
    final label = value?.$1 ?? context.choose('unassigned', '未分配');
    final background = value?.$2 ?? colors.surfaceContainerHighest;
    final foreground = value == null
        ? colors.onSurfaceVariant
        : ThemeData.estimateBrightnessForColor(background) == Brightness.dark
            ? Colors.white
            : Colors.black87;
    final fullLabel =
        context.choose('Slot ${index + 1}, $label', '第 ${index + 1} 格，$label');
    return Semantics(
      label: fullLabel,
      excludeSemantics: true,
      child: Tooltip(
        message: fullLabel,
        child: Container(
          height: 44,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 2),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(6),
            border: value == null ? Border.all(color: colors.outline) : null,
          ),
          child: GameText(
            value == null ? '—' : abbreviations[label] ?? label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall
                ?.copyWith(color: foreground, fontWeight: FontWeight.w700),
          ),
        ),
      ),
    );
  }
}

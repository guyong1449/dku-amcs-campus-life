import 'package:flutter/material.dart';

import '../../domain/engine/campus_expression.dart';
import '../../domain/models/campus_appearance.dart';
import '../language.dart';
import '../theme.dart';

class CampusPortrait extends StatelessWidget {
  const CampusPortrait({
    super.key,
    required this.size,
    this.appearance = const CampusAppearance(),
    this.expression = CampusExpression.neutral,
  });

  final double size;
  final CampusAppearance appearance;
  final CampusExpression expression;

  @override
  Widget build(BuildContext context) => SizedBox.square(
        dimension: size,
        child: FittedBox(
          alignment: Alignment.bottomCenter,
          child: SizedBox(
            width: 334,
            height: 354,
            child: Stack(children: [
              _layer('${appearance.character.assetPrefix}${expression.asset}',
                  key: ValueKey('avd-face:${expression.name}')),
              if (appearance.hoodie != CampusHoodie.cocoa)
                _layer(appearance.hoodie.layer),
              if (appearance.scarf != CampusScarf.none)
                _layer(appearance.scarf.layer),
            ]),
          ),
        ),
      );

  // The original face, hoodie, and scarf layers share a 420 × 720 canvas.
  static Widget _layer(String name, {Key? key}) => Positioned(
        left: -39,
        top: -33,
        width: 420,
        height: 720,
        child: Image.asset('assets/ui/avd/$name.png',
            key: key, gaplessPlayback: true, excludeFromSemantics: true),
      );
}

Future<CampusAppearance?> chooseCampusAppearance(
  BuildContext context,
  CampusAppearance current, {
  required bool starting,
}) =>
    Navigator.of(context).push<CampusAppearance>(
      MaterialPageRoute<CampusAppearance>(
        fullscreenDialog: true,
        builder: (_) => _CampusWardrobe(initial: current, starting: starting),
      ),
    );

class _CampusWardrobe extends StatefulWidget {
  const _CampusWardrobe({required this.initial, required this.starting});

  final CampusAppearance initial;
  final bool starting;

  @override
  State<_CampusWardrobe> createState() => _CampusWardrobeState();
}

class _CampusWardrobeState extends State<_CampusWardrobe> {
  late CampusCharacter _character = widget.initial.character;
  late CampusHoodie _hoodie = widget.initial.hoodie;
  late CampusScarf _scarf = widget.initial.scarf;

  @override
  Widget build(BuildContext context) {
    final appearance =
        CampusAppearance(character: _character, hoodie: _hoodie, scarf: _scarf);
    final expressionCount = campusExpressionsFor(_character).length;
    return Scaffold(
      key: const ValueKey('wardrobe-page'),
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(context.choose('Appearance', '造型')),
        actions: [
          TextButton(
            onPressed: () => _showExpressions(context, appearance),
            child: Text(context.choose(
                'Expressions ($expressionCount)', '表情图鉴（$expressionCount）')),
          )
        ],
      ),
      body: SafeArea(
          bottom: false,
          child: LayoutBuilder(
              builder: (context, bounds) => Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ColoredBox(
                            color: panelLift,
                            child: Center(
                              child: CampusPortrait(
                                  size: (bounds.maxHeight * .28)
                                      .clamp(0, 185)
                                      .toDouble(),
                                  appearance: appearance),
                            )),
                        Expanded(
                            child: ListView(
                                padding: const EdgeInsets.all(16),
                                children: [
                              for (final tone in CampusSkinTone.values) ...[
                                Text(context.choose(tone.english, tone.chinese),
                                    style: sectionStyle(context)),
                                Wrap(spacing: 8, children: [
                                  for (final cast in CampusCharacter.values
                                      .where((c) => c.skinTone == tone))
                                    ChoiceChip(
                                      key: ValueKey(
                                          'wardrobe-character-${cast.name}'),
                                      selected: _character == cast,
                                      label: Text(context.choose(
                                          cast.english, cast.chinese)),
                                      onSelected: (_) =>
                                          setState(() => _character = cast),
                                    ),
                                ]),
                                const SizedBox(height: 8),
                              ],
                              _picker(
                                key: const ValueKey('wardrobe-hoodie'),
                                label: context.choose('Hoodie', '卫衣'),
                                value: _hoodie,
                                choices: CampusHoodie.values,
                                name: (hoodie) => context.choose(
                                    hoodie.english, hoodie.chinese),
                                onSelected: (hoodie) =>
                                    setState(() => _hoodie = hoodie),
                              ),
                              const SizedBox(height: 8),
                              _picker(
                                key: const ValueKey('wardrobe-scarf'),
                                label: context.choose('Scarf', '围巾'),
                                value: _scarf,
                                choices: CampusScarf.values,
                                name: (scarf) => context.choose(
                                    scarf.english, scarf.chinese),
                                onSelected: (scarf) =>
                                    setState(() => _scarf = scarf),
                              ),
                            ])),
                      ]))),
      bottomNavigationBar: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
            child: FilledButton(
              style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48)),
              onPressed: () => Navigator.pop(context, appearance),
              child: Text(widget.starting
                  ? context.choose('Start campus life', '开始校园生活')
                  : context.choose('Save my look', '保存造型')),
            ),
          )),
    );
  }

  Widget _picker<T extends Enum>({
    required Key key,
    required String label,
    required T value,
    required List<T> choices,
    required String Function(T) name,
    required ValueChanged<T> onSelected,
  }) =>
      InputDecorator(
        decoration: InputDecoration(
            labelText: label,
            border: const OutlineInputBorder(),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12)),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<T>(
            key: key,
            isExpanded: true,
            value: value,
            menuMaxHeight: 390,
            items: [
              for (final choice in choices)
                DropdownMenuItem<T>(
                  value: choice,
                  child: Text(name(choice), overflow: TextOverflow.ellipsis),
                )
            ],
            onChanged: (choice) {
              if (choice != null) onSelected(choice);
            },
          ),
        ),
      );
}

Future<void> _showExpressions(
    BuildContext context, CampusAppearance appearance) {
  final faces =
      campusExpressionsFor(appearance.character).toList(growable: false);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => FractionallySizedBox(
      heightFactor: .9,
      child: Column(children: [
        ListTile(
          title: Text(context.choose('Expression guide', '表情图鉴'),
              style: sectionStyle(context)),
          subtitle: Text(context.choose(
              '${faces.length} original expressions for ${appearance.character.english}',
              '${appearance.character.chinese}的 ${faces.length} 张原版表情与实际触发场景')),
          trailing: IconButton(
              icon: const Icon(Icons.close),
              tooltip: context.choose('Close', '关闭'),
              onPressed: () => Navigator.pop(context)),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
            itemCount: faces.length,
            separatorBuilder: (_, index) => const Divider(),
            itemBuilder: (context, index) {
              final face = faces[index];
              return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CampusPortrait(
                        size: 74, appearance: appearance, expression: face),
                    const SizedBox(width: 12),
                    Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          Text(context.choose(face.label.$1, face.label.$2),
                              style:
                                  const TextStyle(fontWeight: FontWeight.w800)),
                          for (final (english, chinese)
                              in campusExpressionContexts(face,
                                  character: appearance.character))
                            Text(context.choose(english, chinese),
                                style: const TextStyle(color: softInk)),
                        ])),
                  ]);
            },
          ),
        ),
      ]),
    ),
  );
}

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/responsive/responsive.dart';
import '../../core/motion/motion.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/block.dart';
import '../../core/widgets/blocky_character.dart';
import '../../core/widgets/scene.dart';
import '../../domain/models/avatar_config.dart';

enum _Cat {
  body('Body', Icons.accessibility_new_rounded),
  eras('Eras', Icons.stars_rounded),
  match('Match', Icons.favorite_rounded),
  hair('Hair', Icons.face_retouching_natural_rounded),
  face('Face', Icons.mood_rounded),
  top('Top', Icons.checkroom_rounded),
  bottom('Bottom', Icons.straighten_rounded),
  shoes('Shoes', Icons.snowshoeing_rounded),
  extras('Extras', Icons.auto_awesome_rounded);

  const _Cat(this.label, this.icon);
  final String label;
  final IconData icon;
}

/// A turntable preview plus tabs for every part of the character: body type,
/// skin, hair, face, top, bottom, shoes and extras.
class CharacterBuilder extends StatefulWidget {
  const CharacterBuilder({
    super.key,
    required this.config,
    required this.onChanged,
  });

  final AvatarConfig config;
  final ValueChanged<AvatarConfig> onChanged;

  @override
  State<CharacterBuilder> createState() => _CharacterBuilderState();
}

class _CharacterBuilderState extends State<CharacterBuilder> {
  _Cat _cat = _Cat.body;

  AvatarConfig get c => widget.config;
  void _set(AvatarConfig n) {
    HapticFeedback.selectionClick();
    widget.onChanged(n);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: context.fluid(300),
          width: double.infinity,
          child: Scene(
            child: Stack(
              alignment: Alignment.center,
              children: [
                Align(
                  alignment: const Alignment(0, 0.1),
                  child: IdleBlockyCharacter(
                    height: context.fluid(250),
                    config: c,
                    interactive: true,
                  ),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: Column(
                    children: [
                      IconButton.filledTonal(
                        tooltip: 'Randomize character',
                        style: IconButton.styleFrom(
                          minimumSize: const Size(48, 48),
                          backgroundColor: AppColors.card,
                          foregroundColor: AppColors.text,
                          shape: BlockBorder(
                            edge: edgeOf(AppColors.card),
                            radius: 16,
                            depth: 3,
                          ),
                        ),
                        onPressed: () =>
                            _set(AvatarConfig.random().copyWith(body: c.body)),
                        icon: const Icon(Icons.casino_rounded),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  bottom: 6,
                  child: Row(
                    children: [
                      Icon(
                        Icons.swipe_rounded,
                        size: 16,
                        color: AppColors.textMuted,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Drag to turn around',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 4,
          children: [
            Icon(Icons.favorite_rounded, size: 16, color: AppColors.accent),
            Text(
              'Wedding look',
              style: TextStyle(
                color: AppColors.textMuted,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
            ActionChip(
              avatar: const Icon(Icons.diamond_rounded, size: 18),
              label: const Text('Bride'),
              onPressed: () => _set(c.asBride()),
            ),
            ActionChip(
              avatar: const Icon(Icons.checkroom_rounded, size: 18),
              label: const Text('Groom'),
              onPressed: () => _set(c.asGroom()),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 52,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _Cat.values.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final k = _Cat.values[i];
              final on = k == _cat;
              return Semantics(
                button: true,
                selected: on,
                label: k.label,
                child: GestureDetector(
                  onTap: () => setState(() => _cat = k),
                  child: AnimatedContainer(
                    duration: reducedMotion(context)
                        ? Duration.zero
                        : Motion.base,
                    curve: Motion.curve,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: on ? AppColors.accent : AppColors.surface,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: ExcludeSemantics(
                      child: Row(
                        children: [
                          Icon(
                            k.icon,
                            size: 20,
                            color: on
                                ? AppColors.onAccent
                                : AppColors.textMuted,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            k.label,
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: on ? AppColors.onAccent : AppColors.text,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        AnimatedSwitcher(
          transitionBuilder: fadeSwitch,
          duration: reducedMotion(context) ? Duration.zero : Motion.quick,
          child: KeyedSubtree(key: ValueKey(_cat), child: _panel()),
        ),
      ],
    );
  }

  Widget _panel() {
    switch (_cat) {
      case _Cat.body:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _Label('I am a'),
            Row(
              children: [
                for (var i = 0; i < AvatarConfig.bodyCount; i++) ...[
                  if (i > 0) const SizedBox(width: 10),
                  Expanded(
                    child: _BodyChoice(
                      label: AvatarConfig.bodyNames[i],
                      icon: const [
                        Icons.male_rounded,
                        Icons.female_rounded,
                        Icons.transgender_rounded,
                      ][i],
                      selected: c.body == i,
                      onTap: () => _set(c.copyWith(body: i)),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 18),
            const _Label('Skin'),
            _Swatches(
              colors: AvatarConfig.skinTones,
              selected: c.skin,
              onSelected: (i) => _set(c.copyWith(skin: i)),
              label: 'Skin',
            ),
          ],
        );
      case _Cat.eras:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _Label('Tour-inspired looks, one tap'),
            SizedBox(
              height: 150,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: AvatarConfig.erasLooks.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, i) {
                  final look = AvatarConfig.erasLooks[i];
                  final preview = look.apply(c);
                  return Semantics(
                    button: true,
                    label: '${look.name} look',
                    child: GestureDetector(
                      onTap: () => _set(preview),
                      child: SizedBox(
                        width: 92,
                        child: ExcludeSemantics(
                          child: Column(
                            children: [
                              Container(
                                width: 88,
                                height: 120,
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: BorderRadius.circular(22),
                                  border: Border.all(
                                    color: preview == c
                                        ? AppColors.accent
                                        : Colors.transparent,
                                    width: 2.5,
                                  ),
                                ),
                                child: Center(
                                  child: IdleBlockyCharacter(
                                    height: 112,
                                    config: preview,
                                    animate: false,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                look.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: preview == c
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                  color: preview == c
                                      ? AppColors.text
                                      : AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 18),
            const _Label('Tops'),
            _Options(
              ids: AvatarConfig.eraTops,
              names: AvatarConfig.topNames,
              selected: c.top,
              variant: (i) => c.copyWith(top: i),
              onSelected: _set,
              base: c,
              torso: true,
            ),
            const SizedBox(height: 18),
            const _Label('Bottoms'),
            _Options(
              ids: AvatarConfig.eraBottoms,
              names: AvatarConfig.bottomNames,
              selected: c.bottom,
              variant: (i) => c.copyWith(bottom: i),
              onSelected: _set,
              base: c,
              full: true,
            ),
            const SizedBox(height: 18),
            const _Label('Shoes'),
            _Options(
              ids: AvatarConfig.eraShoes,
              names: AvatarConfig.shoeNames,
              selected: c.shoes,
              variant: (i) => c.copyWith(shoes: i),
              onSelected: _set,
              base: c,
              full: true,
            ),
            const SizedBox(height: 18),
            const _Label('Extras'),
            _Options(
              ids: AvatarConfig.eraExtras,
              names: AvatarConfig.accessoryNames,
              selected: c.accessory,
              isSelected: c.wears,
              variant: (i) => c.withAccessoryToggled(i),
              onSelected: _set,
              base: c,
              torsoWhen: (i) => const {31, 33, 34, 35}.contains(i),
            ),
          ],
        );
      case _Cat.match:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _Label('Looks for two: you wear one, they wear the other'),
            Wrap(
              spacing: 10,
              runSpacing: 14,
              children: [
                for (final m in AvatarConfig.matchLooks)
                  _MatchCard(look: m, base: c, onSelected: _set),
              ],
            ),
          ],
        );
      case _Cat.hair:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _Label('Style'),
            _Options(
              ids: _range(AvatarConfig.hairStyleCount),
              names: AvatarConfig.hairStyleNames,
              selected: c.hair,
              variant: (i) => c.copyWith(hair: i),
              onSelected: _set,
              base: c,
            ),
            if (c.hair != 3) ...[
              const SizedBox(height: 18),
              const _Label('Colour'),
              _Swatches(
                colors: AvatarConfig.hairColors,
                selected: c.hairColor,
                onSelected: (i) => _set(c.copyWith(hairColor: i)),
                label: 'Hair colour',
              ),
            ],
          ],
        );
      case _Cat.face:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _Label('Expression'),
            _Options(
              ids: _range(AvatarConfig.faceCount),
              names: AvatarConfig.faceNames,
              selected: c.face,
              variant: (i) => c.copyWith(face: i),
              onSelected: _set,
              base: c,
            ),
          ],
        );
      case _Cat.top:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _Label('Style'),
            _Options(
              ids: _range(AvatarConfig.topCount),
              names: AvatarConfig.topNames,
              selected: c.top,
              variant: (i) => c.copyWith(top: i),
              onSelected: _set,
              base: c,
              torso: true,
            ),
            const SizedBox(height: 18),
            const _Label('Colour'),
            _Swatches(
              colors: AvatarConfig.shirtColors,
              selected: c.shirt,
              onSelected: (i) => _set(c.copyWith(shirt: i)),
              label: 'Top colour',
            ),
          ],
        );
      case _Cat.bottom:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _Label('Style'),
            _Options(
              ids: _range(AvatarConfig.bottomCount),
              names: AvatarConfig.bottomNames,
              selected: c.bottom,
              variant: (i) => c.copyWith(bottom: i),
              onSelected: _set,
              base: c,
              full: true,
            ),
            const SizedBox(height: 18),
            const _Label('Colour'),
            _Swatches(
              colors: AvatarConfig.pantsColors,
              selected: c.pants,
              onSelected: (i) => _set(c.copyWith(pants: i)),
              label: 'Bottom colour',
            ),
            if (c.top == 5)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  'Dresses cover the bottom. Pick another top to show it.',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 13),
                ),
              ),
          ],
        );
      case _Cat.shoes:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _Label('Style'),
            _Options(
              ids: _range(AvatarConfig.shoeCount),
              names: AvatarConfig.shoeNames,
              selected: c.shoes,
              variant: (i) => c.copyWith(shoes: i),
              onSelected: _set,
              base: c,
              full: true,
            ),
          ],
        );
      case _Cat.extras:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _Label(
              'Mix and match: one hat, one pair of glasses, a scarf and a bag',
            ),
            _Options(
              ids: _range(AvatarConfig.accessoryCount),
              names: AvatarConfig.accessoryNames,
              selected: c.accessory,
              isSelected: (i) => i == 0 ? c.accessories == 0 : c.wears(i),
              variant: (i) => c.withAccessoryToggled(i),
              onSelected: _set,
              base: c,
              torsoWhen: (i) =>
                  const {19, 20, 21, 23, 24, 26, 31, 33, 34, 38}.contains(i),
            ),
          ],
        );
    }
  }
}

List<int> _range(int n) => List.generate(n, (i) => i);

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(
      text,
      style: TextStyle(
        color: AppColors.textMuted,
        fontSize: 15,
        fontWeight: FontWeight.w800,
      ),
    ),
  );
}

class _BodyChoice extends StatelessWidget {
  const _BodyChoice({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: Motion.base,
          curve: Motion.curve,
          constraints: const BoxConstraints(minHeight: 84),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? AppColors.accent : AppColors.surface,
            borderRadius: BorderRadius.circular(26),
          ),
          child: ExcludeSemantics(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 30,
                  color: selected ? AppColors.onAccent : AppColors.textMuted,
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: selected ? AppColors.onAccent : AppColors.text,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Visual choices: each option is drawn on the character being built.
class _Options extends StatelessWidget {
  const _Options({
    required this.ids,
    required this.names,
    required this.selected,
    required this.variant,
    required this.onSelected,
    required this.base,
    this.full = false,
    this.torso = false,
    this.torsoWhen,
    this.isSelected,
  });

  final List<int> ids;
  final List<String> names;
  final int selected;
  final AvatarConfig Function(int) variant;
  final ValueChanged<AvatarConfig> onSelected;
  final AvatarConfig base;

  /// Show the whole body (for bottoms and shoes) instead of the head.
  final bool full;

  /// Show head and torso.
  final bool torso;

  /// Options that need the torso in view (a scarf, a backpack, wings).
  final bool Function(int)? torsoWhen;

  /// Lets several options be on at once (accessories). Defaults to one.
  final bool Function(int)? isSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 10,
      children: [
        for (final i in ids)
          Semantics(
            button: true,
            selected: (isSelected?.call(i) ?? i == selected),
            label: names[i],
            child: GestureDetector(
              onTap: () => onSelected(variant(i)),
              child: SizedBox(
                width: 80,
                child: ExcludeSemantics(
                  child: Column(
                    children: [
                      if (full)
                        AnimatedContainer(
                          duration: Motion.base,
                          width: 72,
                          height: 96,
                          decoration: BoxDecoration(
                            color: (isSelected?.call(i) ?? i == selected)
                                ? AppColors.accentSoft
                                : AppColors.surface,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                              color: (isSelected?.call(i) ?? i == selected)
                                  ? AppColors.accent
                                  : Colors.transparent,
                              width: 2.5,
                            ),
                          ),
                          child: Center(
                            child: IdleBlockyCharacter(
                              height: 90,
                              config: variant(i),
                              animate: false,
                            ),
                          ),
                        )
                      else
                        AvatarBadge(
                          config: variant(i),
                          size: 72,
                          ring: (isSelected?.call(i) ?? i == selected),
                          crop: !(torso || (torsoWhen?.call(i) ?? false)),
                        ),
                      const SizedBox(height: 4),
                      Text(
                        names[i],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: (isSelected?.call(i) ?? i == selected)
                              ? FontWeight.w800
                              : FontWeight.w600,
                          color: (isSelected?.call(i) ?? i == selected)
                              ? AppColors.text
                              : AppColors.textMuted,
                        ),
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

class _Swatches extends StatelessWidget {
  const _Swatches({
    required this.colors,
    required this.selected,
    required this.onSelected,
    required this.label,
  });

  final List<Color> colors;
  final int selected;
  final ValueChanged<int> onSelected;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      children: [
        for (var i = 0; i < colors.length; i++)
          Semantics(
            button: true,
            selected: i == selected,
            label: '$label option ${i + 1}',
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onSelected(i),
              child: SizedBox(
                width: 52,
                height: 52,
                child: Center(
                  child: AnimatedContainer(
                    duration: Motion.base,
                    curve: Motion.curve,
                    width: i == selected ? 42 : 34,
                    height: i == selected ? 42 : 34,
                    decoration: BoxDecoration(
                      color: colors[i],
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: i == selected
                            ? AppColors.text
                            : AppColors.border,
                        width: i == selected ? 2.5 : 1,
                      ),
                    ),
                    child: i == selected
                        ? Icon(
                            Icons.check_rounded,
                            size: 20,
                            color:
                                ThemeData.estimateBrightnessForColor(
                                      colors[i],
                                    ) ==
                                    Brightness.dark
                                ? Colors.white
                                : const Color(0xFF0B0D0D),
                          )
                        : null,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Both halves of a matching look. Each can be tapped.
class _MatchCard extends StatelessWidget {
  const _MatchCard({
    required this.look,
    required this.base,
    required this.onSelected,
  });

  final MatchLook look;
  final AvatarConfig base;
  final ValueChanged<AvatarConfig> onSelected;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 148,
    child: Column(
      children: [
        Row(
          children: [
            for (final i in [0, 1]) ...[
              if (i > 0) const SizedBox(width: 6),
              Expanded(child: _half(i)),
            ],
          ],
        ),
        const SizedBox(height: 4),
        ExcludeSemantics(
          child: Text(
            look.name,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    ),
  );

  Widget _half(int i) {
    final preview = look.half(i, base);
    final on = preview == base;
    return Semantics(
      button: true,
      selected: on,
      label: '${look.name}, half ${i + 1}',
      child: GestureDetector(
        onTap: () => onSelected(preview),
        child: ExcludeSemantics(
          child: Container(
            height: 104,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: on ? AppColors.accent : Colors.transparent,
                width: 2.5,
              ),
            ),
            child: Center(
              child: IdleBlockyCharacter(
                height: 92,
                config: preview,
                animate: false,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

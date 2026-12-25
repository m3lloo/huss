part of 'blocky_character.dart';

// The things to dress up in for a photo, block by block like the hats and
// glasses of every day.

/// Props that sit down over the hair, and how low each one reaches.
const _propLine = {
  PhotoProp.pirate: .42,
  PhotoProp.viking: .42,
  PhotoProp.santa: .42,
  PhotoProp.propeller: .42,
  PhotoProp.frog: .42,
  PhotoProp.shark: .42,
  PhotoProp.wizard: .56,
  PhotoProp.chefHat: .5,
  PhotoProp.sombrero: .56,
};

/// Letters of three by five.
const _pixels = {
  'L': ['#..', '#..', '#..', '#..', '###'],
  'O': ['###', '#.#', '#.#', '#.#', '###'],
  'V': ['#.#', '#.#', '#.#', '#.#', '.#.'],
  'E': ['###', '#..', '##.', '#..', '###'],
  'H': ['#.#', '#.#', '###', '#.#', '#.#'],
  'A': ['.#.', '#.#', '###', '#.#', '#.#'],
  'U': ['#.#', '#.#', '#.#', '#.#', '###'],
  'S': ['###', '#..', '###', '..#', '###'],
  'W': ['#.#', '#.#', '###', '###', '#.#'],
  'N': ['##.', '#.#', '#.#', '#.#', '#.#'],
  'Y': ['#.#', '#.#', '.#.', '.#.', '.#.'],
  'R': ['##.', '#.#', '##.', '#.#', '#.#'],
};

/// The blocks of [p] on a head at [hy] with [hair], and on a body that is [w]
/// to each side and from [tb] at the back to [tf] in front. What goes over the
/// head begins above [top].
List<_Part> _propParts(
  PhotoProp p,
  double hy,
  List<_Part> hair,
  double w,
  double tf,
  double tb,
  double top,
) {
  const gold = Color(0xFFFFC53D), red = Color(0xFFE5484D);
  const white = Color(0xFFFFFDF7), pink = Color(0xFFFF7EB6);
  const blue = Color(0xFF4FA8F7), green = Color(0xFF5CC26A);
  final out = <_Part>[];
  // On the body, and measured from the middle of the head.
  void at(
    double x0,
    double x1,
    double y0,
    double y1,
    double z0,
    double z1,
    Color c,
  ) => out.add(_Part(x0, x1, y0, y1, z0, z1, c));
  void b(
    double x0,
    double x1,
    double y0,
    double y1,
    double z0,
    double z1,
    Color c,
  ) => at(x0, x1, hy + y0, hy + y1, z0, z1, c);
  // The same on both sides.
  void both(
    double x0,
    double x1,
    double y0,
    double y1,
    double z0,
    double z1,
    Color c,
  ) {
    b(x0, x1, y0, y1, z0, z1, c);
    b(-x1, -x0, y0, y1, z0, z1, c);
  }

  double flat(double x, double z, [double z0 = double.nan]) =>
      BlockyCharacterPainter._plateau(hair, hy, -x, x, z0.isNaN ? -z : z0, z);

  void text(String s, double y, double z, double cell, Color c) {
    var x = -(s.replaceAll(' ', '').length * 4 - 1 + (s.contains(' ') ? 1 : 0));
    for (final ch in s.split('')) {
      if (ch == ' ') {
        x += 2;
        continue;
      }
      for (final (r, row) in _pixels[ch]!.indexed) {
        for (var i = 0; i < 3; i++) {
          if (row[i] != '#') continue;
          // Neighbours in a row are one block.
          var n = 1;
          while (i + n < 3 && row[i + n] == '#') {
            n++;
          }
          final x0 = (x / 2 + i) * cell, y0 = y + (4 - r) * cell;
          b(x0, x0 + n * cell, y0, y0 + cell, z, z + .06, c);
          i += n;
        }
      }
      x += 8;
    }
  }

  void bubble(String s, Color ink) {
    const cell = .1;
    final n = s.replaceAll(' ', '').length * 4 - 1 + (s.contains(' ') ? 1 : 0);
    final half = n * cell / 2 + .14, y = math.max(1.3, top - hy + .3);
    b(-half, half, y, y + .78, -.05, .05, white);
    b(-half - .07, -half, y + .07, y + .71, -.05, .05, white);
    b(half, half + .07, y + .07, y + .71, -.05, .05, white);
    // The tail points at whoever says it.
    b(-.14, .1, y - .1, y, -.05, .05, white);
    b(-.08, .02, y - .2, y - .1, -.05, .05, white);
    text(s, y + .14, .05, cell, ink);
  }

  /// Something round the neck: seven pieces hanging in a bow.
  void garland(
    double size,
    double deep,
    double thick,
    Color Function(int i) c, {
    double wide = .62,
  }) {
    for (var i = 0; i < 7; i++) {
      final x = -wide + i * wide / 3;
      final y = 3.98 - deep * math.sin(math.pi * i / 6);
      at(
        x - size / 2,
        x + size / 2,
        y - size / 2,
        y + size / 2,
        tf,
        tf + thick,
        c(i),
      );
    }
    for (var i = 0; i < 5; i++) {
      final x = -wide + i * wide / 2;
      at(x - size / 2, x + size / 2, 3.86, 3.86 + size, tb - thick, tb, c(i));
    }
  }

  switch (p) {
    case PhotoProp.cake:
      final t = flat(.42, .42);
      b(-.48, .48, t, t + .36, -.48, .48, const Color(0xFFFFE2B8));
      b(-.51, .51, t + .26, t + .42, -.51, .51, pink);
      for (final x in [-.4, -.1, .24]) {
        b(x, x + .13, t + .14, t + .26, .48, .51, pink);
      }
      b(-.3, .3, t + .42, t + .66, -.3, .3, const Color(0xFFFFE2B8));
      b(-.32, .32, t + .6, t + .7, -.32, .32, white);
      for (final x in [-.2, 0.0, .2]) {
        b(x - .035, x + .035, t + .7, t + .94, -.035, .035, blue);
        b(x - .04, x + .04, t + .94, t + 1.06, -.04, .04, gold);
      }
    case PhotoProp.pirate:
      const felt = Color(0xFF26222E);
      b(-.66, .66, .42, .74, -.66, .66, felt);
      for (final z in [.52, -.68]) {
        b(-1.0, 1.0, .56, .8, z, z + .16, felt);
        b(-.66, .66, .8, 1.04, z, z + .16, felt);
        b(-.32, .32, 1.04, 1.2, z, z + .16, felt);
        b(-1.0, 1.0, .5, .56, z, z + .17, gold);
      }
      b(-.15, .15, .76, 1.0, .68, .72, white);
      b(-.09, .09, .68, .76, .68, .72, white);
      both(.03, .1, .82, .9, .72, .735, felt);
    case PhotoProp.wizard:
      const cloth = Color(0xFF5B3FC4);
      b(-1.0, 1.0, .56, .64, -1.0, 1.0, cloth);
      b(-.58, .58, .64, .94, -.58, .58, cloth);
      b(-.595, .595, .66, .8, -.595, .595, gold);
      b(-.44, .46, .94, 1.24, -.44, .44, cloth);
      b(-.26, .36, 1.24, 1.54, -.3, .3, cloth);
      b(0, .3, 1.54, 1.78, -.15, .15, cloth);
      b(.2, .42, 1.7, 1.88, -.1, .1, _shade(cloth, 1.25));
      b(-.25, -.11, 1.02, 1.16, .44, .47, gold);
      b(.05, .15, 1.34, 1.44, .3, .33, gold);
      b(.16, .26, .98, 1.08, .44, .47, white);
    case PhotoProp.viking:
      const steel = Color(0xFFB9C2CC), bone = Color(0xFFF6EBD2);
      b(-.64, .64, .56, 1.0, -.66, .64, steel);
      b(-.42, .42, 1.0, 1.14, -.42, .42, steel);
      b(-.68, .68, .42, .58, -.68, .68, gold);
      b(-.07, .07, .58, 1.16, .64, .7, gold);
      both(.66, .92, .62, .86, -.13, .13, bone);
      both(.82, 1.02, .86, 1.12, -.1, .1, bone);
      both(.9, 1.02, 1.12, 1.34, -.07, .07, _shade(bone, .85));
    case PhotoProp.chefHat:
      b(-.6, .6, .5, .9, -.6, .6, white);
      b(-.76, .76, .9, 1.4, -.76, .76, white);
      b(-.5, .5, 1.4, 1.54, -.5, .5, white);
      for (final x in [-.4, 0.0, .4]) {
        b(x - .02, x + .02, .94, 1.36, .76, .77, const Color(0xFFDAD5CC));
      }
    case PhotoProp.santa:
      b(-.7, .7, .4, .62, -.7, .7, white);
      b(-.6, .6, .62, .96, -.6, .6, red);
      b(-.42, .54, .96, 1.2, -.44, .44, red);
      b(-.12, .72, 1.2, 1.38, -.26, .26, red);
      b(.6, .84, .98, 1.3, -.2, .2, red);
      b(.56, .9, .7, .98, -.17, .17, white);
    case PhotoProp.sombrero:
      const straw = Color(0xFFF0C46A);
      b(-1.35, 1.35, .56, .64, -1.15, 1.15, straw);
      both(1.22, 1.35, .64, .8, -1.15, 1.15, straw);
      b(-1.22, 1.22, .64, .74, 1.03, 1.15, straw);
      b(-1.22, 1.22, .64, .74, -1.15, -1.03, straw);
      b(-.56, .56, .64, 1.1, -.56, .56, straw);
      b(-.36, .36, 1.1, 1.34, -.36, .36, straw);
      b(-.575, .575, .66, .8, -.575, .575, red);
      b(-.57, .57, .84, .92, -.57, .57, green);
      for (var i = 0; i < 8; i++) {
        final x = -1.05 + i * .3;
        b(x - .05, x + .05, .5, .56, 1.08, 1.15, i.isEven ? red : green);
      }
    case PhotoProp.propeller:
      b(-.65, 0, .5, .92, 0, .65, red);
      b(0, .65, .5, .92, 0, .65, gold);
      b(-.65, 0, .5, .92, -.65, 0, blue);
      b(0, .65, .5, .92, -.65, 0, green);
      b(-.66, .66, .42, .5, -.66, .66, blue);
      b(-.5, .5, .42, .5, .66, 1.12, red);
      b(-.05, .05, .92, 1.16, -.05, .05, _ink);
      b(-.62, 0, 1.16, 1.22, -.13, .03, red);
      b(0, .62, 1.16, 1.22, -.03, .13, gold);
      b(-.07, .07, 1.22, 1.3, -.07, .07, blue);
    case PhotoProp.unicorn:
      final t = flat(.16, .5, .2);
      for (var i = 0; i < 6; i++) {
        final r = .15 - i * .022;
        b(
          -r,
          r,
          t + i * .16,
          t + .16 + i * .16,
          .35 - r,
          .35 + r,
          i.isEven ? gold : const Color(0xFFFFE9A8),
        );
      }
      final ear = flat(.46, .1);
      both(.28, .48, ear, ear + .28, -.08, .08, white);
      both(.33, .43, ear, ear + .18, .08, .1, pink);
      for (final (i, c) in const [pink, gold, blue].indexed) {
        b(-.6 + i * .16, -.46 + i * .16, t - .04, t + .1, .3, .46, c);
      }
    case PhotoProp.frog:
      const skin = Color(0xFF7BCB5A), dark = Color(0xFF3F7F34);
      b(-.68, .68, .42, 1.0, -.68, .68, skin);
      both(.18, .56, 1.0, 1.34, .06, .5, skin);
      both(.23, .51, 1.05, 1.29, .5, .54, white);
      both(.31, .43, 1.09, 1.23, .54, .56, _ink);
      b(-.38, .38, .62, .67, .68, .7, dark);
      both(.38, .44, .67, .74, .68, .7, dark);
      both(.46, .6, .74, .84, .68, .7, pink);
    case PhotoProp.shark:
      const skin = Color(0xFF6F8FB3);
      b(-.7, .7, .48, 1.04, -.78, .82, skin);
      b(-.5, .5, .56, .92, .82, .98, skin);
      b(-.68, .68, .42, .48, -.76, .8, white);
      for (var i = 0; i < 6; i++) {
        final x = -.55 + i * .22;
        b(x - .06, x + .06, .32, .42, .7, .78, white);
      }
      b(-.06, .06, 1.04, 1.32, -.42, .16, skin);
      b(-.06, .06, 1.32, 1.56, -.42, -.1, skin);
      both(.7, .73, .68, .84, .4, .56, _ink);
      b(-.1, .1, .6, .9, -1.16, -.78, skin);
      b(-.06, .06, .8, 1.3, -1.36, -1.1, skin);
    case PhotoProp.astronaut:
      const glass = Color(0x38BFE8FF), shell = Color(0xFFEFF2F6);
      b(-.92, .92, -.6, 1.06, -.92, .92, glass);
      b(-.96, .96, -.72, -.56, -.96, .96, shell);
      b(-.96, .96, 1.06, 1.16, -.96, .96, shell);
      b(-.96, .96, -.56, 1.06, -.96, -.86, shell);
      both(.92, 1.08, -.06, .4, -.24, .24, const Color(0xFFFF8A3D));
      b(.6, .66, 1.16, 1.5, -.03, .03, shell);
      b(.55, .71, 1.5, 1.64, -.08, .08, red);
      b(-.7, -.6, .5, .86, .925, .93, const Color(0x90FFFFFF));
    case PhotoProp.duck:
      const down = Color(0xFFFFD63D), beak = Color(0xFFFF8A3D);
      final t = flat(.36, .4);
      b(-.36, .36, t, t + .34, -.44, .36, down);
      b(-.16, .16, t + .28, t + .48, -.56, -.36, down);
      both(.36, .42, t + .08, t + .28, -.26, .14, _shade(down, .88));
      b(-.24, .24, t + .34, t + .76, .02, .46, down);
      b(-.15, .15, t + .42, t + .53, .46, .64, beak);
      both(.09, .16, t + .58, t + .66, .46, .475, _ink);
    case PhotoProp.antlers:
      const horn = Color(0xFF8A5A2B);
      final t = flat(.4, .1);
      b(-.6, .6, t, t + .07, -.07, .07, red);
      both(.22, .32, t + .07, t + .66, -.05, .05, horn);
      both(.32, .62, t + .3, t + .4, -.05, .05, horn);
      both(.54, .63, t + .4, t + .68, -.05, .05, horn);
      both(.08, .22, t + .46, t + .55, -.05, .05, horn);
      both(.4, .56, t + .07, t + .26, -.06, .06, const Color(0xFFC98B5E));
    case PhotoProp.heartSprings || PhotoProp.starSprings:
      final star = p == PhotoProp.starSprings;
      final c = star ? gold : red;
      final t = flat(.5, .1);
      b(-.6, .6, t, t + .07, -.07, .07, star ? blue : pink);
      for (final s in [-1.0, 1.0]) {
        final x = s * .34, y = t + .5;
        for (var i = 0; i < 4; i++) {
          final dx = i.isEven ? .02 : -.02;
          b(
            x + dx - .025,
            x + dx + .025,
            t + .07 + i * .11,
            t + .18 + i * .11,
            -.025,
            .025,
            const Color(0xFFCFD6DD),
          );
        }
        if (star) {
          b(x - .24, x + .24, y + .2, y + .32, -.06, .06, c);
          b(x - .08, x + .08, y + .32, y + .48, -.06, .06, c);
          b(x - .14, x + .14, y + .1, y + .2, -.06, .06, c);
          b(x - .19, x - .07, y, y + .1, -.06, .06, c);
          b(x + .07, x + .19, y, y + .1, -.06, .06, c);
        } else {
          b(x - .22, x - .03, y + .3, y + .4, -.06, .06, c);
          b(x + .03, x + .22, y + .3, y + .4, -.06, .06, c);
          b(x - .24, x + .24, y + .16, y + .3, -.06, .06, c);
          b(x - .15, x + .15, y + .07, y + .16, -.06, .06, c);
          b(x - .06, x + .06, y - .02, y + .07, -.06, .06, c);
        }
      }
    case PhotoProp.newYear:
      final t = flat(.55, .4, .2);
      b(-.6, .6, t, t + .1, .2, .36, gold);
      both(.52, .6, t + .1, t + .3, .22, .34, gold);
      // No year on it: an old strip is drawn again every time.
      text('NEW', t + .44, .25, .055, const Color(0xFFFFE27A));
      text('YEAR', t + .13, .25, .055, const Color(0xFFFFE27A));
      for (final (i, c) in const [pink, blue, green, pink].indexed) {
        b(
          -.42 + i * .28 - .03,
          -.42 + i * .28 + .03,
          t + .02,
          t + .08,
          .36,
          .38,
          c,
        );
      }
    case PhotoProp.pixelShades:
      b(-.6, .6, .2, .28, .56, .62, _ink);
      for (final x in [-.52, .08]) {
        b(x, x + .44, .06, .2, .56, .62, _ink);
        b(x + .08, x + .36, -.04, .06, .56, .62, _ink);
        b(x + .08, x + .16, .1, .18, .62, .63, white);
        b(x + .16, x + .24, .02, .1, .62, .63, white);
      }
      both(.57, .63, .2, .28, -.25, .62, _ink);
    case PhotoProp.starShades:
      for (final x in [-.29, .29]) {
        b(x - .25, x + .25, .08, .2, .56, .61, gold);
        b(x - .08, x + .08, .2, .36, .56, .61, gold);
        b(x - .17, x + .17, -.02, .08, .56, .61, gold);
        b(x - .21, x - .07, -.12, -.02, .56, .61, gold);
        b(x + .07, x + .21, -.12, -.02, .56, .61, gold);
        b(x - .11, x + .11, .04, .17, .61, .62, const Color(0xFF7A4B12));
      }
      both(.54, .62, .12, .18, -.25, .6, gold);
    case PhotoProp.hugeGlasses:
      const lens = Color(0x38BFE3FF);
      for (final x in [-.35, .35]) {
        b(x - .27, x + .27, -.14, .36, .575, .58, lens);
        b(x - .33, x + .33, .36, .43, .56, .64, red);
        b(x - .33, x + .33, -.21, -.14, .56, .64, red);
        b(x - .33, x - .26, -.14, .36, .56, .64, red);
        b(x + .26, x + .33, -.14, .36, .56, .64, red);
      }
      both(.62, .69, .16, .24, -.25, .56, red);
    case PhotoProp.goggles:
      both(.57, .64, .02, .2, -.62, .6, _ink);
      b(-.64, .64, .02, .2, -.7, -.62, _ink);
      b(-.56, .56, -.12, .34, .56, .72, white);
      b(-.48, 0, -.05, .27, .72, .75, const Color(0xFFFF8A3D));
      b(0, .48, -.05, .27, .72, .75, const Color(0xFFFF5C8A));
      b(-.4, -.32, .06, .22, .75, .755, const Color(0xB0FFFFFF));
    case PhotoProp.eyePatch:
      b(-.44, -.1, -.08, .26, .56, .62, _ink);
      b(-.37, -.17, -.14, -.08, .56, .62, _ink);
      b(-.1, .6, .26, .32, .56, .59, _ink);
      b(-.6, -.38, .22, .28, .56, .59, _ink);
      both(.57, .61, .24, .3, -.58, .58, _ink);
    case PhotoProp.redBlue:
      b(-.6, .6, .22, .32, .56, .61, white);
      b(-.07, .07, .02, .22, .56, .61, white);
      both(.5, .6, -.08, .22, .56, .61, white);
      both(.07, .5, -.12, -.06, .56, .61, white);
      b(-.5, -.07, -.06, .22, .57, .6, const Color(0xD0E5484D));
      b(.07, .5, -.06, .22, .57, .6, const Color(0xD03F7FE8));
      both(.57, .62, .2, .28, -.25, .6, white);
    case PhotoProp.clown:
      b(-.13, .13, -.15, .07, .56, .8, red);
      b(-.17, .17, -.1, .02, .6, .76, red);
      both(.34, .5, -.2, -.08, .56, .575, const Color(0xFFFFA9B8));
    case PhotoProp.beard:
      const fur = Color(0xFF9A5A2E);
      both(.46, .62, -.44, .16, .2, .62, fur);
      both(.02, .32, -.17, -.08, .56, .68, fur);
      both(.3, .42, -.24, -.14, .56, .66, fur);
      b(-.56, .56, -.62, -.36, .4, .7, fur);
      b(-.42, .42, -.86, -.62, .42, .7, fur);
      b(-.24, .24, -1.06, -.86, .46, .68, _shade(fur, .85));
    case PhotoProp.curlyMoustache:
      both(.02, .34, -.16, -.06, .56, .64, _ink);
      both(.34, .46, -.12, .0, .56, .63, _ink);
      both(.42, .5, .0, .09, .56, .62, _ink);
      both(.34, .42, .05, .11, .56, .62, _ink);
    case PhotoProp.whiskers:
      b(-.08, .08, -.08, .0, .56, .63, pink);
      b(-.03, .03, -.14, -.08, .56, .6, _ink);
      both(.26, .74, -.07, -.04, .56, .585, _ink);
      both(.26, .72, -.17, -.14, .56, .585, _ink);
      both(.28, .68, -.27, -.24, .56, .585, _ink);
    case PhotoProp.bubblegum:
      const gum = Color(0xFFFF8CC6);
      b(-.17, .17, -.43, -.05, .6, .98, gum);
      b(-.23, .23, -.37, -.11, .64, .94, gum);
      b(-.05, .05, -.29, -.19, .56, .6, gum);
      b(-.14, -.07, -.17, -.1, .98, .985, white);
    case PhotoProp.kisses:
      const lip = Color(0xFFD8264E);
      void kiss(double x, double y) {
        b(x - .11, x - .02, y + .05, y + .09, .56, .575, lip);
        b(x + .02, x + .11, y + .05, y + .09, .56, .575, lip);
        b(x - .13, x + .13, y + .01, y + .05, .56, .575, lip);
        b(x - .09, x + .09, y - .07, y - .02, .56, .575, lip);
      }
      kiss(.39, -.2);
      kiss(-.4, -.14);
      kiss(.3, .36);
    case PhotoProp.lei:
      garland(
        .27,
        .5,
        .16,
        (i) => const [pink, gold, white, Color(0xFFB56CE0)][i % 4],
      );
      for (var i = 0; i < 6; i++) {
        final x = -.52 + i * .207;
        final y = 3.98 - .5 * math.sin(math.pi * (i + .5) / 6);
        at(x - .07, x + .07, y - .2, y - .06, tf, tf + .1, green);
      }
    case PhotoProp.medal:
      for (final s in [-1.0, 1.0]) {
        for (var i = 0; i < 4; i++) {
          final x = s * (.42 - i * .11);
          at(
            x - .09,
            x + .09,
            3.84 - i * .17,
            4.04 - i * .17,
            tf,
            tf + .05,
            s < 0 ? red : blue,
          );
        }
      }
      at(-.17, .17, 2.8, 3.32, tf + .02, tf + .1, gold);
      at(-.26, .26, 2.88, 3.24, tf + .02, tf + .1, gold);
      at(-.04, .04, 2.94, 3.18, tf + .1, tf + .115, white);
      at(-.1, .1, 2.92, 2.97, tf + .1, tf + .115, white);
    case PhotoProp.chain:
      garland(.14, .62, .08, (i) => gold, wide: .56);
      at(-.2, -.03, 3.2, 3.32, tf, tf + .1, pink);
      at(.03, .2, 3.2, 3.32, tf, tf + .1, pink);
      at(-.24, .24, 3.06, 3.2, tf, tf + .1, pink);
      at(-.15, .15, 2.96, 3.06, tf, tf + .1, pink);
      at(-.06, .06, 2.87, 2.96, tf, tf + .1, pink);
    case PhotoProp.boa:
      const deep = Color(0xFFE9559B);
      garland(.36, .16, .24, (i) => i.isEven ? pink : deep, wide: .66);
      for (final s in [-1.0, 1.0]) {
        for (var i = 0; i < (s < 0 ? 6 : 4); i++) {
          final x = s * .62 + (i.isEven ? .04 : -.04), y = 3.72 - i * .27;
          at(
            x - .18,
            x + .18,
            y - .16,
            y + .14,
            tf,
            tf + .24,
            i.isEven ? deep : pink,
          );
        }
      }
    case PhotoProp.butterfly:
      const wing = Color(0xFF7A5CF0), dot = Color(0xFFFFD6EC);
      final z = tb - .16;
      for (final s in [-1.0, 1.0]) {
        void side(
          double x0,
          double x1,
          double y0,
          double y1,
          double d,
          Color c,
        ) => at(s > 0 ? x0 : -x1, s > 0 ? x1 : -x0, y0, y1, z - d, z + d, c);
        side(.1, 1.95, 3.5, 4.8, .05, wing);
        side(1.3, 2.15, 3.9, 5.1, .05, wing);
        side(.1, 1.65, 2.2, 3.4, .05, pink);
        side(1.35, 1.85, 4.1, 4.7, .07, dot);
        side(1.75, 1.95, 4.75, 4.95, .07, dot);
        side(.95, 1.45, 2.45, 2.95, .07, dot);
      }
      at(-.1, .1, 2.4, 4.5, z - .08, z + .1, _ink);
    case PhotoProp.cape:
      const cloth = Color(0xFFD3323F);
      at(-w - .04, w + .04, 2.6, 4.02, tb - .14, tb - .04, cloth);
      at(-w - .2, w + .2, 1.6, 2.6, tb - .26, tb - .14, cloth);
      at(-w - .42, w + .42, .55, 1.6, tb - .4, tb - .26, cloth);
      for (final s in [-1.0, 1.0]) {
        at(
          s > 0 ? .5 : -w - .02,
          s > 0 ? w + .02 : -.5,
          3.95,
          4.12,
          tb - .1,
          tf + .06,
          cloth,
        );
        at(s > 0 ? .5 : -.72, s > 0 ? .72 : -.5, 3.7, 3.98, tf, tf + .08, gold);
      }
      // A star on the chest.
      at(-.3, .3, 3.2, 3.34, tf, tf + .04, gold);
      at(-.09, .09, 3.34, 3.52, tf, tf + .04, gold);
      at(-.18, .18, 3.08, 3.2, tf, tf + .04, gold);
      at(-.24, -.09, 2.96, 3.08, tf, tf + .04, gold);
      at(.09, .24, 2.96, 3.08, tf, tf + .04, gold);
    case PhotoProp.jetpack:
      const tank = Color(0xFFC9CED6), cone = Color(0xFFE5484D);
      for (final s in [-1.0, 1.0]) {
        final x = s * .5, z = tb - .4;
        at(x - .34, x + .34, 2.5, 4.3, z - .32, z + .34, tank);
        at(x - .22, x + .22, 4.3, 4.56, z - .2, z + .2, cone);
        at(x - .2, x + .2, 2.28, 2.5, z - .2, z + .2, const Color(0xFF3B3F45));
        at(x - .24, x + .24, 1.72, 2.28, z - .22, z + .22, gold);
        at(
          x - .14,
          x + .14,
          1.3,
          1.72,
          z - .12,
          z + .12,
          const Color(0xFFFF8A3D),
        );
        at(
          s > 0 ? .4 : -.58,
          s > 0 ? .58 : -.4,
          2.6,
          4.06,
          tf,
          tf + .05,
          const Color(0xFF3B3F45),
        );
      }
    case PhotoProp.balloons:
      for (final (x, y, c) in const [
        (-.74, 6.35, red),
        (.74, 6.2, blue),
        (0.0, 6.9, gold),
      ]) {
        const z = -.95;
        at(x - .34, x + .34, y - .42, y + .42, z - .34, z + .34, c);
        at(x - .42, x + .42, y - .28, y + .28, z - .42, z + .42, c);
        at(
          x - .05,
          x + .05,
          y - .52,
          y - .42,
          z - .05,
          z + .05,
          _shade(c, .75),
        );
        at(x - .015, x + .015, 4.6, y - .52, z - .015, z + .015, white);
        at(
          x + .16,
          x + .26,
          y + .1,
          y + .28,
          z + .42,
          z + .43,
          const Color(0xB0FFFFFF),
        );
      }
      at(-.76, .76, 4.55, 4.62, -.97, -.93, white);
      at(-.02, .02, 3.6, 4.6, -.97, -.93, white);
    case PhotoProp.parrot:
      final x = w + .2;
      at(x - .17, x + .17, 4.12, 4.62, -.17, .17, red);
      at(x - .15, x + .15, 4.62, 4.92, -.12, .2, red);
      at(x - .06, x + .06, 4.66, 4.8, .2, .34, gold);
      at(x + .17, x + .22, 4.2, 4.54, -.2, .12, blue);
      at(x - .22, x - .17, 4.2, 4.54, -.2, .12, blue);
      at(x - .07, x + .07, 3.7, 4.2, -.3, -.17, green);
      at(x - .13, x - .06, 4.76, 4.84, .2, .21, _ink);
      at(x + .06, x + .13, 4.76, 4.84, .2, .21, _ink);
    case PhotoProp.kitten:
      const fur = Color(0xFFF2A65A), belly = Color(0xFFFFE6C8);
      final x = w + .2;
      at(x - .2, x + .2, 4.1, 4.44, -.3, .14, fur);
      at(x - .22, x + .22, 4.4, 4.78, -.08, .3, fur);
      at(x - .22, x - .1, 4.78, 4.92, .04, .14, fur);
      at(x + .1, x + .22, 4.78, 4.92, .04, .14, fur);
      at(x - .1, x + .1, 4.42, 4.54, .3, .33, belly);
      at(x - .03, x + .03, 4.52, 4.56, .33, .34, pink);
      at(x - .16, x - .09, 4.58, 4.67, .3, .31, _ink);
      at(x + .09, x + .16, 4.58, 4.67, .3, .31, _ink);
      at(x - .15, x - .03, 4.1, 4.2, .14, .24, belly);
      at(x + .03, x + .15, 4.1, 4.2, .14, .24, belly);
      at(x + .06, x + .14, 4.3, 4.86, -.4, -.3, fur);
    case PhotoProp.ghost:
      final x = w + .28;
      at(x - .26, x + .26, 4.44, 5.0, -.22, .22, white);
      at(x - .18, x + .18, 5.0, 5.12, -.16, .16, white);
      for (final dx in [-.18, .0, .18]) {
        at(x + dx - .07, x + dx + .07, 4.32, 4.44, -.2, .2, white);
      }
      at(x - .15, x - .07, 4.72, 4.86, .22, .23, _ink);
      at(x + .07, x + .15, 4.72, 4.86, .22, .23, _ink);
      at(x - .05, x + .05, 4.58, 4.66, .22, .23, _ink);
      at(x - .23, x - .16, 4.62, 4.68, .22, .23, pink);
      at(x + .16, x + .23, 4.62, 4.68, .22, .23, pink);
    case PhotoProp.love:
      bubble('LOVE', red);
    case PhotoProp.haha:
      bubble('HA HA', blue);
    case PhotoProp.huss:
      bubble('HUSS', const Color(0xFF3E8E00));
    case PhotoProp.wow:
      bubble('WOW', const Color(0xFFB56CE0));
  }
  return out;
}

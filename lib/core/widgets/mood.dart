import 'dart:ui' show lerpDouble;

/// What a face shows. Every number moves smoothly, so one mood can melt into
/// the next (see [mix]).
class Mood {
  const Mood({
    this.open = 1,
    this.arc = 0,
    this.low = 0,
    this.heavy = 0,
    this.slant = 0,
    this.wide = 0,
    this.brow = 0,
    this.lift = 0,
    this.quirk = 0,
    this.smile = .55,
    this.broad = 1,
    this.gape = 0,
    this.teeth = 0,
    this.wobble = 0,
    this.blush = 0,
    this.tears = 0,
    this.sweat = 0,
    this.shine = 0,
    this.up = 0,
  });

  /// How far the eyes are open: 0 closed, 1 as always, up to 1.4.
  final double open;

  /// The line of a closed eye: 1 laughs (it bows up), -1 rests (it hangs down).
  final double arc;

  /// The lower lid pushed up by a smile, and the upper one hanging, 0 to 1.
  final double low, heavy;

  /// The upper lid cut slantwise: 1 is angry (down at the nose), -1 is sad.
  final double slant;

  /// The white showing all round a small pupil, 0 to 1.
  final double wide;

  /// The brows: 1 frowns, -1 worries; how high they are; one higher than the
  /// other.
  final double brow, lift, quirk;

  /// The corners of the mouth, -1 to 1, how broad it is, and how far open.
  final double smile, broad, gape;

  /// Teeth in an open mouth, and a mouth that cannot hold still, 0 to 1.
  final double teeth, wobble;

  final double blush, tears, sweat;

  /// Wet eyes, or eyes full of light, 0 to 1.
  final double shine;

  /// Where the eyes point: 1 up, -1 down.
  final double up;

  static const calm = Mood();
  static const glad = Mood(smile: .95, low: .25, lift: .25, blush: .25);
  static const happy = Mood(
    smile: 1,
    gape: .55,
    teeth: 1,
    low: .4,
    lift: .5,
    blush: .4,
    broad: 1.12,
  );
  static const laugh = Mood(
    open: 0,
    arc: 1,
    smile: 1,
    gape: .95,
    teeth: 1,
    lift: .7,
    blush: .6,
    broad: 1.25,
  );
  static const love = Mood(
    smile: .95,
    low: .3,
    lift: .35,
    brow: -.35,
    blush: .95,
    shine: 1,
    open: 1.08,
  );
  static const bliss = Mood(
    open: 0,
    arc: -1,
    smile: .9,
    lift: .3,
    brow: -.3,
    blush: .9,
  );
  static const shy = Mood(
    smile: .55,
    broad: .62,
    brow: -.7,
    lift: .2,
    heavy: .18,
    up: -.9,
    blush: 1,
    wobble: .25,
  );
  static const dream = Mood(
    smile: .6,
    heavy: .24,
    lift: .35,
    brow: -.25,
    up: .8,
    blush: .5,
    shine: .7,
  );
  static const hope = Mood(
    smile: .4,
    broad: .8,
    brow: -.6,
    lift: .55,
    open: 1.12,
    up: .5,
    shine: .8,
    blush: .2,
  );
  static const sad = Mood(
    smile: -.75,
    broad: .8,
    brow: -1,
    lift: .15,
    slant: -.7,
    heavy: .15,
    up: -.5,
    shine: .5,
  );
  static const cry = Mood(
    smile: -1,
    broad: 1.05,
    brow: -1.2,
    lift: .2,
    slant: -.9,
    low: .3,
    wobble: 1,
    tears: 1,
    shine: 1,
    blush: .5,
  );

  /// Tears, but good ones.
  static const moved = Mood(
    smile: .8,
    brow: -1,
    lift: .4,
    slant: -.3,
    low: .3,
    tears: .8,
    shine: 1,
    blush: .8,
    wobble: .2,
  );
  static const worry = Mood(
    smile: -.4,
    broad: .7,
    brow: -.95,
    lift: .35,
    open: 1.05,
    sweat: .6,
    wobble: .3,
  );
  static const scared = Mood(
    smile: -.6,
    broad: .95,
    gape: .35,
    teeth: .9,
    brow: -1.1,
    lift: .8,
    open: 1.25,
    wide: .85,
    sweat: 1,
    wobble: .6,
  );
  static const shock = Mood(
    smile: 0,
    broad: .55,
    gape: .85,
    brow: -.25,
    lift: 1.1,
    open: 1.35,
    wide: 1,
  );

  /// Shouting for dear life.
  static const scream = Mood(
    smile: -.15,
    broad: 1.1,
    gape: 1.1,
    teeth: .7,
    brow: -.8,
    lift: .9,
    open: 1.3,
    wide: .9,
    sweat: 1,
  );
  static const angry = Mood(
    smile: -.8,
    broad: .9,
    brow: 1.15,
    lift: -.35,
    slant: .8,
    low: .15,
  );
  static const brave = Mood(
    smile: .3,
    broad: .75,
    brow: .8,
    lift: -.2,
    slant: .45,
    open: 1.02,
  );
  static const think = Mood(
    smile: -.12,
    broad: .5,
    brow: .3,
    quirk: 1,
    heavy: .12,
    up: .8,
  );
  static const doubt = Mood(
    smile: -.35,
    broad: .7,
    brow: .45,
    quirk: .8,
    heavy: .3,
  );
  static const sly = Mood(
    smile: .8,
    broad: .8,
    brow: .5,
    quirk: .9,
    heavy: .3,
    low: .25,
  );
  static const tired = Mood(
    smile: -.25,
    broad: .7,
    brow: -.55,
    heavy: .55,
    low: .1,
    up: -.4,
  );

  /// Tired, but glad to see you.
  static const soft = Mood(
    smile: .6,
    broad: .85,
    brow: -.5,
    heavy: .36,
    low: .2,
    blush: .4,
  );
  static const asleep = Mood(open: 0, arc: -1, smile: .3, broad: .6);
  static const pain = Mood(
    open: 0,
    arc: .5,
    smile: -.9,
    gape: .3,
    teeth: 1,
    brow: 1,
    lift: -.2,
  );

  /// Out of breath, in a race.
  static const strain = Mood(
    smile: -.3,
    gape: .45,
    teeth: 1,
    brow: .7,
    slant: .4,
    sweat: 1,
    open: 1.1,
  );
  static const blank = Mood(smile: 0, broad: .55, open: 1.05);

  static const named = {
    'calm': calm,
    'glad': glad,
    'happy': happy,
    'laugh': laugh,
    'love': love,
    'bliss': bliss,
    'shy': shy,
    'dream': dream,
    'hope': hope,
    'sad': sad,
    'cry': cry,
    'moved': moved,
    'worry': worry,
    'scared': scared,
    'shock': shock,
    'scream': scream,
    'angry': angry,
    'brave': brave,
    'think': think,
    'doubt': doubt,
    'sly': sly,
    'tired': tired,
    'soft': soft,
    'asleep': asleep,
    'pain': pain,
    'strain': strain,
    'blank': blank,
  };

  /// The same, with the brows and the eyes a little higher: a face that talks
  /// or looks about is never quite still.
  Mood stir({double lift = 0, double up = 0, double open = 0}) => Mood(
    open: this.open < .1 ? this.open : this.open + open,
    arc: arc,
    low: low,
    heavy: heavy,
    slant: slant,
    wide: wide,
    brow: brow,
    lift: this.lift + lift,
    quirk: quirk,
    smile: smile,
    broad: broad,
    gape: gape,
    teeth: teeth,
    wobble: wobble,
    blush: blush,
    tears: tears,
    sweat: sweat,
    shine: shine,
    up: this.up + up,
  );

  static Mood mix(Mood a, Mood b, double k) {
    if (k <= 0 || identical(a, b)) return a;
    if (k >= 1) return b;
    double m(double x, double y) => lerpDouble(x, y, k)!;
    return Mood(
      open: m(a.open, b.open),
      arc: m(a.arc, b.arc),
      low: m(a.low, b.low),
      heavy: m(a.heavy, b.heavy),
      slant: m(a.slant, b.slant),
      wide: m(a.wide, b.wide),
      brow: m(a.brow, b.brow),
      lift: m(a.lift, b.lift),
      quirk: m(a.quirk, b.quirk),
      smile: m(a.smile, b.smile),
      broad: m(a.broad, b.broad),
      gape: m(a.gape, b.gape),
      teeth: m(a.teeth, b.teeth),
      wobble: m(a.wobble, b.wobble),
      blush: m(a.blush, b.blush),
      tears: m(a.tears, b.tears),
      sweat: m(a.sweat, b.sweat),
      shine: m(a.shine, b.shine),
      up: m(a.up, b.up),
    );
  }
}

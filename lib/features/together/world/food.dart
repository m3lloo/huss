import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/graphics/solid.dart' show Poly, SolidTree;
import '../room/room3d.dart';

part 'food_dishes.dart';
part 'food_parts.dart';
part 'food_shapes.dart';
part 'food_snacks.dart';

typedef _Bites = List<List<Box>>;

/// What is on the plate, in the bites it goes in: the first of [bites] is eaten
/// last. The [dish] itself stays when all is gone.
class FoodModel {
  FoodModel(List<List<Box>> bites, [this.dish = const []])
    : bites = _small(bites);

  /// Anything that would be gone in three bites is cut into smaller ones.
  static _Bites _small(_Bites all) {
    final out = [...all];
    while (out.length < 4) {
      double room(Box q) => (q.x1 - q.x0) * (q.y1 - q.y0) * (q.z1 - q.z0);
      // The biggest one, every part of it through the middle.
      double size(List<Box> b) => b.fold(0, (s, q) => s + room(q));
      var at = 0;
      for (var i = 1; i < out.length; i++) {
        if (size(out[i]) > size(out[at])) at = i;
      }
      final low = <Box>[], high = <Box>[];
      for (final q in out[at]) {
        final (a, b) = _halves(q);
        low.add(a);
        if (b != null) high.add(b);
      }
      // Something in one piece: at least it goes one part after the other.
      if (high.isEmpty) high.add(low.removeLast());
      out.replaceRange(at, at + 1, [low, high]);
    }
    return out;
  }

  static (Box, Box?) _halves(Box q) {
    if (q is Shaped) return q.halves?.call() ?? (q, null);
    final m = (q.x0 + q.x1) / 2;
    return (
      Box(q.x0, m, q.y0, q.y1, q.z0, q.z1, q.color),
      Box(m, q.x1, q.y0, q.y1, q.z0, q.z1, q.color),
    );
  }

  final List<Box> dish;
  final List<List<Box>> bites;
  final _left = <int, Furniture>{};

  int _count(double eaten) =>
      (bites.length * (1 - eaten.clamp(0.0, 1.0)) - 1e-6).ceil();

  /// What is left once [eaten] (0 to 1) of it is gone.
  Furniture left(double eaten) {
    final n = _count(eaten);
    return _left[n] ??= Furniture([
      ...dish,
      for (final b in bites.take(n)) ...b,
    ], height: .8);
  }

  /// The colour of the bite that is taken next.
  Color taste(double eaten) => bites[math.max(0, _count(eaten) - 1)].last.color;

  Furniture get whole => left(0);

  /// All of it in order, once and for good: a bowl of noodles has hundreds of
  /// little faces. Every face knows the bite it belongs to.
  late final SolidTree tree = () {
    final all = <Poly>[];
    void add(List<Box> boxes, int? bite) {
      final out = <Poly>[];
      for (final b in boxes) {
        addBlock(out, b);
      }
      all.addAll([for (final q in out) q..of = bite]);
    }

    add(dish, null);
    for (final (i, b) in bites.indexed) {
      add(b, i);
    }
    return SolidTree.build(all, care: true)!;
  }();

  /// What is left of it once [eaten] of it is gone, put somewhere.
  SolidTree served(double eaten, V3 Function(V3) put) {
    final n = _count(eaten);
    return tree.moved(
      put,
      keep: (q) => switch (q.of) {
        final int bite => bite < n,
        _ => true,
      },
    );
  }
}

/// Every dish there is. They are only made when somebody looks at them.
final _food = <String, FoodModel Function()>{..._dishes, ..._snacks};
final _made = <String, FoodModel>{};

/// The model of a dish, or of brownies when there is none.
FoodModel mealFor(String id) =>
    _made[id] ??= (_food[id] ?? _food['brownies']!)();

/// The whole of it, for a picture.
Furniture foodFor(String id) => mealFor(id).whole;

bool hasFood(String id) => _food.containsKey(id);

/// All there is, for the tests.
@visibleForTesting
Iterable<String> get everyFood => _food.keys;

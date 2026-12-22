import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Two animation mistakes that crashed the app on a phone. Both compile, pass
/// the analyzer and look fine until someone taps quickly, so they are banned
/// in the source itself.
List<String> problemsIn(String source, String name) {
  final out = <String>[];
  for (final m in RegExp(r'\bAnimatedSwitcher\(').allMatches(source)) {
    // This widget's own arguments, without anything nested in them.
    final own = StringBuffer();
    var depth = 1;
    for (var i = m.end; i < source.length && depth > 0; i++) {
      final c = source[i];
      if ('([{'.contains(c)) depth++;
      if (depth == 1) own.write(c);
      if (')]}'.contains(c)) depth--;
    }
    final line = '\n'.allMatches(source.substring(0, m.start)).length + 1;
    if (!own.toString().contains('transitionBuilder:')) {
      out.add(
        '$name:$line AnimatedSwitcher needs a transitionBuilder. Use '
        'fadeSwitch: the default crashes when switched back and forth fast.',
      );
    }
    if (RegExp(r'switch(In|Out)Curve:\s*Curves\.(\w*Back|elastic\w*)')
        .hasMatch(own.toString())) {
      out.add(
        '$name:$line a bouncy switch curve goes past 1 and crashes fades. '
        'Put the bounce on the ScaleTransition only.',
      );
    }
  }
  return out;
}

void main() {
  test('no AnimatedSwitcher can crash on quick taps', () {
    final problems = [
      for (final f in Directory('lib').listSync(recursive: true))
        if (f is File && f.path.endsWith('.dart'))
          ...problemsIn(f.readAsStringSync(), f.path),
    ];
    expect(problems, isEmpty, reason: problems.join('\n'));
  });

  test('the rule notices both mistakes', () {
    expect(
      problemsIn('AnimatedSwitcher(duration: d, child: Text(x))', 'a'),
      hasLength(1),
    );
    expect(
      problemsIn(
        'AnimatedSwitcher(transitionBuilder: f, '
            'switchInCurve: Curves.easeOutBack, child: x)',
        'a',
      ),
      hasLength(1),
    );
    expect(
      problemsIn('AnimatedSwitcher(transitionBuilder: f, child: x)', 'a'),
      isEmpty,
    );
  });
}

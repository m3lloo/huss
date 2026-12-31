import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show StringCharacters;

/// Keeps text within [max] the way the server counts it. A text field's own
/// `maxLength` counts an emoji as one, but some are eleven long, and the whole
/// text would then be refused.
class TextLimit extends TextInputFormatter {
  const TextLimit(this.max);

  final int max;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;
    if (text.length <= max) return newValue;
    // What was just typed ends at the cursor, so that is what gives way. The
    // text after it was there before and stays.
    final at = newValue.selection.isValid
        ? newValue.selection.end
        : text.length;
    var head = text.substring(0, at).characters;
    var tail = text.substring(at).characters;
    while (head.string.length + tail.string.length > max) {
      if (head.isNotEmpty) {
        head = head.skipLast(1);
      } else {
        tail = tail.skipLast(1);
      }
    }
    return TextEditingValue(
      text: head.string + tail.string,
      selection: TextSelection.collapsed(offset: head.string.length),
    );
  }
}

/// Where to cut [text] after about [n] letters without cutting an emoji in two.
int wholeCut(String text, int n) {
  if (n >= text.length) return text.length;
  if (n <= 0) return 0;
  final at = text.codeUnitAt(n);
  return at >= 0xDC00 && at < 0xE000 ? n + 1 : n;
}

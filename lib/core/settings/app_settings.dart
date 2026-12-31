import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/avatar_config.dart';

/// Sound, vibration and quiet-hours preferences. Kept on the phone (so the
/// foreground alert follows them instantly) and copied to `userSettings/{uid}`
/// so the push worker can send a silent notification when sound is off or
/// quiet hours apply. Muting never blocks delivery: the notification still
/// arrives, silently.
class AppSettings extends ChangeNotifier {
  AppSettings([SharedPreferences? prefs]) : _prefs = prefs;

  final SharedPreferences? _prefs;
  String? _uid;

  /// Whoever was signed in on this phone last.
  String? _account;

  bool soundEnabled = true;
  bool vibrationEnabled = true;
  bool quietEnabled = false;

  /// People pinned to the front of the Home row. Local to this phone.
  Set<String> favorites = {};

  /// Whether friends can see that I have the app open.
  bool showOnline = true;

  /// Whether my connections can see where I am (off until I turn it on).
  bool shareLocation = false;

  /// Share the exact spot, or only the area (about 1 km).
  bool preciseLocation = true;

  /// What our two characters do in the Double HUSS celebration (an
  /// `Interaction` name from the room). Local to this phone.
  String doubleHussMove = 'hug';

  /// Cutscenes already shown on this phone, by name.
  Set<String> seenScenes = {};

  /// Milestone badges already celebrated, as `connectionId:milestoneId`.
  Set<String> celebrated = {};

  /// The update version the user chose "Later" for, so we do not nag.
  String dismissedUpdate = '';

  /// The newest version whose news were told on this phone.
  String seenNews = '';

  /// What whoever is signed in on this phone looks like, or null when nobody
  /// is. The opening is on the screen before the account is there.
  AvatarConfig? look;

  /// Minutes after midnight, local time.
  int quietStart = 22 * 60;
  int quietEnd = 7 * 60;

  static Future<AppSettings> load() async {
    final prefs = await SharedPreferences.getInstance();
    final s = AppSettings(prefs);
    s._account = prefs.getString('account');
    s.soundEnabled = prefs.getBool('soundEnabled') ?? true;
    s.vibrationEnabled = prefs.getBool('vibrationEnabled') ?? true;
    s.quietEnabled = prefs.getBool('quietEnabled') ?? false;
    s.showOnline = prefs.getBool('showOnline') ?? true;
    s.shareLocation = prefs.getBool('shareLocation') ?? false;
    s.preciseLocation = prefs.getBool('preciseLocation') ?? true;
    s.dismissedUpdate = prefs.getString('dismissedUpdate') ?? '';
    s.seenNews = prefs.getString('seenNews') ?? '';
    s.doubleHussMove = prefs.getString('doubleHussMove') ?? 'hug';
    s.celebrated = (prefs.getStringList('celebrated') ?? const []).toSet();
    s.seenScenes = (prefs.getStringList('seenScenes') ?? const []).toSet();
    s.favorites = (prefs.getStringList('favorites') ?? const []).toSet();
    s.quietStart = prefs.getInt('quietStart') ?? s.quietStart;
    s.quietEnd = prefs.getInt('quietEnd') ?? s.quietEnd;
    try {
      s.look = AvatarConfig.fromMap(
        jsonDecode(prefs.getString('look')!) as Map<String, dynamic>,
      );
    } catch (_) {
      // None yet.
    }
    return s;
  }

  /// Whether [now] falls inside quiet hours (which may wrap past midnight).
  bool isQuiet(DateTime now) {
    if (!quietEnabled || quietStart == quietEnd) return false;
    final m = now.hour * 60 + now.minute;
    return quietStart < quietEnd
        ? (m >= quietStart && m < quietEnd)
        : (m >= quietStart || m < quietEnd);
  }

  bool shouldPlaySound(DateTime now) => soundEnabled && !isQuiet(now);
  bool shouldVibrate(DateTime now) => vibrationEnabled && !isQuiet(now);

  void update({
    bool? soundEnabled,
    bool? vibrationEnabled,
    bool? quietEnabled,
    int? quietStart,
    int? quietEnd,
  }) {
    this.soundEnabled = soundEnabled ?? this.soundEnabled;
    this.vibrationEnabled = vibrationEnabled ?? this.vibrationEnabled;
    this.quietEnabled = quietEnabled ?? this.quietEnabled;
    this.quietStart = quietStart ?? this.quietStart;
    this.quietEnd = quietEnd ?? this.quietEnd;
    notifyListeners();
    unawaited(_save());
  }

  void dismissUpdate(String version) {
    dismissedUpdate = version;
    unawaited(_prefs?.setString('dismissedUpdate', version));
  }

  void markNewsSeen(String version) {
    seenNews = version;
    unawaited(_prefs?.setString('seenNews', version));
  }

  void setDoubleHussMove(String name) {
    doubleHussMove = name;
    notifyListeners();
    unawaited(_prefs?.setString('doubleHussMove', name));
  }

  void setShowOnline(bool v) {
    showOnline = v;
    notifyListeners();
    unawaited(_prefs?.setBool('showOnline', v));
  }

  void setShareLocation(bool v) {
    shareLocation = v;
    notifyListeners();
    unawaited(_prefs?.setBool('shareLocation', v));
  }

  void setPreciseLocation(bool v) {
    preciseLocation = v;
    notifyListeners();
    unawaited(_prefs?.setBool('preciseLocation', v));
  }

  bool isFavorite(String uid) => favorites.contains(uid);

  void toggleFavorite(String uid) {
    favorites.contains(uid) ? favorites.remove(uid) : favorites.add(uid);
    notifyListeners();
    unawaited(_prefs?.setStringList('favorites', favorites.toList()));
  }

  void markCelebrated(Iterable<String> keys) {
    celebrated.addAll(keys);
    unawaited(_prefs?.setStringList('celebrated', celebrated.toList()));
  }

  void markSeen(String scene) {
    if (!seenScenes.add(scene)) return;
    unawaited(_prefs?.setStringList('seenScenes', seenScenes.toList()));
  }

  /// Keeps [now] for the next opening, or forgets it (null) after signing out.
  void rememberLook(AvatarConfig? now) {
    if (now == look) return;
    look = now;
    unawaited(
      now == null
          ? _prefs?.remove('look')
          : _prefs?.setString('look', jsonEncode(now.toMap())),
    );
  }

  final _lastHuss = <String, DateTime>{};

  /// When the newest HUSS to [uid] that this phone has told about was sent. Null
  /// when it never told about any.
  DateTime? lastHuss(String uid) {
    final saved = _prefs?.getInt('lastHuss_$uid');
    return _lastHuss[uid] ??
        (saved == null ? null : DateTime.fromMicrosecondsSinceEpoch(saved));
  }

  void toldHuss(String uid, DateTime upTo) {
    _lastHuss[uid] = upTo;
    unawaited(_prefs?.setInt('lastHuss_$uid', upTo.microsecondsSinceEpoch));
  }

  /// Called when someone signs in or out, so settings reach the right account.
  void bindAccount(String? uid) {
    _uid = uid;
    if (uid == null) return;
    // What the last person on this phone chose to show is not this one's choice.
    if (_account != null && _account != uid) {
      setShareLocation(false);
      setShowOnline(true);
    }
    _account = uid;
    unawaited(_prefs?.setString('account', uid));
    unawaited(_sync());
  }

  Future<void> _save() async {
    final p = _prefs;
    if (p != null) {
      await p.setBool('soundEnabled', soundEnabled);
      await p.setBool('vibrationEnabled', vibrationEnabled);
      await p.setBool('quietEnabled', quietEnabled);
      await p.setInt('quietStart', quietStart);
      await p.setInt('quietEnd', quietEnd);
    }
    await _sync();
  }

  Future<void> _sync() async {
    final uid = _uid;
    if (uid == null || _prefs == null) {
      return; // no prefs object = test/unconfigured
    }
    try {
      await FirebaseFirestore.instance.collection('userSettings').doc(uid).set({
        'soundEnabled': soundEnabled,
        'vibrationEnabled': vibrationEnabled,
        'quietEnabled': quietEnabled,
        'quietStart': quietStart,
        'quietEnd': quietEnd,
        'tzOffset': DateTime.now().timeZoneOffset.inMinutes,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('HUSS settings sync failed: $e');
    }
  }
}

/// Overridden in `main()` with the loaded settings. Tests get plain defaults.
/// Widgets listen with a ListenableBuilder.
final appSettingsProvider = Provider<AppSettings>((ref) => AppSettings());

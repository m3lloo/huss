import '../models/space.dart';

/// The things a couple shares: coins, a room, game scores and dates.
/// Implementations throw [AppFailure].
abstract class SpaceRepository {
  Stream<Space> watchSpace(String pairId);

  /// Saves where the furniture stands.
  Future<void> savePlacement(String pairId, List<PlacedItem> placed);

  /// Spends [price] shared coins on [itemId]. Fails if there are not enough.
  Future<void> buyItem(
    String pairId, {
    required String itemId,
    required int price,
  });

  /// Records my Sync Tap round: my score (0-100), [coins] earned for both of
  /// us, and the team score as the new best if [teamScore] beat it.
  /// [teamScore] is null until both of us have finished the round.
  Future<void> submitRound(
    String pairId, {
    required String myUid,
    required int score,
    required int coins,
    int? teamScore,
  });

  Stream<SyncSession> watchSync(String pairId);

  /// Says I am ready for the next round. If my partner already is, the round
  /// starts for both of us.
  Future<void> syncReady(
    String pairId, {
    required String myUid,
    required String partnerUid,
  });

  Future<void> syncFinish(
    String pairId, {
    required String myUid,
    required SyncResult result,
  });

  Stream<List<DatePlan>> watchDates(String pairId);

  Future<void> saveDate(String pairId, DatePlan date, {required String myUid});

  /// Deletes the date and its photos.
  Future<void> deleteDate(String pairId, String day);

  Stream<List<DatePhoto>> watchPhotos(String pairId, String day);

  Future<void> addPhoto(
    String pairId,
    String day, {
    required String myUid,
    required String base64Jpeg,
  });

  Future<void> deletePhoto(String pairId, String day, String photoId);

  /// A live shared game document. [game] is one of `room`, `ttt`, `memory`,
  /// `doodle` or `quiz`.
  Stream<LiveDoc> watchLive(String pairId, String game);

  /// Reads the game's document, lets [change] decide the new content, and
  /// writes it back in one step. Returning the same text changes nothing.
  Future<void> editLive(
    String pairId,
    String game,
    String Function(String? current) change,
  );

  /// Records a solo run: [coins] go into the shared purse and [score] becomes
  /// my best for [scoreKey] if it beats the old one. Works whether or not my
  /// partner is online.
  Future<void> submitSolo(
    String pairId, {
    required String scoreKey,
    required int score,
    required int coins,
  });

  /// Adds coins to the shared purse.
  Future<void> addCoins(String pairId, int coins);
}

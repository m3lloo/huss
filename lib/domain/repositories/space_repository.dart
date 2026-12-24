import '../models/space.dart';

/// The things a couple shares: coins, a room, game scores and dates.
/// Implementations throw [AppFailure].
abstract class SpaceRepository {
  Stream<Space> watchSpace(String pairId);

  /// Saves where the furniture stands.
  /// Saves how the rooms are furnished. With [only], just that piece is put,
  /// moved or taken away, and the rest stays as the server has it.
  Future<void> savePlacement(
    String pairId,
    List<PlacedItem> placed, {
    String? only,
  });

  /// Spends [price] shared coins on [itemId] and stands it at [at] (or in the
  /// middle of the living room). Fails if there are not enough.
  Future<void> buyItem(
    String pairId, {
    required String itemId,
    required int price,
    PlacedItem? at,
  });

  /// Changes what the two of you carry around town and moves coins in the same
  /// step: [change] gets the saved text and the coins, and returns the new text
  /// with the coins to add (or take, when negative). Throw [AppFailure] from it
  /// to change nothing.
  Future<void> editLife(
    String pairId,
    ({String text, int coins}) Function(String? current, int coins) change,
  );

  /// Records my Sync Tap round: my score (0-100) and the [coins] it earned for
  /// both of us.
  Future<void> submitRound(
    String pairId, {
    required String myUid,
    required int score,
    required int coins,
  });

  /// Keeps [teamScore] if it is the best so far. Used when my partner's result
  /// comes in after mine was already saved.
  Future<void> saveTeamScore(String pairId, int teamScore);

  Stream<SyncSession> watchSync(String pairId);

  /// Says I am ready for the next round. If my partner already is, the round
  /// starts for both of us.
  Future<int> syncReady(
    String pairId, {
    required String myUid,
    required String partnerUid,
  });

  /// Takes my "ready" for [round] back, if that round has not begun.
  Future<void> syncUnready(
    String pairId, {
    required String myUid,
    required int round,
  });

  Future<void> syncFinish(
    String pairId, {
    required String myUid,
    required SyncResult result,
  });

  Stream<List<DatePlan>> watchDates(String pairId);

  /// Saves [date]. If it is there already, only what differs from [from] (what
  /// this phone started with; a blank date without it) is changed, so the two
  /// of you can fill in different parts at the same time.
  Future<void> saveDate(
    String pairId,
    DatePlan date, {
    required String myUid,
    DatePlan? from,
  });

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

  /// A live shared game document. [game] is one of `room`, `pos`, `where`,
  /// `life`, `ttt`, `memory`, `doodle` or `quiz`.
  Stream<LiveDoc> watchLive(String pairId, String game);

  /// Reads the game's document, lets [change] decide the new content, and
  /// writes it back in one step. Returning the same text changes nothing.
  Future<void> editLive(
    String pairId,
    String game,
    String Function(String? current) change,
  );

  /// Writes [data] over the game's document without looking at it first. Quick,
  /// and only for a document that nobody else writes in. Done once it arrived.
  Future<void> setLive(String pairId, String game, String data);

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

import '../models/match_model.dart';
import '../models/team.dart';

/// The list of data operations the app needs.
/// AppProvider depends on this, not on Firebase directly.
abstract class MatchRepository {
  Stream<List<Team>> watchTeams();
  Stream<List<MatchModel>> watchMatches();

  String newMatchId();

  Future<void> saveMatch(MatchModel m, {required bool isNew});
  Future<void> deleteMatch(String matchId);
  Future<void> updateScore(MatchModel m, int scoreA, int scoreB);
  Future<void> setStatus(MatchModel m, String status);

  Future<void> saveTeam({String? id, required String name, String logoUrl = ''});
  Future<void> deleteTeam(String id);

  Future<void> seedSampleData();
  Future<void> clearSampleData();
}
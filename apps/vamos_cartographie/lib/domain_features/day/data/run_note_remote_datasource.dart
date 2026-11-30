import 'package:domain_core/domain_core.dart';
import 'package:ferry/ferry.dart';
import 'package:gql_tristate_value/gql_tristate_value.dart';
import 'package:trip_application/trip_application.dart';
import 'package:vamos_cartographie/core/network/ferry_client_x.dart';
import 'package:vamos_cartographie/domain_features/day/data/graphql/graphql.dart';
import 'package:vamos_cartographie/domain_features/day/domain/run_note.dart';

extension GRunNoteDetailsMapper on GRunNoteDetails {
  RunNote toDomain() => RunNote(
    stayId: stayId == null ? null : StayId(stayId!),
    spanId: SpanId(spanId),
    title: title,
  );
}

/// Les morceaux de journée, côté serveur : leur titre.
class RunNoteRemoteDatasource {
  RunNoteRemoteDatasource(this.ferryClient);

  final Client ferryClient;

  /// Tous les morceaux du trip.
  Future<List<RunNote>> runNotes({required Id<Trip> tripId}) async {
    final data = await ferryClient.execute(
      GRunNotesReq(vars: GRunNotesVars(tripId: tripId.value)),
    );
    return [for (final n in data.runNotes) n.toDomain()];
  }

  /// Renvoie null si le morceau a été oublié : titre vide et aucun contenu.
  Future<RunNote?> setRunTitle({
    required Id<Trip> tripId,
    required StayId? stayId,
    required SpanId spanId,
    required String title,
  }) async {
    final data = await ferryClient.execute(
      GSetRunTitleReq(
        vars: GSetRunTitleVars(
          tripId: tripId.value,
          spanId: spanId.value,
          stayId: Value.present(stayId?.value),
          title: title,
        ),
      ),
    );
    return data.setRunTitle?.toDomain();
  }
}

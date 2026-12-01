import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../chauffeur/data/chauffeur_repository.dart' show FileSignal;
import '../../chauffeur/data/file_error.dart';
import '../../chauffeur/data/passage.dart';
import '../../chauffeur/data/reservation_passage.dart';
import 'agent_models.dart';

export '../../chauffeur/data/chauffeur_repository.dart' show FileSignal;

/// Station agent data: their line, its queue and today's figures. Every
/// write goes through an RPC (`autoriser_depart`, `corriger_places`,
/// `retirer_louage`), never a direct write (rule 1). RLS limits the
/// reservations the agent can read to their own line.
class AgentRepository {
  AgentRepository(this._client);

  final SupabaseClient _client;

  /// Makes every channel topic unique (see ChauffeurRepository).
  static int _channelSeq = 0;

  static const requestTimeout = Duration(seconds: 15);

  String get _uid {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) throw StateError('No signed-in user');
    return uid;
  }

  /// My name and my line, or null when no (active) line is assigned.
  Future<AgentLigne?> maLigne() => _guard(() async {
    final row = await _client
        .from('profils')
        .select(AgentLigne.columns)
        .eq('id', _uid)
        .maybeSingle();
    return row == null ? null : AgentLigne.fromRow(row);
  });

  /// The queue of [ligneId], head first, with each chauffeur's name.
  Future<List<AgentFileEntree>> fileDeLigne(String ligneId) => _guard(() async {
    final rows = await _client
        .from('file_attente')
        .select(AgentFileEntree.columns)
        .eq('ligne_id', ligneId)
        .order('rang', ascending: true);
    final file = [for (final r in rows) AgentFileEntree.fromRow(r)];
    if (file.isEmpty) return file;
    final louages = await _client
        .from('louages')
        .select('id, chauffeur:profils!louages_chauffeur_id_fkey(prenom, nom)')
        .inFilter('id', [for (final e in file) e.louageId]);
    final noms = <String, (String?, String?)>{
      for (final l in louages)
        if (l case {
          'id': final String id,
          'chauffeur': final Map<String, dynamic> p,
        })
          id: (p['prenom'] as String?, p['nom'] as String?),
    };
    return [
      for (final e in file)
        switch (noms[e.louageId]) {
          (final prenom, final nom) => e.withChauffeur(prenom, nom),
          null => e,
        },
    ];
  });

  /// Active reservations (EN_ATTENTE + CONFIRMEE) of louages still in the
  /// queue of [ligneId].
  Future<int> reservationsActives(String ligneId) => _guard(() async {
    final rows = await _client
        .from('reservations')
        .select('id, passages!inner(ligne_id, etat)')
        .eq('passages.ligne_id', ligneId)
        .inFilter('passages.etat', [
          for (final e in EtatPassage.actifs) e.value,
        ])
        .inFilter('etat', ['EN_ATTENTE', 'CONFIRMEE']);
    return rows.length;
  });

  /// Louages of [ligneId] that left (PARTI) since [depuis].
  Future<int> departsDepuis(String ligneId, DateTime depuis) =>
      _guard(() async {
        final rows = await _client
            .from('passages')
            .select('id')
            .eq('ligne_id', ligneId)
            .eq('etat', EtatPassage.parti.value)
            .gte('heure_depart', depuis.toUtc().toIso8601String());
        return rows.length;
      });

  /// Active reservations of [passageId] (`reservations_du_passage` RPC):
  /// not scanned yet first, soonest expiry first.
  Future<List<ReservationPassage>> reservationsDuPassage(String passageId) =>
      _guard(() async {
        final rows = await _client.rpc<List<dynamic>>(
          'reservations_du_passage',
          params: {'p_passage_id': passageId},
        );
        return [
          for (final r in rows)
            ReservationPassage.fromRow(r as Map<String, dynamic>),
        ];
      });

  /// R5: cancels the reservations not scanned yet (voyageurs notified),
  /// frees their seats and sends the louage off (PARTI). The next louage
  /// moves up (database trigger).
  Future<void> autoriserDepart(String passageId) =>
      _rpc('autoriser_depart', {'p_passage_id': passageId});

  /// Sets the exact seats of the head louage. Refused under the number of
  /// counted reservations (PLACES_SOUS_RESERVATIONS).
  Future<void> corrigerPlaces(String passageId, int places) =>
      _rpc('corriger_places', {'p_passage_id': passageId, 'p_places': places});

  /// Takes a louage out of the queue (RETIRE); its pending reservations are
  /// cancelled. If it was the head, the next louage moves up.
  Future<void> retirerLouage(String passageId) =>
      _rpc('retirer_louage', {'p_passage_id': passageId});

  Future<void> _rpc(String fn, Map<String, dynamic> params) =>
      _guard(() async => _client.rpc<dynamic>(fn, params: params));

  /// Realtime changes of the agent's board: every passage of [ligneId]
  /// (`file_attente` is a view, so the subscription is on its source
  /// table), and the reservations of the head passage [tetePassageId]
  /// (only the head takes reservations, rule R3).
  Stream<FileSignal> ecouter({required String ligneId, String? tetePassageId}) {
    RealtimeChannel? channel;
    StreamSubscription<RealtimeHeartbeatStatus>? heartbeat;
    late final StreamController<FileSignal> out;
    void emit(FileSignal s) {
      if (!out.isClosed) out.add(s);
    }

    void changed(PostgresChangePayload _) => emit(FileSignal.changement);
    PostgresChangeFilter eq(String column, String value) =>
        PostgresChangeFilter(
          type: PostgresChangeFilterType.eq,
          column: column,
          value: value,
        );

    out = StreamController<FileSignal>(
      onListen: () {
        final c = _client.channel('agent:$ligneId:${_channelSeq++}')
          ..onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: 'passages',
            filter: eq('ligne_id', ligneId),
            callback: changed,
          );
        if (tetePassageId != null) {
          c.onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: 'reservations',
            filter: eq('passage_id', tetePassageId),
            callback: changed,
          );
        }
        c.subscribe(
          (status, _) => emit(
            status == RealtimeSubscribeStatus.subscribed
                ? FileSignal.connecte
                : FileSignal.deconnecte,
          ),
        );
        channel = c;
        heartbeat = _client.realtime.onHeartbeat.listen(
          (s) => switch (s) {
            RealtimeHeartbeatStatus.ok => emit(FileSignal.vivant),
            RealtimeHeartbeatStatus.error ||
            RealtimeHeartbeatStatus.timeout => emit(FileSignal.deconnecte),
            RealtimeHeartbeatStatus.sent => null,
          },
          onError: (Object _) {},
        );
      },
      onCancel: () async {
        await heartbeat?.cancel();
        if (channel case final c?) await _client.removeChannel(c);
        await out.close();
      },
    );
    return out.stream;
  }

  Future<T> _guard<T>(Future<T> Function() body) async {
    try {
      return await body().timeout(requestTimeout);
    } catch (e, st) {
      Error.throwWithStackTrace(
        FileAttenteException(classifyFileError(e, st), e),
        st,
      );
    }
  }
}

import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../chauffeur/data/file_error.dart';
import 'reservation.dart';
import 'voyageur_models.dart';

/// What the Realtime subscription of [VoyageurRepository.ecouterLignes]
/// reports.
sealed class LigneSignal {
  const LigneSignal();
}

/// The channel is (re)subscribed: refetch, events may have been missed.
class LigneConnectee extends LigneSignal {
  const LigneConnectee();
}

/// The socket answered a heartbeat: the connection is alive.
class LigneVivante extends LigneSignal {
  const LigneVivante();
}

/// The channel or the socket failed; Supabase reconnects by itself.
class LigneDeconnectee extends LigneSignal {
  const LigneDeconnectee();
}

/// A `passages` row of a watched line was inserted / updated / deleted.
class PassageModifie extends LigneSignal {
  const PassageModifie({
    required this.type,
    required this.row,
    required this.commitTimestamp,
  });

  final PostgresChangeEvent type;

  /// The new row (the old one for a delete).
  final Map<String, dynamic> row;

  /// When the database committed the change (server clock).
  final DateTime commitTimestamp;
}

/// One of my `reservations` rows changed (scanned, expired, cancelled…).
class ReservationModifiee extends LigneSignal {
  const ReservationModifiee({required this.row});

  final Map<String, dynamic> row;
}

/// Data of the voyageur screens. Nothing here writes to a table: seats and
/// reservations only change through the RPCs (rule 1).
class VoyageurRepository {
  VoyageurRepository(this._client);

  final SupabaseClient _client;

  static int _channelSeq = 0;
  static const requestTimeout = Duration(seconds: 15);

  /// `auth.uid()`, or null when signed out.
  String? get monId => _client.auth.currentUser?.id;

  /// E-mail of the signed-in account (Profil tab).
  String? get monEmail => _client.auth.currentUser?.email;

  /// First name of the signed-in voyageur, or null if not filled in.
  Future<String?> monPrenom() => _guard(() async {
    final id = monId;
    if (id == null) return null;
    final row = await _client
        .from('profils')
        .select('prenom')
        .eq('id', id)
        .maybeSingle();
    return switch (row?['prenom']) {
      final String p when p.trim().isNotEmpty => p.trim(),
      _ => null,
    };
  });

  /// Active stations with the arrival cities of their active lines.
  Future<List<StationInfo>> stations() => _guard(() async {
    final rows = await _client
        .from('stations')
        .select('id, nom, ville, lignes(ville_arrivee)')
        .eq('actif', true)
        .eq('lignes.actif', true)
        .order('nom', ascending: true);
    return [for (final r in rows) StationInfo.fromRow(r)];
  });

  /// Active lines leaving [stationId], sorted by arrival city.
  Future<List<LigneInfo>> lignesDeStation(String stationId) => _guard(() async {
    final rows = await _client
        .from('lignes')
        .select(LigneInfo.columns)
        .eq('station_id', stationId)
        .eq('actif', true)
        .order('ville_arrivee', ascending: true);
    return [for (final r in rows) LigneInfo.fromRow(r)];
  });

  /// The lines [ids] (inactive or unknown ones are left out).
  Future<List<LigneInfo>> lignes(List<String> ids) => _guard(() async {
    if (ids.isEmpty) return const [];
    final rows = await _client
        .from('lignes')
        .select(LigneInfo.columns)
        .inFilter('id', ids)
        .eq('actif', true);
    return [for (final r in rows) LigneInfo.fromRow(r)];
  });

  /// The queues of [ligneIds], each head first.
  Future<List<LouageEnFile>> files(List<String> ligneIds) => _guard(() async {
    if (ligneIds.isEmpty) return const [];
    final rows = await _client
        .from('file_attente')
        .select(LouageEnFile.columns)
        .inFilter('ligne_id', ligneIds)
        .order('rang', ascending: true);
    return [for (final r in rows) LouageEnFile.fromRow(r)];
  });

  /// Every passage of [ligneIds] that was filling at some point after
  /// [depuis] (the louage at the head now included): the ETA input.
  Future<List<Remplissage>> remplissages(
    List<String> ligneIds,
    DateTime depuis,
  ) => _guard(() async {
    if (ligneIds.isEmpty) return const [];
    final t = depuis.toUtc().toIso8601String();
    final rows = await _client
        .from('passages')
        .select(Remplissage.columns)
        .inFilter('ligne_id', ligneIds)
        .not('heure_debut_remplissage', 'is', null)
        .or(
          'etat.eq.EN_REMPLISSAGE,heure_complet.gte.$t,'
          'heure_depart.gte.$t,heure_retrait.gte.$t',
        );
    return [for (final r in rows) ?Remplissage.fromRow(r)];
  });

  /// Hold time of a reservation, in minutes (`parametres`).
  Future<int> dureeReservationMin() => _guard(() async {
    final row = await _client
        .from('parametres')
        .select('duree_expiration_reservation_min')
        .single();
    return switch (row['duree_expiration_reservation_min']) {
      final int n => n,
      final other => throw FormatException('Malformed parametres: $other'),
    };
  });

  /// My latest reservations, newest first (RLS: only mine).
  Future<List<Reservation>> mesReservations({int limit = 30}) =>
      _guard(() async {
        final id = monId;
        if (id == null) return const [];
        final rows = await _client
            .from('reservations')
            .select(Reservation.columns)
            .eq('voyageur_id', id)
            .order('date_creation', ascending: false)
            .limit(limit);
        return [for (final r in rows) Reservation.fromRow(r)];
      });

  /// Books one seat in the head louage [passageId] (`reserver_place`).
  /// Returns the new reservation's id. The backend enforces the rules
  /// (RESERVATION_DEJA_EN_COURS, LOUAGE_COMPLET, LOUAGE_PAS_EN_TETE…).
  Future<String> reserverPlace(String passageId) => _guard(() async {
    final result = await _client.rpc<dynamic>(
      'reserver_place',
      params: {'p_passage_id': passageId},
    );
    final row = result is List ? result.firstOrNull : result;
    return switch (row) {
      {'id': final String id} => id,
      _ => throw FormatException('Malformed reserver_place result: $row'),
    };
  });

  /// Cancels my pending reservation (`annuler_reservation`).
  Future<void> annulerReservation(String reservationId) => _guard(() async {
    await _client.rpc<dynamic>(
      'annuler_reservation',
      params: {'p_reservation_id': reservationId},
    );
  });

  /// Realtime changes of the `passages` of [ligneIds] (`file_attente` is a
  /// view: the subscription is on its source table). RLS lets every signed
  /// in user read passages. The channel is removed when the stream is
  /// cancelled.
  Stream<LigneSignal> ecouterLignes(List<String> ligneIds) => _ecouter(
    topic: 'voyageur:lignes',
    table: 'passages',
    filter: ligneIds.length == 1
        ? PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'ligne_id',
            value: ligneIds.single,
          )
        : PostgresChangeFilter(
            type: PostgresChangeFilterType.inFilter,
            column: 'ligne_id',
            value: ligneIds,
          ),
    toSignal: (p) => PassageModifie(
      type: p.eventType,
      row: p.eventType == PostgresChangeEvent.delete
          ? p.oldRecord
          : p.newRecord,
      commitTimestamp: p.commitTimestamp,
    ),
  );

  /// Realtime changes of my reservations [voyageurId] (RLS: only mine).
  Stream<LigneSignal> ecouterReservations(String voyageurId) => _ecouter(
    topic: 'voyageur:reservations',
    table: 'reservations',
    filter: PostgresChangeFilter(
      type: PostgresChangeFilterType.eq,
      column: 'voyageur_id',
      value: voyageurId,
    ),
    toSignal: (p) => ReservationModifiee(row: p.newRecord),
  );

  Stream<LigneSignal> _ecouter({
    required String topic,
    required String table,
    required PostgresChangeFilter filter,
    required LigneSignal Function(PostgresChangePayload) toSignal,
  }) {
    RealtimeChannel? channel;
    StreamSubscription<RealtimeHeartbeatStatus>? heartbeat;
    late final StreamController<LigneSignal> out;
    void emit(LigneSignal s) {
      if (!out.isClosed) out.add(s);
    }

    out = StreamController<LigneSignal>(
      onListen: () {
        final c = _client.channel('$topic:${_channelSeq++}')
          ..onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: table,
            filter: filter,
            callback: (p) => emit(toSignal(p)),
          )
          ..subscribe(
            (status, _) => emit(
              status == RealtimeSubscribeStatus.subscribed
                  ? const LigneConnectee()
                  : const LigneDeconnectee(),
            ),
          );
        channel = c;
        heartbeat = _client.realtime.onHeartbeat.listen(
          (s) => switch (s) {
            RealtimeHeartbeatStatus.ok => emit(const LigneVivante()),
            RealtimeHeartbeatStatus.error ||
            RealtimeHeartbeatStatus.timeout => emit(const LigneDeconnectee()),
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

import 'package:flutter/foundation.dart';

/// `etat_reservation` in Supabase.
enum EtatReservation {
  enAttente('EN_ATTENTE'),
  confirmee('CONFIRMEE'),
  annulee('ANNULEE'),
  expiree('EXPIREE');

  const EtatReservation(this.value);

  final String value;

  static EtatReservation fromValue(Object? value) => values.firstWhere(
    (e) => e.value == value,
    orElse: () => throw FormatException('Unknown etat_reservation: $value'),
  );
}

/// One reservation of the signed-in voyageur, with what the ticket shows.
@immutable
class Reservation {
  const Reservation({
    required this.id,
    required this.codeQr,
    required this.etat,
    required this.dateCreation,
    required this.dateExpiration,
    required this.passageId,
    required this.ligneId,
    required this.immatriculation,
    required this.stationNom,
    required this.villeDepart,
    required this.villeArrivee,
    required this.tarif,
    required this.row,
    this.dateConfirmation,
    this.dateAnnulation,
  });

  static const columns =
      'id, code_qr, etat, date_creation, date_expiration, date_confirmation, '
      'date_annulation, passage_id, passages(ligne_id, louages(immatriculation), '
      'lignes(ville_arrivee, tarif, stations(nom, ville)))';

  /// From a `reservations` row with the embeds of [columns]. The row is
  /// kept as is: it is what the ticket cache stores.
  factory Reservation.fromRow(Map<String, dynamic> row) {
    final passage = row['passages'];
    final louage = passage is Map ? passage['louages'] : null;
    final ligne = passage is Map ? passage['lignes'] : null;
    final station = ligne is Map ? ligne['stations'] : null;
    return switch (row) {
      {
        'id': final String id,
        'code_qr': final String codeQr,
        'etat': final String etat,
        'date_creation': final String creation,
        'date_expiration': final String expiration,
        'passage_id': final String passageId,
      } =>
        Reservation(
          id: id,
          codeQr: codeQr,
          etat: EtatReservation.fromValue(etat),
          dateCreation: DateTime.parse(creation),
          dateExpiration: DateTime.parse(expiration),
          dateConfirmation: _date(row['date_confirmation']),
          dateAnnulation: _date(row['date_annulation']),
          passageId: passageId,
          ligneId: passage is Map ? '${passage['ligne_id'] ?? ''}' : '',
          // A deactivated line is hidden by RLS: the ticket still opens.
          immatriculation: louage is Map ? '${louage['immatriculation']}' : '',
          stationNom: station is Map ? '${station['nom']}' : '',
          villeDepart: station is Map ? '${station['ville']}' : '',
          villeArrivee: ligne is Map ? '${ligne['ville_arrivee']}' : '',
          tarif: ligne is Map && ligne['tarif'] is num
              ? (ligne['tarif'] as num).toDouble()
              : 0,
          row: row,
        ),
      _ => throw FormatException('Malformed reservations row: $row'),
    };
  }

  final String id;

  /// Content of the ticket QR code (scanned by the chauffeur).
  final String codeQr;
  final EtatReservation etat;
  final DateTime dateCreation;
  final DateTime dateExpiration;
  final DateTime? dateConfirmation;
  final DateTime? dateAnnulation;
  final String passageId;
  final String ligneId;
  final String immatriculation;
  final String stationNom;
  final String villeDepart;
  final String villeArrivee;

  /// Fare in TND, paid in cash to the chauffeur.
  final double tarif;

  /// The database row it was built from.
  final Map<String, dynamic> row;

  bool get enAttente => etat == EtatReservation.enAttente;

  /// Time left before it expires (zero once past).
  Duration resteAvant(DateTime now) {
    final left = dateExpiration.difference(now);
    return left.isNegative ? Duration.zero : left;
  }

  /// A Realtime change (state and dates) applied to this reservation.
  Reservation avecChangement(Map<String, dynamic> change) {
    final next = {...row};
    for (final k in const [
      'etat',
      'date_expiration',
      'date_confirmation',
      'date_annulation',
    ]) {
      if (change.containsKey(k)) next[k] = change[k];
    }
    return Reservation.fromRow(next);
  }

  @override
  bool operator ==(Object other) =>
      other is Reservation &&
      other.id == id &&
      other.codeQr == codeQr &&
      other.etat == etat &&
      other.dateCreation == dateCreation &&
      other.dateExpiration == dateExpiration &&
      other.dateConfirmation == dateConfirmation &&
      other.dateAnnulation == dateAnnulation &&
      other.passageId == passageId &&
      other.ligneId == ligneId &&
      other.immatriculation == immatriculation &&
      other.stationNom == stationNom &&
      other.villeDepart == villeDepart &&
      other.villeArrivee == villeArrivee &&
      other.tarif == tarif;

  @override
  int get hashCode => Object.hash(
    id,
    codeQr,
    etat,
    dateCreation,
    dateExpiration,
    dateConfirmation,
    dateAnnulation,
    passageId,
    ligneId,
    immatriculation,
    stationNom,
    villeDepart,
    villeArrivee,
    tarif,
  );
}

DateTime? _date(Object? value) =>
    value is String ? DateTime.tryParse(value) : null;

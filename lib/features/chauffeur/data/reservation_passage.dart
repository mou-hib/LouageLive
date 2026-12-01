import 'package:flutter/foundation.dart';

/// An active reservation of the chauffeur's passage
/// (`reservations_du_passage` RPC). The chauffeur only gets the voyageur's
/// first name and last-name initial, never the profile itself.
@immutable
class ReservationPassage {
  const ReservationPassage({
    required this.id,
    required this.scannee,
    required this.expiration,
    this.prenom,
    this.initiale,
  });

  factory ReservationPassage.fromRow(Map<String, dynamic> row) => switch (row) {
    {
      'id': final String id,
      'etat': final String etat,
      'date_expiration': final String expiration,
    } =>
      ReservationPassage(
        id: id,
        scannee: switch (etat) {
          'CONFIRMEE' => true,
          'EN_ATTENTE' => false,
          _ => throw FormatException('Unexpected reservation state: $etat'),
        },
        expiration: DateTime.parse(expiration),
        prenom: row['voyageur_prenom'] as String?,
        initiale: row['voyageur_initiale'] as String?,
      ),
    _ => throw FormatException('Malformed reservations_du_passage row: $row'),
  };

  final String id;

  /// CONFIRMEE (scanned at boarding); otherwise EN_ATTENTE.
  final bool scannee;

  /// When a reservation not scanned yet stops holding its seat.
  final DateTime expiration;
  final String? prenom;
  final String? initiale;

  @override
  bool operator ==(Object other) =>
      other is ReservationPassage &&
      other.id == id &&
      other.scannee == scannee &&
      other.expiration == expiration &&
      other.prenom == prenom &&
      other.initiale == initiale;

  @override
  int get hashCode => Object.hash(id, scannee, expiration, prenom, initiale);
}

/// What `scanner_reservation` returns once a ticket is validated (C5).
@immutable
class ScanResultat {
  const ScanResultat({
    required this.places,
    required this.tarif,
    required this.placesOccupees,
    required this.capacite,
    this.prenom,
    this.initiale,
  });

  factory ScanResultat.fromJson(Object? json) => switch (json) {
    {
      'places': final int places,
      'tarif': final num tarif,
      'places_occupees': final int placesOccupees,
      'capacite': final int capacite,
    } =>
      ScanResultat(
        places: places,
        tarif: tarif.toDouble(),
        placesOccupees: placesOccupees,
        capacite: capacite,
        prenom: (json as Map)['voyageur_prenom'] as String?,
        initiale: json['voyageur_initiale'] as String?,
      ),
    _ => throw FormatException('Malformed scanner_reservation result: $json'),
  };

  /// Seats of the reservation (always 1, rule R2).
  final int places;

  /// Amount to collect in cash, TND.
  final double tarif;

  /// Seats of the louage after the scan (unchanged: already counted).
  final int placesOccupees;
  final int capacite;
  final String? prenom;
  final String? initiale;
}

/// One departure of the chauffeur's louage (C7).
@immutable
class Depart {
  const Depart({
    required this.id,
    required this.heureDepart,
    required this.stationVille,
    required this.villeArrivee,
    required this.placesOccupees,
    required this.capacite,
    required this.tarif,
    required this.reservations,
  });

  static const columns =
      'id, heure_depart, places_occupees, capacite, '
      'lignes(ville_arrivee, tarif, stations(ville)), reservations(etat)';

  factory Depart.fromRow(Map<String, dynamic> row) => switch (row) {
    {
      'id': final String id,
      'heure_depart': final String heure,
      'places_occupees': final int placesOccupees,
      'capacite': final int capacite,
      'lignes': {
        'ville_arrivee': final String villeArrivee,
        'tarif': final num tarif,
        'stations': {'ville': final String stationVille},
      },
    } =>
      Depart(
        id: id,
        heureDepart: DateTime.parse(heure),
        stationVille: stationVille,
        villeArrivee: villeArrivee,
        placesOccupees: placesOccupees,
        capacite: capacite,
        tarif: tarif.toDouble(),
        reservations: switch (row['reservations']) {
          final List<dynamic> rs => rs.where((r) {
            return r is Map && r['etat'] == 'CONFIRMEE';
          }).length,
          _ => 0,
        },
      ),
    _ => throw FormatException('Malformed departure row: $row'),
  };

  final String id;
  final DateTime heureDepart;
  final String stationVille;
  final String villeArrivee;
  final int placesOccupees;
  final int capacite;
  final double tarif;

  /// Reservations scanned at boarding.
  final int reservations;

  /// Fares collected for this departure, TND.
  double get total => placesOccupees * tarif;
}

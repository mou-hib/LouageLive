import 'package:flutter/foundation.dart';

/// States of a louage still in a queue (`file_attente` only lists these).
const etatsEnFile = {'EN_ATTENTE', 'EN_REMPLISSAGE', 'COMPLET'};

/// An active station and the arrival cities of its active lines (B2 search).
@immutable
class StationInfo {
  const StationInfo({
    required this.id,
    required this.nom,
    required this.ville,
    this.destinations = const [],
  });

  /// From a `stations` row with embedded `lignes(ville_arrivee)`.
  factory StationInfo.fromRow(Map<String, dynamic> row) => switch (row) {
    {
      'id': final String id,
      'nom': final String nom,
      'ville': final String ville,
    } =>
      StationInfo(
        id: id,
        nom: nom,
        ville: ville,
        destinations: [
          for (final l in (row['lignes'] as List<dynamic>? ?? const []))
            if (l case {'ville_arrivee': final String v}) v,
        ]..sort(),
      ),
    _ => throw FormatException('Malformed stations row: $row'),
  };

  final String id;
  final String nom;

  /// Departure city of every line of this station.
  final String ville;

  /// Arrival cities, sorted.
  final List<String> destinations;
}

/// A line with what the voyageur screens show about it.
@immutable
class LigneInfo {
  const LigneInfo({
    required this.id,
    required this.stationId,
    required this.stationNom,
    required this.villeDepart,
    required this.villeArrivee,
    required this.tarif,
  });

  static const columns =
      'id, ville_arrivee, tarif, station_id, stations(nom, ville)';

  /// From a `lignes` row with embedded `stations(nom, ville)`.
  factory LigneInfo.fromRow(Map<String, dynamic> row) => switch (row) {
    {
      'id': final String id,
      'ville_arrivee': final String villeArrivee,
      'tarif': final num tarif,
      'station_id': final String stationId,
      'stations': {'nom': final String stationNom, 'ville': final String ville},
    } =>
      LigneInfo(
        id: id,
        stationId: stationId,
        stationNom: stationNom,
        villeDepart: ville,
        villeArrivee: villeArrivee,
        tarif: tarif.toDouble(),
      ),
    _ => throw FormatException('Malformed lignes row: $row'),
  };

  final String id;
  final String stationId;
  final String stationNom;
  final String villeDepart;
  final String villeArrivee;

  /// Official fare in TND.
  final double tarif;

  @override
  bool operator ==(Object other) =>
      other is LigneInfo &&
      other.id == id &&
      other.stationId == stationId &&
      other.stationNom == stationNom &&
      other.villeDepart == villeDepart &&
      other.villeArrivee == villeArrivee &&
      other.tarif == tarif;

  @override
  int get hashCode =>
      Object.hash(id, stationId, stationNom, villeDepart, villeArrivee, tarif);
}

/// One louage of a line's queue (`file_attente`, rank 1 = head).
@immutable
class LouageEnFile {
  const LouageEnFile({
    required this.passageId,
    required this.ligneId,
    required this.immatriculation,
    required this.etat,
    required this.placesOccupees,
    required this.capacite,
    required this.rang,
    this.heureDebutRemplissage,
  });

  static const columns =
      'passage_id, ligne_id, immatriculation, etat, places_occupees, '
      'capacite, rang, heure_debut_remplissage';

  factory LouageEnFile.fromRow(Map<String, dynamic> row) => switch (row) {
    {
      'passage_id': final String passageId,
      'ligne_id': final String ligneId,
      'immatriculation': final String immatriculation,
      'etat': final String etat,
      'places_occupees': final int placesOccupees,
      'capacite': final int capacite,
      'rang': final int rang,
    } =>
      LouageEnFile(
        passageId: passageId,
        ligneId: ligneId,
        immatriculation: immatriculation,
        etat: etat,
        placesOccupees: placesOccupees,
        capacite: capacite,
        rang: rang,
        heureDebutRemplissage: _date(row['heure_debut_remplissage']),
      ),
    _ => throw FormatException('Malformed file_attente row: $row'),
  };

  final String passageId;
  final String ligneId;
  final String immatriculation;

  /// `etat_passage` value (EN_ATTENTE, EN_REMPLISSAGE, COMPLET).
  final String etat;
  final int placesOccupees;
  final int capacite;
  final int rang;
  final DateTime? heureDebutRemplissage;

  int get placesLibres => (capacite - placesOccupees).clamp(0, capacite);
  bool get complet => etat == 'COMPLET' || placesLibres == 0;

  LouageEnFile copyWith({
    String? etat,
    int? placesOccupees,
    int? capacite,
    int? rang,
    DateTime? heureDebutRemplissage,
  }) => LouageEnFile(
    passageId: passageId,
    ligneId: ligneId,
    immatriculation: immatriculation,
    etat: etat ?? this.etat,
    placesOccupees: placesOccupees ?? this.placesOccupees,
    capacite: capacite ?? this.capacite,
    rang: rang ?? this.rang,
    heureDebutRemplissage: heureDebutRemplissage ?? this.heureDebutRemplissage,
  );

  @override
  bool operator ==(Object other) =>
      other is LouageEnFile &&
      other.passageId == passageId &&
      other.ligneId == ligneId &&
      other.immatriculation == immatriculation &&
      other.etat == etat &&
      other.placesOccupees == placesOccupees &&
      other.capacite == capacite &&
      other.rang == rang &&
      other.heureDebutRemplissage == heureDebutRemplissage;

  @override
  int get hashCode => Object.hash(
    passageId,
    ligneId,
    immatriculation,
    etat,
    placesOccupees,
    capacite,
    rang,
    heureDebutRemplissage,
  );
}

/// How one louage filled: from becoming head ([debut]) until full or gone
/// ([fin], null while still filling), with [places] seats taken. Input of
/// the ETA (see `estimerDepart`).
@immutable
class Remplissage {
  const Remplissage({
    required this.passageId,
    required this.ligneId,
    required this.debut,
    required this.places,
    this.fin,
  });

  static const columns =
      'id, ligne_id, places_occupees, heure_debut_remplissage, '
      'heure_complet, heure_depart, heure_retrait';

  /// From a `passages` row; null when it never reached the head.
  static Remplissage? fromRow(Map<String, dynamic> row) {
    final debut = _date(row['heure_debut_remplissage']);
    return switch (row) {
      {
        'id': final String id,
        'ligne_id': final String ligneId,
        'places_occupees': final int places,
      }
          when debut != null =>
        Remplissage(
          passageId: id,
          ligneId: ligneId,
          debut: debut,
          places: places,
          fin:
              _date(row['heure_complet']) ??
              _date(row['heure_depart']) ??
              _date(row['heure_retrait']),
        ),
      _ => null,
    };
  }

  final String passageId;
  final String ligneId;
  final DateTime debut;
  final DateTime? fin;
  final int places;

  @override
  bool operator ==(Object other) =>
      other is Remplissage &&
      other.passageId == passageId &&
      other.ligneId == ligneId &&
      other.debut == debut &&
      other.fin == fin &&
      other.places == places;

  @override
  int get hashCode => Object.hash(passageId, ligneId, debut, fin, places);
}

DateTime? _date(Object? value) =>
    value is String ? DateTime.tryParse(value) : null;

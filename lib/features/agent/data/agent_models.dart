import 'package:flutter/foundation.dart';

import '../../chauffeur/data/passage.dart';

/// The signed-in agent and the one line they supervise
/// (`profils.ligne_id`).
@immutable
class AgentLigne {
  const AgentLigne({
    required this.ligneId,
    required this.stationNom,
    required this.stationVille,
    required this.villeArrivee,
    this.prenom,
    this.nom,
  });

  static const columns =
      'prenom, nom, ligne_id, lignes(ville_arrivee, stations(nom, ville))';

  /// From a `profils` row with embedded
  /// `lignes(ville_arrivee, stations(nom, ville))`, or null when the line
  /// is missing or not readable (inactive line: RLS hides it).
  static AgentLigne? fromRow(Map<String, dynamic> row) => switch (row) {
    {
      'ligne_id': final String ligneId,
      'lignes': {
        'ville_arrivee': final String villeArrivee,
        'stations': {
          'nom': final String stationNom,
          'ville': final String ville,
        },
      },
    } =>
      AgentLigne(
        ligneId: ligneId,
        stationNom: stationNom,
        stationVille: ville,
        villeArrivee: villeArrivee,
        prenom: _clean(row['prenom']),
        nom: _clean(row['nom']),
      ),
    _ => null,
  };

  final String ligneId;
  final String stationNom;

  /// Departure city (the station's city).
  final String stationVille;
  final String villeArrivee;
  final String? prenom;
  final String? nom;

  /// "AG" — initials of the profile avatar, "?" when no name is filled in.
  String get initiales {
    final i = [
      for (final part in [prenom, nom])
        if (part != null && part.isNotEmpty) part.substring(0, 1),
    ].join();
    return i.isEmpty ? '?' : i.toUpperCase();
  }

  @override
  bool operator ==(Object other) =>
      other is AgentLigne &&
      other.ligneId == ligneId &&
      other.stationNom == stationNom &&
      other.stationVille == stationVille &&
      other.villeArrivee == villeArrivee &&
      other.prenom == prenom &&
      other.nom == nom;

  @override
  int get hashCode =>
      Object.hash(ligneId, stationNom, stationVille, villeArrivee, prenom, nom);
}

/// One louage of the agent's queue (`file_attente`, rank 1 = head), with
/// its chauffeur's name (agents may read profiles).
@immutable
class AgentFileEntree {
  const AgentFileEntree({
    required this.passageId,
    required this.louageId,
    required this.immatriculation,
    required this.etat,
    required this.placesOccupees,
    required this.capacite,
    required this.rang,
    required this.heureEntree,
    this.chauffeurPrenom,
    this.chauffeurNom,
  });

  static const columns =
      'passage_id, louage_id, immatriculation, etat, places_occupees, '
      'capacite, rang, heure_entree';

  factory AgentFileEntree.fromRow(Map<String, dynamic> row) => switch (row) {
    {
      'passage_id': final String passageId,
      'louage_id': final String louageId,
      'immatriculation': final String immatriculation,
      'etat': final String etat,
      'places_occupees': final int placesOccupees,
      'capacite': final int capacite,
      'rang': final int rang,
      'heure_entree': final String heureEntree,
    } =>
      AgentFileEntree(
        passageId: passageId,
        louageId: louageId,
        immatriculation: immatriculation,
        etat: EtatPassage.fromValue(etat),
        placesOccupees: placesOccupees,
        capacite: capacite,
        rang: rang,
        heureEntree: DateTime.parse(heureEntree),
      ),
    _ => throw FormatException('Malformed file_attente row: $row'),
  };

  final String passageId;
  final String louageId;
  final String immatriculation;
  final EtatPassage etat;
  final int placesOccupees;
  final int capacite;
  final int rang;
  final DateTime heureEntree;

  /// Null when the louage has no chauffeur account (or no name).
  final String? chauffeurPrenom;
  final String? chauffeurNom;

  bool get tete => etat != EtatPassage.enAttente;

  /// The chauffeur has an account, so the app shows them the removal (C8).
  bool get aChauffeur => chauffeurPrenom != null || chauffeurNom != null;

  AgentFileEntree withChauffeur(String? prenom, String? nom) => AgentFileEntree(
    passageId: passageId,
    louageId: louageId,
    immatriculation: immatriculation,
    etat: etat,
    placesOccupees: placesOccupees,
    capacite: capacite,
    rang: rang,
    heureEntree: heureEntree,
    chauffeurPrenom: _clean(prenom),
    chauffeurNom: _clean(nom),
  );

  @override
  bool operator ==(Object other) =>
      other is AgentFileEntree &&
      other.passageId == passageId &&
      other.louageId == louageId &&
      other.immatriculation == immatriculation &&
      other.etat == etat &&
      other.placesOccupees == placesOccupees &&
      other.capacite == capacite &&
      other.rang == rang &&
      other.heureEntree == heureEntree &&
      other.chauffeurPrenom == chauffeurPrenom &&
      other.chauffeurNom == chauffeurNom;

  @override
  int get hashCode => Object.hash(
    passageId,
    louageId,
    immatriculation,
    etat,
    placesOccupees,
    capacite,
    rang,
    heureEntree,
    chauffeurPrenom,
    chauffeurNom,
  );
}

String? _clean(Object? s) => switch (s) {
  final String v when v.trim().isNotEmpty => v.trim(),
  _ => null,
};

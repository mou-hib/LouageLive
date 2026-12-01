import '../../../l10n/app_localizations.dart';
import '../data/file_error.dart';

/// User-facing text of a [FileError]. [expiration] (see
/// [FileAttenteException.expiration]) is shown for
/// [FileError.reservationEnAttente] when known. [agent] words the refusals
/// for the station agent (D1–D3) instead of the chauffeur.
String fileErrorMessage(
  AppLocalizations l10n,
  FileError error, {
  DateTime? expiration,
  bool agent = false,
}) => switch (error) {
  FileError.accesRefuse when agent => l10n.agentErrAccesRefuse,
  FileError.passageDejaTermine when agent => l10n.agentErrPassageDejaTermine,
  FileError.louagePasEnTete when agent => l10n.agentErrLouagePasEnTete,
  FileError.accesRefuse => l10n.fileErrAccesRefuse,
  FileError.aucunLouage => l10n.fileErrAucunLouage,
  FileError.qrStationInvalide => l10n.fileErrQrInvalide,
  FileError.dejaEnFile => l10n.fileErrDejaEnFile,
  FileError.reservationDejaEnCours => l10n.fileErrReservationDejaEnCours,
  FileError.louagePasEnTete => l10n.fileErrLouagePasEnTete,
  FileError.louagePasComplet => l10n.fileErrLouagePasComplet,
  FileError.reservationEnAttente =>
    expiration == null
        ? l10n.fileErrReservationEnAttente
        : l10n.fileErrReservationEnAttenteJusqua(expiration.toLocal()),
  FileError.placesSousReservations => l10n.fileErrPlacesSousReservations,
  FileError.louageComplet => l10n.fileErrLouageComplet,
  FileError.quitterImpossibleEnTete => l10n.fileErrQuitterImpossibleEnTete,
  FileError.passageDejaTermine => l10n.fileErrPassageDejaTermine,
  FileError.reservationImpossible => l10n.fileErrReservationImpossible,
  FileError.reservationIntrouvable => l10n.fileErrReservationIntrouvable,
  FileError.annulationImpossible => l10n.fileErrAnnulationImpossible,
  FileError.qrReservationInvalide => l10n.fileErrQrReservationInvalide,
  FileError.reservationAutreLouage => l10n.fileErrReservationAutreLouage,
  FileError.reservationDejaScannee => l10n.fileErrReservationDejaScannee,
  FileError.reservationExpiree => l10n.fileErrReservationExpiree,
  FileError.reservationAnnulee => l10n.fileErrReservationAnnulee,
  FileError.reseau => l10n.loginNetworkError,
  FileError.inconnue => l10n.genericError,
};

/// [FileError] of any error thrown by the chauffeur repository.
FileError fileErrorOf(Object error) =>
    error is FileAttenteException ? error.error : FileError.inconnue;

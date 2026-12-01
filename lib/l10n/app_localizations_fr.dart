// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Louage Live';

  @override
  String get login => 'Connexion';

  @override
  String get logout => 'Se déconnecter';

  @override
  String get email => 'E-mail';

  @override
  String get password => 'Mot de passe';

  @override
  String get signIn => 'Se connecter';

  @override
  String get voyageurHomeTitle => 'Espace voyageur';

  @override
  String get chauffeurHomeTitle => 'Espace chauffeur';

  @override
  String get agentHomeTitle => 'Espace agent de station';

  @override
  String get adminHomeTitle => 'Administration';

  @override
  String get changeLanguage => 'Changer de langue';

  @override
  String get genericError => 'Une erreur est survenue. Veuillez réessayer.';

  @override
  String get loginFailed => 'E-mail ou mot de passe incorrect.';

  @override
  String get fieldRequired => 'Ce champ est obligatoire.';

  @override
  String get emailInvalid => 'Adresse e-mail invalide.';

  @override
  String get loginEmailNotConfirmed => 'Adresse e-mail non confirmée.';

  @override
  String get loginTooManyAttempts =>
      'Trop de tentatives, réessayez dans un moment.';

  @override
  String get loginNetworkError => 'Pas de connexion internet.';

  @override
  String get createAccount => 'Créer un compte';

  @override
  String get noAccountCreateOne => 'Pas encore de compte ? Créer un compte';

  @override
  String get staffAccountNote =>
      'Chauffeurs et agents : votre compte est créé par l\'administrateur.';

  @override
  String get alreadyHaveAccount => 'Déjà un compte ? Se connecter';

  @override
  String get firstName => 'Prénom';

  @override
  String get lastName => 'Nom';

  @override
  String get phone => 'Téléphone';

  @override
  String get phoneHint => 'Ex. 98 123 456';

  @override
  String get confirmPassword => 'Confirmer le mot de passe';

  @override
  String get showPassword => 'Afficher le mot de passe';

  @override
  String get hidePassword => 'Masquer le mot de passe';

  @override
  String get phoneInvalid => 'Numéro invalide : 8 chiffres, +216 facultatif.';

  @override
  String passwordTooShort(int min) {
    return 'Au moins $min caractères.';
  }

  @override
  String get passwordsDontMatch => 'Les mots de passe ne correspondent pas.';

  @override
  String get signUpEmailExists => 'Un compte existe déjà avec cet e-mail.';

  @override
  String signUpWeakPassword(int min) {
    return 'Mot de passe trop faible ($min caractères minimum).';
  }

  @override
  String get signUpTooManyAttempts =>
      'Trop de tentatives, réessayez plus tard.';

  @override
  String get checkEmailTitle => 'Vérifiez votre e-mail';

  @override
  String get checkEmailSentTo =>
      'Nous avons envoyé un lien de confirmation à :';

  @override
  String get checkEmailNextStep =>
      'Ouvrez ce lien pour activer votre compte, puis connectez-vous.';

  @override
  String get backToLogin => 'Retour à la connexion';

  @override
  String get chauffeurNoLouage =>
      'Aucun louage associé, contactez l\'agent de station.';

  @override
  String louageCapacite(int capacite) {
    String _temp0 = intl.Intl.pluralLogic(
      capacite,
      locale: localeName,
      other: '$capacite places',
      one: '1 place',
    );
    return 'Capacité : $_temp0';
  }

  @override
  String chauffeurInQueue(String station, String ville) {
    return 'Vous êtes dans la file : $station → $ville';
  }

  @override
  String get scanStationQr => 'Scanner le QR de la station';

  @override
  String get scannerHint => 'Placez le QR code de la station dans le cadre.';

  @override
  String get torchOn => 'Allumer la lampe';

  @override
  String get torchOff => 'Éteindre la lampe';

  @override
  String get cameraPermissionDenied =>
      'Autorisez l\'accès à la caméra pour scanner le QR de la station.';

  @override
  String get openSettings => 'Ouvrir les réglages';

  @override
  String get cameraUnavailable =>
      'Impossible d\'utiliser la caméra sur cet appareil.';

  @override
  String get chooseLine => 'Choisissez votre ligne';

  @override
  String get noActiveLine => 'Aucune ligne active dans cette station.';

  @override
  String tarifDt(String tarif) {
    return '$tarif DT';
  }

  @override
  String joinQueueConfirm(String station, String ville) {
    return 'Rejoindre la file $station → $ville ?';
  }

  @override
  String get cancel => 'Annuler';

  @override
  String get joinQueue => 'Rejoindre';

  @override
  String get joinedQueue => 'Vous avez rejoint la file.';

  @override
  String get fileErrAccesRefuse =>
      'Seuls les chauffeurs peuvent rejoindre une file.';

  @override
  String get fileErrAucunLouage =>
      'Aucun louage actif n\'est associé à votre compte.';

  @override
  String get fileErrQrInvalide =>
      'QR code non reconnu. Scannez le QR de la station.';

  @override
  String get fileErrDejaEnFile => 'Votre louage est déjà dans une file.';

  @override
  String get fileErrReservationDejaEnCours =>
      'Vous avez déjà une réservation en cours.';

  @override
  String get fileErrLouagePasEnTete =>
      'Seul le louage en tête de file peut être réservé.';

  @override
  String get fileErrLouagePasComplet =>
      'Le louage doit être complet pour partir.';

  @override
  String get fileErrReservationEnAttente =>
      'Des réservations ne sont pas encore scannées.';

  @override
  String fileErrReservationEnAttenteJusqua(DateTime heure) {
    final intl.DateFormat heureDateFormat = intl.DateFormat.Hm(localeName);
    final String heureString = heureDateFormat.format(heure);

    return 'Une réservation n\'est pas encore scannée. Elle expire à ⁦$heureString⁩.';
  }

  @override
  String get fileErrPlacesSousReservations =>
      'Impossible : moins de places que de réservations.';

  @override
  String get comingSoon =>
      'Les fonctionnalités arrivent dans les prochains sprints.';

  @override
  String get retry => 'Réessayer';

  @override
  String get profileErrorGeneric =>
      'Impossible de charger votre profil. Réessayez ou contactez l\'administrateur.';

  @override
  String get profileErrorNetwork =>
      'Impossible de charger votre profil. Vérifiez votre connexion internet.';

  @override
  String get configMissing =>
      'Configuration Supabase manquante. Lancez l\'application avec --dart-define-from-file=config/env.json (voir README).';

  @override
  String seatsOccupiedA11y(int occupied, int capacity) {
    String _temp0 = intl.Intl.pluralLogic(
      occupied,
      locale: localeName,
      other: '$occupied places occupées',
      one: '$occupied place occupée',
    );
    return '$_temp0 sur $capacity';
  }

  @override
  String get statusEnAttente => 'En attente';

  @override
  String get statusEnRemplissage => 'En remplissage';

  @override
  String get statusPresqueComplet => 'Presque complet';

  @override
  String get statusComplet => 'Complet';

  @override
  String get statusParti => 'Parti';

  @override
  String get statusRetire => 'Retiré';

  @override
  String get reservationEnAttente => 'En attente';

  @override
  String get reservationConfirmee => 'Confirmée';

  @override
  String get reservationAnnulee => 'Annulée';

  @override
  String get reservationExpiree => 'Expirée';

  @override
  String get queueHead => 'En tête de file';

  @override
  String queueRankA11y(int rank) {
    return 'Rang $rank';
  }

  @override
  String get etaLabel => 'Départ estimé';

  @override
  String get fareLabel => 'Tarif';

  @override
  String get liveNow => 'En direct';

  @override
  String liveUpdatedSecondsAgo(int seconds) {
    return 'Mis à jour il y a $seconds s';
  }

  @override
  String liveUpdatedMinutesAgo(int minutes) {
    return 'Mis à jour il y a $minutes min';
  }

  @override
  String get liveOffline => 'Hors connexion';

  @override
  String get loading => 'Chargement…';

  @override
  String get seatStepperRemove => 'Retirer une place';

  @override
  String get seatStepperAdd => 'Ajouter une place';

  @override
  String seatStepperValueA11y(int value) {
    return 'Places : $value';
  }

  @override
  String get galleryTitle => 'Galerie des composants';

  @override
  String get gallerySubtitle => 'Louage blanc';

  @override
  String get galleryOpen => 'Ouvrir la galerie';

  @override
  String get galleryDarkMode => 'Mode sombre';

  @override
  String get galleryArabic => 'Arabe (RTL)';

  @override
  String get galleryReduceMotion => 'Sans animations';

  @override
  String get galleryConnected => 'Connecté';

  @override
  String get galleryLoading => 'Chargement';

  @override
  String get galleryButtons => 'Boutons';

  @override
  String get gallerySeats => 'Places';

  @override
  String get galleryChips => 'États';

  @override
  String get galleryCards => 'Cartes louage';

  @override
  String get galleryBanners => 'Bandeaux';

  @override
  String get galleryFields => 'Champs';

  @override
  String get galleryStepper => 'Compteur chauffeur';

  @override
  String get galleryStatusView => 'Écran d\'état';

  @override
  String get gallerySkeleton => 'Chargement (squelette)';

  @override
  String get galleryTypography => 'Typographie';

  @override
  String get galleryAppBar => 'Barre d\'application';

  @override
  String get galleryLive => 'Temps réel';

  @override
  String get galleryPrimary => 'Principal';

  @override
  String get gallerySecondary => 'Secondaire';

  @override
  String get galleryOutline => 'Contour';

  @override
  String get galleryText => 'Texte';

  @override
  String get galleryDestructive => 'Supprimer';

  @override
  String get galleryDriver => 'Démarrer le départ';

  @override
  String get galleryRoute => 'Bab Saadoun → Sousse';

  @override
  String get galleryEta => '≈ 10 min';

  @override
  String get galleryBannerOffline =>
      'Pas de connexion. Les places affichées peuvent être anciennes.';

  @override
  String get galleryBannerError => 'Impossible de mettre à jour la file.';

  @override
  String get galleryBannerWarn => 'Plus que 2 places dans ce louage.';

  @override
  String get galleryBannerOk => 'Réservation confirmée.';

  @override
  String get galleryStatusTitle => 'Aucun louage en file';

  @override
  String get galleryStatusMessage =>
      'Les louages apparaîtront ici dès qu\'un chauffeur rejoint la file.';

  @override
  String get splashTagline => 'Le louage en direct';

  @override
  String get otherLanguageName => 'العربية';

  @override
  String get loginSubtitle => 'Suivez votre louage en direct.';

  @override
  String get forgotPassword => 'Mot de passe oublié ?';

  @override
  String get forgotPasswordInfo =>
      'Pour réinitialiser votre mot de passe, contactez l\'agent de station ou l\'administrateur.';

  @override
  String get signingIn => 'Connexion…';

  @override
  String get noAccountYet => 'Pas encore de compte ?';

  @override
  String get createTravelerAccount => 'Créer un compte voyageur';

  @override
  String get loginOfflineBanner =>
      'Pas de connexion internet. Vous pourrez vous connecter dès le retour du réseau.';

  @override
  String get loginFieldCheckCredentials =>
      'Vérifiez l\'e-mail et le mot de passe.';

  @override
  String get loginFieldEmailNotConfirmed =>
      'Ouvrez le lien reçu par e-mail pour confirmer cette adresse.';

  @override
  String get createMyAccount => 'Créer mon compte';

  @override
  String get alreadyHaveAccountQuestion => 'Déjà un compte ?';

  @override
  String get back => 'Retour';

  @override
  String get profileErrorTitle => 'Profil introuvable';

  @override
  String get changePasswordTitle => 'Nouveau mot de passe';

  @override
  String signedInAs(String email) {
    return 'Connecté en tant que $email';
  }

  @override
  String get changePasswordTempBanner =>
      'Votre compte a été créé avec un mot de passe temporaire. Choisissez-en un nouveau pour continuer.';

  @override
  String get newPasswordLabel => 'Nouveau mot de passe';

  @override
  String get confirmShort => 'Confirmer';

  @override
  String ruleMinLength(int min) {
    return 'Au moins $min caractères';
  }

  @override
  String get ruleDigit => 'Au moins un chiffre';

  @override
  String get ruleMatch => 'Les deux mots de passe sont identiques';

  @override
  String ruleMetA11y(String rule) {
    return '$rule : respecté';
  }

  @override
  String ruleNotMetA11y(String rule) {
    return '$rule : non respecté';
  }

  @override
  String get saveAndContinue => 'Enregistrer et continuer';

  @override
  String get saving => 'Enregistrement…';

  @override
  String get changePwdErrWeak =>
      'Mot de passe trop faible ou trop courant. Choisissez-en un autre.';

  @override
  String get changePwdErrSame =>
      'Le nouveau mot de passe doit être différent du mot de passe temporaire.';

  @override
  String get changePwdErrSession =>
      'Votre session a expiré. Reconnectez-vous puis recommencez.';

  @override
  String ligneLabel(String depart, String arrivee) {
    return '$depart → $arrivee';
  }

  @override
  String get statusHorsFile => 'Hors file';

  @override
  String chauffeurGreeting(String prenom) {
    return 'Bonjour $prenom';
  }

  @override
  String get chauffeurGreetingNoName => 'Bonjour';

  @override
  String get myLouage => 'Mon louage';

  @override
  String louagePlaces(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count places',
      one: '1 place',
    );
    return '$_temp0';
  }

  @override
  String get arrivedAtStation => 'Arrivé à la station ?';

  @override
  String get arrivedAtStationHint =>
      'Scannez le QR code affiché au guichet pour rejoindre la file.';

  @override
  String get joinTheQueue => 'Rejoindre la file';

  @override
  String get myDepartures => 'Mes départs';

  @override
  String get chauffeurOfflineBanner =>
      'Pas de connexion. Les chiffres affichés peuvent être anciens.';

  @override
  String get close => 'Fermer';

  @override
  String get enterCode => 'Saisir le code';

  @override
  String get enterCodeTitle => 'Code de la station';

  @override
  String get enterCodeHint => 'Code imprimé sous le QR';

  @override
  String get validate => 'Valider';

  @override
  String stationRecognized(String nom) {
    return 'Station $nom reconnue';
  }

  @override
  String louagesAhead(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count louages devant vous',
      one: '1 louage devant vous',
      zero: 'Aucun louage devant vous',
    );
    return '$_temp0';
  }

  @override
  String get enterQueue => 'Entrer dans la file';

  @override
  String get scanAnother => 'Scanner un autre QR';

  @override
  String get queueYourPlace => 'Votre place dans la file';

  @override
  String queueRankOrdinal(int rank) {
    String _temp0 = intl.Intl.pluralLogic(
      rank,
      locale: localeName,
      other: '${rank}e',
      one: '1er',
    );
    return '$_temp0';
  }

  @override
  String yourLouage(String plaque) {
    return 'Votre louage : $plaque';
  }

  @override
  String get queueTitle => 'La file';

  @override
  String get queueYou => 'Vous';

  @override
  String get queueStayNear =>
      'Restez près de votre louage. Le téléphone sonne quand vous passez en tête.';

  @override
  String get leaveQueue => 'Quitter la file';

  @override
  String get leaveQueueConfirmTitle => 'Quitter la file ?';

  @override
  String leaveQueueConfirmBody(String plaque) {
    return '$plaque perdra sa place dans la file.';
  }

  @override
  String get headAlertTitle => 'C\'est votre tour !';

  @override
  String headAlertBody(String ligne) {
    return 'Votre louage est en tête de la file $ligne.';
  }

  @override
  String get headAlertChannel => 'Tête de file';

  @override
  String headOfQueueSubtitle(String plaque) {
    return '$plaque · en tête de file';
  }

  @override
  String seatsFree(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count places libres',
      one: '1 place libre',
      zero: 'Aucune place libre',
    );
    return '$_temp0';
  }

  @override
  String reservationsToScan(int count, DateTime heure) {
    final intl.DateFormat heureDateFormat = intl.DateFormat.Hm(localeName);
    final String heureString = heureDateFormat.format(heure);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count réservations à scanner',
      one: '1 réservation à scanner',
    );
    return '$_temp0 · expire à ⁦$heureString⁩';
  }

  @override
  String get scanReservation => 'Scanner une réservation';

  @override
  String get retireTitle => 'Louage retiré de la file';

  @override
  String retireMessage(
    String station,
    String plaque,
    String ligne,
    DateTime heure,
  ) {
    final intl.DateFormat heureDateFormat = intl.DateFormat.Hm(localeName);
    final String heureString = heureDateFormat.format(heure);

    return 'L\'agent de la station $station a retiré $plaque de la file $ligne à ⁦$heureString⁩.';
  }

  @override
  String retireMessageNoTime(String station, String plaque, String ligne) {
    return 'L\'agent de la station $station a retiré $plaque de la file $ligne.';
  }

  @override
  String get retireTalkToAgent => 'Parlez à l\'agent au guichet.';

  @override
  String get joinAQueue => 'Rejoindre une file';

  @override
  String get backToHome => 'Retour à l\'accueil';

  @override
  String get comingSoonTitle => 'Bientôt disponible';

  @override
  String get fileErrLouageComplet => 'Le louage est déjà complet.';

  @override
  String get statusQuitte => 'Sorti de la file';

  @override
  String get leftQueue => 'Vous avez quitté la file.';

  @override
  String get fileErrQuitterImpossibleEnTete =>
      'Votre louage est en tête de file : il ne peut plus la quitter. Parlez à l\'agent.';

  @override
  String get fileErrPassageDejaTermine =>
      'Votre louage n\'est plus dans cette file.';

  @override
  String get navAccueil => 'Accueil';

  @override
  String get navReservations => 'Réservations';

  @override
  String get navProfil => 'Profil';

  @override
  String get notifications => 'Notifications';

  @override
  String voyageurGreeting(String prenom) {
    return 'Bonjour $prenom';
  }

  @override
  String get voyageurGreetingNoName => 'Bonjour';

  @override
  String get searchFrom => 'De';

  @override
  String get searchTo => 'Vers';

  @override
  String get searchToAll => 'Toutes les destinations';

  @override
  String get searchSwap => 'Inverser départ et arrivée';

  @override
  String get chooseStation => 'Choisissez une station';

  @override
  String get chooseDestination => 'Choisissez une destination';

  @override
  String get seeDepartures => 'Voir les départs';

  @override
  String get myLines => 'Mes lignes';

  @override
  String get myLinesEmpty =>
      'Les lignes que vous consultez apparaîtront ici, en direct.';

  @override
  String seatsLeftChip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count places restantes',
      one: '1 place restante',
    );
    return '$_temp0';
  }

  @override
  String get noLouageInQueue => 'Aucun louage en file';

  @override
  String departuresTitle(String station) {
    return 'Départs · $station';
  }

  @override
  String departuresSummary(int count, String ville) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lignes depuis $ville.',
      one: '1 ligne depuis $ville.',
    );
    return '$_temp0 Seul le louage en tête se remplit.';
  }

  @override
  String get departuresEmptyTitle => 'Aucune ligne';

  @override
  String get departuresEmptyMessage =>
      'Aucune ligne active ne part de cette station vers cette destination pour le moment.';

  @override
  String estimatedDepartureAt(DateTime heure) {
    final intl.DateFormat heureDateFormat = intl.DateFormat.Hm(localeName);
    final String heureString = heureDateFormat.format(heure);

    return 'Départ estimé ⁦$heureString⁩';
  }

  @override
  String get estimatedDepartureUnknown => 'Départ estimé ⁦—⁩';

  @override
  String moreInQueue(int count) {
    return '⁦+$count⁩ en file';
  }

  @override
  String etaTime(DateTime heure) {
    final intl.DateFormat heureDateFormat = intl.DateFormat.Hm(localeName);
    final String heureString = heureDateFormat.format(heure);

    return '$heureString';
  }

  @override
  String etaIn(int minutes) {
    return 'dans ~⁦$minutes⁩ min';
  }

  @override
  String get etaImminent => 'Départ imminent';

  @override
  String get etaNoData => 'Pas encore assez de données';

  @override
  String get freeSeatsLabel => 'Places libres';

  @override
  String get nextInQueue => 'Ensuite dans la file';

  @override
  String get nextInQueueEmpty => 'Aucun autre louage en attente.';

  @override
  String get queueEmptyMessage =>
      'Les louages apparaîtront ici dès qu\'un chauffeur rejoint la file.';

  @override
  String reserveSeat(String tarif) {
    return 'Réserver une place · $tarif';
  }

  @override
  String get reserveDisabledComplet =>
      'Ce louage est complet. Le suivant prend la tête dès son départ.';

  @override
  String get reserveDisabledNoHead =>
      'Aucun louage ne se remplit sur cette ligne pour le moment.';

  @override
  String get reserveDisabledOffline =>
      'Pas de connexion : vous pourrez réserver dès le retour du réseau.';

  @override
  String get reserveTitle => 'Réserver une place';

  @override
  String get lineNotFound => 'Cette ligne n\'est plus active.';

  @override
  String get voyageurOfflineBanner =>
      'Pas de connexion. Les places affichées peuvent être anciennes.';

  @override
  String get languageLabel => 'Langue';

  @override
  String villeNom(String ville) {
    String _temp0 = intl.Intl.selectLogic(ville, {
      'Tunis': 'Tunis',
      'Sousse': 'Sousse',
      'Sfax': 'Sfax',
      'Nabeul': 'Nabeul',
      'Bizerte': 'Bizerte',
      'Monastir': 'Monastir',
      'Mahdia': 'Mahdia',
      'Kairouan': 'Kairouan',
      'Gafsa': 'Gafsa',
      'other': '$ville',
    });
    return '$_temp0';
  }

  @override
  String get fileErrReservationImpossible =>
      'Réservation impossible sur ce louage.';

  @override
  String get fileErrReservationIntrouvable => 'Réservation introuvable.';

  @override
  String get fileErrAnnulationImpossible =>
      'Cette réservation ne peut plus être annulée.';

  @override
  String get rowLouage => 'Louage';

  @override
  String get rowPlacesOccupees => 'Places occupées';

  @override
  String get rowPlacesReservees => 'Places réservées';

  @override
  String get rowAPayer => 'À payer au chauffeur';

  @override
  String get ticketPlaces => 'Places';

  @override
  String get ticketAPayer => 'À payer';

  @override
  String reservationHoldInfo(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes',
      one: '1 minute',
    );
    return 'Votre place est gardée $_temp0. Passé ce délai sans être scannée, la réservation expire et la place est libérée.';
  }

  @override
  String get reservationHoldInfoNoN =>
      'Votre place est gardée quelques minutes. Passé ce délai sans être scannée, la réservation expire et la place est libérée.';

  @override
  String get reservationRules =>
      'Paiement en espèces au chauffeur à l\'embarquement. Une seule réservation à la fois.';

  @override
  String get confirmReservation => 'Confirmer la réservation';

  @override
  String get myTicket => 'Mon ticket';

  @override
  String expiresIn(String time) {
    return 'Expire dans ⁦$time⁩';
  }

  @override
  String get showToDriver => 'Montrez ce code au chauffeur';

  @override
  String get qrA11y => 'Code QR de votre réservation';

  @override
  String get cancelReservation => 'Annuler la réservation';

  @override
  String get cancelSheetTitle => 'Annuler la réservation ?';

  @override
  String get cancelSheetBody =>
      'Votre place est libérée tout de suite pour un autre voyageur. Aucune pénalité : vous pourrez réserver à nouveau s\'il reste des places.';

  @override
  String get keepMySeat => 'Garder ma place';

  @override
  String get reservationConfirmedBanner =>
      'Réservation confirmée par le chauffeur. Bon voyage !';

  @override
  String get ticketOfflineBanner =>
      'Pas de connexion : ticket enregistré sur le téléphone, il reste valable.';

  @override
  String get reservationExpiredTitle => 'Réservation expirée';

  @override
  String get reservationCancelledTitle => 'Réservation annulée';

  @override
  String reservationExpiredAt(DateTime heure) {
    final intl.DateFormat heureDateFormat = intl.DateFormat.Hm(localeName);
    final String heureString = heureDateFormat.format(heure);

    return 'Votre place n\'a pas été scannée avant ⁦$heureString⁩. Elle a été libérée.';
  }

  @override
  String reservationCancelledAt(DateTime heure) {
    final intl.DateFormat heureDateFormat = intl.DateFormat.Hm(localeName);
    final String heureString = heureDateFormat.format(heure);

    return 'Réservation annulée à ⁦$heureString⁩. La place a été libérée.';
  }

  @override
  String get sameLouageStillOpen => 'Ce louage a encore des places';

  @override
  String get bookAgain => 'Réserver à nouveau';

  @override
  String get sectionEnCours => 'En cours';

  @override
  String get sectionPassees => 'Passées';

  @override
  String get showTicket => 'Afficher le ticket';

  @override
  String get reservationsEmptyTitle => 'Aucune réservation';

  @override
  String get reservationsEmptyMessage =>
      'Réservez une place depuis la file d\'une ligne : elle apparaîtra ici avec son ticket.';

  @override
  String get searchTrip => 'Rechercher un trajet';

  @override
  String pastReservationMeta(DateTime date, DateTime heure, String tarif) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);
    final intl.DateFormat heureDateFormat = intl.DateFormat.Hm(localeName);
    final String heureString = heureDateFormat.format(heure);

    return '$dateString · ⁦$heureString⁩ · ⁦$tarif⁩';
  }

  @override
  String activeReservationMeta(String plaque, String eta, String tarif) {
    return '$plaque · ⁦$eta⁩ · ⁦$tarif⁩';
  }

  @override
  String get scanResaHint =>
      'Placez le QR du ticket du voyageur dans le cadre.';

  @override
  String get scanResaValidee => 'Réservation validée';

  @override
  String get scanResaVoyageur => 'Voyageur';

  @override
  String get scanResaPlaces => 'Places';

  @override
  String get scanResaAEncaisser => 'À encaisser';

  @override
  String scanResaDejaComptee(int occupees, int capacite) {
    return 'La place était déjà comptée : le louage reste à ⁦$occupees/$capacite⁩.';
  }

  @override
  String get backToLouage => 'Retour au louage';

  @override
  String get scanAnotherReservation => 'Scanner une autre réservation';

  @override
  String voyageurNom(String prenom, String initiale) {
    return '$prenom $initiale.';
  }

  @override
  String get voyageurSansNom => 'Voyageur';

  @override
  String get fileErrQrReservationInvalide =>
      'Ce QR code n\'est pas un ticket Louage Live.';

  @override
  String get fileErrReservationAutreLouage =>
      'Cette réservation est pour un autre louage.';

  @override
  String get fileErrReservationDejaScannee =>
      'Cette réservation a déjà été scannée.';

  @override
  String get fileErrReservationExpiree =>
      'Cette réservation a expiré : elle n\'est plus valable.';

  @override
  String get fileErrReservationAnnulee =>
      'Le voyageur a annulé cette réservation.';

  @override
  String get departResaScannees => 'Réservations scannées';

  @override
  String get departAucuneReservation => 'Aucune';

  @override
  String get departPassagers => 'Passagers';

  @override
  String departPassagersValeur(int passagers, String montant) {
    return '⁦$passagers⁩ · ⁦$montant⁩';
  }

  @override
  String get departSuivantEnTete =>
      'Après votre départ, le louage suivant passe automatiquement en tête.';

  @override
  String get confirmDepart => 'Confirmer le départ';

  @override
  String get confirmDepartTitle => 'Confirmer le départ ?';

  @override
  String confirmDepartBody(String plaque, String ligne, int passagers) {
    String _temp0 = intl.Intl.pluralLogic(
      passagers,
      locale: localeName,
      other: '$passagers passagers',
      one: '1 passager',
    );
    return '$plaque quitte la file $ligne avec $_temp0. Le départ ne pourra pas être annulé.';
  }

  @override
  String departBloqueTitre(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count réservations pas encore scannées',
      one: '1 réservation pas encore scannée',
    );
    return '$_temp0';
  }

  @override
  String departBloqueLigne(String voyageur, DateTime heure, String restant) {
    final intl.DateFormat heureDateFormat = intl.DateFormat.Hm(localeName);
    final String heureString = heureDateFormat.format(heure);

    return '$voyageur · expire à ⁦$heureString⁩ ($restant)';
  }

  @override
  String departBloqueLigneSansNom(DateTime heure, String restant) {
    final intl.DateFormat heureDateFormat = intl.DateFormat.Hm(localeName);
    final String heureString = heureDateFormat.format(heure);

    return 'Expire à ⁦$heureString⁩ ($restant)';
  }

  @override
  String dansMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'dans $minutes min',
      one: 'dans 1 min',
      zero: 'dans moins d\'1 min',
    );
    return '$_temp0';
  }

  @override
  String get departBloqueAgent =>
      'L\'agent de station peut autoriser le départ. La réservation sera alors annulée.';

  @override
  String get bonVoyageTitre => 'Bon voyage !';

  @override
  String bonVoyageMessage(String ligne, int passagers) {
    String _temp0 = intl.Intl.pluralLogic(
      passagers,
      locale: localeName,
      other: '$passagers passagers',
      one: '1 passager',
    );
    return '$ligne · $_temp0';
  }

  @override
  String get bonVoyageSuivant => 'Le louage suivant passe en tête de la file.';

  @override
  String get departsAujourdhui => 'Aujourd\'hui';

  @override
  String departsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count départs',
      one: '1 départ',
      zero: 'Aucun départ',
    );
    return '$_temp0';
  }

  @override
  String passagersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count passagers',
      one: '1 passager',
      zero: '0 passager',
    );
    return '$_temp0';
  }

  @override
  String departDetail(int occupees, int capacite, int reservations) {
    String _temp0 = intl.Intl.pluralLogic(
      reservations,
      locale: localeName,
      other: '$reservations réservations',
      one: '1 réservation',
      zero: 'aucune réservation',
    );
    return '⁦$occupees/$capacite⁩ · $_temp0';
  }

  @override
  String departHeure(DateTime heure) {
    final intl.DateFormat heureDateFormat = intl.DateFormat.Hm(localeName);
    final String heureString = heureDateFormat.format(heure);

    return '$heureString';
  }

  @override
  String get departsVide =>
      'Aucun départ aujourd\'hui. Vos départs confirmés apparaîtront ici.';

  @override
  String agentSousTitre(String station) {
    return 'Agent · $station';
  }

  @override
  String get agentProfil => 'Mon profil';

  @override
  String agentFigLouages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'louages en file',
      one: 'louage en file',
      zero: 'louage en file',
    );
    return '$_temp0';
  }

  @override
  String agentFigReservations(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'réservations actives',
      one: 'réservation active',
      zero: 'réservation active',
    );
    return '$_temp0';
  }

  @override
  String agentFigDeparts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'départs aujourd\'hui',
      one: 'départ aujourd\'hui',
      zero: 'départ aujourd\'hui',
    );
    return '$_temp0';
  }

  @override
  String get agentDepartBloqueTitre => 'Départ bloqué';

  @override
  String agentDepartBloqueTexte(int count, DateTime heure) {
    final intl.DateFormat heureDateFormat = intl.DateFormat.Hm(localeName);
    final String heureString = heureDateFormat.format(heure);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count réservations ne sont pas scannées. La dernière expire à ⁦$heureString⁩.',
      one: '1 réservation n\'est pas scannée. Elle expire à ⁦$heureString⁩.',
    );
    return '$_temp0';
  }

  @override
  String get agentAutoriserDepart => 'Autoriser le départ';

  @override
  String get agentFileVide => 'Aucun louage dans la file pour l\'instant.';

  @override
  String agentEtatRemplissage(int occupees, int capacite) {
    return 'En remplissage · ⁦$occupees/$capacite⁩';
  }

  @override
  String agentEtatComplet(int occupees, int capacite) {
    return 'Complet · ⁦$occupees/$capacite⁩';
  }

  @override
  String agentEtatAttente(DateTime heure) {
    final intl.DateFormat heureDateFormat = intl.DateFormat.Hm(localeName);
    final String heureString = heureDateFormat.format(heure);

    return 'En attente depuis ⁦$heureString⁩';
  }

  @override
  String agentActionsA11y(String plate) {
    return 'Actions pour $plate';
  }

  @override
  String get agentCorrigerPlaces => 'Corriger les places';

  @override
  String get agentRetirer => 'Retirer de la file';

  @override
  String get agentAjouterLouage => 'Ajouter un louage à la file';

  @override
  String get agentNouveauChauffeur => 'Nouveau chauffeur';

  @override
  String get agentAucuneLigneTitre => 'Aucune ligne attribuée';

  @override
  String get agentAucuneLigneTexte =>
      'Votre compte n\'est relié à aucune ligne active. Contactez l\'administrateur.';

  @override
  String agentAutoriserTitre(String plate) {
    return 'Autoriser le départ de $plate ?';
  }

  @override
  String get agentRowResaNonScannee => 'Réservation non scannée';

  @override
  String agentResaValeur(String voyageur, int places) {
    String _temp0 = intl.Intl.pluralLogic(
      places,
      locale: localeName,
      other: '$places places',
      one: '1 place',
    );
    return '$voyageur · $_temp0';
  }

  @override
  String get agentRowExpireA => 'Expire à';

  @override
  String agentHeure(DateTime heure) {
    final intl.DateFormat heureDateFormat = intl.DateFormat.Hm(localeName);
    final String heureString = heureDateFormat.format(heure);

    return '$heureString';
  }

  @override
  String get agentRowPartA => 'Le louage part à';

  @override
  String agentAutoriserTexte(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Les $count réservations sont annulées et les voyageurs reçoivent une notification.',
      one: 'La réservation est annulée et le voyageur reçoit une notification.',
    );
    return '$_temp0 Cette action ne peut pas être annulée.';
  }

  @override
  String agentAutoriserConfirmer(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Annuler les réservations et autoriser',
      one: 'Annuler la réservation et autoriser',
    );
    return '$_temp0';
  }

  @override
  String agentAttendreVoyageur(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Attendre les voyageurs',
      one: 'Attendre le voyageur',
    );
    return '$_temp0';
  }

  @override
  String agentDepartAutorise(String plate) {
    return '$plate est parti. Le louage suivant passe en tête.';
  }

  @override
  String agentRetirerTitre(String plate) {
    return 'Retirer $plate de la file ?';
  }

  @override
  String get agentRowPosition => 'Position';

  @override
  String get agentRowEnsuite => 'Ensuite';

  @override
  String agentEnsuiteTete(String plate) {
    return '$plate passe en tête';
  }

  @override
  String agentEnsuiteAvance(String plate) {
    return '$plate avance d\'une place';
  }

  @override
  String get agentEnsuiteAucun => 'Aucun louage derrière';

  @override
  String get agentRowChauffeurPrevenu => 'Chauffeur prévenu';

  @override
  String agentChauffeurPrevenuOui(String nom) {
    return 'Oui · $nom';
  }

  @override
  String get agentChauffeurPrevenuNon => 'Non (sans compte)';

  @override
  String get agentRetirerTexte =>
      'Le louage sort de la file tout de suite. Ses réservations non scannées sont annulées et les voyageurs reçoivent une notification.';

  @override
  String get agentGarder => 'Garder dans la file';

  @override
  String agentLouageRetire(String plate) {
    return '$plate a été retiré de la file.';
  }

  @override
  String get agentDansLApp => 'Dans l\'app';

  @override
  String get agentCompteSurPlace => 'Compté sur place';

  @override
  String agentCorrigerAide(int min) {
    String _temp0 = intl.Intl.pluralLogic(
      min,
      locale: localeName,
      other:
          'Comptez les voyageurs assis dans le louage. Minimum $min : $min réservations sont déjà comptées.',
      one: 'Comptez les voyageurs assis dans le louage. Minimum 1 : une réservation est déjà comptée.',
      zero: 'Comptez les voyageurs assis dans le louage.',
    );
    return '$_temp0';
  }

  @override
  String agentEnregistrer(int places, int capacite) {
    return 'Enregistrer ⁦$places/$capacite⁩';
  }

  @override
  String agentPlacesCorrigees(int places, int capacite) {
    return 'Places corrigées : ⁦$places/$capacite⁩.';
  }

  @override
  String get agentPlusEnTeteTitre => 'Ce louage n\'est plus en tête';

  @override
  String get agentPlusEnTeteTexte => 'Il est parti ou a été retiré de la file.';

  @override
  String get agentRetourFile => 'Retour à la file';

  @override
  String get agentErrAccesRefuse => 'Ce louage n\'est pas sur votre ligne.';

  @override
  String get agentErrPassageDejaTermine =>
      'Ce louage n\'est plus dans la file.';

  @override
  String get agentErrLouagePasEnTete =>
      'Ce louage n\'est pas en tête de la file.';
}

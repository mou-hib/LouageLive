import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('fr'),
  ];

  /// Nom de l'application
  ///
  /// In fr, this message translates to:
  /// **'Louage Live'**
  String get appTitle;

  /// Titre de l'écran de connexion
  ///
  /// In fr, this message translates to:
  /// **'Connexion'**
  String get login;

  /// No description provided for @logout.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter'**
  String get logout;

  /// No description provided for @email.
  ///
  /// In fr, this message translates to:
  /// **'E-mail'**
  String get email;

  /// No description provided for @password.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe'**
  String get password;

  /// Bouton de connexion
  ///
  /// In fr, this message translates to:
  /// **'Se connecter'**
  String get signIn;

  /// No description provided for @voyageurHomeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Espace voyageur'**
  String get voyageurHomeTitle;

  /// No description provided for @chauffeurHomeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Espace chauffeur'**
  String get chauffeurHomeTitle;

  /// No description provided for @agentHomeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Espace agent de station'**
  String get agentHomeTitle;

  /// No description provided for @adminHomeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Administration'**
  String get adminHomeTitle;

  /// No description provided for @changeLanguage.
  ///
  /// In fr, this message translates to:
  /// **'Changer de langue'**
  String get changeLanguage;

  /// No description provided for @genericError.
  ///
  /// In fr, this message translates to:
  /// **'Une erreur est survenue. Veuillez réessayer.'**
  String get genericError;

  /// No description provided for @loginFailed.
  ///
  /// In fr, this message translates to:
  /// **'E-mail ou mot de passe incorrect.'**
  String get loginFailed;

  /// No description provided for @fieldRequired.
  ///
  /// In fr, this message translates to:
  /// **'Ce champ est obligatoire.'**
  String get fieldRequired;

  /// Validation du champ e-mail (format)
  ///
  /// In fr, this message translates to:
  /// **'Adresse e-mail invalide.'**
  String get emailInvalid;

  /// Connexion refusée : e-mail pas encore confirmé
  ///
  /// In fr, this message translates to:
  /// **'Adresse e-mail non confirmée.'**
  String get loginEmailNotConfirmed;

  /// Connexion refusée : limite de tentatives (429)
  ///
  /// In fr, this message translates to:
  /// **'Trop de tentatives, réessayez dans un moment.'**
  String get loginTooManyAttempts;

  /// Connexion impossible : pas de réseau ou délai dépassé
  ///
  /// In fr, this message translates to:
  /// **'Pas de connexion internet.'**
  String get loginNetworkError;

  /// Titre de l'écran d'inscription (B1) et bouton d'envoi
  ///
  /// In fr, this message translates to:
  /// **'Créer un compte'**
  String get createAccount;

  /// Lien de l'écran de connexion vers l'inscription
  ///
  /// In fr, this message translates to:
  /// **'Pas encore de compte ? Créer un compte'**
  String get noAccountCreateOne;

  /// Note sous la connexion : seuls les voyageurs s'inscrivent eux-mêmes
  ///
  /// In fr, this message translates to:
  /// **'Chauffeurs et agents : votre compte est créé par l\'administrateur.'**
  String get staffAccountNote;

  /// Lien de l'inscription vers la connexion
  ///
  /// In fr, this message translates to:
  /// **'Déjà un compte ? Se connecter'**
  String get alreadyHaveAccount;

  /// No description provided for @firstName.
  ///
  /// In fr, this message translates to:
  /// **'Prénom'**
  String get firstName;

  /// No description provided for @lastName.
  ///
  /// In fr, this message translates to:
  /// **'Nom'**
  String get lastName;

  /// No description provided for @phone.
  ///
  /// In fr, this message translates to:
  /// **'Téléphone'**
  String get phone;

  /// Exemple sous le champ téléphone
  ///
  /// In fr, this message translates to:
  /// **'Ex. 98 123 456'**
  String get phoneHint;

  /// No description provided for @confirmPassword.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer le mot de passe'**
  String get confirmPassword;

  /// No description provided for @showPassword.
  ///
  /// In fr, this message translates to:
  /// **'Afficher le mot de passe'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In fr, this message translates to:
  /// **'Masquer le mot de passe'**
  String get hidePassword;

  /// No description provided for @phoneInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Numéro invalide : 8 chiffres, +216 facultatif.'**
  String get phoneInvalid;

  /// Validation : mot de passe trop court
  ///
  /// In fr, this message translates to:
  /// **'Au moins {min} caractères.'**
  String passwordTooShort(int min);

  /// No description provided for @passwordsDontMatch.
  ///
  /// In fr, this message translates to:
  /// **'Les mots de passe ne correspondent pas.'**
  String get passwordsDontMatch;

  /// Inscription refusée : e-mail déjà utilisé
  ///
  /// In fr, this message translates to:
  /// **'Un compte existe déjà avec cet e-mail.'**
  String get signUpEmailExists;

  /// Inscription refusée par Supabase : weak_password
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe trop faible ({min} caractères minimum).'**
  String signUpWeakPassword(int min);

  /// Inscription refusée : limite d'envoi d'e-mails (429)
  ///
  /// In fr, this message translates to:
  /// **'Trop de tentatives, réessayez plus tard.'**
  String get signUpTooManyAttempts;

  /// Après inscription quand la confirmation par e-mail est activée
  ///
  /// In fr, this message translates to:
  /// **'Vérifiez votre e-mail'**
  String get checkEmailTitle;

  /// No description provided for @checkEmailSentTo.
  ///
  /// In fr, this message translates to:
  /// **'Nous avons envoyé un lien de confirmation à :'**
  String get checkEmailSentTo;

  /// No description provided for @checkEmailNextStep.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrez ce lien pour activer votre compte, puis connectez-vous.'**
  String get checkEmailNextStep;

  /// No description provided for @backToLogin.
  ///
  /// In fr, this message translates to:
  /// **'Retour à la connexion'**
  String get backToLogin;

  /// C1 : le chauffeur n'a pas de louage actif
  ///
  /// In fr, this message translates to:
  /// **'Aucun louage associé, contactez l\'agent de station.'**
  String get chauffeurNoLouage;

  /// C1 : capacité du louage
  ///
  /// In fr, this message translates to:
  /// **'Capacité : {capacite, plural, =1{1 place} other{{capacite} places}}'**
  String louageCapacite(int capacite);

  /// C1 : le louage est déjà dans une file
  ///
  /// In fr, this message translates to:
  /// **'Vous êtes dans la file : {station} → {ville}'**
  String chauffeurInQueue(String station, String ville);

  /// C1 : bouton principal, et titre de C2
  ///
  /// In fr, this message translates to:
  /// **'Scanner le QR de la station'**
  String get scanStationQr;

  /// No description provided for @scannerHint.
  ///
  /// In fr, this message translates to:
  /// **'Placez le QR code de la station dans le cadre.'**
  String get scannerHint;

  /// No description provided for @torchOn.
  ///
  /// In fr, this message translates to:
  /// **'Allumer la lampe'**
  String get torchOn;

  /// No description provided for @torchOff.
  ///
  /// In fr, this message translates to:
  /// **'Éteindre la lampe'**
  String get torchOff;

  /// C2 : permission caméra refusée
  ///
  /// In fr, this message translates to:
  /// **'Autorisez l\'accès à la caméra pour scanner le QR de la station.'**
  String get cameraPermissionDenied;

  /// No description provided for @openSettings.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir les réglages'**
  String get openSettings;

  /// No description provided for @cameraUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'utiliser la caméra sur cet appareil.'**
  String get cameraUnavailable;

  /// No description provided for @chooseLine.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez votre ligne'**
  String get chooseLine;

  /// No description provided for @noActiveLine.
  ///
  /// In fr, this message translates to:
  /// **'Aucune ligne active dans cette station.'**
  String get noActiveLine;

  /// Tarif officiel en dinars tunisiens
  ///
  /// In fr, this message translates to:
  /// **'{tarif} DT'**
  String tarifDt(String tarif);

  /// C2 : dialogue de confirmation
  ///
  /// In fr, this message translates to:
  /// **'Rejoindre la file {station} → {ville} ?'**
  String joinQueueConfirm(String station, String ville);

  /// No description provided for @cancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get cancel;

  /// No description provided for @joinQueue.
  ///
  /// In fr, this message translates to:
  /// **'Rejoindre'**
  String get joinQueue;

  /// No description provided for @joinedQueue.
  ///
  /// In fr, this message translates to:
  /// **'Vous avez rejoint la file.'**
  String get joinedQueue;

  /// No description provided for @fileErrAccesRefuse.
  ///
  /// In fr, this message translates to:
  /// **'Seuls les chauffeurs peuvent rejoindre une file.'**
  String get fileErrAccesRefuse;

  /// No description provided for @fileErrAucunLouage.
  ///
  /// In fr, this message translates to:
  /// **'Aucun louage actif n\'est associé à votre compte.'**
  String get fileErrAucunLouage;

  /// No description provided for @fileErrQrInvalide.
  ///
  /// In fr, this message translates to:
  /// **'QR code non reconnu. Scannez le QR de la station.'**
  String get fileErrQrInvalide;

  /// No description provided for @fileErrDejaEnFile.
  ///
  /// In fr, this message translates to:
  /// **'Votre louage est déjà dans une file.'**
  String get fileErrDejaEnFile;

  /// Réservation refusée : réservation déjà en cours (RESERVATION_DEJA_EN_COURS)
  ///
  /// In fr, this message translates to:
  /// **'Vous avez déjà une réservation en cours.'**
  String get fileErrReservationDejaEnCours;

  /// Refus : le louage n'est pas en tête de file (LOUAGE_PAS_EN_TETE)
  ///
  /// In fr, this message translates to:
  /// **'Seul le louage en tête de file peut être réservé.'**
  String get fileErrLouagePasEnTete;

  /// Départ refusé : louage pas complet (LOUAGE_PAS_COMPLET)
  ///
  /// In fr, this message translates to:
  /// **'Le louage doit être complet pour partir.'**
  String get fileErrLouagePasComplet;

  /// Départ refusé : réservation en attente, heure inconnue (RESERVATION_EN_ATTENTE)
  ///
  /// In fr, this message translates to:
  /// **'Des réservations ne sont pas encore scannées.'**
  String get fileErrReservationEnAttente;

  /// Départ refusé : réservation en attente jusqu'à {heure} (RESERVATION_EN_ATTENTE)
  ///
  /// In fr, this message translates to:
  /// **'Une réservation n\'est pas encore scannée. Elle expire à ⁦{heure}⁩.'**
  String fileErrReservationEnAttenteJusqua(DateTime heure);

  /// Places refusées : sous le nombre de réservations (PLACES_SOUS_RESERVATIONS)
  ///
  /// In fr, this message translates to:
  /// **'Impossible : moins de places que de réservations.'**
  String get fileErrPlacesSousReservations;

  /// No description provided for @comingSoon.
  ///
  /// In fr, this message translates to:
  /// **'Les fonctionnalités arrivent dans les prochains sprints.'**
  String get comingSoon;

  /// Bouton qui relance le chargement du profil
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get retry;

  /// Écran d'erreur : profil introuvable, invalide ou erreur serveur
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger votre profil. Réessayez ou contactez l\'administrateur.'**
  String get profileErrorGeneric;

  /// Écran d'erreur : pas de réseau ou délai dépassé
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger votre profil. Vérifiez votre connexion internet.'**
  String get profileErrorNetwork;

  /// Affiché si SUPABASE_URL ou SUPABASE_ANON_KEY est vide
  ///
  /// In fr, this message translates to:
  /// **'Configuration Supabase manquante. Lancez l\'application avec --dart-define-from-file=config/env.json (voir README).'**
  String get configMissing;

  /// Lecteur d'écran : indicateur de places (ex. 6 places occupées sur 8)
  ///
  /// In fr, this message translates to:
  /// **'{occupied, plural, one{{occupied} place occupée} other{{occupied} places occupées}} sur {capacity}'**
  String seatsOccupiedA11y(int occupied, int capacity);

  /// Pastille d'état : louage en attente dans la file
  ///
  /// In fr, this message translates to:
  /// **'En attente'**
  String get statusEnAttente;

  /// Pastille d'état : louage en tête, des places restent
  ///
  /// In fr, this message translates to:
  /// **'En remplissage'**
  String get statusEnRemplissage;

  /// Pastille d'état : 1 ou 2 places restantes
  ///
  /// In fr, this message translates to:
  /// **'Presque complet'**
  String get statusPresqueComplet;

  /// No description provided for @statusComplet.
  ///
  /// In fr, this message translates to:
  /// **'Complet'**
  String get statusComplet;

  /// No description provided for @statusParti.
  ///
  /// In fr, this message translates to:
  /// **'Parti'**
  String get statusParti;

  /// Pastille d'état : louage retiré de la file
  ///
  /// In fr, this message translates to:
  /// **'Retiré'**
  String get statusRetire;

  /// Pastille d'état : réservation pas encore confirmée
  ///
  /// In fr, this message translates to:
  /// **'En attente'**
  String get reservationEnAttente;

  /// No description provided for @reservationConfirmee.
  ///
  /// In fr, this message translates to:
  /// **'Confirmée'**
  String get reservationConfirmee;

  /// No description provided for @reservationAnnulee.
  ///
  /// In fr, this message translates to:
  /// **'Annulée'**
  String get reservationAnnulee;

  /// No description provided for @reservationExpiree.
  ///
  /// In fr, this message translates to:
  /// **'Expirée'**
  String get reservationExpiree;

  /// Surtitre de la carte du louage en tête de file
  ///
  /// In fr, this message translates to:
  /// **'En tête de file'**
  String get queueHead;

  /// Lecteur d'écran : rang du louage dans la file
  ///
  /// In fr, this message translates to:
  /// **'Rang {rank}'**
  String queueRankA11y(int rank);

  /// No description provided for @etaLabel.
  ///
  /// In fr, this message translates to:
  /// **'Départ estimé'**
  String get etaLabel;

  /// No description provided for @fareLabel.
  ///
  /// In fr, this message translates to:
  /// **'Tarif'**
  String get fareLabel;

  /// Badge temps réel connecté
  ///
  /// In fr, this message translates to:
  /// **'En direct'**
  String get liveNow;

  /// Badge temps réel déconnecté, moins d'une minute
  ///
  /// In fr, this message translates to:
  /// **'Mis à jour il y a {seconds} s'**
  String liveUpdatedSecondsAgo(int seconds);

  /// Badge temps réel déconnecté, une minute ou plus
  ///
  /// In fr, this message translates to:
  /// **'Mis à jour il y a {minutes} min'**
  String liveUpdatedMinutesAgo(int minutes);

  /// Badge temps réel déconnecté, aucune mise à jour reçue
  ///
  /// In fr, this message translates to:
  /// **'Hors connexion'**
  String get liveOffline;

  /// Lecteur d'écran : bouton en cours de chargement
  ///
  /// In fr, this message translates to:
  /// **'Chargement…'**
  String get loading;

  /// No description provided for @seatStepperRemove.
  ///
  /// In fr, this message translates to:
  /// **'Retirer une place'**
  String get seatStepperRemove;

  /// No description provided for @seatStepperAdd.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une place'**
  String get seatStepperAdd;

  /// Lecteur d'écran : valeur du compteur de places
  ///
  /// In fr, this message translates to:
  /// **'Places : {value}'**
  String seatStepperValueA11y(int value);

  /// Écran de développement /dev/gallery (debug uniquement)
  ///
  /// In fr, this message translates to:
  /// **'Galerie des composants'**
  String get galleryTitle;

  /// No description provided for @gallerySubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Louage blanc'**
  String get gallerySubtitle;

  /// No description provided for @galleryOpen.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir la galerie'**
  String get galleryOpen;

  /// No description provided for @galleryDarkMode.
  ///
  /// In fr, this message translates to:
  /// **'Mode sombre'**
  String get galleryDarkMode;

  /// No description provided for @galleryArabic.
  ///
  /// In fr, this message translates to:
  /// **'Arabe (RTL)'**
  String get galleryArabic;

  /// No description provided for @galleryReduceMotion.
  ///
  /// In fr, this message translates to:
  /// **'Sans animations'**
  String get galleryReduceMotion;

  /// No description provided for @galleryConnected.
  ///
  /// In fr, this message translates to:
  /// **'Connecté'**
  String get galleryConnected;

  /// No description provided for @galleryLoading.
  ///
  /// In fr, this message translates to:
  /// **'Chargement'**
  String get galleryLoading;

  /// No description provided for @galleryButtons.
  ///
  /// In fr, this message translates to:
  /// **'Boutons'**
  String get galleryButtons;

  /// No description provided for @gallerySeats.
  ///
  /// In fr, this message translates to:
  /// **'Places'**
  String get gallerySeats;

  /// No description provided for @galleryChips.
  ///
  /// In fr, this message translates to:
  /// **'États'**
  String get galleryChips;

  /// No description provided for @galleryCards.
  ///
  /// In fr, this message translates to:
  /// **'Cartes louage'**
  String get galleryCards;

  /// No description provided for @galleryBanners.
  ///
  /// In fr, this message translates to:
  /// **'Bandeaux'**
  String get galleryBanners;

  /// No description provided for @galleryFields.
  ///
  /// In fr, this message translates to:
  /// **'Champs'**
  String get galleryFields;

  /// No description provided for @galleryStepper.
  ///
  /// In fr, this message translates to:
  /// **'Compteur chauffeur'**
  String get galleryStepper;

  /// No description provided for @galleryStatusView.
  ///
  /// In fr, this message translates to:
  /// **'Écran d\'état'**
  String get galleryStatusView;

  /// No description provided for @gallerySkeleton.
  ///
  /// In fr, this message translates to:
  /// **'Chargement (squelette)'**
  String get gallerySkeleton;

  /// No description provided for @galleryTypography.
  ///
  /// In fr, this message translates to:
  /// **'Typographie'**
  String get galleryTypography;

  /// No description provided for @galleryAppBar.
  ///
  /// In fr, this message translates to:
  /// **'Barre d\'application'**
  String get galleryAppBar;

  /// No description provided for @galleryLive.
  ///
  /// In fr, this message translates to:
  /// **'Temps réel'**
  String get galleryLive;

  /// No description provided for @galleryPrimary.
  ///
  /// In fr, this message translates to:
  /// **'Principal'**
  String get galleryPrimary;

  /// No description provided for @gallerySecondary.
  ///
  /// In fr, this message translates to:
  /// **'Secondaire'**
  String get gallerySecondary;

  /// No description provided for @galleryOutline.
  ///
  /// In fr, this message translates to:
  /// **'Contour'**
  String get galleryOutline;

  /// No description provided for @galleryText.
  ///
  /// In fr, this message translates to:
  /// **'Texte'**
  String get galleryText;

  /// No description provided for @galleryDestructive.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get galleryDestructive;

  /// No description provided for @galleryDriver.
  ///
  /// In fr, this message translates to:
  /// **'Démarrer le départ'**
  String get galleryDriver;

  /// No description provided for @galleryRoute.
  ///
  /// In fr, this message translates to:
  /// **'Bab Saadoun → Sousse'**
  String get galleryRoute;

  /// No description provided for @galleryEta.
  ///
  /// In fr, this message translates to:
  /// **'≈ 10 min'**
  String get galleryEta;

  /// No description provided for @galleryBannerOffline.
  ///
  /// In fr, this message translates to:
  /// **'Pas de connexion. Les places affichées peuvent être anciennes.'**
  String get galleryBannerOffline;

  /// No description provided for @galleryBannerError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de mettre à jour la file.'**
  String get galleryBannerError;

  /// No description provided for @galleryBannerWarn.
  ///
  /// In fr, this message translates to:
  /// **'Plus que 2 places dans ce louage.'**
  String get galleryBannerWarn;

  /// No description provided for @galleryBannerOk.
  ///
  /// In fr, this message translates to:
  /// **'Réservation confirmée.'**
  String get galleryBannerOk;

  /// No description provided for @galleryStatusTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucun louage en file'**
  String get galleryStatusTitle;

  /// No description provided for @galleryStatusMessage.
  ///
  /// In fr, this message translates to:
  /// **'Les louages apparaîtront ici dès qu\'un chauffeur rejoint la file.'**
  String get galleryStatusMessage;

  /// A1 : slogan sous le nom de l'application
  ///
  /// In fr, this message translates to:
  /// **'Le louage en direct'**
  String get splashTagline;

  /// Pilule de langue : nom de l'AUTRE langue (FR → arabe)
  ///
  /// In fr, this message translates to:
  /// **'العربية'**
  String get otherLanguageName;

  /// A2 : sous-titre sous « Connexion »
  ///
  /// In fr, this message translates to:
  /// **'Suivez votre louage en direct.'**
  String get loginSubtitle;

  /// A2 : lien sous le mot de passe
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe oublié ?'**
  String get forgotPassword;

  /// A2 : message du lien « Mot de passe oublié ? »
  ///
  /// In fr, this message translates to:
  /// **'Pour réinitialiser votre mot de passe, contactez l\'agent de station ou l\'administrateur.'**
  String get forgotPasswordInfo;

  /// A2 : bouton pendant la connexion
  ///
  /// In fr, this message translates to:
  /// **'Connexion…'**
  String get signingIn;

  /// A2 : texte avant le lien d'inscription
  ///
  /// In fr, this message translates to:
  /// **'Pas encore de compte ?'**
  String get noAccountYet;

  /// A2 : lien vers l'inscription (B1)
  ///
  /// In fr, this message translates to:
  /// **'Créer un compte voyageur'**
  String get createTravelerAccount;

  /// A2 : bandeau hors connexion
  ///
  /// In fr, this message translates to:
  /// **'Pas de connexion internet. Vous pourrez vous connecter dès le retour du réseau.'**
  String get loginOfflineBanner;

  /// A2 : aide sous le mot de passe après identifiants invalides
  ///
  /// In fr, this message translates to:
  /// **'Vérifiez l\'e-mail et le mot de passe.'**
  String get loginFieldCheckCredentials;

  /// A2 : aide sous l'e-mail non confirmé
  ///
  /// In fr, this message translates to:
  /// **'Ouvrez le lien reçu par e-mail pour confirmer cette adresse.'**
  String get loginFieldEmailNotConfirmed;

  /// B1 : bouton d'envoi
  ///
  /// In fr, this message translates to:
  /// **'Créer mon compte'**
  String get createMyAccount;

  /// B1 : texte avant le lien « Se connecter »
  ///
  /// In fr, this message translates to:
  /// **'Déjà un compte ?'**
  String get alreadyHaveAccountQuestion;

  /// Bouton retour de la barre d'application
  ///
  /// In fr, this message translates to:
  /// **'Retour'**
  String get back;

  /// Écran d'erreur profil : titre
  ///
  /// In fr, this message translates to:
  /// **'Profil introuvable'**
  String get profileErrorTitle;

  /// A8 : titre
  ///
  /// In fr, this message translates to:
  /// **'Nouveau mot de passe'**
  String get changePasswordTitle;

  /// A8 : compte connecté
  ///
  /// In fr, this message translates to:
  /// **'Connecté en tant que {email}'**
  String signedInAs(String email);

  /// A8 : bandeau d'avertissement
  ///
  /// In fr, this message translates to:
  /// **'Votre compte a été créé avec un mot de passe temporaire. Choisissez-en un nouveau pour continuer.'**
  String get changePasswordTempBanner;

  /// A8 : champ
  ///
  /// In fr, this message translates to:
  /// **'Nouveau mot de passe'**
  String get newPasswordLabel;

  /// A8 : champ de confirmation
  ///
  /// In fr, this message translates to:
  /// **'Confirmer'**
  String get confirmShort;

  /// A8 : règle de longueur
  ///
  /// In fr, this message translates to:
  /// **'Au moins {min} caractères'**
  String ruleMinLength(int min);

  /// A8 : règle chiffre
  ///
  /// In fr, this message translates to:
  /// **'Au moins un chiffre'**
  String get ruleDigit;

  /// A8 : règle confirmation
  ///
  /// In fr, this message translates to:
  /// **'Les deux mots de passe sont identiques'**
  String get ruleMatch;

  /// Lecteur d'écran : règle remplie
  ///
  /// In fr, this message translates to:
  /// **'{rule} : respecté'**
  String ruleMetA11y(String rule);

  /// Lecteur d'écran : règle non remplie
  ///
  /// In fr, this message translates to:
  /// **'{rule} : non respecté'**
  String ruleNotMetA11y(String rule);

  /// A8 : bouton principal
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer et continuer'**
  String get saveAndContinue;

  /// A8 : bouton pendant l'enregistrement
  ///
  /// In fr, this message translates to:
  /// **'Enregistrement…'**
  String get saving;

  /// A8 : Supabase weak_password
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe trop faible ou trop courant. Choisissez-en un autre.'**
  String get changePwdErrWeak;

  /// A8 : Supabase same_password
  ///
  /// In fr, this message translates to:
  /// **'Le nouveau mot de passe doit être différent du mot de passe temporaire.'**
  String get changePwdErrSame;

  /// A8 : session expirée / réauthentification
  ///
  /// In fr, this message translates to:
  /// **'Votre session a expiré. Reconnectez-vous puis recommencez.'**
  String get changePwdErrSession;

  /// Nom d'une ligne (ville de départ → arrivée)
  ///
  /// In fr, this message translates to:
  /// **'{depart} → {arrivee}'**
  String ligneLabel(String depart, String arrivee);

  /// Pastille d'état : louage dans aucune file (C1)
  ///
  /// In fr, this message translates to:
  /// **'Hors file'**
  String get statusHorsFile;

  /// C1 : salutation
  ///
  /// In fr, this message translates to:
  /// **'Bonjour {prenom}'**
  String chauffeurGreeting(String prenom);

  /// C1 : salutation sans prénom
  ///
  /// In fr, this message translates to:
  /// **'Bonjour'**
  String get chauffeurGreetingNoName;

  /// C1 : surtitre de la carte du louage
  ///
  /// In fr, this message translates to:
  /// **'Mon louage'**
  String get myLouage;

  /// C1 : capacité du louage
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 place} other{{count} places}}'**
  String louagePlaces(int count);

  /// C1 : titre
  ///
  /// In fr, this message translates to:
  /// **'Arrivé à la station ?'**
  String get arrivedAtStation;

  /// C1 : explication
  ///
  /// In fr, this message translates to:
  /// **'Scannez le QR code affiché au guichet pour rejoindre la file.'**
  String get arrivedAtStationHint;

  /// C1 : bouton principal (ouvre le scanner)
  ///
  /// In fr, this message translates to:
  /// **'Rejoindre la file'**
  String get joinTheQueue;

  /// C1 : lien vers l'historique des départs
  ///
  /// In fr, this message translates to:
  /// **'Mes départs'**
  String get myDepartures;

  /// Écrans chauffeur : bandeau hors connexion
  ///
  /// In fr, this message translates to:
  /// **'Pas de connexion. Les chiffres affichés peuvent être anciens.'**
  String get chauffeurOfflineBanner;

  /// C2 : bouton rond de fermeture du scanner
  ///
  /// In fr, this message translates to:
  /// **'Fermer'**
  String get close;

  /// C2 : saisie manuelle si le scan échoue
  ///
  /// In fr, this message translates to:
  /// **'Saisir le code'**
  String get enterCode;

  /// C2 : titre de la saisie manuelle
  ///
  /// In fr, this message translates to:
  /// **'Code de la station'**
  String get enterCodeTitle;

  /// C2 : aide du champ de saisie manuelle
  ///
  /// In fr, this message translates to:
  /// **'Code imprimé sous le QR'**
  String get enterCodeHint;

  /// C2 : valider le code saisi
  ///
  /// In fr, this message translates to:
  /// **'Valider'**
  String get validate;

  /// C2 : QR de station valide
  ///
  /// In fr, this message translates to:
  /// **'Station {nom} reconnue'**
  String stationRecognized(String nom);

  /// C2 / C3 : louages devant le chauffeur
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucun louage devant vous} =1{1 louage devant vous} other{{count} louages devant vous}}'**
  String louagesAhead(int count);

  /// C2 : bouton de la feuille « Choisissez votre ligne »
  ///
  /// In fr, this message translates to:
  /// **'Entrer dans la file'**
  String get enterQueue;

  /// C2 : rescanner
  ///
  /// In fr, this message translates to:
  /// **'Scanner un autre QR'**
  String get scanAnother;

  /// C3 : surtitre de la carte du rang
  ///
  /// In fr, this message translates to:
  /// **'Votre place dans la file'**
  String get queueYourPlace;

  /// C3 : rang en grand (3e)
  ///
  /// In fr, this message translates to:
  /// **'{rank, plural, =1{1er} other{{rank}e}}'**
  String queueRankOrdinal(int rank);

  /// C3 : rappel de la plaque
  ///
  /// In fr, this message translates to:
  /// **'Votre louage : {plaque}'**
  String yourLouage(String plaque);

  /// C3 : titre de la liste
  ///
  /// In fr, this message translates to:
  /// **'La file'**
  String get queueTitle;

  /// C3 : marque la ligne du chauffeur dans la file
  ///
  /// In fr, this message translates to:
  /// **'Vous'**
  String get queueYou;

  /// C3 : encadré d'information
  ///
  /// In fr, this message translates to:
  /// **'Restez près de votre louage. Le téléphone sonne quand vous passez en tête.'**
  String get queueStayNear;

  /// C3 : bouton contour
  ///
  /// In fr, this message translates to:
  /// **'Quitter la file'**
  String get leaveQueue;

  /// C3 : titre de la feuille de confirmation
  ///
  /// In fr, this message translates to:
  /// **'Quitter la file ?'**
  String get leaveQueueConfirmTitle;

  /// C3 : texte de la feuille de confirmation
  ///
  /// In fr, this message translates to:
  /// **'{plaque} perdra sa place dans la file.'**
  String leaveQueueConfirmBody(String plaque);

  /// Notification locale : louage passé en tête
  ///
  /// In fr, this message translates to:
  /// **'C\'est votre tour !'**
  String get headAlertTitle;

  /// Notification locale : corps
  ///
  /// In fr, this message translates to:
  /// **'Votre louage est en tête de la file {ligne}.'**
  String headAlertBody(String ligne);

  /// Nom du canal de notification Android
  ///
  /// In fr, this message translates to:
  /// **'Tête de file'**
  String get headAlertChannel;

  /// C4 : sous-titre de la barre
  ///
  /// In fr, this message translates to:
  /// **'{plaque} · en tête de file'**
  String headOfQueueSubtitle(String plaque);

  /// C4 : places libres
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucune place libre} =1{1 place libre} other{{count} places libres}}'**
  String seatsFree(int count);

  /// C4 : réservations pas encore scannées
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 réservation à scanner} other{{count} réservations à scanner}} · expire à ⁦{heure}⁩'**
  String reservationsToScan(int count, DateTime heure);

  /// C4 : bouton contour (scanner du QR voyageur)
  ///
  /// In fr, this message translates to:
  /// **'Scanner une réservation'**
  String get scanReservation;

  /// C8 : titre
  ///
  /// In fr, this message translates to:
  /// **'Louage retiré de la file'**
  String get retireTitle;

  /// C8 : message
  ///
  /// In fr, this message translates to:
  /// **'L\'agent de la station {station} a retiré {plaque} de la file {ligne} à ⁦{heure}⁩.'**
  String retireMessage(
    String station,
    String plaque,
    String ligne,
    DateTime heure,
  );

  /// C8 : message sans heure
  ///
  /// In fr, this message translates to:
  /// **'L\'agent de la station {station} a retiré {plaque} de la file {ligne}.'**
  String retireMessageNoTime(String station, String plaque, String ligne);

  /// C8 : encadré d'information
  ///
  /// In fr, this message translates to:
  /// **'Parlez à l\'agent au guichet.'**
  String get retireTalkToAgent;

  /// C8 : bouton principal
  ///
  /// In fr, this message translates to:
  /// **'Rejoindre une file'**
  String get joinAQueue;

  /// C8 : lien
  ///
  /// In fr, this message translates to:
  /// **'Retour à l\'accueil'**
  String get backToHome;

  /// Écran provisoire (Mes départs, scanner de réservation)
  ///
  /// In fr, this message translates to:
  /// **'Bientôt disponible'**
  String get comingSoonTitle;

  /// +1 refusé : louage complet (LOUAGE_COMPLET)
  ///
  /// In fr, this message translates to:
  /// **'Le louage est déjà complet.'**
  String get fileErrLouageComplet;

  /// Pastille d'état : le chauffeur a quitté la file (QUITTE)
  ///
  /// In fr, this message translates to:
  /// **'Sorti de la file'**
  String get statusQuitte;

  /// C3 : confirmation après quitter_file
  ///
  /// In fr, this message translates to:
  /// **'Vous avez quitté la file.'**
  String get leftQueue;

  /// Sortie refusée : louage en tête (QUITTER_IMPOSSIBLE_EN_TETE)
  ///
  /// In fr, this message translates to:
  /// **'Votre louage est en tête de file : il ne peut plus la quitter. Parlez à l\'agent.'**
  String get fileErrQuitterImpossibleEnTete;

  /// Refus : passage déjà terminé (PASSAGE_DEJA_TERMINE)
  ///
  /// In fr, this message translates to:
  /// **'Votre louage n\'est plus dans cette file.'**
  String get fileErrPassageDejaTermine;

  /// Voyageur : onglet du bas
  ///
  /// In fr, this message translates to:
  /// **'Accueil'**
  String get navAccueil;

  /// Voyageur : onglet du bas
  ///
  /// In fr, this message translates to:
  /// **'Réservations'**
  String get navReservations;

  /// Voyageur : onglet du bas, et titre de l'écran Profil
  ///
  /// In fr, this message translates to:
  /// **'Profil'**
  String get navProfil;

  /// B2 : cloche de la barre, et titre de l'écran provisoire
  ///
  /// In fr, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// B2 : salutation
  ///
  /// In fr, this message translates to:
  /// **'Bonjour {prenom}'**
  String voyageurGreeting(String prenom);

  /// B2 : salutation sans prénom
  ///
  /// In fr, this message translates to:
  /// **'Bonjour'**
  String get voyageurGreetingNoName;

  /// B2 : surtitre du champ station de départ
  ///
  /// In fr, this message translates to:
  /// **'De'**
  String get searchFrom;

  /// B2 : surtitre du champ ville d'arrivée
  ///
  /// In fr, this message translates to:
  /// **'Vers'**
  String get searchTo;

  /// B2 : champ « Vers » sans ville choisie
  ///
  /// In fr, this message translates to:
  /// **'Toutes les destinations'**
  String get searchToAll;

  /// B2 : bouton d'inversion (lecteur d'écran)
  ///
  /// In fr, this message translates to:
  /// **'Inverser départ et arrivée'**
  String get searchSwap;

  /// B2 : titre de la liste des stations
  ///
  /// In fr, this message translates to:
  /// **'Choisissez une station'**
  String get chooseStation;

  /// B2 : titre de la liste des villes
  ///
  /// In fr, this message translates to:
  /// **'Choisissez une destination'**
  String get chooseDestination;

  /// B2 : bouton principal
  ///
  /// In fr, this message translates to:
  /// **'Voir les départs'**
  String get seeDepartures;

  /// B2 : titre de la section des lignes récentes
  ///
  /// In fr, this message translates to:
  /// **'Mes lignes'**
  String get myLines;

  /// B2 : aucune ligne récente
  ///
  /// In fr, this message translates to:
  /// **'Les lignes que vous consultez apparaîtront ici, en direct.'**
  String get myLinesEmpty;

  /// B2 : pastille orange quand 1 ou 2 places restent
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 place restante} other{{count} places restantes}}'**
  String seatsLeftChip(int count);

  /// B2 / B3 / B4 : ligne sans louage
  ///
  /// In fr, this message translates to:
  /// **'Aucun louage en file'**
  String get noLouageInQueue;

  /// B3 : titre de la barre
  ///
  /// In fr, this message translates to:
  /// **'Départs · {station}'**
  String departuresTitle(String station);

  /// B3 : phrase sous la barre
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 ligne depuis {ville}.} other{{count} lignes depuis {ville}.}} Seul le louage en tête se remplit.'**
  String departuresSummary(int count, String ville);

  /// B3 : état vide
  ///
  /// In fr, this message translates to:
  /// **'Aucune ligne'**
  String get departuresEmptyTitle;

  /// B3 : état vide, message
  ///
  /// In fr, this message translates to:
  /// **'Aucune ligne active ne part de cette station vers cette destination pour le moment.'**
  String get departuresEmptyMessage;

  /// B3 : pied de carte
  ///
  /// In fr, this message translates to:
  /// **'Départ estimé ⁦{heure}⁩'**
  String estimatedDepartureAt(DateTime heure);

  /// B3 : pied de carte, pas assez de données
  ///
  /// In fr, this message translates to:
  /// **'Départ estimé ⁦—⁩'**
  String get estimatedDepartureUnknown;

  /// B3 : louages derrière celui en tête
  ///
  /// In fr, this message translates to:
  /// **'⁦+{count}⁩ en file'**
  String moreInQueue(int count);

  /// B4 : heure de départ estimée en grand
  ///
  /// In fr, this message translates to:
  /// **'{heure}'**
  String etaTime(DateTime heure);

  /// B4 : délai avant le départ estimé
  ///
  /// In fr, this message translates to:
  /// **'dans ~⁦{minutes}⁩ min'**
  String etaIn(int minutes);

  /// B4 : louage complet, départ estimé maintenant
  ///
  /// In fr, this message translates to:
  /// **'Départ imminent'**
  String get etaImminent;

  /// B4 : pas d'estimation de départ
  ///
  /// In fr, this message translates to:
  /// **'Pas encore assez de données'**
  String get etaNoData;

  /// B4 : surtitre du nombre de places libres
  ///
  /// In fr, this message translates to:
  /// **'Places libres'**
  String get freeSeatsLabel;

  /// B4 : titre de la liste des louages suivants
  ///
  /// In fr, this message translates to:
  /// **'Ensuite dans la file'**
  String get nextInQueue;

  /// B4 : liste des suivants vide
  ///
  /// In fr, this message translates to:
  /// **'Aucun autre louage en attente.'**
  String get nextInQueueEmpty;

  /// B4 : file vide
  ///
  /// In fr, this message translates to:
  /// **'Les louages apparaîtront ici dès qu\'un chauffeur rejoint la file.'**
  String get queueEmptyMessage;

  /// B4 : bouton principal
  ///
  /// In fr, this message translates to:
  /// **'Réserver une place · {tarif}'**
  String reserveSeat(String tarif);

  /// B4 : bouton désactivé, louage en tête complet
  ///
  /// In fr, this message translates to:
  /// **'Ce louage est complet. Le suivant prend la tête dès son départ.'**
  String get reserveDisabledComplet;

  /// B4 : bouton désactivé, file vide
  ///
  /// In fr, this message translates to:
  /// **'Aucun louage ne se remplit sur cette ligne pour le moment.'**
  String get reserveDisabledNoHead;

  /// B4 : bouton désactivé, hors connexion
  ///
  /// In fr, this message translates to:
  /// **'Pas de connexion : vous pourrez réserver dès le retour du réseau.'**
  String get reserveDisabledOffline;

  /// Écran provisoire de réservation (étape 3d)
  ///
  /// In fr, this message translates to:
  /// **'Réserver une place'**
  String get reserveTitle;

  /// B4 : ligne inconnue ou désactivée
  ///
  /// In fr, this message translates to:
  /// **'Cette ligne n\'est plus active.'**
  String get lineNotFound;

  /// Écrans voyageur : bandeau hors connexion
  ///
  /// In fr, this message translates to:
  /// **'Pas de connexion. Les places affichées peuvent être anciennes.'**
  String get voyageurOfflineBanner;

  /// Profil : ligne de changement de langue
  ///
  /// In fr, this message translates to:
  /// **'Langue'**
  String get languageLabel;

  /// Nom d'une ville stockée en français dans la base (repli : le nom tel quel)
  ///
  /// In fr, this message translates to:
  /// **'{ville, select, Tunis{Tunis} Sousse{Sousse} Sfax{Sfax} Nabeul{Nabeul} Bizerte{Bizerte} Monastir{Monastir} Mahdia{Mahdia} Kairouan{Kairouan} Gafsa{Gafsa} other{{ville}}}'**
  String villeNom(String ville);

  /// Refus : RESERVATION_IMPOSSIBLE
  ///
  /// In fr, this message translates to:
  /// **'Réservation impossible sur ce louage.'**
  String get fileErrReservationImpossible;

  /// Refus : RESERVATION_INTROUVABLE (et B6 sans réservation)
  ///
  /// In fr, this message translates to:
  /// **'Réservation introuvable.'**
  String get fileErrReservationIntrouvable;

  /// Refus : ANNULATION_IMPOSSIBLE
  ///
  /// In fr, this message translates to:
  /// **'Cette réservation ne peut plus être annulée.'**
  String get fileErrAnnulationImpossible;

  /// B5 / B6 : libellé de la plaque
  ///
  /// In fr, this message translates to:
  /// **'Louage'**
  String get rowLouage;

  /// B5 : libellé
  ///
  /// In fr, this message translates to:
  /// **'Places occupées'**
  String get rowPlacesOccupees;

  /// B5 : libellé
  ///
  /// In fr, this message translates to:
  /// **'Places réservées'**
  String get rowPlacesReservees;

  /// B5 : libellé du tarif
  ///
  /// In fr, this message translates to:
  /// **'À payer au chauffeur'**
  String get rowAPayer;

  /// B6 : case de la grille
  ///
  /// In fr, this message translates to:
  /// **'Places'**
  String get ticketPlaces;

  /// B6 : case de la grille
  ///
  /// In fr, this message translates to:
  /// **'À payer'**
  String get ticketAPayer;

  /// B5 : encadré, N lu dans parametres
  ///
  /// In fr, this message translates to:
  /// **'Votre place est gardée {minutes, plural, =1{1 minute} other{{minutes} minutes}}. Passé ce délai sans être scannée, la réservation expire et la place est libérée.'**
  String reservationHoldInfo(int minutes);

  /// B5 : encadré, durée pas encore chargée
  ///
  /// In fr, this message translates to:
  /// **'Votre place est gardée quelques minutes. Passé ce délai sans être scannée, la réservation expire et la place est libérée.'**
  String get reservationHoldInfoNoN;

  /// B5 : petit texte
  ///
  /// In fr, this message translates to:
  /// **'Paiement en espèces au chauffeur à l\'embarquement. Une seule réservation à la fois.'**
  String get reservationRules;

  /// B5 : bouton principal
  ///
  /// In fr, this message translates to:
  /// **'Confirmer la réservation'**
  String get confirmReservation;

  /// B6 : titre
  ///
  /// In fr, this message translates to:
  /// **'Mon ticket'**
  String get myTicket;

  /// B6 / B7 : compte à rebours (mm:ss)
  ///
  /// In fr, this message translates to:
  /// **'Expire dans ⁦{time}⁩'**
  String expiresIn(String time);

  /// B6 : sous le QR
  ///
  /// In fr, this message translates to:
  /// **'Montrez ce code au chauffeur'**
  String get showToDriver;

  /// Lecteur d'écran : QR du ticket
  ///
  /// In fr, this message translates to:
  /// **'Code QR de votre réservation'**
  String get qrA11y;

  /// B6 : bouton texte, et bouton de la feuille
  ///
  /// In fr, this message translates to:
  /// **'Annuler la réservation'**
  String get cancelReservation;

  /// B6 : titre de la feuille de confirmation
  ///
  /// In fr, this message translates to:
  /// **'Annuler la réservation ?'**
  String get cancelSheetTitle;

  /// B6 : texte de la feuille
  ///
  /// In fr, this message translates to:
  /// **'Votre place est libérée tout de suite pour un autre voyageur. Aucune pénalité : vous pourrez réserver à nouveau s\'il reste des places.'**
  String get cancelSheetBody;

  /// B6 : bouton texte de la feuille
  ///
  /// In fr, this message translates to:
  /// **'Garder ma place'**
  String get keepMySeat;

  /// B6 : bandeau quand le QR est scanné
  ///
  /// In fr, this message translates to:
  /// **'Réservation confirmée par le chauffeur. Bon voyage !'**
  String get reservationConfirmedBanner;

  /// B6 : bandeau hors connexion
  ///
  /// In fr, this message translates to:
  /// **'Pas de connexion : ticket enregistré sur le téléphone, il reste valable.'**
  String get ticketOfflineBanner;

  /// B8 : titre
  ///
  /// In fr, this message translates to:
  /// **'Réservation expirée'**
  String get reservationExpiredTitle;

  /// B8 : titre
  ///
  /// In fr, this message translates to:
  /// **'Réservation annulée'**
  String get reservationCancelledTitle;

  /// B8 : message expirée
  ///
  /// In fr, this message translates to:
  /// **'Votre place n\'a pas été scannée avant ⁦{heure}⁩. Elle a été libérée.'**
  String reservationExpiredAt(DateTime heure);

  /// B8 : message annulée
  ///
  /// In fr, this message translates to:
  /// **'Réservation annulée à ⁦{heure}⁩. La place a été libérée.'**
  String reservationCancelledAt(DateTime heure);

  /// B8 : titre de la carte en direct
  ///
  /// In fr, this message translates to:
  /// **'Ce louage a encore des places'**
  String get sameLouageStillOpen;

  /// B8 : bouton principal
  ///
  /// In fr, this message translates to:
  /// **'Réserver à nouveau'**
  String get bookAgain;

  /// B7 : section
  ///
  /// In fr, this message translates to:
  /// **'En cours'**
  String get sectionEnCours;

  /// B7 : section
  ///
  /// In fr, this message translates to:
  /// **'Passées'**
  String get sectionPassees;

  /// B7 : bouton principal ; B4 si une réservation est en cours
  ///
  /// In fr, this message translates to:
  /// **'Afficher le ticket'**
  String get showTicket;

  /// B7 : état vide
  ///
  /// In fr, this message translates to:
  /// **'Aucune réservation'**
  String get reservationsEmptyTitle;

  /// B7 : état vide, message
  ///
  /// In fr, this message translates to:
  /// **'Réservez une place depuis la file d\'une ligne : elle apparaîtra ici avec son ticket.'**
  String get reservationsEmptyMessage;

  /// B7 : bouton de l'état vide
  ///
  /// In fr, this message translates to:
  /// **'Rechercher un trajet'**
  String get searchTrip;

  /// B7 : date · heure · tarif d'une réservation passée
  ///
  /// In fr, this message translates to:
  /// **'{date} · ⁦{heure}⁩ · ⁦{tarif}⁩'**
  String pastReservationMeta(DateTime date, DateTime heure, String tarif);

  /// B7 : plaque · départ estimé · tarif
  ///
  /// In fr, this message translates to:
  /// **'{plaque} · ⁦{eta}⁩ · ⁦{tarif}⁩'**
  String activeReservationMeta(String plaque, String eta, String tarif);

  /// C5 : consigne sous le cadre
  ///
  /// In fr, this message translates to:
  /// **'Placez le QR du ticket du voyageur dans le cadre.'**
  String get scanResaHint;

  /// C5 : puce verte après un scan réussi
  ///
  /// In fr, this message translates to:
  /// **'Réservation validée'**
  String get scanResaValidee;

  /// C5 : libellé de ligne
  ///
  /// In fr, this message translates to:
  /// **'Voyageur'**
  String get scanResaVoyageur;

  /// C5 : libellé de ligne
  ///
  /// In fr, this message translates to:
  /// **'Places'**
  String get scanResaPlaces;

  /// C5 : montant à encaisser (espèces)
  ///
  /// In fr, this message translates to:
  /// **'À encaisser'**
  String get scanResaAEncaisser;

  /// C5 : le scan ne change pas le nombre de places
  ///
  /// In fr, this message translates to:
  /// **'La place était déjà comptée : le louage reste à ⁦{occupees}/{capacite}⁩.'**
  String scanResaDejaComptee(int occupees, int capacite);

  /// C5 : bouton principal après un scan
  ///
  /// In fr, this message translates to:
  /// **'Retour au louage'**
  String get backToLouage;

  /// C5 : bouton texte après un scan
  ///
  /// In fr, this message translates to:
  /// **'Scanner une autre réservation'**
  String get scanAnotherReservation;

  /// Prénom + initiale du nom d'un voyageur
  ///
  /// In fr, this message translates to:
  /// **'{prenom} {initiale}.'**
  String voyageurNom(String prenom, String initiale);

  /// Voyageur sans prénom renseigné
  ///
  /// In fr, this message translates to:
  /// **'Voyageur'**
  String get voyageurSansNom;

  /// Scan refusé : QR_RESERVATION_INVALIDE
  ///
  /// In fr, this message translates to:
  /// **'Ce QR code n\'est pas un ticket Louage Live.'**
  String get fileErrQrReservationInvalide;

  /// Scan refusé : RESERVATION_AUTRE_LOUAGE
  ///
  /// In fr, this message translates to:
  /// **'Cette réservation est pour un autre louage.'**
  String get fileErrReservationAutreLouage;

  /// Scan refusé : RESERVATION_DEJA_SCANNEE
  ///
  /// In fr, this message translates to:
  /// **'Cette réservation a déjà été scannée.'**
  String get fileErrReservationDejaScannee;

  /// Scan refusé : RESERVATION_EXPIREE
  ///
  /// In fr, this message translates to:
  /// **'Cette réservation a expiré : elle n\'est plus valable.'**
  String get fileErrReservationExpiree;

  /// Scan refusé : RESERVATION_ANNULEE
  ///
  /// In fr, this message translates to:
  /// **'Le voyageur a annulé cette réservation.'**
  String get fileErrReservationAnnulee;

  /// C6 : libellé de ligne
  ///
  /// In fr, this message translates to:
  /// **'Réservations scannées'**
  String get departResaScannees;

  /// C6 : aucune réservation sur ce louage
  ///
  /// In fr, this message translates to:
  /// **'Aucune'**
  String get departAucuneReservation;

  /// C6 : libellé de ligne
  ///
  /// In fr, this message translates to:
  /// **'Passagers'**
  String get departPassagers;

  /// C6 : « 8 · 96 DT »
  ///
  /// In fr, this message translates to:
  /// **'⁦{passagers}⁩ · ⁦{montant}⁩'**
  String departPassagersValeur(int passagers, String montant);

  /// C6 : explication
  ///
  /// In fr, this message translates to:
  /// **'Après votre départ, le louage suivant passe automatiquement en tête.'**
  String get departSuivantEnTete;

  /// C6 : bouton principal
  ///
  /// In fr, this message translates to:
  /// **'Confirmer le départ'**
  String get confirmDepart;

  /// C6 : titre de la feuille de confirmation
  ///
  /// In fr, this message translates to:
  /// **'Confirmer le départ ?'**
  String get confirmDepartTitle;

  /// C6 : texte de la feuille de confirmation
  ///
  /// In fr, this message translates to:
  /// **'{plaque} quitte la file {ligne} avec {passagers, plural, =1{1 passager} other{{passagers} passagers}}. Le départ ne pourra pas être annulé.'**
  String confirmDepartBody(String plaque, String ligne, int passagers);

  /// C6 bloqué : titre de l'alerte
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 réservation pas encore scannée} other{{count} réservations pas encore scannées}}'**
  String departBloqueTitre(int count);

  /// C6 bloqué : une réservation en attente
  ///
  /// In fr, this message translates to:
  /// **'{voyageur} · expire à ⁦{heure}⁩ ({restant})'**
  String departBloqueLigne(String voyageur, DateTime heure, String restant);

  /// C6 bloqué : réservation en attente connue seulement par l'erreur RESERVATION_EN_ATTENTE
  ///
  /// In fr, this message translates to:
  /// **'Expire à ⁦{heure}⁩ ({restant})'**
  String departBloqueLigneSansNom(DateTime heure, String restant);

  /// Temps restant avant l'expiration
  ///
  /// In fr, this message translates to:
  /// **'{minutes, plural, =0{dans moins d\'1 min} =1{dans 1 min} other{dans {minutes} min}}'**
  String dansMinutes(int minutes);

  /// C6 bloqué : information
  ///
  /// In fr, this message translates to:
  /// **'L\'agent de station peut autoriser le départ. La réservation sera alors annulée.'**
  String get departBloqueAgent;

  /// Après PARTI : titre
  ///
  /// In fr, this message translates to:
  /// **'Bon voyage !'**
  String get bonVoyageTitre;

  /// Après PARTI : ligne et passagers
  ///
  /// In fr, this message translates to:
  /// **'{ligne} · {passagers, plural, =1{1 passager} other{{passagers} passagers}}'**
  String bonVoyageMessage(String ligne, int passagers);

  /// Après PARTI : explication
  ///
  /// In fr, this message translates to:
  /// **'Le louage suivant passe en tête de la file.'**
  String get bonVoyageSuivant;

  /// C7 : surtitre du résumé
  ///
  /// In fr, this message translates to:
  /// **'Aujourd\'hui'**
  String get departsAujourdhui;

  /// C7 : nombre de départs du jour
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucun départ} =1{1 départ} other{{count} départs}}'**
  String departsCount(int count);

  /// C7 : passagers du jour
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{0 passager} =1{1 passager} other{{count} passagers}}'**
  String passagersCount(int count);

  /// C7 : places et réservations d'un départ
  ///
  /// In fr, this message translates to:
  /// **'⁦{occupees}/{capacite}⁩ · {reservations, plural, =0{aucune réservation} =1{1 réservation} other{{reservations} réservations}}'**
  String departDetail(int occupees, int capacite, int reservations);

  /// C7 : heure d'un départ
  ///
  /// In fr, this message translates to:
  /// **'{heure}'**
  String departHeure(DateTime heure);

  /// C7 : liste vide
  ///
  /// In fr, this message translates to:
  /// **'Aucun départ aujourd\'hui. Vos départs confirmés apparaîtront ici.'**
  String get departsVide;

  /// D1 : sous-titre de la barre (nom de la station)
  ///
  /// In fr, this message translates to:
  /// **'Agent · {station}'**
  String agentSousTitre(String station);

  /// D1 : avatar de la barre
  ///
  /// In fr, this message translates to:
  /// **'Mon profil'**
  String get agentProfil;

  /// D1 : chiffre louages en file (le nombre est affiché à part)
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{louage en file} =1{louage en file} other{louages en file}}'**
  String agentFigLouages(int count);

  /// D1 : chiffre réservations actives
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{réservation active} =1{réservation active} other{réservations actives}}'**
  String agentFigReservations(int count);

  /// D1 : chiffre départs aujourd'hui
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{départ aujourd\'hui} =1{départ aujourd\'hui} other{départs aujourd\'hui}}'**
  String agentFigDeparts(int count);

  /// D1 : titre de l'alerte (tête complète, réservation non scannée)
  ///
  /// In fr, this message translates to:
  /// **'Départ bloqué'**
  String get agentDepartBloqueTitre;

  /// D1 : texte de l'alerte départ bloqué
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 réservation n\'est pas scannée. Elle expire à ⁦{heure}⁩.} other{{count} réservations ne sont pas scannées. La dernière expire à ⁦{heure}⁩.}}'**
  String agentDepartBloqueTexte(int count, DateTime heure);

  /// D1 : bouton de l'alerte
  ///
  /// In fr, this message translates to:
  /// **'Autoriser le départ'**
  String get agentAutoriserDepart;

  /// D1 : file vide
  ///
  /// In fr, this message translates to:
  /// **'Aucun louage dans la file pour l\'instant.'**
  String get agentFileVide;

  /// D1 : ligne d'état de la tête
  ///
  /// In fr, this message translates to:
  /// **'En remplissage · ⁦{occupees}/{capacite}⁩'**
  String agentEtatRemplissage(int occupees, int capacite);

  /// D1 : ligne d'état de la tête complète
  ///
  /// In fr, this message translates to:
  /// **'Complet · ⁦{occupees}/{capacite}⁩'**
  String agentEtatComplet(int occupees, int capacite);

  /// D1 : ligne d'état d'un louage en attente
  ///
  /// In fr, this message translates to:
  /// **'En attente depuis ⁦{heure}⁩'**
  String agentEtatAttente(DateTime heure);

  /// D1 : bouton ⋮ d'une ligne
  ///
  /// In fr, this message translates to:
  /// **'Actions pour {plate}'**
  String agentActionsA11y(String plate);

  /// D1 : action (tête seulement) et titre D2
  ///
  /// In fr, this message translates to:
  /// **'Corriger les places'**
  String get agentCorrigerPlaces;

  /// D1 : action ; D3 : bouton de confirmation
  ///
  /// In fr, this message translates to:
  /// **'Retirer de la file'**
  String get agentRetirer;

  /// D1 : bouton principal (D4)
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un louage à la file'**
  String get agentAjouterLouage;

  /// D1 : bouton texte (D5)
  ///
  /// In fr, this message translates to:
  /// **'Nouveau chauffeur'**
  String get agentNouveauChauffeur;

  /// D1 : agent sans ligne active
  ///
  /// In fr, this message translates to:
  /// **'Aucune ligne attribuée'**
  String get agentAucuneLigneTitre;

  /// D1 : agent sans ligne active
  ///
  /// In fr, this message translates to:
  /// **'Votre compte n\'est relié à aucune ligne active. Contactez l\'administrateur.'**
  String get agentAucuneLigneTexte;

  /// Feuille autoriser le départ : titre
  ///
  /// In fr, this message translates to:
  /// **'Autoriser le départ de {plate} ?'**
  String agentAutoriserTitre(String plate);

  /// Feuille autoriser : libellé
  ///
  /// In fr, this message translates to:
  /// **'Réservation non scannée'**
  String get agentRowResaNonScannee;

  /// Feuille autoriser : voyageur et places
  ///
  /// In fr, this message translates to:
  /// **'{voyageur} · {places, plural, =1{1 place} other{{places} places}}'**
  String agentResaValeur(String voyageur, int places);

  /// Feuille autoriser : libellé
  ///
  /// In fr, this message translates to:
  /// **'Expire à'**
  String get agentRowExpireA;

  /// Heure seule (HH:MM)
  ///
  /// In fr, this message translates to:
  /// **'{heure}'**
  String agentHeure(DateTime heure);

  /// Feuille autoriser : places au départ (7/8)
  ///
  /// In fr, this message translates to:
  /// **'Le louage part à'**
  String get agentRowPartA;

  /// Feuille autoriser : avertissement
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{La réservation est annulée et le voyageur reçoit une notification.} other{Les {count} réservations sont annulées et les voyageurs reçoivent une notification.}} Cette action ne peut pas être annulée.'**
  String agentAutoriserTexte(int count);

  /// Feuille autoriser : bouton destructif
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Annuler la réservation et autoriser} other{Annuler les réservations et autoriser}}'**
  String agentAutoriserConfirmer(int count);

  /// Feuille autoriser : bouton texte
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Attendre le voyageur} other{Attendre les voyageurs}}'**
  String agentAttendreVoyageur(int count);

  /// Snackbar après autoriser_depart
  ///
  /// In fr, this message translates to:
  /// **'{plate} est parti. Le louage suivant passe en tête.'**
  String agentDepartAutorise(String plate);

  /// D3 : titre
  ///
  /// In fr, this message translates to:
  /// **'Retirer {plate} de la file ?'**
  String agentRetirerTitre(String plate);

  /// D3 : libellé
  ///
  /// In fr, this message translates to:
  /// **'Position'**
  String get agentRowPosition;

  /// D3 : libellé (qui avance)
  ///
  /// In fr, this message translates to:
  /// **'Ensuite'**
  String get agentRowEnsuite;

  /// D3 : le suivant devient la tête
  ///
  /// In fr, this message translates to:
  /// **'{plate} passe en tête'**
  String agentEnsuiteTete(String plate);

  /// D3 : le suivant avance
  ///
  /// In fr, this message translates to:
  /// **'{plate} avance d\'une place'**
  String agentEnsuiteAvance(String plate);

  /// D3 : dernier de la file
  ///
  /// In fr, this message translates to:
  /// **'Aucun louage derrière'**
  String get agentEnsuiteAucun;

  /// D3 : libellé
  ///
  /// In fr, this message translates to:
  /// **'Chauffeur prévenu'**
  String get agentRowChauffeurPrevenu;

  /// D3 : le chauffeur voit le retrait dans l'app
  ///
  /// In fr, this message translates to:
  /// **'Oui · {nom}'**
  String agentChauffeurPrevenuOui(String nom);

  /// D3 : louage sans compte chauffeur
  ///
  /// In fr, this message translates to:
  /// **'Non (sans compte)'**
  String get agentChauffeurPrevenuNon;

  /// D3 : avertissement
  ///
  /// In fr, this message translates to:
  /// **'Le louage sort de la file tout de suite. Ses réservations non scannées sont annulées et les voyageurs reçoivent une notification.'**
  String get agentRetirerTexte;

  /// D3 : bouton texte
  ///
  /// In fr, this message translates to:
  /// **'Garder dans la file'**
  String get agentGarder;

  /// Snackbar après retirer_louage
  ///
  /// In fr, this message translates to:
  /// **'{plate} a été retiré de la file.'**
  String agentLouageRetire(String plate);

  /// D2 : chiffre actuel (majuscules en FR)
  ///
  /// In fr, this message translates to:
  /// **'Dans l\'app'**
  String get agentDansLApp;

  /// D2 : chiffre saisi (majuscules en FR)
  ///
  /// In fr, this message translates to:
  /// **'Compté sur place'**
  String get agentCompteSurPlace;

  /// D2 : aide sous le compteur
  ///
  /// In fr, this message translates to:
  /// **'{min, plural, =0{Comptez les voyageurs assis dans le louage.} =1{Comptez les voyageurs assis dans le louage. Minimum 1 : une réservation est déjà comptée.} other{Comptez les voyageurs assis dans le louage. Minimum {min} : {min} réservations sont déjà comptées.}}'**
  String agentCorrigerAide(int min);

  /// D2 : bouton principal
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer ⁦{places}/{capacite}⁩'**
  String agentEnregistrer(int places, int capacite);

  /// Snackbar après corriger_places
  ///
  /// In fr, this message translates to:
  /// **'Places corrigées : ⁦{places}/{capacite}⁩.'**
  String agentPlacesCorrigees(int places, int capacite);

  /// D2 : la tête a changé
  ///
  /// In fr, this message translates to:
  /// **'Ce louage n\'est plus en tête'**
  String get agentPlusEnTeteTitre;

  /// D2 : la tête a changé
  ///
  /// In fr, this message translates to:
  /// **'Il est parti ou a été retiré de la file.'**
  String get agentPlusEnTeteTexte;

  /// D2 : bouton
  ///
  /// In fr, this message translates to:
  /// **'Retour à la file'**
  String get agentRetourFile;

  /// Refus agent : ACCES_REFUSE
  ///
  /// In fr, this message translates to:
  /// **'Ce louage n\'est pas sur votre ligne.'**
  String get agentErrAccesRefuse;

  /// Refus agent : PASSAGE_DEJA_TERMINE
  ///
  /// In fr, this message translates to:
  /// **'Ce louage n\'est plus dans la file.'**
  String get agentErrPassageDejaTermine;

  /// Refus agent : LOUAGE_PAS_EN_TETE
  ///
  /// In fr, this message translates to:
  /// **'Ce louage n\'est pas en tête de la file.'**
  String get agentErrLouagePasEnTete;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

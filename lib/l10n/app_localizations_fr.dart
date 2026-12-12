// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get navHome => 'Accueil';

  @override
  String get navDashboard => 'Tableau';

  @override
  String get navFamily => 'Famille';

  @override
  String get navPlanner => 'Agenda';

  @override
  String get navProfile => 'Profil';

  @override
  String get commonToday => 'Aujourd\'hui';

  @override
  String get commonTomorrow => 'Demain';

  @override
  String get commonOverdue => 'En retard';

  @override
  String get statusUpcoming => 'À venir';

  @override
  String get statusPaidRecorded => 'Payée · enregistrée';

  @override
  String get statusOverdue => 'En retard';

  @override
  String get statusReview => 'À vérifier';

  @override
  String get statusManual => 'Manuel';

  @override
  String get serviceElectricity => 'Électricité';

  @override
  String get serviceWater => 'Eau';

  @override
  String get serviceGas => 'Gaz';

  @override
  String get serviceRent => 'Loyer';

  @override
  String get serviceHousingInstallments => 'Échéances logement';

  @override
  String get recurrenceMonthly => 'Mensuelle';

  @override
  String get recurrenceQuarterly => 'Trimestrielle';

  @override
  String get recurrenceYearly => 'Annuelle';

  @override
  String get validationEmailOrPhone =>
      'Veuillez saisir votre e-mail ou téléphone.';

  @override
  String get validationPassword => 'Veuillez saisir votre mot de passe.';

  @override
  String get validationFullName => 'Veuillez saisir votre nom complet.';

  @override
  String get validationPasswordRule =>
      'Au moins 8 caractères, dont une lettre et un chiffre.';

  @override
  String get validationPasswordsMismatch =>
      'Les mots de passe ne correspondent pas.';

  @override
  String get validationEmail => 'Saisissez une adresse e-mail valide.';

  @override
  String get validationAmount => 'Saisissez un montant supérieur à 0 DZD.';

  @override
  String get validationBillName => 'Saisissez un nom de facture.';

  @override
  String get authLogIn => 'Se connecter';

  @override
  String get authEmailOrPhone => 'E-mail ou téléphone';

  @override
  String get authPassword => 'Mot de passe';

  @override
  String get welcomeHeadline =>
      'Un peu plus de calme.\nBeaucoup plus de foyer.';

  @override
  String get welcomeIntro =>
      'Factures, projets de famille et dépenses du quotidien. Un seul endroit bienveillant pour faire avancer votre foyer ensemble.';

  @override
  String get welcomeSharedSense => 'UN FOYER PARTAGÉ';

  @override
  String get welcomeLessToKeep => 'Moins de choses en tête.';

  @override
  String get welcomeBetterTogether => 'Mieux, ensemble.';

  @override
  String get welcomeLittleThings => 'Les petites choses, réglées.';

  @override
  String get welcomeClearBills =>
      'Des factures claires. Des responsabilités partagées.';

  @override
  String get welcomeGetStarted => 'Commencer';

  @override
  String get welcomeTagline => 'Votre foyer, mieux organisé.';

  @override
  String get loginWelcomeBack => 'Bon retour';

  @override
  String loginWelcomeBackName(String name) {
    return 'Bon retour\n$name';
  }

  @override
  String get loginSubtitle =>
      'Un endroit familier pour tout ce qui touche au foyer.';

  @override
  String get loginForgotPassword => 'Mot de passe oublié ?';

  @override
  String get loginCreateAccountLink => 'Nouveau sur Darna ? Créer un compte';

  @override
  String get loginPrivacyTitle => 'Votre foyer, vos informations';

  @override
  String get loginPrivacyBody =>
      'Suivez vos finances sans connecter de compte bancaire. Darna ne déplace jamais votre argent.';

  @override
  String get registerEyebrow => 'CRÉER VOTRE COMPTE';

  @override
  String get registerTitle => 'Faites place\nau calme';

  @override
  String get registerSubtitle =>
      'Commencez par vous. Invitez votre foyer quand vous serez prêt.';

  @override
  String get registerFullName => 'Nom complet';

  @override
  String get registerConfirmPassword => 'Confirmer le mot de passe';

  @override
  String get registerTerms =>
      'En créant un compte, vous acceptez les Conditions d\'utilisation et la Politique de confidentialité. Retrouvez-les dans Paramètres → Confidentialité et compte.';

  @override
  String get registerLoginLink => 'Déjà sur Darna ? Se connecter';

  @override
  String get registerCreateAccount => 'Créer un compte';

  @override
  String get forgotEyebrow => 'RÉCUPÉRATION DU COMPTE';

  @override
  String get forgotTitle => 'Retrouvons l\'accès à votre compte';

  @override
  String get forgotSubtitle =>
      'Saisissez l\'e-mail de votre compte. Nous vous enverrons les instructions pour réinitialiser votre mot de passe.';

  @override
  String get forgotEmailLabel => 'Adresse e-mail';

  @override
  String get forgotSend => 'Envoyer les instructions';

  @override
  String get forgotCheckInbox => 'Consultez votre boîte mail';

  @override
  String forgotRequestedFor(String email) {
    return 'Les instructions ont été demandées pour $email. Si un compte existe, vous recevrez un e-mail sous peu.';
  }

  @override
  String get forgotOpenLink =>
      'Ouvrez le lien sécurisé reçu par e-mail pour choisir un nouveau mot de passe, puis revenez à la connexion.';

  @override
  String get forgotBackToLogin => 'Retour à la connexion';

  @override
  String get forgotNoEmail =>
      'Pas d\'e-mail ? Vérifiez vos spams ou renvoyez les instructions après 60 secondes.';

  @override
  String get homeGoodMorning => 'Bonjour,';

  @override
  String get homeReminders => 'Rappels';

  @override
  String get homeAllCaughtUp => 'Tout est à jour.';

  @override
  String homeTaskSubtitle(String when, String who, String category) {
    return '$when · $who · Foyer : $category';
  }

  @override
  String homeBillOverdue(String title) {
    return '$title est en retard';
  }

  @override
  String homeBillDueToday(String title) {
    return '$title à payer aujourd\'hui';
  }

  @override
  String homeBillDueTomorrow(String title) {
    return '$title à payer demain';
  }

  @override
  String homeBillDueInDays(String title, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$title à payer dans $days jours',
      one: '$title à payer dans 1 jour',
    );
    return '$_temp0';
  }

  @override
  String homeTaskOverdue(String date, String who) {
    return 'En retard · $date · $who';
  }

  @override
  String homeTaskToday(String who) {
    return 'Aujourd\'hui · $who';
  }

  @override
  String get homeNextUpToday => 'PROCHAINE · AUJOURD\'HUI';

  @override
  String get homeNextUpTomorrow => 'PROCHAINE · DEMAIN';

  @override
  String homeNextUpInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'PROCHAINE · DANS $days JOURS',
      one: 'PROCHAINE · DANS 1 JOUR',
    );
    return '$_temp0';
  }

  @override
  String homeBillDueOn(String title, String date) {
    return '$title : échéance le $date';
  }

  @override
  String homeIsOnIt(String name) {
    return '$name s\'en occupe';
  }

  @override
  String get homeReviewBill => 'Voir la facture';

  @override
  String get homeYourServices => 'Vos services';

  @override
  String get homeAllBills => 'Toutes les factures';

  @override
  String get homeHousingShort => 'Échéances\nlogement';

  @override
  String get homeAddObligation => 'Ajouter une charge';

  @override
  String get homeQuickAccess => 'Accès rapide';

  @override
  String get homeFamilySpace => 'Espace famille';

  @override
  String get homeTodoList => 'À faire';

  @override
  String get homeSalary => 'Répartition\ndu salaire';

  @override
  String get homeDontForget => 'N\'oubliez pas';

  @override
  String get homePlannerLink => 'Agenda →';

  @override
  String billsEyebrow(String month) {
    return '$month · DZD';
  }

  @override
  String get billsTitle => 'Toutes les factures';

  @override
  String get billsFindBill => 'Trouver une facture';

  @override
  String get billsSearchHint => 'Service ou nom de la facture';

  @override
  String get billsFilterAll => 'Toutes';

  @override
  String get billsFilterUpcoming => 'À venir';

  @override
  String get billsFilterPaid => 'Payées';

  @override
  String get billsFilterOverdue => 'En retard';

  @override
  String get billsNoneYet => 'Aucune facture pour l\'instant.';

  @override
  String billsNoMatch(String query) {
    return 'Aucune facture ne correspond à « $query »';
  }

  @override
  String get billsUtilities => 'Services publics';

  @override
  String get billsHomeObligations => 'Charges du foyer';

  @override
  String get billsStatusDisclaimer =>
      'Le statut de paiement reflète les enregistrements de votre foyer, pas une confirmation du fournisseur.';

  @override
  String billsMonthTotal(String month, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Total $month · $count factures',
      one: 'Total $month · 1 facture',
    );
    return '$_temp0';
  }

  @override
  String billsUnpaidCount(int count) {
    return 'Impayées · $count';
  }

  @override
  String billsPaidCount(int count) {
    return 'Payées · $count';
  }

  @override
  String get billsAddBill => 'Ajouter une facture';

  @override
  String get addBillEyebrow => 'CONFIGURER LE SERVICE · 2 SUR 2';

  @override
  String addBillTitle(String service) {
    return 'Nouvelle facture · $service';
  }

  @override
  String get addBillVariableUnpaid => 'Montant variable · impayée';

  @override
  String get addBillFixedUnpaid => 'Montant fixe · impayée';

  @override
  String addBillDueResponsible(String date, String name) {
    return 'Échéance $date · $name s\'en occupe';
  }

  @override
  String get addBillThisBillCaption => 'DZD · cette facture';

  @override
  String get addBillName => 'Nom de la facture';

  @override
  String get addBillProvider => 'Fournisseur · facultatif';

  @override
  String get addBillReference => 'Compte / référence · facultatif';

  @override
  String get addBillExpected => 'Prévu · DZD';

  @override
  String get addBillThisBill => 'Cette facture · DZD';

  @override
  String get addBillAmount => 'Montant · DZD';

  @override
  String get addBillRecurrence => 'Récurrence';

  @override
  String get addBillDueDate => 'Date d\'échéance';

  @override
  String get addBillReminder => 'Rappel';

  @override
  String get addBillDefaultReminder => '2 jours avant · 9 h 00';

  @override
  String get addBillResponsible => 'Membre responsable';

  @override
  String get addBillNotes => 'Notes · facultatif';

  @override
  String get addBillVariableHelp =>
      'Les services publics varient chaque mois. Le montant prévu est une estimation ; le montant réel est utilisé pour cette facture. Saisissez le montant de la prochaine facture à sa réception.';

  @override
  String get addBillFixedHelp =>
      'Les charges fixes reviennent avec le même montant. Vous pourrez le modifier s\'il change.';

  @override
  String get addBillRecordTitle =>
      'Votre enregistrement, pas un paiement au fournisseur';

  @override
  String get addBillRecordBody =>
      'Enregistrez cette facture dans votre foyer. Vous pourrez noter un paiement externe plus tard. Aucun argent ne passe par Darna.';

  @override
  String get addBillSave => 'Enregistrer la facture';

  @override
  String get billDetailsCurrentBill => 'Facture actuelle';

  @override
  String billDetailsDue(String date) {
    return 'Échéance le $date';
  }

  @override
  String billDetailsRecurrenceDay(String recurrence, int day) {
    return '$recurrence · le $day';
  }

  @override
  String get billDetailsReviewAlert => 'Voir l\'alerte';

  @override
  String get billDetailsUnpaidUpcoming => 'Impayée · à venir';

  @override
  String get billDetailsUnpaidOverdue => 'Impayée · en retard';

  @override
  String get billDetailsProvider => 'Fournisseur';

  @override
  String get billDetailsReference => 'Référence';

  @override
  String get billDetailsRecurrence => 'Récurrence';

  @override
  String get billDetailsInstallments => 'Échéances';

  @override
  String billDetailsInstallmentsRecorded(int paid, int total) {
    return '$paid échéances enregistrées sur $total';
  }

  @override
  String get billDetailsNotes => 'Notes';

  @override
  String get billDetailsHistory => 'Historique récent';

  @override
  String get billDetailsShowLess => 'Voir moins';

  @override
  String get billDetailsViewHistory => 'Voir l\'historique';

  @override
  String get billDetailsNoPayments => 'Aucun paiement enregistré.';

  @override
  String billDetailsHistoryRow(String date, String name) {
    return '$date · Payée · $name';
  }

  @override
  String get billDetailsAverage => 'Moyenne sur 3 mois';

  @override
  String billDetailsNextOccurrence(String date) {
    return 'Prochaine échéance · $date';
  }

  @override
  String billDetailsExpectedAround(String amount) {
    return 'Environ $amount prévus. Saisissez le montant réel à la réception de la facture.';
  }

  @override
  String billDetailsSameAmount(String amount) {
    return 'Même montant : $amount.';
  }

  @override
  String get billDetailsWorthALook => 'À vérifier';

  @override
  String billDetailsHigherThanUsual(String amount) {
    return '$amount de plus que d\'habitude';
  }

  @override
  String billDetailsComparedWithAverage(int percent, String average) {
    return '+$percent % par rapport à votre moyenne de $average. Un changement de consommation ou de tarif peut l\'expliquer.';
  }

  @override
  String get billDetailsWhoTakesCare => 'Qui s\'en occupe ?';

  @override
  String get billDetailsAssign => 'Attribuer';

  @override
  String billDetailsResponsibleDue(String date) {
    return 'Responsable · échéance le $date';
  }

  @override
  String get billDetailsReminderOn => 'Rappel activé';

  @override
  String billDetailsReminderWhen(String date) {
    return '$date · 9 h 00 · Modifier le rappel';
  }

  @override
  String get billDetailsRecordingNotPaying => 'Enregistrer n\'est pas payer';

  @override
  String get billDetailsRecordingBody =>
      'Enregistrer un paiement ne paie pas le fournisseur. Payez d\'abord par vos moyens habituels, puis ajoutez votre enregistrement ici.';

  @override
  String get billDetailsEditBill => 'Modifier la facture';

  @override
  String get billDetailsMarkAsPaid => 'Marquer comme payée';

  @override
  String get paymentRecorded => 'Paiement enregistré';

  @override
  String get settingsEyebrow => 'PARAMÈTRES';

  @override
  String get settingsTitle => 'Faites comme chez vous';

  @override
  String get settingsNudge => 'Un petit rappel';

  @override
  String get settingsBillReminders => 'Rappels de factures';

  @override
  String get settingsBillRemindersSub => 'Activés · 2 jours avant, 9 h 00';

  @override
  String get settingsFamilyAssignments => 'Attributions familiales';

  @override
  String get settingsFamilyAssignmentsSub =>
      'Quand une responsabilité est partagée';

  @override
  String get settingsTasksEvents => 'Tâches et événements';

  @override
  String get settingsTasksEventsSub => 'À l\'heure de votre choix';

  @override
  String get settingsWeeklySummary => 'Résumé hebdomadaire du foyer';

  @override
  String get settingsWeeklySummarySub => 'Un aperçu tranquille le dimanche';

  @override
  String get settingsReminderTime => 'Heure de rappel par défaut';

  @override
  String get settingsReminderTimeSub => '9 h 00 · Afrique/Alger';

  @override
  String get settingsPreferences => 'Vos préférences';

  @override
  String get settingsCurrency => 'Devise et région';

  @override
  String get settingsCurrencySub => 'DZD · Algérie';

  @override
  String get settingsLanguage => 'Langue';

  @override
  String get settingsLanguagePhone => 'Langue du téléphone';

  @override
  String get settingsChooseLanguage => 'Choisir une langue';

  @override
  String get settingsPrivacyAccount => 'Confidentialité et compte';

  @override
  String get settingsPrivacyData => 'Confidentialité et données';

  @override
  String get settingsPrivacyDataSub => 'Vos données, votre contrôle';

  @override
  String get settingsSecurity => 'Sécurité du compte';

  @override
  String get settingsSecuritySub => 'Mot de passe et aide à la connexion';

  @override
  String get settingsHelp => 'Aide et assistance';

  @override
  String get settingsHelpSub => 'Guides, contact et avis';

  @override
  String get settingsTerms => 'Conditions d\'utilisation';

  @override
  String get settingsTermsSub => 'Comment fonctionne Darna';

  @override
  String get settingsLogOut => 'Se déconnecter';

  @override
  String get settingsFooter =>
      'Darna v1.0 · Saisi par vous, partagé avec le foyer.';

  @override
  String get messageBillUpdated => 'Facture mise à jour';

  @override
  String get messageResponsibilityAssigned => 'Responsabilité attribuée';

  @override
  String get messageSalaryComingSoon =>
      'La répartition du salaire arrivera après le MVP.';

  @override
  String get messageHelpComingSoon => 'L\'aide arrivera après le MVP.';

  @override
  String get messageComingSoon => 'Cette fonction arrivera après le MVP.';

  @override
  String get billDetailsDeleteBill => 'Supprimer la facture';

  @override
  String deleteBillTitle(String bill) {
    return 'Supprimer $bill ?';
  }

  @override
  String get deleteBillBody =>
      'La facture et son historique de paiements seront supprimés de ce téléphone. Cette action est définitive.';

  @override
  String messageBillDeleted(String bill) {
    return '$bill supprimée';
  }

  @override
  String deleteTaskTitle(String task) {
    return 'Supprimer « $task » ?';
  }

  @override
  String get deleteTaskBody =>
      'La tâche sera supprimée de ce téléphone. Cette action est définitive.';

  @override
  String messageTaskDeleted(String task) {
    return '« $task » supprimée';
  }

  @override
  String get deleteTaskTooltip => 'Supprimer la tâche';

  @override
  String get deleteConfirm => 'Supprimer';

  @override
  String get deleteKeep => 'Garder';

  @override
  String get messageRemindersComingSoon =>
      'Les rappels de factures arriveront après le MVP.';

  @override
  String get messageProfileSaved => 'Profil enregistré';

  @override
  String get logOutTitle => 'Se déconnecter de Darna ?';

  @override
  String get logOutBody =>
      'Les données de votre foyer sont enregistrées. Vous pouvez vous reconnecter à tout moment.';

  @override
  String get logOutStay => 'Rester sur Darna';

  @override
  String get categoryTask => 'Tâche';

  @override
  String get categoryEvent => 'Événement';

  @override
  String get categoryPurchase => 'Achat';

  @override
  String get categoryBill => 'Facture';

  @override
  String get roleOwner => 'Responsable du foyer';

  @override
  String get roleAdmin => 'Administrateur';

  @override
  String get roleMember => 'Membre';

  @override
  String get commonUpcoming => 'À venir';

  @override
  String get commonCompleted => 'Terminées';

  @override
  String get commonSave => 'Enregistrer';

  @override
  String get commonCancel => 'Annuler';

  @override
  String get commonEmail => 'E-mail';

  @override
  String get commonPhone => 'Téléphone';

  @override
  String get commonYou => 'Vous';

  @override
  String get commonPaid => 'Payée';

  @override
  String get commonUnpaid => 'Impayée';

  @override
  String get commonOpen => 'À faire';

  @override
  String get commonDone => 'Fait';

  @override
  String get commonType => 'Type';

  @override
  String get commonDate => 'Date';

  @override
  String get commonNotes => 'Notes';

  @override
  String get commonAssignee => 'Responsable';

  @override
  String get commonDue => 'Échéance';

  @override
  String get commonResponsible => 'Responsable';

  @override
  String get commonRepeats => 'Récurrence';

  @override
  String commonBillCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count factures',
      one: '1 facture',
    );
    return '$_temp0';
  }

  @override
  String commonTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tâches',
      one: '1 tâche',
    );
    return '$_temp0';
  }

  @override
  String get validationTaskTitle => 'Donnez un titre à la tâche.';

  @override
  String get validationName => 'Saisissez son nom.';

  @override
  String get validationYourName => 'Saisissez votre nom.';

  @override
  String get validationAlreadyMember =>
      'Cette personne fait déjà partie du foyer.';

  @override
  String get validationEmailTaken => 'Cet e-mail appartient à un autre membre.';

  @override
  String get chooseEyebrow => 'AJOUTER UNE CHARGE · 1 SUR 2';

  @override
  String get chooseTitle => 'Qu\'ajoutons-nous ?';

  @override
  String get chooseSubtitle =>
      'Choisissez un service. Nous ne gardons que les détails utiles.';

  @override
  String get chooseVariable => 'Montant variable · récurrent ou ponctuel';

  @override
  String get chooseFixedRecurring => 'Montant fixe · récurrent';

  @override
  String get chooseFixedPlan => 'Montant fixe · échéancier';

  @override
  String get chooseMadeFor => 'Pensé pour votre foyer';

  @override
  String get chooseMadeForBody =>
      'Ajouter un service crée seulement un suivi. Aucune connexion de compte ni aucun paiement n\'est nécessaire.';

  @override
  String get billCreatedEyebrow => 'FACTURE ENREGISTRÉE';

  @override
  String get billCreatedTitle => 'Une chose de moins à retenir';

  @override
  String billCreatedOnList(String title) {
    return '$title est sur la liste.';
  }

  @override
  String get billCreatedHouseholdSees =>
      'Votre foyer voit la facture et qui s\'en occupe.';

  @override
  String billCreatedSavedTo(String month) {
    return 'Enregistrée dans $month';
  }

  @override
  String billCreatedSummary(
    String bills,
    String total,
    String paid,
    String remaining,
  ) {
    return '$bills · $total au total. $paid enregistrés comme payés ; $remaining restent impayés.';
  }

  @override
  String get billCreatedViewDetails => 'Voir la facture';

  @override
  String get billCreatedBackToAll => 'Retour aux factures';

  @override
  String editBillEyebrow(String month) {
    return 'MODIFIER LA FACTURE · $month';
  }

  @override
  String editBillTitle(String service) {
    return 'Modifier · $service';
  }

  @override
  String editBillDue(String date) {
    return 'Échéance $date';
  }

  @override
  String editBillDueAverage(String date, String average) {
    return 'Échéance $date · moyenne récente $average';
  }

  @override
  String editBillMonthPaid(String month) {
    return '$month · payée';
  }

  @override
  String editBillVariableAmount(String service) {
    return '$service · montant variable';
  }

  @override
  String editBillFixedAmount(String service) {
    return '$service · montant fixe';
  }

  @override
  String get editBillFootnote =>
      'Les modifications ne changent que cet enregistrement. Retour garde la facture telle quelle.';

  @override
  String get editBillSave => 'Enregistrer les modifications';

  @override
  String get payFootnote =>
      'La confirmation revient à la facture avec ce paiement enregistré.';

  @override
  String get payTitle => 'Enregistrer un paiement';

  @override
  String get payTheProvider => 'le fournisseur';

  @override
  String get payAlreadyPaid => 'Déjà payé en dehors de Darna ?';

  @override
  String payTrackingOnly(String provider) {
    return 'Cela met seulement à jour le suivi de votre foyer. Darna n\'envoie pas d\'argent et ne paie pas $provider.';
  }

  @override
  String get payAmountPaid => 'Montant payé à l’extérieur · DZD';

  @override
  String get payProviderReference => 'Référence fournisseur';

  @override
  String get payDate => 'Date du paiement';

  @override
  String get payRecordedBy => 'Enregistré par';

  @override
  String get payNote => 'Note / reçu externe · facultatif';

  @override
  String get payNoteHint => 'ex. Payé à la poste';

  @override
  String get payAfterConfirm => 'Après confirmation';

  @override
  String payBillPaidRecorded(String title) {
    return '$title · Payée · enregistrée';
  }

  @override
  String payMonthPaid(String month, int count, int total) {
    return '$month payées · $count sur $total';
  }

  @override
  String payMonthUnpaid(String month, int count, int total) {
    return '$month impayées · $count sur $total';
  }

  @override
  String get payReminderStops =>
      'Le rappel de cette facture s\'arrêtera. Le paiement est ajouté à son historique.';

  @override
  String get payConfirm => 'Confirmer l\'enregistrement';

  @override
  String get dashTitle => 'Vue d\'ensemble';

  @override
  String get dashRemaining => 'Reste à enregistrer ce mois-ci';

  @override
  String dashPaidBills(String bills) {
    return 'Payées · $bills';
  }

  @override
  String dashUnpaidBills(String bills) {
    return 'Impayées · $bills';
  }

  @override
  String dashPercentPaid(int percent, String total) {
    return '$percent % de $total enregistrés comme payés';
  }

  @override
  String get dashMonthlyPayments => 'Paiements mensuels';

  @override
  String get dashRecordedSoFar => 'Enregistré ce mois-ci';

  @override
  String dashPaymentsRecorded(int count) {
    return 'Paiements enregistrés · $count';
  }

  @override
  String get dashStillToRecord => 'Reste à enregistrer';

  @override
  String dashInProgress(String month, String date) {
    return '¹ $month est en cours, jusqu’au $date.  ·  Paiements que vous avez saisis, pas des opérations bancaires.';
  }

  @override
  String dashInstallmentNote(int paid, int total, int left) {
    return '$paid paiements enregistrés sur $total · encore $left.';
  }

  @override
  String dashNextDate(String date) {
    return ' Prochaine : $date.';
  }

  @override
  String get dashHomeStep => 'Un foyer, pas à pas';

  @override
  String dashPaidToward(String total) {
    return 'Payé sur $total';
  }

  @override
  String get dashRemainingShort => 'Reste';

  @override
  String get dashNextDue => 'Prochaines échéances';

  @override
  String get dashAllPaid =>
      'Toutes les factures du mois sont enregistrées comme payées.';

  @override
  String get dashViewDetails => 'Voir le détail financier';

  @override
  String get finIntro =>
      'Une vue claire de ce qui est prévu, dû et déjà enregistré.';

  @override
  String get finTitle => 'Détail financier';

  @override
  String get finSalary => 'Répartition du salaire';

  @override
  String get finPlan => 'Votre plan mensuel';

  @override
  String get finPreview => 'Aperçu · après le MVP';

  @override
  String get finIncome => 'Revenu · saisi par vous';

  @override
  String get finAllocated => 'Budget réparti';

  @override
  String get finUnallocated => 'Non réparti';

  @override
  String finAllocatedOf(String allocated, String income) {
    return '$allocated répartis sur $income';
  }

  @override
  String finObligations(String month) {
    return 'Charges de $month';
  }

  @override
  String finUtilities(String bills) {
    return 'Services publics · $bills';
  }

  @override
  String finRent(String bills) {
    return 'Loyer · $bills';
  }

  @override
  String finHousing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Logement · $count échéances',
      one: 'Logement · 1 échéance',
    );
    return '$_temp0';
  }

  @override
  String finTotal(String bills) {
    return 'Total · $bills';
  }

  @override
  String finPaidOf(int count, int total) {
    return 'Payées · $count sur $total';
  }

  @override
  String finUnpaidOf(int count, int total) {
    return 'Impayées · $count sur $total';
  }

  @override
  String get finViewAll => 'Voir toutes les factures';

  @override
  String finThrough(String date) {
    return 'Jusqu\'au $date';
  }

  @override
  String get finSpending => 'Dépenses enregistrées';

  @override
  String get finNoPayments => 'Aucun paiement enregistré ce mois-ci';

  @override
  String finPaidOn(String title, String date) {
    return '$title · payée le $date';
  }

  @override
  String finTotalThrough(String date) {
    return 'Total jusqu\'au $date';
  }

  @override
  String get finPlannedNotSpent => 'Prévu n\'est pas dépensé';

  @override
  String get finPlannedBody =>
      'Les budgets sont vos propres répartitions. Les dépenses ne comptent que les paiements saisis ; les factures à venir ne sont pas comptées.';

  @override
  String get assignWhoCanHelp => 'Qui peut aider ?';

  @override
  String get assignWhatNeedsHand => 'De quoi s\'agit-il ?';

  @override
  String assignWorkload(String bills, String tasks) {
    return '$bills à venir · $tasks';
  }

  @override
  String assignYouWorkload(String load) {
    return 'Vous · $load';
  }

  @override
  String get assignAllPaid =>
      'Toutes les factures sont déjà enregistrées comme payées.';

  @override
  String get assignChooseBill => 'Choisir la facture';

  @override
  String assignWillSee(String name) {
    return '$name verra cette attribution';
  }

  @override
  String assignAlreadyResponsible(String name, String bill) {
    return '$name s\'occupe déjà de $bill.';
  }

  @override
  String assignMoves(String bill, String from, String to) {
    return '$bill passe de $from à $to. Le montant et l\'échéance restent les mêmes. Aucun paiement n\'est effectué.';
  }

  @override
  String get assignWhatToBuy => 'Quoi acheter';

  @override
  String get assignHintPurchase => 'ex. Pain et lait';

  @override
  String get assignHintTask => 'ex. Appeler le plombier';

  @override
  String get assignDeadline => 'Date limite';

  @override
  String get assignNote => 'Note · facultatif';

  @override
  String get assignPurchaseAppears =>
      'L\'achat apparaît dans sa liste. Aucun argent ne bouge.';

  @override
  String get assignTaskAppears =>
      'La tâche apparaît dans sa liste. Aucun argent ne bouge.';

  @override
  String get assignTitle => 'Partager une responsabilité';

  @override
  String get assignSubtitle =>
      'Un petit coup de main allège la journée de tous.';

  @override
  String assignAssigningTo(String name) {
    return 'Attribution à $name';
  }

  @override
  String get assignConfirm => 'Confirmer l\'attribution';

  @override
  String memberSummary(String bills, String pending) {
    return '$bills · $pending';
  }

  @override
  String memberPendingTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tâches en attente',
      one: '1 tâche en attente',
    );
    return '$_temp0';
  }

  @override
  String get memberPending => 'En attente';

  @override
  String memberNothingPending(String name) {
    return 'Rien en attente pour $name.';
  }

  @override
  String get memberNoCompleted => 'Aucune tâche terminée pour le moment.';

  @override
  String get memberYourShare => 'Votre part du foyer.';

  @override
  String memberThanks(String name) {
    return 'Merci pour ton aide, $name.';
  }

  @override
  String memberNext(String date) {
    return 'Prochaine : $date';
  }

  @override
  String get memberAssignedBills => 'Factures attribuées';

  @override
  String memberNoBills(String name) {
    return 'Aucune facture attribuée à $name.';
  }

  @override
  String memberStillToRecord(int count) {
    return '$count à enregistrer';
  }

  @override
  String memberCompletedOn(String date) {
    return 'Terminée le $date';
  }

  @override
  String get memberLinkedPurchases => 'Achats liés';

  @override
  String memberNoPurchases(String name) {
    return 'Aucun achat attribué à $name. Vous pouvez partager une course depuis l\'Espace famille.';
  }

  @override
  String get memberAssignAnother => 'Attribuer une autre responsabilité';

  @override
  String familyMemberCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count membres',
      one: '1 membre',
    );
    return '$_temp0';
  }

  @override
  String familyPendingCount(int count) {
    return ' · $count en attente';
  }

  @override
  String get familyEyebrow => 'ESPACE FAMILLE';

  @override
  String get familyTagline => 'Un foyer partagé. Un peu d\'entraide.';

  @override
  String get familyInviteButton => '+ Inviter';

  @override
  String get familyAllRecorded =>
      'Toutes les factures du mois sont enregistrées. Bel esprit d’équipe.';

  @override
  String familyCouldSomeoneHelp(String title, String date, String name) {
    return '$title arrive à échéance le $date. Quelqu\'un peut-il aider $name cette semaine ?';
  }

  @override
  String get familyThisWeek => 'Cette semaine, ensemble';

  @override
  String get familyBillsToRecord => 'Factures à enregistrer';

  @override
  String get familyOpenTasks => 'Tâches ouvertes';

  @override
  String get familyThisWeekFooter => 'cette semaine';

  @override
  String get familyAssign => 'Attribuer une responsabilité';

  @override
  String get familyMembers => 'Membres';

  @override
  String get familyInvite => 'Inviter';

  @override
  String familyInvitationPending(String code) {
    return 'Invitation en attente · $code';
  }

  @override
  String get familyWhoTakesCare => 'Qui s\'occupe de quoi ?';

  @override
  String get familyAllPaid =>
      'Toutes les factures sont enregistrées comme payées.';

  @override
  String familyPaidLine(String title, String amount, String name, String date) {
    return '$title · $amount · $name · paiement ajouté le $date';
  }

  @override
  String get familyLittleThings => 'Les petites choses, partagées';

  @override
  String get familyNothingOpen => 'Rien à faire. Profitez du calme.';

  @override
  String familyWhenToday(String date) {
    return 'Aujourd\'hui · $date';
  }

  @override
  String familyWhenTomorrow(String date) {
    return 'Demain · $date';
  }

  @override
  String familyWhenOverdue(String date) {
    return 'En retard · $date';
  }

  @override
  String get inviteIntro =>
      'Invitez une personne de confiance à voir les factures, projets et responsabilités du foyer.';

  @override
  String get inviteName => 'Nom du membre';

  @override
  String get inviteSend => 'Créer l’invitation';

  @override
  String get inviteBackToFamily => 'Retour à l\'Espace famille';

  @override
  String inviteTo(String household) {
    return 'Inviter dans $household';
  }

  @override
  String get inviteTitle => 'Un foyer se partage';

  @override
  String get inviteRole => 'Rôle';

  @override
  String get inviteRoleMember => 'Membre du foyer';

  @override
  String get inviteRoleAdmin => 'Administrateur · gère les membres';

  @override
  String get inviteWhatTheySee => 'Ce qu’il ou elle verra';

  @override
  String get inviteWhatTheySeeBody =>
      'Les membres voient les données partagées du foyer, ajoutent des tâches et enregistrent des paiements externes. Aucune donnée bancaire n’est connectée.';

  @override
  String get inviteSent => 'Invitation créée';

  @override
  String get invitePendingAcceptance => 'En attente d\'acceptation';

  @override
  String inviteShareCode(String code) {
    return 'Partagez ce code : $code';
  }

  @override
  String invitePlaceAtHome(String name) {
    return 'Une place au foyer pour $name.';
  }

  @override
  String inviteSentBody(String name) {
    return 'Envoyez ce code à $name, par exemple sur WhatsApp. Cette personne le saisit dans Espace famille › Rejoindre un foyer et apparaît ici une fois inscrite. Le code ne sert qu’une fois.';
  }

  @override
  String get inviteShareButton => 'Partager le code';

  @override
  String get inviteCopyButton => 'Copier le code';

  @override
  String get messageInviteCopied => 'Code d’invitation copié';

  @override
  String get inviteShareSubject => 'Rejoignez notre foyer sur Darna';

  @override
  String inviteShareMessage(String name, String household, String code) {
    return 'Bonjour $name ! Rejoignez notre foyer « $household » sur Darna : ouvrez l’application, allez dans Espace famille › Rejoindre un foyer et saisissez le code $code. Le code ne sert qu’une fois.';
  }

  @override
  String get inviteStatus => 'Statut de l\'invitation';

  @override
  String get calBillBadge => 'FACTURE';

  @override
  String get calPaidBadge => 'PAYÉE';

  @override
  String calBillDue(String title) {
    return '$title à payer';
  }

  @override
  String calBillPaid(String title) {
    return '$title payée';
  }

  @override
  String get calEyebrow => 'AGENDA DU FOYER';

  @override
  String get calTitle => 'De la place pour tout';

  @override
  String get calWeekdays => 'L,M,M,J,V,S,D';

  @override
  String calLegendToday(String date) {
    return 'Encadré : aujourd\'hui, $date';
  }

  @override
  String get calLegendDot => 'Point : activité';

  @override
  String get calTodaySuffix => ' · Aujourd\'hui';

  @override
  String calNothingPlanned(String date) {
    return 'Rien de prévu le $date.';
  }

  @override
  String get calComingUp => 'À venir';

  @override
  String get calNothingElse => 'Rien d’autre à venir. Profitez du calme.';

  @override
  String get calAddEvent => 'Ajouter un événement';

  @override
  String createEyebrow(String household) {
    return '$household · AGENDA';
  }

  @override
  String get createTitle => 'Créer une tâche';

  @override
  String get createFieldTitle => 'Titre de la tâche ou de l’événement';

  @override
  String get createHint => 'ex. Relever le compteur';

  @override
  String get createNotes => 'Notes · facultatif';

  @override
  String get createInfoTitle => 'Tâche du foyer, pas un paiement';

  @override
  String get createInfoBody =>
      'Enregistrez la tâche dans le plan du foyer. Aucun argent ne bouge.';

  @override
  String get createButton => 'Créer la tâche';

  @override
  String get taskCreatedEyebrow => 'TÂCHE ENREGISTRÉE';

  @override
  String get taskCreatedTitle => 'Votre agenda avance d’un pas';

  @override
  String taskCreatedOnList(String category) {
    return 'Foyer : $category, sur la liste.';
  }

  @override
  String get taskCreatedHouseholdSees => 'Le foyer voit ce qui arrive ensuite.';

  @override
  String taskCreatedKind(String category) {
    return 'Foyer : $category';
  }

  @override
  String taskCreatedSavedTo(String month) {
    return 'Enregistrée dans $month';
  }

  @override
  String get taskCreatedPlanKnows =>
      'Le plan du foyer connaît maintenant cette tâche.';

  @override
  String get taskCreatedViewPlanner => 'Voir dans l\'agenda';

  @override
  String get taskCreatedBack => 'Retour à la liste';

  @override
  String get todoEveryone => 'Tout le monde';

  @override
  String get todoMine => 'Les miennes';

  @override
  String todoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count choses à faire. Plusieurs mains pour aider.',
      one: '1 chose à faire. Plusieurs mains pour aider.',
      zero: 'Tout est fait. Profitez du calme.',
    );
    return '$_temp0';
  }

  @override
  String todoCompletedLine(String date, String name) {
    return 'Terminée le $date · $name';
  }

  @override
  String todoTodayLine(String kind, String name) {
    return 'Aujourd\'hui · $kind · $name';
  }

  @override
  String todoOverdueLine(String date, String kind, String name) {
    return 'En retard · $date · $kind · $name';
  }

  @override
  String todoTodayTitle(String date) {
    return 'Aujourd\'hui · $date';
  }

  @override
  String get todoEyebrow => 'TÂCHES DU FOYER';

  @override
  String get todoTitle => 'Les petites choses';

  @override
  String get todoWins => 'Les petites victoires comptent.';

  @override
  String get todoNoneCompleted =>
      'Aucune tâche terminée ce mois-ci. La première fait du bien.';

  @override
  String todoCompletedThisMonth(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count tâches du foyer terminées ce mois-ci. Merci de faire avancer les choses.',
      one: '1 tâche du foyer terminée ce mois-ci. Merci de faire avancer les choses.',
    );
    return '$_temp0';
  }

  @override
  String get todoAddTask => 'Ajouter une tâche';

  @override
  String get profileTagline => 'Darna · Votre foyer, mieux organisé.';

  @override
  String get profileEyebrow => 'PROFIL';

  @override
  String get profileTitle => 'Votre coin du foyer';

  @override
  String get profileNotAdded => 'Non renseigné';

  @override
  String get profileEditButton => 'Modifier le profil';

  @override
  String get profileEditTitle => 'Modifier le profil';

  @override
  String get profilePhoneOptional => 'Téléphone · facultatif';

  @override
  String profileAnd(String first, String last) {
    return '$first et $last';
  }

  @override
  String profilePeople(int count, String who) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$who · $count personnes partagent le quotidien.',
      one: '$who · 1 personne partage le quotidien.',
    );
    return '$_temp0';
  }

  @override
  String get profileOpenFamily => 'Ouvrir l\'Espace famille';

  @override
  String get profileMakeYours => 'Personnalisez Darna';

  @override
  String get profileSettings => 'Paramètres';

  @override
  String get profileSettingsSub => 'Rappels, devise, langue et compte';

  @override
  String get profileHelpSub => 'Un coup de main quand vous en avez besoin';

  @override
  String get anomalyKicker => 'CHANGEMENT POSSIBLE · ÉLECTRICITÉ';

  @override
  String get anomalyTitle => 'Une facture à vérifier';

  @override
  String get anomalyInvestigateTitle => 'Analyse de la hausse';

  @override
  String anomalyDueLine(String month, String date) {
    return 'Facture de $month · échéance le $date';
  }

  @override
  String get anomalyHigherTitle => 'Plus élevée que votre moyenne récente';

  @override
  String get anomalyHigherBody =>
      'Ceci est un simple avertissement, pas une erreur confirmée. Il peut y avoir une raison tout à fait normale.';

  @override
  String get anomalyHomeElectricity => 'Électricité du foyer';

  @override
  String get anomalyUsualAvg => 'Moy. habituelle';

  @override
  String anomalyRecentAverage(String range) {
    return 'Moyenne récente · $range';
  }

  @override
  String anomalyBasedOn(String bills) {
    return 'Basé sur 3 factures saisies manuellement : $bills.';
  }

  @override
  String get anomalyExplainTitle => 'Qu’est-ce qui pourrait l’expliquer ?';

  @override
  String get anomalyExplainBody =>
      'Plus de climatisation, une période de facturation plus longue ou un changement de tarif peuvent augmenter une facture. Vérifiez votre saisie et le relevé du fournisseur avant de décider.';

  @override
  String get anomalyReviewBill => 'Revoir la facture';

  @override
  String get anomalyBackToAlert => 'Retour à l’alerte';

  @override
  String get anomalyMarkExpected => 'Marquer comme prévue';

  @override
  String get anomalyInvestigate => 'Analyser';

  @override
  String anomalyMarkExpectedNote(String month) {
    return '« Marquer comme prévue » ferme seulement l’alerte de $month. Le montant ne change pas et aucun paiement n’est enregistré.';
  }

  @override
  String get anomalyInvestigateNote =>
      'Plus de contexte aide. Le foyer peut parler de la consommation, des habitudes de climatisation ou des changements de période de facturation.';

  @override
  String get salaryTitle => 'Donnez un plan à vos revenus';

  @override
  String get salaryIncomeLabel => 'Revenu mensuel du foyer';

  @override
  String get salaryIncomeSource => 'Saisi par vous · Modifier le revenu';

  @override
  String get salaryRemaining => 'Reste non réparti';

  @override
  String salaryAllocatedPercent(int percent) {
    return '$percent % réparti';
  }

  @override
  String get salaryFlexibleNote =>
      'Restez flexible — chaque dinar n’a pas besoin d’un rôle tout de suite.';

  @override
  String salaryAllocatedTotal(String amount) {
    return '$amount réparti';
  }

  @override
  String salaryIncomeTotal(String amount) {
    return '$amount de revenu';
  }

  @override
  String get salaryUtilities => 'Charges';

  @override
  String get salaryUtilitiesSub => 'Électricité, eau et gaz';

  @override
  String get salaryRentSub => 'Loyer mensuel du logement';

  @override
  String get salaryHousingSub => 'Plan de paiement du logement familial';

  @override
  String get salaryGroceries => 'Courses';

  @override
  String get salaryGroceriesSub => 'Budget des courses du foyer';

  @override
  String get salaryOther => 'Autre';

  @override
  String get salaryOtherSub => 'Souplesse au quotidien';

  @override
  String get salaryYourAllocations => 'Vos répartitions';

  @override
  String get salaryEditAll => 'Tout modifier';

  @override
  String get salaryRulesTitle => 'Votre argent, vos règles';

  @override
  String get salaryRulesBody =>
      'Les montants sont choisis par vous, pas des pourcentages fixes. Ce plan ne déplace pas d’argent, ne se connecte à aucune banque et ne paie pas les factures automatiquement.';

  @override
  String get salaryEditAllocation => 'Modifier la répartition';

  @override
  String get errorNoConnection =>
      'Pas de connexion. Vérifiez votre internet et réessayez.';

  @override
  String get errorWrongPassword => 'E-mail ou mot de passe incorrect.';

  @override
  String get errorEmailTaken =>
      'Un compte utilise déjà cet e-mail. Connectez-vous plutôt.';

  @override
  String get errorWeakPassword =>
      'Ce mot de passe est trop faible. Choisissez-en un plus long, avec des lettres et des chiffres.';

  @override
  String get errorEmailNotConfirmed =>
      'Confirmez d’abord votre e-mail : ouvrez le lien envoyé, puis connectez-vous.';

  @override
  String get errorUseEmail =>
      'Utilisez votre adresse e-mail. La connexion par numéro de téléphone n’est pas encore disponible.';

  @override
  String get errorInvalidCode =>
      'Ce code est incorrect, expiré ou déjà utilisé.';

  @override
  String get errorNotAllowed =>
      'Vous n’avez pas l’autorisation de faire cela. Demandez au propriétaire du foyer.';

  @override
  String get errorTooManyRequests =>
      'Trop de tentatives. Patientez une minute et réessayez.';

  @override
  String get errorNeedsAccount =>
      'Cela nécessite un compte en ligne. L’application est en mode démo.';

  @override
  String get errorUnknown => 'Une erreur est survenue. Veuillez réessayer.';

  @override
  String get familyJoinLink =>
      'Vous avez un code d’invitation ? Rejoindre un foyer';

  @override
  String get joinTitle => 'Rejoindre un foyer';

  @override
  String get joinIntro =>
      'Saisissez le code d’invitation reçu. Vous rejoindrez ce foyer et verrez ses membres.';

  @override
  String get joinCodeLabel => 'Code d’invitation';

  @override
  String get joinButton => 'Rejoindre le foyer';

  @override
  String get joinValidation => 'Saisissez le code d’invitation.';

  @override
  String messageJoined(String household) {
    return 'Vous avez rejoint $household.';
  }

  @override
  String get todoShowAll => 'Voir toutes les tâches';

  @override
  String get holidayBadge => 'FÉRIÉ';

  @override
  String get holidayPublic => 'Jour férié';

  @override
  String holidayLine(String name) {
    return 'Jour férié · $name';
  }

  @override
  String get holidayNewYear => 'Jour de l’An';

  @override
  String get holidayYennayer => 'Nouvel An amazigh (Yennayer)';

  @override
  String get holidayLabourDay => 'Fête du Travail';

  @override
  String get holidayIndependence => 'Fête de l’Indépendance';

  @override
  String get holidayRevolution => 'Fête de la Révolution';

  @override
  String get settingsPush => 'Notifications push';

  @override
  String get settingsPushPermission => 'Autorisation';

  @override
  String get settingsPushAllowed => 'Autorisées sur ce téléphone';

  @override
  String get settingsPushDenied =>
      'Bloquées. Autorisez-les dans les réglages du téléphone';

  @override
  String get settingsPushNotAsked => 'Pas encore autorisées';

  @override
  String get settingsPushUnsupported =>
      'Disponibles dans l’application Android';

  @override
  String get settingsPushAllow => 'Autoriser';

  @override
  String get settingsPushToken => 'Jeton de l’appareil';

  @override
  String get settingsPushNoToken => 'Pas encore disponible';

  @override
  String get settingsPushCopy => 'Copier';

  @override
  String get messageTokenCopied => 'Jeton copié';
}

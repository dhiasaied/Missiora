import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class L10nFr extends L10n {
  L10nFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'Missiora';

  @override
  String get tagline => 'Vos missions, avec ou sans réseau.';

  @override
  String get signInTitle => 'Connexion';

  @override
  String get username => 'Identifiant';

  @override
  String get password => 'Mot de passe';

  @override
  String get showPassword => 'Afficher le mot de passe';

  @override
  String get hidePassword => 'Masquer le mot de passe';

  @override
  String get signIn => 'Se connecter';

  @override
  String get fieldRequired => 'Remplissez ce champ.';

  @override
  String get badCredentials => 'Identifiant ou mot de passe incorrect.';

  @override
  String get signInOffline => 'Pas de connexion. La première connexion nécessite le réseau.';

  @override
  String get serverBusy => 'Le serveur est indisponible. Réessayez dans un instant.';

  @override
  String get sessionExpired => 'Votre session est terminée. Reconnectez-vous : le travail enregistré sur ce téléphone sera alors envoyé.';

  @override
  String get mockAccounts => 'Serveur fictif. Choisissez un rôle pour remplir le formulaire.';

  @override
  String get roleDriver => 'Livreur';

  @override
  String get rolePicker => 'Préparateur';

  @override
  String get roleHotel => 'Équipe hôtel';

  @override
  String get tabMissions => 'Missions';

  @override
  String get tabMap => 'Carte';

  @override
  String get tabPicking => 'Prélèvement';

  @override
  String get tabRooms => 'Chambres';

  @override
  String get tabScan => 'Scanner';

  @override
  String get tabMore => 'Plus';

  @override
  String get filterOpen => 'À faire';

  @override
  String get filterDone => 'Historique';

  @override
  String get nowSection => 'Maintenant';

  @override
  String get nextSection => 'Ensuite';

  @override
  String get emptyOpenTitle => 'Rien à faire pour le moment';

  @override
  String get emptyOpenBody => 'Les nouvelles missions s\'affichent ici dès que le dispatcher les envoie.';

  @override
  String get emptyDoneTitle => 'Aucune mission terminée';

  @override
  String get emptyDoneBody => 'Les missions terminées ou confiées à quelqu\'un d\'autre restent ici.';

  @override
  String get loadErrorTitle => 'Impossible d\'ouvrir les missions';

  @override
  String get loadErrorBody => 'Votre travail est toujours sur ce téléphone. Réessayez.';

  @override
  String get tryAgain => 'Réessayer';

  @override
  String get statusAssigned => 'À accepter';

  @override
  String get statusAccepted => 'Acceptée';

  @override
  String get statusInProgress => 'En cours';

  @override
  String get statusIssue => 'Problème signalé';

  @override
  String get statusCompleted => 'Terminée';

  @override
  String get statusCancelled => 'Annulée';

  @override
  String get statusReassigned => 'Confiée à quelqu\'un d\'autre';

  @override
  String get priorityLow => 'Priorité basse';

  @override
  String get priorityNormal => 'Priorité normale';

  @override
  String get priorityHigh => 'Priorité haute';

  @override
  String get priorityUrgent => 'Urgent';

  @override
  String get late => 'En retard';

  @override
  String get newBadge => 'Nouveau';

  @override
  String get accept => 'Accepter la mission';

  @override
  String get start => 'Démarrer la mission';

  @override
  String get resume => 'Reprendre la mission';

  @override
  String get scanCodes => 'Scanner les codes';

  @override
  String get addProof => 'Ajouter la preuve et terminer';

  @override
  String get complete => 'Terminer la mission';

  @override
  String get reportProblem => 'Signaler un problème';

  @override
  String get open => 'Ouvrir';

  @override
  String get close => 'Fermer';

  @override
  String get cancel => 'Annuler';

  @override
  String get back => 'Retour';

  @override
  String get instructions => 'Consignes';

  @override
  String get contact => 'Contact';

  @override
  String get call => 'Appeler';

  @override
  String get navigate => 'Itinéraire';

  @override
  String get cannotOpen => 'Aucune application ne peut ouvrir ceci.';

  @override
  String get itemsToScan => 'À scanner';

  @override
  String scannedOf(String done, String total) {
    return '$done sur $total scannés';
  }

  @override
  String quantityOf(String n) {
    return 'Qté $n';
  }

  @override
  String get missionGone => 'Cette mission n\'est plus sur ce téléphone.';

  @override
  String get issueTitle => 'Quel est le problème ?';

  @override
  String get issueNobodyThere => 'Personne sur place';

  @override
  String get issueWrongAddress => 'Mauvaise adresse ou lieu';

  @override
  String get issueDamaged => 'Marchandise abîmée';

  @override
  String get issueMissingItem => 'Il manque quelque chose';

  @override
  String get issueNoAccess => 'Accès impossible';

  @override
  String get issueOther => 'Autre chose';

  @override
  String get issueNote => 'Note pour le dispatcher (facultatif)';

  @override
  String get issueSend => 'Envoyer le signalement';

  @override
  String get scanTitle => 'Scanner un code';

  @override
  String get scanHint => 'Placez le code dans le cadre.';

  @override
  String get scanOfflineOk => 'Les codes sont vérifiés sur ce téléphone, même hors ligne.';

  @override
  String get torch => 'Lampe';

  @override
  String get typeCode => 'Saisir le code';

  @override
  String get codeField => 'Code sous le QR';

  @override
  String get checkCode => 'Vérifier le code';

  @override
  String scanOk(String label) {
    return '$label : code correct';
  }

  @override
  String scanAlready(String label) {
    return '$label : déjà scanné';
  }

  @override
  String scanOther(String code) {
    return 'Ce code appartient à $code.';
  }

  @override
  String get scanUnknown => 'Ce code n\'est pas attendu. Vérifiez l\'étiquette et recommencez.';

  @override
  String scanStartFirst(String code) {
    return 'Démarrez $code avant de scanner ses codes.';
  }

  @override
  String get scanAllDone => 'Tous les codes sont scannés';

  @override
  String get cameraDeniedTitle => 'Caméra non autorisée';

  @override
  String get cameraDeniedBody => 'Autorisez la caméra dans les réglages du téléphone, ou saisissez le code.';

  @override
  String get cameraErrorTitle => 'La caméra n\'a pas démarré';

  @override
  String get cameraErrorBody => 'Fermez les autres applications qui l\'utilisent, ou saisissez le code.';

  @override
  String get openSettings => 'Ouvrir les réglages';

  @override
  String get proofTitle => 'Preuve d\'exécution';

  @override
  String get proofPhoto => 'Photo';

  @override
  String get proofTakePhoto => 'Prendre une photo';

  @override
  String get proofRetake => 'Reprendre la photo';

  @override
  String get proofPhotoFailed => 'La photo n\'a pas pu être prise. Vérifiez que la caméra est autorisée.';

  @override
  String get proofSignature => 'Signature';

  @override
  String get proofSignHere => 'Signez ici';

  @override
  String get proofClear => 'Effacer la signature';

  @override
  String get proofSignedBy => 'Nom de la personne qui signe';

  @override
  String get proofPlaceTime => 'Lieu et heure';

  @override
  String get proofLocating => 'Recherche de votre position…';

  @override
  String proofPosition(String lat, String lng, String metres) {
    return '$lat, $lng, à $metres m près';
  }

  @override
  String get proofNoPosition => 'Position indisponible. La preuve sera envoyée sans elle.';

  @override
  String get proofAllowPosition => 'Autoriser la position';

  @override
  String proofMissing(String items) {
    return 'Il manque : $items';
  }

  @override
  String get proofSubmit => 'Terminer la mission';

  @override
  String get doneTitle => 'Mission terminée';

  @override
  String get doneStamp => 'FAIT';

  @override
  String get doneSaved => 'Enregistrée sur ce téléphone. Elle sera envoyée au retour du réseau.';

  @override
  String get doneSent => 'Le dispatcher l\'a reçue.';

  @override
  String get doneNext => 'Retour aux missions';

  @override
  String get offlineStrip => 'Hors ligne. Votre travail est enregistré sur ce téléphone.';

  @override
  String get busyStrip => 'Serveur indisponible. Nouvel essai automatique.';

  @override
  String get decisionStrip => 'Une mission attend votre décision.';

  @override
  String get syncTitle => 'Synchronisation';

  @override
  String get syncNow => 'Synchroniser maintenant';

  @override
  String get syncUpToDate => 'Tout est envoyé';

  @override
  String get syncWorking => 'Synchronisation…';

  @override
  String syncLast(String time) {
    return 'Dernier échange avec le serveur : $time';
  }

  @override
  String get syncNever => 'Aucun échange avec le serveur';

  @override
  String get syncEmpty => 'Vos actions seront listées ici.';

  @override
  String get statePending => 'En attente d\'envoi';

  @override
  String get stateSending => 'Envoi en cours';

  @override
  String get stateConflict => 'Attend votre décision';

  @override
  String get stateRejected => 'Refusée par le serveur';

  @override
  String get stateDone => 'Reçue par le serveur';

  @override
  String get stateDiscarded => 'Mise de côté par vous';

  @override
  String get actionAccept => 'Mission acceptée';

  @override
  String get actionStart => 'Mission démarrée';

  @override
  String get actionScan => 'Code scanné';

  @override
  String get actionReportIssue => 'Problème signalé';

  @override
  String get actionProof => 'Preuve ajoutée';

  @override
  String get actionComplete => 'Mission terminée';

  @override
  String get conflictTitle => 'La mission a changé';

  @override
  String conflictBody(String code) {
    return 'Vous avez travaillé sur $code pendant que le dispatcher la modifiait. Choisissez ce qui compte.';
  }

  @override
  String get conflictYours => 'Votre travail';

  @override
  String get conflictTheirs => 'Dispatcher';

  @override
  String get conflictKeep => 'Garder mon travail';

  @override
  String get conflictTake => 'Prendre la version du dispatcher';

  @override
  String get conflictTakeNote => 'Vos actions restent dans l\'historique, mises de côté. Elles ne sont pas envoyées.';

  @override
  String get conflictNoKeep => 'Quelqu\'un d\'autre a déjà terminé cette mission : votre travail ne peut pas remplacer le sien.';

  @override
  String rejectedBody(String code) {
    return 'Le serveur a refusé une action sur $code. Vous pouvez la renvoyer ou la mettre de côté.';
  }

  @override
  String get sendAgain => 'Renvoyer';

  @override
  String get decide => 'Décider';

  @override
  String get noticeAssigned => 'Nouvelle mission';

  @override
  String get noticeReassigned => 'Confiée à quelqu\'un d\'autre';

  @override
  String get noticeCancelled => 'Mission annulée';

  @override
  String get noticeUpdated => 'Mission modifiée';

  @override
  String get mapNoPlaces => 'Aucune mission avec une adresse sur la carte';

  @override
  String get mapNoPlacesBody => 'Les missions avec une position s\'affichent ici.';

  @override
  String get mapMe => 'Ma position';

  @override
  String get mapNoMe => 'Votre position est indisponible. Vérifiez que la localisation est activée et autorisée.';

  @override
  String get mapSave => 'Enregistrer cette zone';

  @override
  String mapSaving(String percent) {
    return 'Enregistrement : $percent %';
  }

  @override
  String get mapSaved => 'Cette zone est disponible hors ligne.';

  @override
  String get mapSaveFailed => 'Une partie de la carte n\'a pas pu être enregistrée. Réessayez avec un meilleur réseau.';

  @override
  String get mapTooLarge => 'Zoomez pour enregistrer une zone plus petite.';

  @override
  String get pickingTitle => 'Liste de prélèvement';

  @override
  String get pickingEmpty => 'Rien à prélever';

  @override
  String get pickingEmptyBody => 'Les lignes des commandes acceptées s\'affichent ici, triées par allée.';

  @override
  String aisle(String name) {
    return 'Allée $name';
  }

  @override
  String get roomsTitle => 'Chambres';

  @override
  String get roomsEmpty => 'Aucune chambre à faire';

  @override
  String get roomsEmptyBody => 'Les chambres avec une mission en cours s\'affichent ici, étage par étage.';

  @override
  String floor(String name) {
    return 'Étage $name';
  }

  @override
  String get appearance => 'Couleurs';

  @override
  String get appearanceBody => 'Appliquées à tous les écrans.';

  @override
  String get themePetrol => 'Pétrole';

  @override
  String get themeCobalt => 'Cobalt';

  @override
  String get themePlum => 'Prune';

  @override
  String get themeBrick => 'Brique';

  @override
  String get themeForest => 'Forêt';

  @override
  String get themeGraphite => 'Graphite';

  @override
  String get themeCustom => 'Mes couleurs';

  @override
  String get mainColour => 'Couleur principale';

  @override
  String get accentColour => 'Couleur d\'accent';

  @override
  String get hue => 'Teinte';

  @override
  String get strength => 'Intensité';

  @override
  String get lightness => 'Luminosité';

  @override
  String get brightness => 'Clair ou sombre';

  @override
  String get modeSystem => 'Téléphone';

  @override
  String get modeLight => 'Clair';

  @override
  String get modeDark => 'Sombre';

  @override
  String get contrastNote => 'Les textes sont ajustés pour rester lisibles en plein soleil, quelles que soient les couleurs.';

  @override
  String get language => 'Langue';

  @override
  String get languageSystem => 'Comme le téléphone';

  @override
  String get trackingTitle => 'Partager ma position pendant les missions';

  @override
  String get trackingBody => 'Enregistrée uniquement pendant une mission en cours. Elle s\'arrête dès la fin de la mission.';

  @override
  String trackingOn(String code) {
    return 'Votre position est enregistrée pour $code.';
  }

  @override
  String get trackingBlocked => 'Le téléphone n\'autorise pas la position. Rien n\'est enregistré.';

  @override
  String get trackingAskTitle => 'Partager votre position ?';

  @override
  String get trackingAskBody => 'Le dispatcher peut suivre cette mission et réagir plus vite. Votre position est enregistrée uniquement pendant une mission en cours. Vous pouvez changer d\'avis à tout moment dans Plus.';

  @override
  String get trackingYes => 'Partager pendant les missions';

  @override
  String get trackingNo => 'Ne pas partager';

  @override
  String get trackingNotice => 'Mission en cours';

  @override
  String get trackingNoticeBody => 'Votre position est enregistrée jusqu\'à la fin de la mission.';

  @override
  String get signOut => 'Se déconnecter';

  @override
  String get signOutTitle => 'Se déconnecter ?';

  @override
  String get signOutClean => 'Tout a été envoyé.';

  @override
  String signOutUnsent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count actions ne sont pas encore envoyées. Elles restent chiffrées sur ce téléphone et partiront à votre prochaine connexion ici.',
      one: '1 action n\'est pas encore envoyée. Elle reste chiffrée sur ce téléphone et partira à votre prochaine connexion ici.',
    );
    return '$_temp0';
  }

  @override
  String unsent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count actions à envoyer',
      one: '1 action à envoyer',
      zero: 'Tout est envoyé',
    );
    return '$_temp0';
  }

  @override
  String get pushOff => 'Notifications application fermée désactivées : cette version n\'a pas de configuration Firebase.';

  @override
  String get mockTitle => 'Dispatcher fictif';

  @override
  String get mockBody => 'Cette version n\'est pas reliée à Dispatcher AI. Utilisez ces boutons pour jouer le dispatcher.';

  @override
  String get mockBadge => 'Données fictives';

  @override
  String get mockOffline => 'Couper le réseau';

  @override
  String get mockNew => 'Envoyer une mission';

  @override
  String get mockReassign => 'Confier la prochaine mission à un autre';

  @override
  String get mockUrgent => 'Rendre la prochaine mission urgente';

  @override
  String get mockReset => 'Repartir avec de nouvelles missions';

  @override
  String get mockCodes => 'Codes de cette mission';

  @override
  String get mockNothing => 'Aucune mission ouverte.';

  @override
  String get mockSent => 'C\'est fait. Les changements hors ligne arrivent au retour du réseau.';
}

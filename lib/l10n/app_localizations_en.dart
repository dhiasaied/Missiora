import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class L10nEn extends L10n {
  L10nEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Missiora';

  @override
  String get tagline => 'Your missions, with or without a network.';

  @override
  String get signInTitle => 'Sign in';

  @override
  String get username => 'User name';

  @override
  String get password => 'Password';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get signIn => 'Sign in';

  @override
  String get fieldRequired => 'Fill in this field.';

  @override
  String get badCredentials => 'The user name or password is not right.';

  @override
  String get signInOffline => 'No connection. The first sign-in needs a network.';

  @override
  String get serverBusy => 'The server is not available. Try again in a moment.';

  @override
  String get sessionExpired => 'Your session has ended. Sign in again: work saved on this phone will then be sent.';

  @override
  String get mockAccounts => 'Mock server. Pick a role to fill in the form.';

  @override
  String get roleDriver => 'Driver';

  @override
  String get rolePicker => 'Order picker';

  @override
  String get roleHotel => 'Hotel team';

  @override
  String get tabMissions => 'Missions';

  @override
  String get tabMap => 'Map';

  @override
  String get tabPicking => 'Picking';

  @override
  String get tabRooms => 'Rooms';

  @override
  String get tabScan => 'Scan';

  @override
  String get tabMore => 'More';

  @override
  String get filterOpen => 'To do';

  @override
  String get filterDone => 'History';

  @override
  String get nowSection => 'Now';

  @override
  String get nextSection => 'Next';

  @override
  String get emptyOpenTitle => 'Nothing to do right now';

  @override
  String get emptyOpenBody => 'New missions appear here as soon as the dispatcher sends them.';

  @override
  String get emptyDoneTitle => 'No finished mission yet';

  @override
  String get emptyDoneBody => 'Missions you complete, and those moved to someone else, are kept here.';

  @override
  String get loadErrorTitle => 'The missions could not be opened';

  @override
  String get loadErrorBody => 'Your work is still on this phone. Try again.';

  @override
  String get tryAgain => 'Try again';

  @override
  String get statusAssigned => 'To accept';

  @override
  String get statusAccepted => 'Accepted';

  @override
  String get statusInProgress => 'In progress';

  @override
  String get statusIssue => 'Problem reported';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get statusReassigned => 'Given to someone else';

  @override
  String get priorityLow => 'Low priority';

  @override
  String get priorityNormal => 'Normal priority';

  @override
  String get priorityHigh => 'High priority';

  @override
  String get priorityUrgent => 'Urgent';

  @override
  String get late => 'Late';

  @override
  String get newBadge => 'New';

  @override
  String get accept => 'Accept mission';

  @override
  String get start => 'Start mission';

  @override
  String get resume => 'Resume mission';

  @override
  String get scanCodes => 'Scan codes';

  @override
  String get addProof => 'Add proof and complete';

  @override
  String get complete => 'Complete mission';

  @override
  String get reportProblem => 'Report a problem';

  @override
  String get open => 'Open';

  @override
  String get close => 'Close';

  @override
  String get cancel => 'Cancel';

  @override
  String get back => 'Back';

  @override
  String get instructions => 'Instructions';

  @override
  String get contact => 'Contact';

  @override
  String get call => 'Call';

  @override
  String get navigate => 'Directions';

  @override
  String get cannotOpen => 'No app on this phone can open this.';

  @override
  String get itemsToScan => 'To scan';

  @override
  String scannedOf(String done, String total) {
    return '$done of $total scanned';
  }

  @override
  String quantityOf(String n) {
    return 'Qty $n';
  }

  @override
  String get missionGone => 'This mission is no longer on this phone.';

  @override
  String get issueTitle => 'What is the problem?';

  @override
  String get issueNobodyThere => 'Nobody there';

  @override
  String get issueWrongAddress => 'Wrong address or place';

  @override
  String get issueDamaged => 'Damaged goods';

  @override
  String get issueMissingItem => 'Something is missing';

  @override
  String get issueNoAccess => 'No access';

  @override
  String get issueOther => 'Something else';

  @override
  String get issueNote => 'Note for the dispatcher (optional)';

  @override
  String get issueSend => 'Send report';

  @override
  String get scanTitle => 'Scan a code';

  @override
  String get scanHint => 'Hold the code inside the frame.';

  @override
  String get scanOfflineOk => 'Codes are checked on this phone, even offline.';

  @override
  String get torch => 'Light';

  @override
  String get typeCode => 'Type the code';

  @override
  String get codeField => 'Code under the QR';

  @override
  String get checkCode => 'Check code';

  @override
  String scanOk(String label) {
    return '$label: correct code';
  }

  @override
  String scanAlready(String label) {
    return '$label: already scanned';
  }

  @override
  String scanOther(String code) {
    return 'This code belongs to $code.';
  }

  @override
  String get scanUnknown => 'This code is not expected. Check the label and scan again.';

  @override
  String scanStartFirst(String code) {
    return 'Start $code before you scan its codes.';
  }

  @override
  String get scanAllDone => 'All codes scanned';

  @override
  String get cameraDeniedTitle => 'The camera is not allowed';

  @override
  String get cameraDeniedBody => 'Allow the camera in the phone settings, or type the code.';

  @override
  String get cameraErrorTitle => 'The camera did not start';

  @override
  String get cameraErrorBody => 'Close other apps that use it, or type the code.';

  @override
  String get openSettings => 'Open settings';

  @override
  String get proofTitle => 'Proof of execution';

  @override
  String get proofPhoto => 'Photo';

  @override
  String get proofTakePhoto => 'Take a photo';

  @override
  String get proofRetake => 'Take another photo';

  @override
  String get proofPhotoFailed => 'The photo could not be taken. Check that the camera is allowed.';

  @override
  String get proofSignature => 'Signature';

  @override
  String get proofSignHere => 'Sign here';

  @override
  String get proofClear => 'Clear signature';

  @override
  String get proofSignedBy => 'Name of the person who signs';

  @override
  String get proofPlaceTime => 'Place and time';

  @override
  String get proofLocating => 'Looking for your position…';

  @override
  String proofPosition(String lat, String lng, String metres) {
    return '$lat, $lng, within $metres m';
  }

  @override
  String get proofNoPosition => 'Position not available. The proof will be sent without it.';

  @override
  String get proofAllowPosition => 'Allow position';

  @override
  String proofMissing(String items) {
    return 'Still needed: $items';
  }

  @override
  String get proofSubmit => 'Complete mission';

  @override
  String get doneTitle => 'Mission completed';

  @override
  String get doneStamp => 'DONE';

  @override
  String get doneSaved => 'Saved on this phone. It will be sent when the network returns.';

  @override
  String get doneSent => 'The dispatcher has received it.';

  @override
  String get doneNext => 'Back to missions';

  @override
  String get offlineStrip => 'Offline. Your work is saved on this phone.';

  @override
  String get busyStrip => 'The server is not available. Trying again by itself.';

  @override
  String get decisionStrip => 'A mission needs your decision.';

  @override
  String get syncTitle => 'Synchronization';

  @override
  String get syncNow => 'Synchronize now';

  @override
  String get syncUpToDate => 'Everything is sent';

  @override
  String get syncWorking => 'Synchronizing…';

  @override
  String syncLast(String time) {
    return 'Last exchange with the server: $time';
  }

  @override
  String get syncNever => 'No exchange with the server yet';

  @override
  String get syncEmpty => 'Your actions will be listed here.';

  @override
  String get statePending => 'Waiting to be sent';

  @override
  String get stateSending => 'Being sent';

  @override
  String get stateConflict => 'Needs your decision';

  @override
  String get stateRejected => 'Refused by the server';

  @override
  String get stateDone => 'Received by the server';

  @override
  String get stateDiscarded => 'Set aside by you';

  @override
  String get actionAccept => 'Mission accepted';

  @override
  String get actionStart => 'Mission started';

  @override
  String get actionScan => 'Code scanned';

  @override
  String get actionReportIssue => 'Problem reported';

  @override
  String get actionProof => 'Proof added';

  @override
  String get actionComplete => 'Mission completed';

  @override
  String get conflictTitle => 'The mission has changed';

  @override
  String conflictBody(String code) {
    return 'You worked on $code while the dispatcher changed it. Choose what counts.';
  }

  @override
  String get conflictYours => 'Your work';

  @override
  String get conflictTheirs => 'Dispatcher';

  @override
  String get conflictKeep => 'Keep my work';

  @override
  String get conflictTake => 'Use the dispatcher\'s version';

  @override
  String get conflictTakeNote => 'Your actions stay in the history, marked as set aside. They are not sent.';

  @override
  String get conflictNoKeep => 'Someone else has already completed this mission, so your work cannot replace theirs.';

  @override
  String rejectedBody(String code) {
    return 'The server refused an action on $code. You can send it again or set it aside.';
  }

  @override
  String get sendAgain => 'Send again';

  @override
  String get decide => 'Decide';

  @override
  String get noticeAssigned => 'New mission';

  @override
  String get noticeReassigned => 'Given to someone else';

  @override
  String get noticeCancelled => 'Mission cancelled';

  @override
  String get noticeUpdated => 'Mission changed';

  @override
  String get mapNoPlaces => 'No mission with an address on the map';

  @override
  String get mapNoPlacesBody => 'Missions with a position appear here.';

  @override
  String get mapMe => 'My position';

  @override
  String get mapNoMe => 'Your position is not available. Check that location is on and allowed.';

  @override
  String get mapSave => 'Save this area';

  @override
  String mapSaving(String percent) {
    return 'Saving the map: $percent%';
  }

  @override
  String get mapSaved => 'This area is available offline.';

  @override
  String get mapSaveFailed => 'Part of the map could not be saved. Try again with a better network.';

  @override
  String get mapTooLarge => 'Zoom in to save a smaller area.';

  @override
  String get pickingTitle => 'Picking list';

  @override
  String get pickingEmpty => 'Nothing to pick';

  @override
  String get pickingEmptyBody => 'Lines of accepted orders appear here, sorted by aisle.';

  @override
  String aisle(String name) {
    return 'Aisle $name';
  }

  @override
  String get roomsTitle => 'Rooms';

  @override
  String get roomsEmpty => 'No room to do';

  @override
  String get roomsEmptyBody => 'Rooms with an open mission appear here, floor by floor.';

  @override
  String floor(String name) {
    return 'Floor $name';
  }

  @override
  String get appearance => 'Colours';

  @override
  String get appearanceBody => 'Applied to every screen at once.';

  @override
  String get themePetrol => 'Petrol';

  @override
  String get themeCobalt => 'Cobalt';

  @override
  String get themePlum => 'Plum';

  @override
  String get themeBrick => 'Brick';

  @override
  String get themeForest => 'Forest';

  @override
  String get themeGraphite => 'Graphite';

  @override
  String get themeCustom => 'My colours';

  @override
  String get mainColour => 'Main colour';

  @override
  String get accentColour => 'Accent colour';

  @override
  String get hue => 'Hue';

  @override
  String get strength => 'Strength';

  @override
  String get lightness => 'Lightness';

  @override
  String get brightness => 'Light or dark';

  @override
  String get modeSystem => 'Phone';

  @override
  String get modeLight => 'Light';

  @override
  String get modeDark => 'Dark';

  @override
  String get contrastNote => 'Texts are adjusted to stay readable in full sun, whatever the colours.';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'Same as the phone';

  @override
  String get trackingTitle => 'Share my position during missions';

  @override
  String get trackingBody => 'Recorded only while a mission is in progress. It stops as soon as the mission ends.';

  @override
  String trackingOn(String code) {
    return 'Your position is being recorded for $code.';
  }

  @override
  String get trackingBlocked => 'The phone does not allow the position. Nothing is recorded.';

  @override
  String get trackingAskTitle => 'Share your position?';

  @override
  String get trackingAskBody => 'The dispatcher can follow this mission and send help faster. Your position is recorded only while a mission is in progress. You can change this at any time under More.';

  @override
  String get trackingYes => 'Share during missions';

  @override
  String get trackingNo => 'Do not share';

  @override
  String get trackingNotice => 'Mission in progress';

  @override
  String get trackingNoticeBody => 'Your position is recorded until the mission ends.';

  @override
  String get signOut => 'Sign out';

  @override
  String get signOutTitle => 'Sign out?';

  @override
  String get signOutClean => 'Everything has been sent.';

  @override
  String signOutUnsent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count actions are not sent yet. They stay encrypted on this phone and are sent when you sign in here again.',
      one: '1 action is not sent yet. It stays encrypted on this phone and is sent when you sign in here again.',
    );
    return '$_temp0';
  }

  @override
  String unsent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count actions to send',
      one: '1 action to send',
      zero: 'Everything is sent',
    );
    return '$_temp0';
  }

  @override
  String get pushOff => 'Notifications with the app closed are off: this build has no Firebase configuration.';

  @override
  String get mockTitle => 'Mock dispatcher';

  @override
  String get mockBody => 'This build is not connected to Dispatcher AI. Use these buttons to play the dispatcher.';

  @override
  String get mockBadge => 'Mock data';

  @override
  String get mockOffline => 'Cut the network';

  @override
  String get mockNew => 'Send a new mission';

  @override
  String get mockReassign => 'Give the next mission to someone else';

  @override
  String get mockUrgent => 'Make the next mission urgent';

  @override
  String get mockReset => 'Start again with fresh missions';

  @override
  String get mockCodes => 'Codes of this mission';

  @override
  String get mockNothing => 'There is no open mission.';

  @override
  String get mockSent => 'Done. Changes made offline arrive when the network is back.';
}

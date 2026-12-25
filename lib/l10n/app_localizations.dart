import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of L10n
/// returned by `L10n.of(context)`.
///
/// Applications need to include `L10n.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: L10n.localizationsDelegates,
///   supportedLocales: L10n.supportedLocales,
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
/// be consistent with the languages listed in the L10n.supportedLocales
/// property.
abstract class L10n {
  L10n(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static L10n of(BuildContext context) {
    return Localizations.of<L10n>(context, L10n)!;
  }

  static const LocalizationsDelegate<L10n> delegate = _L10nDelegate();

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
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('fr')
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Missiora'**
  String get appName;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Your missions, with or without a network.'**
  String get tagline;

  /// No description provided for @signInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInTitle;

  /// No description provided for @username.
  ///
  /// In en, this message translates to:
  /// **'User name'**
  String get username;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'Fill in this field.'**
  String get fieldRequired;

  /// No description provided for @badCredentials.
  ///
  /// In en, this message translates to:
  /// **'The user name or password is not right.'**
  String get badCredentials;

  /// No description provided for @signInOffline.
  ///
  /// In en, this message translates to:
  /// **'No connection. The first sign-in needs a network.'**
  String get signInOffline;

  /// No description provided for @serverBusy.
  ///
  /// In en, this message translates to:
  /// **'The server is not available. Try again in a moment.'**
  String get serverBusy;

  /// No description provided for @sessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session has ended. Sign in again: work saved on this phone will then be sent.'**
  String get sessionExpired;

  /// No description provided for @mockAccounts.
  ///
  /// In en, this message translates to:
  /// **'Mock server. Pick a role to fill in the form.'**
  String get mockAccounts;

  /// No description provided for @roleDriver.
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get roleDriver;

  /// No description provided for @rolePicker.
  ///
  /// In en, this message translates to:
  /// **'Order picker'**
  String get rolePicker;

  /// No description provided for @roleHotel.
  ///
  /// In en, this message translates to:
  /// **'Hotel team'**
  String get roleHotel;

  /// No description provided for @tabMissions.
  ///
  /// In en, this message translates to:
  /// **'Missions'**
  String get tabMissions;

  /// No description provided for @tabMap.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get tabMap;

  /// No description provided for @tabPicking.
  ///
  /// In en, this message translates to:
  /// **'Picking'**
  String get tabPicking;

  /// No description provided for @tabRooms.
  ///
  /// In en, this message translates to:
  /// **'Rooms'**
  String get tabRooms;

  /// No description provided for @tabScan.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get tabScan;

  /// No description provided for @tabMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get tabMore;

  /// No description provided for @filterOpen.
  ///
  /// In en, this message translates to:
  /// **'To do'**
  String get filterOpen;

  /// No description provided for @filterDone.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get filterDone;

  /// No description provided for @nowSection.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get nowSection;

  /// No description provided for @nextSection.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get nextSection;

  /// No description provided for @emptyOpenTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing to do right now'**
  String get emptyOpenTitle;

  /// No description provided for @emptyOpenBody.
  ///
  /// In en, this message translates to:
  /// **'New missions appear here as soon as the dispatcher sends them.'**
  String get emptyOpenBody;

  /// No description provided for @emptyDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'No finished mission yet'**
  String get emptyDoneTitle;

  /// No description provided for @emptyDoneBody.
  ///
  /// In en, this message translates to:
  /// **'Missions you complete, and those moved to someone else, are kept here.'**
  String get emptyDoneBody;

  /// No description provided for @loadErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'The missions could not be opened'**
  String get loadErrorTitle;

  /// No description provided for @loadErrorBody.
  ///
  /// In en, this message translates to:
  /// **'Your work is still on this phone. Try again.'**
  String get loadErrorBody;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @statusAssigned.
  ///
  /// In en, this message translates to:
  /// **'To accept'**
  String get statusAssigned;

  /// No description provided for @statusAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get statusAccepted;

  /// No description provided for @statusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get statusInProgress;

  /// No description provided for @statusIssue.
  ///
  /// In en, this message translates to:
  /// **'Problem reported'**
  String get statusIssue;

  /// No description provided for @statusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompleted;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// No description provided for @statusReassigned.
  ///
  /// In en, this message translates to:
  /// **'Given to someone else'**
  String get statusReassigned;

  /// No description provided for @priorityLow.
  ///
  /// In en, this message translates to:
  /// **'Low priority'**
  String get priorityLow;

  /// No description provided for @priorityNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal priority'**
  String get priorityNormal;

  /// No description provided for @priorityHigh.
  ///
  /// In en, this message translates to:
  /// **'High priority'**
  String get priorityHigh;

  /// No description provided for @priorityUrgent.
  ///
  /// In en, this message translates to:
  /// **'Urgent'**
  String get priorityUrgent;

  /// No description provided for @late.
  ///
  /// In en, this message translates to:
  /// **'Late'**
  String get late;

  /// No description provided for @newBadge.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newBadge;

  /// No description provided for @accept.
  ///
  /// In en, this message translates to:
  /// **'Accept mission'**
  String get accept;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start mission'**
  String get start;

  /// No description provided for @resume.
  ///
  /// In en, this message translates to:
  /// **'Resume mission'**
  String get resume;

  /// No description provided for @scanCodes.
  ///
  /// In en, this message translates to:
  /// **'Scan codes'**
  String get scanCodes;

  /// No description provided for @addProof.
  ///
  /// In en, this message translates to:
  /// **'Add proof and complete'**
  String get addProof;

  /// No description provided for @complete.
  ///
  /// In en, this message translates to:
  /// **'Complete mission'**
  String get complete;

  /// No description provided for @reportProblem.
  ///
  /// In en, this message translates to:
  /// **'Report a problem'**
  String get reportProblem;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @instructions.
  ///
  /// In en, this message translates to:
  /// **'Instructions'**
  String get instructions;

  /// No description provided for @contact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get contact;

  /// No description provided for @call.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get call;

  /// No description provided for @navigate.
  ///
  /// In en, this message translates to:
  /// **'Directions'**
  String get navigate;

  /// No description provided for @cannotOpen.
  ///
  /// In en, this message translates to:
  /// **'No app on this phone can open this.'**
  String get cannotOpen;

  /// No description provided for @itemsToScan.
  ///
  /// In en, this message translates to:
  /// **'To scan'**
  String get itemsToScan;

  /// No description provided for @scannedOf.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} scanned'**
  String scannedOf(String done, String total);

  /// No description provided for @quantityOf.
  ///
  /// In en, this message translates to:
  /// **'Qty {n}'**
  String quantityOf(String n);

  /// No description provided for @missionGone.
  ///
  /// In en, this message translates to:
  /// **'This mission is no longer on this phone.'**
  String get missionGone;

  /// No description provided for @issueTitle.
  ///
  /// In en, this message translates to:
  /// **'What is the problem?'**
  String get issueTitle;

  /// No description provided for @issueNobodyThere.
  ///
  /// In en, this message translates to:
  /// **'Nobody there'**
  String get issueNobodyThere;

  /// No description provided for @issueWrongAddress.
  ///
  /// In en, this message translates to:
  /// **'Wrong address or place'**
  String get issueWrongAddress;

  /// No description provided for @issueDamaged.
  ///
  /// In en, this message translates to:
  /// **'Damaged goods'**
  String get issueDamaged;

  /// No description provided for @issueMissingItem.
  ///
  /// In en, this message translates to:
  /// **'Something is missing'**
  String get issueMissingItem;

  /// No description provided for @issueNoAccess.
  ///
  /// In en, this message translates to:
  /// **'No access'**
  String get issueNoAccess;

  /// No description provided for @issueOther.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get issueOther;

  /// No description provided for @issueNote.
  ///
  /// In en, this message translates to:
  /// **'Note for the dispatcher (optional)'**
  String get issueNote;

  /// No description provided for @issueSend.
  ///
  /// In en, this message translates to:
  /// **'Send report'**
  String get issueSend;

  /// No description provided for @scanTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan a code'**
  String get scanTitle;

  /// No description provided for @scanHint.
  ///
  /// In en, this message translates to:
  /// **'Hold the code inside the frame.'**
  String get scanHint;

  /// No description provided for @scanOfflineOk.
  ///
  /// In en, this message translates to:
  /// **'Codes are checked on this phone, even offline.'**
  String get scanOfflineOk;

  /// No description provided for @torch.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get torch;

  /// No description provided for @typeCode.
  ///
  /// In en, this message translates to:
  /// **'Type the code'**
  String get typeCode;

  /// No description provided for @codeField.
  ///
  /// In en, this message translates to:
  /// **'Code under the QR'**
  String get codeField;

  /// No description provided for @checkCode.
  ///
  /// In en, this message translates to:
  /// **'Check code'**
  String get checkCode;

  /// No description provided for @scanOk.
  ///
  /// In en, this message translates to:
  /// **'{label}: correct code'**
  String scanOk(String label);

  /// No description provided for @scanAlready.
  ///
  /// In en, this message translates to:
  /// **'{label}: already scanned'**
  String scanAlready(String label);

  /// No description provided for @scanOther.
  ///
  /// In en, this message translates to:
  /// **'This code belongs to {code}.'**
  String scanOther(String code);

  /// No description provided for @scanUnknown.
  ///
  /// In en, this message translates to:
  /// **'This code is not expected. Check the label and scan again.'**
  String get scanUnknown;

  /// No description provided for @scanStartFirst.
  ///
  /// In en, this message translates to:
  /// **'Start {code} before you scan its codes.'**
  String scanStartFirst(String code);

  /// No description provided for @scanAllDone.
  ///
  /// In en, this message translates to:
  /// **'All codes scanned'**
  String get scanAllDone;

  /// No description provided for @cameraDeniedTitle.
  ///
  /// In en, this message translates to:
  /// **'The camera is not allowed'**
  String get cameraDeniedTitle;

  /// No description provided for @cameraDeniedBody.
  ///
  /// In en, this message translates to:
  /// **'Allow the camera in the phone settings, or type the code.'**
  String get cameraDeniedBody;

  /// No description provided for @cameraErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'The camera did not start'**
  String get cameraErrorTitle;

  /// No description provided for @cameraErrorBody.
  ///
  /// In en, this message translates to:
  /// **'Close other apps that use it, or type the code.'**
  String get cameraErrorBody;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get openSettings;

  /// No description provided for @proofTitle.
  ///
  /// In en, this message translates to:
  /// **'Proof of execution'**
  String get proofTitle;

  /// No description provided for @proofPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get proofPhoto;

  /// No description provided for @proofTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get proofTakePhoto;

  /// No description provided for @proofRetake.
  ///
  /// In en, this message translates to:
  /// **'Take another photo'**
  String get proofRetake;

  /// No description provided for @proofPhotoFailed.
  ///
  /// In en, this message translates to:
  /// **'The photo could not be taken. Check that the camera is allowed.'**
  String get proofPhotoFailed;

  /// No description provided for @proofSignature.
  ///
  /// In en, this message translates to:
  /// **'Signature'**
  String get proofSignature;

  /// No description provided for @proofSignHere.
  ///
  /// In en, this message translates to:
  /// **'Sign here'**
  String get proofSignHere;

  /// No description provided for @proofClear.
  ///
  /// In en, this message translates to:
  /// **'Clear signature'**
  String get proofClear;

  /// No description provided for @proofSignedBy.
  ///
  /// In en, this message translates to:
  /// **'Name of the person who signs'**
  String get proofSignedBy;

  /// No description provided for @proofPlaceTime.
  ///
  /// In en, this message translates to:
  /// **'Place and time'**
  String get proofPlaceTime;

  /// No description provided for @proofLocating.
  ///
  /// In en, this message translates to:
  /// **'Looking for your position…'**
  String get proofLocating;

  /// No description provided for @proofPosition.
  ///
  /// In en, this message translates to:
  /// **'{lat}, {lng}, within {metres} m'**
  String proofPosition(String lat, String lng, String metres);

  /// No description provided for @proofNoPosition.
  ///
  /// In en, this message translates to:
  /// **'Position not available. The proof will be sent without it.'**
  String get proofNoPosition;

  /// No description provided for @proofAllowPosition.
  ///
  /// In en, this message translates to:
  /// **'Allow position'**
  String get proofAllowPosition;

  /// No description provided for @proofMissing.
  ///
  /// In en, this message translates to:
  /// **'Still needed: {items}'**
  String proofMissing(String items);

  /// No description provided for @proofSubmit.
  ///
  /// In en, this message translates to:
  /// **'Complete mission'**
  String get proofSubmit;

  /// No description provided for @doneTitle.
  ///
  /// In en, this message translates to:
  /// **'Mission completed'**
  String get doneTitle;

  /// No description provided for @doneStamp.
  ///
  /// In en, this message translates to:
  /// **'DONE'**
  String get doneStamp;

  /// No description provided for @doneSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved on this phone. It will be sent when the network returns.'**
  String get doneSaved;

  /// No description provided for @doneSent.
  ///
  /// In en, this message translates to:
  /// **'The dispatcher has received it.'**
  String get doneSent;

  /// No description provided for @doneNext.
  ///
  /// In en, this message translates to:
  /// **'Back to missions'**
  String get doneNext;

  /// No description provided for @offlineStrip.
  ///
  /// In en, this message translates to:
  /// **'Offline. Your work is saved on this phone.'**
  String get offlineStrip;

  /// No description provided for @busyStrip.
  ///
  /// In en, this message translates to:
  /// **'The server is not available. Trying again by itself.'**
  String get busyStrip;

  /// No description provided for @decisionStrip.
  ///
  /// In en, this message translates to:
  /// **'A mission needs your decision.'**
  String get decisionStrip;

  /// No description provided for @syncTitle.
  ///
  /// In en, this message translates to:
  /// **'Synchronization'**
  String get syncTitle;

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'Synchronize now'**
  String get syncNow;

  /// No description provided for @syncUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Everything is sent'**
  String get syncUpToDate;

  /// No description provided for @syncWorking.
  ///
  /// In en, this message translates to:
  /// **'Synchronizing…'**
  String get syncWorking;

  /// No description provided for @syncLast.
  ///
  /// In en, this message translates to:
  /// **'Last exchange with the server: {time}'**
  String syncLast(String time);

  /// No description provided for @syncNever.
  ///
  /// In en, this message translates to:
  /// **'No exchange with the server yet'**
  String get syncNever;

  /// No description provided for @syncEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your actions will be listed here.'**
  String get syncEmpty;

  /// No description provided for @statePending.
  ///
  /// In en, this message translates to:
  /// **'Waiting to be sent'**
  String get statePending;

  /// No description provided for @stateSending.
  ///
  /// In en, this message translates to:
  /// **'Being sent'**
  String get stateSending;

  /// No description provided for @stateConflict.
  ///
  /// In en, this message translates to:
  /// **'Needs your decision'**
  String get stateConflict;

  /// No description provided for @stateRejected.
  ///
  /// In en, this message translates to:
  /// **'Refused by the server'**
  String get stateRejected;

  /// No description provided for @stateDone.
  ///
  /// In en, this message translates to:
  /// **'Received by the server'**
  String get stateDone;

  /// No description provided for @stateDiscarded.
  ///
  /// In en, this message translates to:
  /// **'Set aside by you'**
  String get stateDiscarded;

  /// No description provided for @actionAccept.
  ///
  /// In en, this message translates to:
  /// **'Mission accepted'**
  String get actionAccept;

  /// No description provided for @actionStart.
  ///
  /// In en, this message translates to:
  /// **'Mission started'**
  String get actionStart;

  /// No description provided for @actionScan.
  ///
  /// In en, this message translates to:
  /// **'Code scanned'**
  String get actionScan;

  /// No description provided for @actionReportIssue.
  ///
  /// In en, this message translates to:
  /// **'Problem reported'**
  String get actionReportIssue;

  /// No description provided for @actionProof.
  ///
  /// In en, this message translates to:
  /// **'Proof added'**
  String get actionProof;

  /// No description provided for @actionComplete.
  ///
  /// In en, this message translates to:
  /// **'Mission completed'**
  String get actionComplete;

  /// No description provided for @conflictTitle.
  ///
  /// In en, this message translates to:
  /// **'The mission has changed'**
  String get conflictTitle;

  /// No description provided for @conflictBody.
  ///
  /// In en, this message translates to:
  /// **'You worked on {code} while the dispatcher changed it. Choose what counts.'**
  String conflictBody(String code);

  /// No description provided for @conflictYours.
  ///
  /// In en, this message translates to:
  /// **'Your work'**
  String get conflictYours;

  /// No description provided for @conflictTheirs.
  ///
  /// In en, this message translates to:
  /// **'Dispatcher'**
  String get conflictTheirs;

  /// No description provided for @conflictKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep my work'**
  String get conflictKeep;

  /// No description provided for @conflictTake.
  ///
  /// In en, this message translates to:
  /// **'Use the dispatcher\'s version'**
  String get conflictTake;

  /// No description provided for @conflictTakeNote.
  ///
  /// In en, this message translates to:
  /// **'Your actions stay in the history, marked as set aside. They are not sent.'**
  String get conflictTakeNote;

  /// No description provided for @conflictNoKeep.
  ///
  /// In en, this message translates to:
  /// **'Someone else has already completed this mission, so your work cannot replace theirs.'**
  String get conflictNoKeep;

  /// No description provided for @rejectedBody.
  ///
  /// In en, this message translates to:
  /// **'The server refused an action on {code}. You can send it again or set it aside.'**
  String rejectedBody(String code);

  /// No description provided for @sendAgain.
  ///
  /// In en, this message translates to:
  /// **'Send again'**
  String get sendAgain;

  /// No description provided for @decide.
  ///
  /// In en, this message translates to:
  /// **'Decide'**
  String get decide;

  /// No description provided for @noticeAssigned.
  ///
  /// In en, this message translates to:
  /// **'New mission'**
  String get noticeAssigned;

  /// No description provided for @noticeReassigned.
  ///
  /// In en, this message translates to:
  /// **'Given to someone else'**
  String get noticeReassigned;

  /// No description provided for @noticeCancelled.
  ///
  /// In en, this message translates to:
  /// **'Mission cancelled'**
  String get noticeCancelled;

  /// No description provided for @noticeUpdated.
  ///
  /// In en, this message translates to:
  /// **'Mission changed'**
  String get noticeUpdated;

  /// No description provided for @mapNoPlaces.
  ///
  /// In en, this message translates to:
  /// **'No mission with an address on the map'**
  String get mapNoPlaces;

  /// No description provided for @mapNoPlacesBody.
  ///
  /// In en, this message translates to:
  /// **'Missions with a position appear here.'**
  String get mapNoPlacesBody;

  /// No description provided for @mapMe.
  ///
  /// In en, this message translates to:
  /// **'My position'**
  String get mapMe;

  /// No description provided for @mapNoMe.
  ///
  /// In en, this message translates to:
  /// **'Your position is not available. Check that location is on and allowed.'**
  String get mapNoMe;

  /// No description provided for @mapSave.
  ///
  /// In en, this message translates to:
  /// **'Save this area'**
  String get mapSave;

  /// No description provided for @mapSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving the map: {percent}%'**
  String mapSaving(String percent);

  /// No description provided for @mapSaved.
  ///
  /// In en, this message translates to:
  /// **'This area is available offline.'**
  String get mapSaved;

  /// No description provided for @mapSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Part of the map could not be saved. Try again with a better network.'**
  String get mapSaveFailed;

  /// No description provided for @mapTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Zoom in to save a smaller area.'**
  String get mapTooLarge;

  /// No description provided for @pickingTitle.
  ///
  /// In en, this message translates to:
  /// **'Picking list'**
  String get pickingTitle;

  /// No description provided for @pickingEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing to pick'**
  String get pickingEmpty;

  /// No description provided for @pickingEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Lines of accepted orders appear here, sorted by aisle.'**
  String get pickingEmptyBody;

  /// No description provided for @aisle.
  ///
  /// In en, this message translates to:
  /// **'Aisle {name}'**
  String aisle(String name);

  /// No description provided for @roomsTitle.
  ///
  /// In en, this message translates to:
  /// **'Rooms'**
  String get roomsTitle;

  /// No description provided for @roomsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No room to do'**
  String get roomsEmpty;

  /// No description provided for @roomsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Rooms with an open mission appear here, floor by floor.'**
  String get roomsEmptyBody;

  /// No description provided for @floor.
  ///
  /// In en, this message translates to:
  /// **'Floor {name}'**
  String floor(String name);

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Colours'**
  String get appearance;

  /// No description provided for @appearanceBody.
  ///
  /// In en, this message translates to:
  /// **'Applied to every screen at once.'**
  String get appearanceBody;

  /// No description provided for @themePetrol.
  ///
  /// In en, this message translates to:
  /// **'Petrol'**
  String get themePetrol;

  /// No description provided for @themeCobalt.
  ///
  /// In en, this message translates to:
  /// **'Cobalt'**
  String get themeCobalt;

  /// No description provided for @themePlum.
  ///
  /// In en, this message translates to:
  /// **'Plum'**
  String get themePlum;

  /// No description provided for @themeBrick.
  ///
  /// In en, this message translates to:
  /// **'Brick'**
  String get themeBrick;

  /// No description provided for @themeForest.
  ///
  /// In en, this message translates to:
  /// **'Forest'**
  String get themeForest;

  /// No description provided for @themeGraphite.
  ///
  /// In en, this message translates to:
  /// **'Graphite'**
  String get themeGraphite;

  /// No description provided for @themeCustom.
  ///
  /// In en, this message translates to:
  /// **'My colours'**
  String get themeCustom;

  /// No description provided for @mainColour.
  ///
  /// In en, this message translates to:
  /// **'Main colour'**
  String get mainColour;

  /// No description provided for @accentColour.
  ///
  /// In en, this message translates to:
  /// **'Accent colour'**
  String get accentColour;

  /// No description provided for @hue.
  ///
  /// In en, this message translates to:
  /// **'Hue'**
  String get hue;

  /// No description provided for @strength.
  ///
  /// In en, this message translates to:
  /// **'Strength'**
  String get strength;

  /// No description provided for @lightness.
  ///
  /// In en, this message translates to:
  /// **'Lightness'**
  String get lightness;

  /// No description provided for @brightness.
  ///
  /// In en, this message translates to:
  /// **'Light or dark'**
  String get brightness;

  /// No description provided for @modeSystem.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get modeSystem;

  /// No description provided for @modeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get modeLight;

  /// No description provided for @modeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get modeDark;

  /// No description provided for @contrastNote.
  ///
  /// In en, this message translates to:
  /// **'Texts are adjusted to stay readable in full sun, whatever the colours.'**
  String get contrastNote;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'Same as the phone'**
  String get languageSystem;

  /// No description provided for @trackingTitle.
  ///
  /// In en, this message translates to:
  /// **'Share my position during missions'**
  String get trackingTitle;

  /// No description provided for @trackingBody.
  ///
  /// In en, this message translates to:
  /// **'Recorded only while a mission is in progress. It stops as soon as the mission ends.'**
  String get trackingBody;

  /// No description provided for @trackingOn.
  ///
  /// In en, this message translates to:
  /// **'Your position is being recorded for {code}.'**
  String trackingOn(String code);

  /// No description provided for @trackingBlocked.
  ///
  /// In en, this message translates to:
  /// **'The phone does not allow the position. Nothing is recorded.'**
  String get trackingBlocked;

  /// No description provided for @trackingAskTitle.
  ///
  /// In en, this message translates to:
  /// **'Share your position?'**
  String get trackingAskTitle;

  /// No description provided for @trackingAskBody.
  ///
  /// In en, this message translates to:
  /// **'The dispatcher can follow this mission and send help faster. Your position is recorded only while a mission is in progress. You can change this at any time under More.'**
  String get trackingAskBody;

  /// No description provided for @trackingYes.
  ///
  /// In en, this message translates to:
  /// **'Share during missions'**
  String get trackingYes;

  /// No description provided for @trackingNo.
  ///
  /// In en, this message translates to:
  /// **'Do not share'**
  String get trackingNo;

  /// No description provided for @trackingNotice.
  ///
  /// In en, this message translates to:
  /// **'Mission in progress'**
  String get trackingNotice;

  /// No description provided for @trackingNoticeBody.
  ///
  /// In en, this message translates to:
  /// **'Your position is recorded until the mission ends.'**
  String get trackingNoticeBody;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @signOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get signOutTitle;

  /// No description provided for @signOutClean.
  ///
  /// In en, this message translates to:
  /// **'Everything has been sent.'**
  String get signOutClean;

  /// No description provided for @signOutUnsent.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 action is not sent yet. It stays encrypted on this phone and is sent when you sign in here again.} other{{count} actions are not sent yet. They stay encrypted on this phone and are sent when you sign in here again.}}'**
  String signOutUnsent(int count);

  /// No description provided for @unsent.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Everything is sent} one{1 action to send} other{{count} actions to send}}'**
  String unsent(int count);

  /// No description provided for @pushOff.
  ///
  /// In en, this message translates to:
  /// **'Notifications with the app closed are off: this build has no Firebase configuration.'**
  String get pushOff;

  /// No description provided for @mockTitle.
  ///
  /// In en, this message translates to:
  /// **'Mock dispatcher'**
  String get mockTitle;

  /// No description provided for @mockBody.
  ///
  /// In en, this message translates to:
  /// **'This build is not connected to Dispatcher AI. Use these buttons to play the dispatcher.'**
  String get mockBody;

  /// No description provided for @mockBadge.
  ///
  /// In en, this message translates to:
  /// **'Mock data'**
  String get mockBadge;

  /// No description provided for @mockOffline.
  ///
  /// In en, this message translates to:
  /// **'Cut the network'**
  String get mockOffline;

  /// No description provided for @mockNew.
  ///
  /// In en, this message translates to:
  /// **'Send a new mission'**
  String get mockNew;

  /// No description provided for @mockReassign.
  ///
  /// In en, this message translates to:
  /// **'Give the next mission to someone else'**
  String get mockReassign;

  /// No description provided for @mockUrgent.
  ///
  /// In en, this message translates to:
  /// **'Make the next mission urgent'**
  String get mockUrgent;

  /// No description provided for @mockReset.
  ///
  /// In en, this message translates to:
  /// **'Start again with fresh missions'**
  String get mockReset;

  /// No description provided for @mockCodes.
  ///
  /// In en, this message translates to:
  /// **'Codes of this mission'**
  String get mockCodes;

  /// No description provided for @mockNothing.
  ///
  /// In en, this message translates to:
  /// **'There is no open mission.'**
  String get mockNothing;

  /// No description provided for @mockSent.
  ///
  /// In en, this message translates to:
  /// **'Done. Changes made offline arrive when the network is back.'**
  String get mockSent;
}

class _L10nDelegate extends LocalizationsDelegate<L10n> {
  const _L10nDelegate();

  @override
  Future<L10n> load(Locale locale) {
    return SynchronousFuture<L10n>(lookupL10n(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['ar', 'en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_L10nDelegate old) => false;
}

L10n lookupL10n(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar': return L10nAr();
    case 'en': return L10nEn();
    case 'fr': return L10nFr();
  }

  throw FlutterError(
    'L10n.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}

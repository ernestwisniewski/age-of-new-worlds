import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'aonw_localizations_de.dart';
import 'aonw_localizations_en.dart';
import 'aonw_localizations_es.dart';
import 'aonw_localizations_fr.dart';
import 'aonw_localizations_nl.dart';
import 'aonw_localizations_pl.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AonwLocalizations
/// returned by `AonwLocalizations.of(context)`.
///
/// Applications need to include `AonwLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/aonw_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AonwLocalizations.localizationsDelegates,
///   supportedLocales: AonwLocalizations.supportedLocales,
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
/// be consistent with the languages listed in the AonwLocalizations.supportedLocales
/// property.
abstract class AonwLocalizations {
  AonwLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AonwLocalizations of(BuildContext context) {
    return Localizations.of<AonwLocalizations>(context, AonwLocalizations)!;
  }

  static const LocalizationsDelegate<AonwLocalizations> delegate =
      _AonwLocalizationsDelegate();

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
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('nl'),
    Locale('pl'),
  ];

  /// No description provided for @foundingChooseTiles.
  ///
  /// In en, this message translates to:
  /// **'Choose the highlighted tiles on the map.'**
  String get foundingChooseTiles;

  /// No description provided for @foundingReady.
  ///
  /// In en, this message translates to:
  /// **'You can now found the city.'**
  String get foundingReady;

  /// No description provided for @foundingTileList.
  ///
  /// In en, this message translates to:
  /// **'Tile list'**
  String get foundingTileList;

  /// No description provided for @locationDirection.
  ///
  /// In en, this message translates to:
  /// **'{direction, select, here{Here} north{North} northEast{Northeast} east{East} southEast{Southeast} south{South} southWest{Southwest} west{West} northWest{Northwest} other{Here}}'**
  String locationDirection(String direction);

  /// No description provided for @combatAttackAction.
  ///
  /// In en, this message translates to:
  /// **'Attack'**
  String get combatAttackAction;

  /// No description provided for @combatCancelAttack.
  ///
  /// In en, this message translates to:
  /// **'Cancel attack'**
  String get combatCancelAttack;

  /// No description provided for @combatAttackInstructionEmpty.
  ///
  /// In en, this message translates to:
  /// **'Choose a highlighted enemy or its hex to see the combat forecast.'**
  String get combatAttackInstructionEmpty;

  /// No description provided for @combatAttackInstructionSelected.
  ///
  /// In en, this message translates to:
  /// **'Review the combat forecast and confirm the attack.'**
  String get combatAttackInstructionSelected;

  /// No description provided for @combatPreviewBody.
  ///
  /// In en, this message translates to:
  /// **'Damage and retaliation are ranges. Confirm to issue the attack.'**
  String get combatPreviewBody;

  /// No description provided for @combatForecastTitle.
  ///
  /// In en, this message translates to:
  /// **'Combat forecast'**
  String get combatForecastTitle;

  /// No description provided for @combatAttackerLabel.
  ///
  /// In en, this message translates to:
  /// **'Attacker'**
  String get combatAttackerLabel;

  /// No description provided for @combatDefenderLabel.
  ///
  /// In en, this message translates to:
  /// **'Defender'**
  String get combatDefenderLabel;

  /// No description provided for @researchUnlockSource.
  ///
  /// In en, this message translates to:
  /// **'Unlocked by: {technology}'**
  String researchUnlockSource(String technology);

  /// No description provided for @moveTargeting.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get moveTargeting;

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Age of New Worlds'**
  String get appTitle;

  /// No description provided for @mainMenuTitle.
  ///
  /// In en, this message translates to:
  /// **'Main menu'**
  String get mainMenuTitle;

  /// No description provided for @mainMenuWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome to the Age of New Worlds. Build cities, lead commanders, discover new lands, and write the history of your civilization.'**
  String get mainMenuWelcome;

  /// No description provided for @mainMenuSynopsisTitle.
  ///
  /// In en, this message translates to:
  /// **'Build · Research · Command'**
  String get mainMenuSynopsisTitle;

  /// No description provided for @mainMenuWhatsNew.
  ///
  /// In en, this message translates to:
  /// **'What\'s new'**
  String get mainMenuWhatsNew;

  /// No description provided for @singlePlayer.
  ///
  /// In en, this message translates to:
  /// **'Single player'**
  String get singlePlayer;

  /// No description provided for @singlePlayerSublabel.
  ///
  /// In en, this message translates to:
  /// **'Play against the computer'**
  String get singlePlayerSublabel;

  /// No description provided for @multiplayerSublabel.
  ///
  /// In en, this message translates to:
  /// **'Play online'**
  String get multiplayerSublabel;

  /// No description provided for @hotseat.
  ///
  /// In en, this message translates to:
  /// **'Hotseat'**
  String get hotseat;

  /// No description provided for @hotseatSublabel.
  ///
  /// In en, this message translates to:
  /// **'Players sharing one device'**
  String get hotseatSublabel;

  /// No description provided for @hotseatUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Hotseat setup is not available yet.'**
  String get hotseatUnavailable;

  /// No description provided for @hotseatHandoffTitle.
  ///
  /// In en, this message translates to:
  /// **'Pass the device'**
  String get hotseatHandoffTitle;

  /// No description provided for @hotseatHandoffBody.
  ///
  /// In en, this message translates to:
  /// **'Give the device to {name}. Their map remains hidden until they confirm.'**
  String hotseatHandoffBody(String name);

  /// No description provided for @hotseatContinueAs.
  ///
  /// In en, this message translates to:
  /// **'Continue as {name}'**
  String hotseatContinueAs(String name);

  /// No description provided for @hotseatHandoffSwitching.
  ///
  /// In en, this message translates to:
  /// **'Preparing the next player'**
  String get hotseatHandoffSwitching;

  /// No description provided for @hotseatHandoffFailure.
  ///
  /// In en, this message translates to:
  /// **'The next local player could not be opened safely.'**
  String get hotseatHandoffFailure;

  /// No description provided for @loadGame.
  ///
  /// In en, this message translates to:
  /// **'Load game'**
  String get loadGame;

  /// No description provided for @loadGameSublabel.
  ///
  /// In en, this message translates to:
  /// **'Saved games and replays'**
  String get loadGameSublabel;

  /// No description provided for @exitGame.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get exitGame;

  /// No description provided for @instructions.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get instructions;

  /// No description provided for @creditsTitle.
  ///
  /// In en, this message translates to:
  /// **'Credits'**
  String get creditsTitle;

  /// No description provided for @creditsCreatedBy.
  ///
  /// In en, this message translates to:
  /// **'Created by {name}'**
  String creditsCreatedBy(String name);

  /// No description provided for @devlogLinkLabel.
  ///
  /// In en, this message translates to:
  /// **'Development journal: ernest.dev'**
  String get devlogLinkLabel;

  /// No description provided for @feedbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Feedback'**
  String get feedbackTitle;

  /// No description provided for @feedbackDescription.
  ///
  /// In en, this message translates to:
  /// **'Share ideas, report problems and follow development with the Age of New Worlds community.'**
  String get feedbackDescription;

  /// No description provided for @openFeedback.
  ///
  /// In en, this message translates to:
  /// **'Open r/aonw'**
  String get openFeedback;

  /// No description provided for @externalLinkUnavailable.
  ///
  /// In en, this message translates to:
  /// **'External links are unavailable on this platform.'**
  String get externalLinkUnavailable;

  /// No description provided for @serverUpdateSoon.
  ///
  /// In en, this message translates to:
  /// **'A newer version is ready and will appear on this platform soon. Check your store or launcher again shortly.'**
  String get serverUpdateSoon;

  /// No description provided for @continueGame.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueGame;

  /// No description provided for @resumingGame.
  ///
  /// In en, this message translates to:
  /// **'Resuming game'**
  String get resumingGame;

  /// No description provided for @newGame.
  ///
  /// In en, this message translates to:
  /// **'New game'**
  String get newGame;

  /// No description provided for @multiplayerTitle.
  ///
  /// In en, this message translates to:
  /// **'Multiplayer'**
  String get multiplayerTitle;

  /// No description provided for @multiplayerUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Multiplayer is unavailable in this build.'**
  String get multiplayerUnavailable;

  /// No description provided for @loadingMultiplayer.
  ///
  /// In en, this message translates to:
  /// **'Connecting to multiplayer'**
  String get loadingMultiplayer;

  /// No description provided for @multiplayerAuthenticationTitle.
  ///
  /// In en, this message translates to:
  /// **'AoNW account'**
  String get multiplayerAuthenticationTitle;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @displayNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get displayNameLabel;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get invalidEmail;

  /// No description provided for @invalidPassword.
  ///
  /// In en, this message translates to:
  /// **'Use at least 12 characters.'**
  String get invalidPassword;

  /// No description provided for @invalidDisplayName.
  ///
  /// In en, this message translates to:
  /// **'Enter a display name.'**
  String get invalidDisplayName;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @createNewAccount.
  ///
  /// In en, this message translates to:
  /// **'Create a new account'**
  String get createNewAccount;

  /// No description provided for @useExistingAccount.
  ///
  /// In en, this message translates to:
  /// **'Use an existing account'**
  String get useExistingAccount;

  /// No description provided for @multiplayerLobbyTitle.
  ///
  /// In en, this message translates to:
  /// **'Match lobby'**
  String get multiplayerLobbyTitle;

  /// No description provided for @signedInAccount.
  ///
  /// In en, this message translates to:
  /// **'Account: {userId}'**
  String signedInAccount(String userId);

  /// No description provided for @multiplayerSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Create online game'**
  String get multiplayerSetupTitle;

  /// No description provided for @multiplayerSetupIntro.
  ///
  /// In en, this message translates to:
  /// **'Choose your civilization and map before opening the authoritative waiting room.'**
  String get multiplayerSetupIntro;

  /// No description provided for @multiplayerTurnModeDescription.
  ///
  /// In en, this message translates to:
  /// **'All players act during one shared turn. The engine resolves it after every required submission or the authoritative timeout.'**
  String get multiplayerTurnModeDescription;

  /// No description provided for @continueToLobby.
  ///
  /// In en, this message translates to:
  /// **'Continue to lobby'**
  String get continueToLobby;

  /// No description provided for @createMultiplayerMatch.
  ///
  /// In en, this message translates to:
  /// **'Create match'**
  String get createMultiplayerMatch;

  /// No description provided for @joinMultiplayerMatch.
  ///
  /// In en, this message translates to:
  /// **'Join match'**
  String get joinMultiplayerMatch;

  /// No description provided for @matchIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Match ID'**
  String get matchIdLabel;

  /// No description provided for @playerSeatLabel.
  ///
  /// In en, this message translates to:
  /// **'Player seat'**
  String get playerSeatLabel;

  /// No description provided for @playerSeatOne.
  ///
  /// In en, this message translates to:
  /// **'Player one'**
  String get playerSeatOne;

  /// No description provided for @playerSeatTwo.
  ///
  /// In en, this message translates to:
  /// **'Player two'**
  String get playerSeatTwo;

  /// No description provided for @playerSeatNumber.
  ///
  /// In en, this message translates to:
  /// **'Player {number}'**
  String playerSeatNumber(int number);

  /// No description provided for @refreshMatches.
  ///
  /// In en, this message translates to:
  /// **'Refresh matches'**
  String get refreshMatches;

  /// No description provided for @yourMatches.
  ///
  /// In en, this message translates to:
  /// **'Your matches'**
  String get yourMatches;

  /// No description provided for @noMultiplayerMatches.
  ///
  /// In en, this message translates to:
  /// **'No joined matches yet.'**
  String get noMultiplayerMatches;

  /// No description provided for @matchRevision.
  ///
  /// In en, this message translates to:
  /// **'Revision {revision} · event offset {eventOffset}'**
  String matchRevision(int revision, int eventOffset);

  /// No description provided for @multiplayerMatchPhase.
  ///
  /// In en, this message translates to:
  /// **'Status: {phase, select, lobby{waiting room} running{in progress} finished{finished} abandoned{abandoned} other{unknown}}'**
  String multiplayerMatchPhase(String phase);

  /// No description provided for @multiplayerWaitingRoomTitle.
  ///
  /// In en, this message translates to:
  /// **'Match waiting room'**
  String get multiplayerWaitingRoomTitle;

  /// No description provided for @multiplayerPresence.
  ///
  /// In en, this message translates to:
  /// **'{phase, select, ready{Ready} connected{Connected} connecting{Connecting} reconnecting{Reconnecting} offline{Offline} open{Open seat} other{Offline}}'**
  String multiplayerPresence(String phase);

  /// No description provided for @multiplayerReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get multiplayerReady;

  /// No description provided for @multiplayerNotReady.
  ///
  /// In en, this message translates to:
  /// **'Not ready'**
  String get multiplayerNotReady;

  /// No description provided for @multiplayerSeatOpen.
  ///
  /// In en, this message translates to:
  /// **'Open player seat'**
  String get multiplayerSeatOpen;

  /// No description provided for @multiplayerHumanSeat.
  ///
  /// In en, this message translates to:
  /// **'Human'**
  String get multiplayerHumanSeat;

  /// No description provided for @multiplayerAiSeat.
  ///
  /// In en, this message translates to:
  /// **'Computer'**
  String get multiplayerAiSeat;

  /// No description provided for @multiplayerHost.
  ///
  /// In en, this message translates to:
  /// **'Host'**
  String get multiplayerHost;

  /// No description provided for @multiplayerCurrentPlayer.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get multiplayerCurrentPlayer;

  /// No description provided for @markReady.
  ///
  /// In en, this message translates to:
  /// **'Mark ready'**
  String get markReady;

  /// No description provided for @markNotReady.
  ///
  /// In en, this message translates to:
  /// **'Withdraw readiness'**
  String get markNotReady;

  /// No description provided for @waitingForPlayers.
  ///
  /// In en, this message translates to:
  /// **'Every human player must be connected and ready before the match starts.'**
  String get waitingForPlayers;

  /// No description provided for @refreshMatch.
  ///
  /// In en, this message translates to:
  /// **'Refresh match'**
  String get refreshMatch;

  /// No description provided for @leaveMultiplayerMatch.
  ///
  /// In en, this message translates to:
  /// **'Leave match'**
  String get leaveMultiplayerMatch;

  /// No description provided for @multiplayerResignTitle.
  ///
  /// In en, this message translates to:
  /// **'Resign from this match?'**
  String get multiplayerResignTitle;

  /// No description provided for @multiplayerResignBody.
  ///
  /// In en, this message translates to:
  /// **'Your participation will end immediately and this action cannot be undone.'**
  String get multiplayerResignBody;

  /// No description provided for @multiplayerResignConfirm.
  ///
  /// In en, this message translates to:
  /// **'Resign'**
  String get multiplayerResignConfirm;

  /// No description provided for @multiplayerMatchTitle.
  ///
  /// In en, this message translates to:
  /// **'Online match'**
  String get multiplayerMatchTitle;

  /// No description provided for @multiplayerParticipants.
  ///
  /// In en, this message translates to:
  /// **'Participants'**
  String get multiplayerParticipants;

  /// No description provided for @multiplayerRemoveParticipant.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get multiplayerRemoveParticipant;

  /// No description provided for @multiplayerRemoveParticipantTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove participant?'**
  String get multiplayerRemoveParticipantTitle;

  /// No description provided for @multiplayerRemoveParticipantBody.
  ///
  /// In en, this message translates to:
  /// **'Remove {name} from this match? They will no longer be able to reconnect.'**
  String multiplayerRemoveParticipantBody(String name);

  /// No description provided for @cancelDialog.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelDialog;

  /// No description provided for @matchIdentifier.
  ///
  /// In en, this message translates to:
  /// **'Match: {matchId}'**
  String matchIdentifier(String matchId);

  /// No description provided for @playerIdentifier.
  ///
  /// In en, this message translates to:
  /// **'Player: {playerId}'**
  String playerIdentifier(String playerId);

  /// No description provided for @multiplayerTurn.
  ///
  /// In en, this message translates to:
  /// **'Turn {turn}'**
  String multiplayerTurn(int turn);

  /// No description provided for @multiplayerSubmissionProgress.
  ///
  /// In en, this message translates to:
  /// **'Submitted {submitted} of {required}'**
  String multiplayerSubmissionProgress(int submitted, int required);

  /// No description provided for @visibleUnits.
  ///
  /// In en, this message translates to:
  /// **'Visible units: {count}'**
  String visibleUnits(int count);

  /// No description provided for @networkPhase.
  ///
  /// In en, this message translates to:
  /// **'Connection: {phase, select, connecting{connecting} ready{online} reconnecting{reconnecting} resyncing{synchronizing} failed{offline} closed{closed} other{unavailable}}'**
  String networkPhase(String phase);

  /// No description provided for @submitTurn.
  ///
  /// In en, this message translates to:
  /// **'Submit turn'**
  String get submitTurn;

  /// No description provided for @reconnect.
  ///
  /// In en, this message translates to:
  /// **'Reconnect'**
  String get reconnect;

  /// No description provided for @backToLobby.
  ///
  /// In en, this message translates to:
  /// **'Back to lobby'**
  String get backToLobby;

  /// No description provided for @multiplayerFailure.
  ///
  /// In en, this message translates to:
  /// **'{code, select, client_update_required{Update the client before connecting.} authentication_required{Sign in again to continue.} invalid_authentication_response{The authentication response was invalid.} authentication_identity_changed{The account identity changed during refresh.} connection_interrupted{The connection was interrupted. Reconnect to synchronize the match.} invalid_server_response{The server response failed validation.} invalid_command_sequence{The command sequence was not contiguous.} invalid_resync_sequence{The synchronized state moved backwards.} invalid_match_lifecycle{The match lifecycle response was inconsistent.} match_not_found{The match was not found.} match_not_started{The match has not been started by its host.} match_already_started{The match has already started.} host_required{Only the host can perform this action.} lobby_not_ready{Every human player must be connected and ready before the match starts.} participant_not_claimable{Computer-controlled seats cannot be claimed.} participant_not_active{That participant is no longer active.} invalid_kick_target{The host cannot remove itself.} player_seat_taken{That player seat is already occupied.} other{The multiplayer request could not be completed.}}'**
  String multiplayerFailure(String code);

  /// No description provided for @helpTitle.
  ///
  /// In en, this message translates to:
  /// **'How to play'**
  String get helpTitle;

  /// No description provided for @helpIntroduction.
  ///
  /// In en, this message translates to:
  /// **'Build a civilization turn by turn. The engine resolves every rule; this guide explains the decisions available in the client.'**
  String get helpIntroduction;

  /// No description provided for @helpObjectiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Pursue the objective'**
  String get helpObjectiveTitle;

  /// No description provided for @helpObjectiveBody.
  ///
  /// In en, this message translates to:
  /// **'Expand, develop cities and complete the scenario objectives before your opponent. Open Strategic objectives on the map to review the authored goals.'**
  String get helpObjectiveBody;

  /// No description provided for @helpMapTitle.
  ///
  /// In en, this message translates to:
  /// **'Explore and command'**
  String get helpMapTitle;

  /// No description provided for @helpMapBody.
  ///
  /// In en, this message translates to:
  /// **'Select a visible hex to inspect it. Select your unit, choose a highlighted destination and confirm the route. Keyboard, gamepad and touch controls use the same commands.'**
  String get helpMapBody;

  /// No description provided for @helpDevelopmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Develop your civilization'**
  String get helpDevelopmentTitle;

  /// No description provided for @helpDevelopmentBody.
  ///
  /// In en, this message translates to:
  /// **'Use city, research, production, worker, logistics, artifact and diplomacy panels when their actions become available.'**
  String get helpDevelopmentBody;

  /// No description provided for @helpTurnTitle.
  ///
  /// In en, this message translates to:
  /// **'End the turn deliberately'**
  String get helpTurnTitle;

  /// No description provided for @helpTurnBody.
  ///
  /// In en, this message translates to:
  /// **'Finish your actions, then end the turn. The computer completes its authoritative turn before control returns to you.'**
  String get helpTurnBody;

  /// No description provided for @helpSaveReplayTitle.
  ///
  /// In en, this message translates to:
  /// **'Save and review'**
  String get helpSaveReplayTitle;

  /// No description provided for @helpSaveReplayBody.
  ///
  /// In en, this message translates to:
  /// **'Save from the map. Continue opens the latest valid save, and Replay reviews the authoritative command history without changing the game.'**
  String get helpSaveReplayBody;

  /// No description provided for @startOnboarding.
  ///
  /// In en, this message translates to:
  /// **'Start guided introduction'**
  String get startOnboarding;

  /// No description provided for @onboardingTitle.
  ///
  /// In en, this message translates to:
  /// **'Guided introduction'**
  String get onboardingTitle;

  /// No description provided for @onboardingProgress.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {count}'**
  String onboardingProgress(int step, int count);

  /// No description provided for @onboardingExploreTitle.
  ///
  /// In en, this message translates to:
  /// **'Read the map'**
  String get onboardingExploreTitle;

  /// No description provided for @onboardingExploreBody.
  ///
  /// In en, this message translates to:
  /// **'The map shows only information visible to your player. Select hexes to inspect terrain, cities and units, then pan or zoom to plan your next action.'**
  String get onboardingExploreBody;

  /// No description provided for @onboardingCommandTitle.
  ///
  /// In en, this message translates to:
  /// **'Give precise commands'**
  String get onboardingCommandTitle;

  /// No description provided for @onboardingCommandBody.
  ///
  /// In en, this message translates to:
  /// **'Available destinations and actions come from the game engine. Choose one, review the preview and confirm; rejected or stale commands never change the match.'**
  String get onboardingCommandBody;

  /// No description provided for @onboardingDevelopTitle.
  ///
  /// In en, this message translates to:
  /// **'Build a long-term advantage'**
  String get onboardingDevelopTitle;

  /// No description provided for @onboardingDevelopBody.
  ///
  /// In en, this message translates to:
  /// **'Cities, production, research, workers, logistics, artifacts and diplomacy shape your strategy. Their panels expose only actions currently allowed by the engine.'**
  String get onboardingDevelopBody;

  /// No description provided for @onboardingContinueTitle.
  ///
  /// In en, this message translates to:
  /// **'Continue with confidence'**
  String get onboardingContinueTitle;

  /// No description provided for @onboardingContinueBody.
  ///
  /// In en, this message translates to:
  /// **'Save the authoritative match before leaving. Continue validates it in a fresh engine session, while Replay provides a read-only review of the same history.'**
  String get onboardingContinueBody;

  /// No description provided for @previousOnboardingStep.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previousOnboardingStep;

  /// No description provided for @nextOnboardingStep.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get nextOnboardingStep;

  /// No description provided for @skipOnboarding.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skipOnboarding;

  /// No description provided for @finishOnboarding.
  ///
  /// In en, this message translates to:
  /// **'Create a game'**
  String get finishOnboarding;

  /// No description provided for @newGameTitle.
  ///
  /// In en, this message translates to:
  /// **'Create local game'**
  String get newGameTitle;

  /// No description provided for @singlePlayerSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Play with the computer'**
  String get singlePlayerSetupTitle;

  /// No description provided for @singlePlayerSetupIntro.
  ///
  /// In en, this message translates to:
  /// **'Choose your civilization and set up your game.'**
  String get singlePlayerSetupIntro;

  /// No description provided for @hotseatSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Play in hotseat mode'**
  String get hotseatSetupTitle;

  /// No description provided for @hotseatSetupIntro.
  ///
  /// In en, this message translates to:
  /// **'Share one device. Every human view stays hidden until the next player confirms the handoff.'**
  String get hotseatSetupIntro;

  /// No description provided for @chooseCivilizationTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose civilization'**
  String get chooseCivilizationTitle;

  /// No description provided for @gameSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Game setup'**
  String get gameSetupTitle;

  /// No description provided for @gamePaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Game pace'**
  String get gamePaceTitle;

  /// No description provided for @gamePaceName.
  ///
  /// In en, this message translates to:
  /// **'{value, select, standard60{≈ 60 min} normal90{≈ 90 min} long120{≈ 120 min} unlimited{Unlimited} other{Unknown}}'**
  String gamePaceName(String value);

  /// No description provided for @turnModeTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn mode'**
  String get turnModeTitle;

  /// No description provided for @turnModeName.
  ///
  /// In en, this message translates to:
  /// **'{value, select, sequential{Traditional} simultaneous{Simultaneous} other{Unknown}}'**
  String turnModeName(String value);

  /// No description provided for @turnModeSequentialDescription.
  ///
  /// In en, this message translates to:
  /// **'Civilizations complete and resolve their turns one after another.'**
  String get turnModeSequentialDescription;

  /// No description provided for @turnModeSimultaneousDescription.
  ///
  /// In en, this message translates to:
  /// **'You and the computer act within one shared turn before the engine resolves its common phases.'**
  String get turnModeSimultaneousDescription;

  /// No description provided for @opponentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Opponents'**
  String get opponentsTitle;

  /// No description provided for @opponentControlLabel.
  ///
  /// In en, this message translates to:
  /// **'Opponent control'**
  String get opponentControlLabel;

  /// No description provided for @opponentNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Opponent {number}'**
  String opponentNumberLabel(int number);

  /// No description provided for @humanOpponent.
  ///
  /// In en, this message translates to:
  /// **'Human player'**
  String get humanOpponent;

  /// No description provided for @aiOpponent.
  ///
  /// In en, this message translates to:
  /// **'Computer'**
  String get aiOpponent;

  /// No description provided for @mapSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get mapSetupTitle;

  /// No description provided for @mapSetupBody.
  ///
  /// In en, this message translates to:
  /// **'A compact authored 7 × 7 map for a focused two-civilization match.'**
  String get mapSetupBody;

  /// No description provided for @mapSetupDetails.
  ///
  /// In en, this message translates to:
  /// **'{mapName} · {columns} × {rows} · {players} civilizations'**
  String mapSetupDetails(String mapName, int columns, int rows, int players);

  /// No description provided for @victoryPathsTitle.
  ///
  /// In en, this message translates to:
  /// **'Victory paths'**
  String get victoryPathsTitle;

  /// No description provided for @victoryPathsBody.
  ///
  /// In en, this message translates to:
  /// **'Conquest, domination, culture and score are resolved by the game engine.'**
  String get victoryPathsBody;

  /// No description provided for @settlementToEmpireTitle.
  ///
  /// In en, this message translates to:
  /// **'From settlement to empire'**
  String get settlementToEmpireTitle;

  /// No description provided for @settlementToEmpireBody.
  ///
  /// In en, this message translates to:
  /// **'Explore, found cities, research, produce armies and build lasting advantages.'**
  String get settlementToEmpireBody;

  /// No description provided for @continueToSummary.
  ///
  /// In en, this message translates to:
  /// **'Continue to summary'**
  String get continueToSummary;

  /// No description provided for @gameSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Expedition ready'**
  String get gameSummaryTitle;

  /// No description provided for @gameSummaryIntro.
  ///
  /// In en, this message translates to:
  /// **'Review every local participant before creating the match.'**
  String get gameSummaryIntro;

  /// No description provided for @summaryModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Mode'**
  String get summaryModeLabel;

  /// No description provided for @summaryTurnModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Turns'**
  String get summaryTurnModeLabel;

  /// No description provided for @summaryCivilizationLabel.
  ///
  /// In en, this message translates to:
  /// **'Your civilization'**
  String get summaryCivilizationLabel;

  /// No description provided for @summaryOpponentLabel.
  ///
  /// In en, this message translates to:
  /// **'Opponent'**
  String get summaryOpponentLabel;

  /// No description provided for @summaryMapLabel.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get summaryMapLabel;

  /// No description provided for @summaryFogLabel.
  ///
  /// In en, this message translates to:
  /// **'Fog of war'**
  String get summaryFogLabel;

  /// No description provided for @summaryAiLabel.
  ///
  /// In en, this message translates to:
  /// **'Computer profile'**
  String get summaryAiLabel;

  /// No description provided for @changeSetup.
  ///
  /// In en, this message translates to:
  /// **'Change setup'**
  String get changeSetup;

  /// No description provided for @localModeName.
  ///
  /// In en, this message translates to:
  /// **'{value, select, singlePlayer{Single player} hotseat{Hotseat} other{Local game}}'**
  String localModeName(String value);

  /// No description provided for @participantControlName.
  ///
  /// In en, this message translates to:
  /// **'{value, select, human{Human} ai{Computer} other{Unknown}}'**
  String participantControlName(String value);

  /// No description provided for @fogSettingName.
  ///
  /// In en, this message translates to:
  /// **'{value, select, enabled{Enabled} disabled{Disabled} other{Unknown}}'**
  String fogSettingName(String value);

  /// No description provided for @defaultSecondPlayerName.
  ///
  /// In en, this message translates to:
  /// **'Player 2'**
  String get defaultSecondPlayerName;

  /// No description provided for @defaultNumberedPlayerName.
  ///
  /// In en, this message translates to:
  /// **'Player {number}'**
  String defaultNumberedPlayerName(int number);

  /// No description provided for @defaultNumberedAiName.
  ///
  /// In en, this message translates to:
  /// **'Computer {number}'**
  String defaultNumberedAiName(int number);

  /// No description provided for @scenarioLabel.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get scenarioLabel;

  /// No description provided for @localScenarioName.
  ///
  /// In en, this message translates to:
  /// **'{value, select, starterDuel{Starter} dravonia{Dravonia} myranth{Myranth} terenos{Terenos} verdantia{Verdantia} other{Local map}}'**
  String localScenarioName(String value);

  /// No description provided for @humanCountryLabel.
  ///
  /// In en, this message translates to:
  /// **'Your country'**
  String get humanCountryLabel;

  /// No description provided for @aiCountryLabel.
  ///
  /// In en, this message translates to:
  /// **'AI country'**
  String get aiCountryLabel;

  /// No description provided for @aiDifficultyLabel.
  ///
  /// In en, this message translates to:
  /// **'AI difficulty'**
  String get aiDifficultyLabel;

  /// No description provided for @aiPersonaLabel.
  ///
  /// In en, this message translates to:
  /// **'AI personality'**
  String get aiPersonaLabel;

  /// No description provided for @fogOfWarLabel.
  ///
  /// In en, this message translates to:
  /// **'Fog of war'**
  String get fogOfWarLabel;

  /// No description provided for @startGame.
  ///
  /// In en, this message translates to:
  /// **'Start game'**
  String get startGame;

  /// No description provided for @startingGame.
  ///
  /// In en, this message translates to:
  /// **'Starting game'**
  String get startingGame;

  /// No description provided for @localGameStartFailed.
  ///
  /// In en, this message translates to:
  /// **'The local game could not be started.'**
  String get localGameStartFailed;

  /// No description provided for @saveGame.
  ///
  /// In en, this message translates to:
  /// **'Save game'**
  String get saveGame;

  /// No description provided for @savingGame.
  ///
  /// In en, this message translates to:
  /// **'Saving game'**
  String get savingGame;

  /// No description provided for @gameSaved.
  ///
  /// In en, this message translates to:
  /// **'Game saved'**
  String get gameSaved;

  /// No description provided for @saveFailure.
  ///
  /// In en, this message translates to:
  /// **'{value, select, unavailable{Saving is unavailable for this session.} exportFailed{The game could not be exported.} writeFailed{The save file could not be stored.} other{The game could not be saved.}}'**
  String saveFailure(String value);

  /// No description provided for @resumeFailure.
  ///
  /// In en, this message translates to:
  /// **'{value, select, unavailable{Saved games are unavailable on this platform.} missing{No saved game was found.} unreadable{The saved game could not be read.} incompatible{The saved game is invalid or incompatible with the current game.} other{The saved game could not be resumed.}}'**
  String resumeFailure(String value);

  /// No description provided for @loadGameTitle.
  ///
  /// In en, this message translates to:
  /// **'Load game'**
  String get loadGameTitle;

  /// No description provided for @loadGameEmpty.
  ///
  /// In en, this message translates to:
  /// **'No saved games were found.'**
  String get loadGameEmpty;

  /// No description provided for @loadGameSingleLabel.
  ///
  /// In en, this message translates to:
  /// **'Single player · {scenario}'**
  String loadGameSingleLabel(String scenario);

  /// No description provided for @importSave.
  ///
  /// In en, this message translates to:
  /// **'Import save'**
  String get importSave;

  /// No description provided for @exportSave.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get exportSave;

  /// No description provided for @saveTransferUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Save import and export are unavailable on this platform.'**
  String get saveTransferUnavailable;

  /// No description provided for @saveImportCompleted.
  ///
  /// In en, this message translates to:
  /// **'Imported {map} as a separate saved game.'**
  String saveImportCompleted(String map);

  /// No description provided for @saveExportCompleted.
  ///
  /// In en, this message translates to:
  /// **'Exported {map}.'**
  String saveExportCompleted(String map);

  /// No description provided for @saveTransferFailure.
  ///
  /// In en, this message translates to:
  /// **'{value, select, unavailable{Save transfer is unavailable on this platform.} unreadable{The selected save file could not be read.} tooLarge{The selected save file exceeds the 16 MiB limit.} incompatible{The selected save is invalid or does not match an installed map, ruleset, or engine version.} missing{The selected saved game no longer exists.} writeFailed{The imported save could not be stored.} exportFailed{The save file could not be exported.} other{The save transfer could not be completed.}}'**
  String saveTransferFailure(String value);

  /// No description provided for @replayTitle.
  ///
  /// In en, this message translates to:
  /// **'Replay'**
  String get replayTitle;

  /// No description provided for @loadingReplay.
  ///
  /// In en, this message translates to:
  /// **'Loading replay'**
  String get loadingReplay;

  /// No description provided for @replayUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Replay playback is unavailable.'**
  String get replayUnavailable;

  /// No description provided for @replayFailure.
  ///
  /// In en, this message translates to:
  /// **'{value, select, unavailable{Replay playback is unavailable on this platform.} missing{No replay was found. Save a local game first.} unreadable{The replay file could not be read.} incompatible{The replay is invalid or incompatible with the current game.} seekFailed{The requested replay frame could not be loaded.} other{The replay could not be opened.}}'**
  String replayFailure(String value);

  /// No description provided for @replayMapLabel.
  ///
  /// In en, this message translates to:
  /// **'Replay map'**
  String get replayMapLabel;

  /// No description provided for @replayControls.
  ///
  /// In en, this message translates to:
  /// **'Replay controls'**
  String get replayControls;

  /// No description provided for @playReplay.
  ///
  /// In en, this message translates to:
  /// **'Play replay'**
  String get playReplay;

  /// No description provided for @pauseReplay.
  ///
  /// In en, this message translates to:
  /// **'Pause replay'**
  String get pauseReplay;

  /// No description provided for @saveAndExit.
  ///
  /// In en, this message translates to:
  /// **'Save and exit'**
  String get saveAndExit;

  /// No description provided for @exitWithoutSaving.
  ///
  /// In en, this message translates to:
  /// **'Exit without saving'**
  String get exitWithoutSaving;

  /// No description provided for @unsavedGameWarning.
  ///
  /// In en, this message translates to:
  /// **'Changes since the last save will be lost if you exit without saving.'**
  String get unsavedGameWarning;

  /// No description provided for @gameMenuTitle.
  ///
  /// In en, this message translates to:
  /// **'Game menu'**
  String get gameMenuTitle;

  /// No description provided for @mapLayersTitle.
  ///
  /// In en, this message translates to:
  /// **'Map layers'**
  String get mapLayersTitle;

  /// No description provided for @backToMenu.
  ///
  /// In en, this message translates to:
  /// **'Back to main menu'**
  String get backToMenu;

  /// No description provided for @replayProgress.
  ///
  /// In en, this message translates to:
  /// **'{position} of {entryCount}'**
  String replayProgress(int position, int entryCount);

  /// No description provided for @replaySpeed.
  ///
  /// In en, this message translates to:
  /// **'{value}× speed'**
  String replaySpeed(String value);

  /// No description provided for @aiTurnRunning.
  ///
  /// In en, this message translates to:
  /// **'The computer is taking its turn.'**
  String get aiTurnRunning;

  /// No description provided for @aiTurnFailure.
  ///
  /// In en, this message translates to:
  /// **'{value, select, requestFailed{The computer turn could not be completed.} responseIncompatible{The computer turn response is incompatible with this client.} incomplete{The computer did not complete its turn within the safe command budget.} other{The computer turn could not be completed.}}'**
  String aiTurnFailure(String value);

  /// No description provided for @defaultPlayerName.
  ///
  /// In en, this message translates to:
  /// **'Player'**
  String get defaultPlayerName;

  /// No description provided for @defaultAiName.
  ///
  /// In en, this message translates to:
  /// **'Computer'**
  String get defaultAiName;

  /// No description provided for @countryName.
  ///
  /// In en, this message translates to:
  /// **'{value, select, poland{Poland} ukraine{Ukraine} germany{Germany} france{France} unitedKingdom{United Kingdom} italy{Italy} spain{Spain} netherlands{Netherlands} sweden{Sweden} russia{Russia} unitedStates{United States} canada{Canada} china{China} korea{Korea} japan{Japan} portugal{Portugal} india{India} brazil{Brazil} indonesia{Indonesia} mexico{Mexico} turkey{Turkey} saudiArabia{Saudi Arabia} egypt{Egypt} greece{Greece} other{Unknown country}}'**
  String countryName(String value);

  /// No description provided for @aiDifficultyName.
  ///
  /// In en, this message translates to:
  /// **'{value, select, easy{Easy} normal{Normal} hard{Hard} veryHard{Very hard} other{Unknown difficulty}}'**
  String aiDifficultyName(String value);

  /// No description provided for @aiPersonaName.
  ///
  /// In en, this message translates to:
  /// **'{value, select, balanced{Balanced} aggressive{Aggressive} expansive{Expansive} economic{Economic} scientific{Scientific} other{Unknown personality}}'**
  String aiPersonaName(String value);

  /// No description provided for @unknownRouteLabel.
  ///
  /// In en, this message translates to:
  /// **'Unknown route'**
  String get unknownRouteLabel;

  /// No description provided for @pageUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Page unavailable'**
  String get pageUnavailable;

  /// No description provided for @unknownRouteMessage.
  ///
  /// In en, this message translates to:
  /// **'Unknown route: {location}'**
  String unknownRouteMessage(String location);

  /// No description provided for @missingRouteLocation.
  ///
  /// In en, this message translates to:
  /// **'(missing)'**
  String get missingRouteLocation;

  /// No description provided for @mapSemanticsLabel.
  ///
  /// In en, this message translates to:
  /// **'Map {mapId}, {cols} by {rows} hexes'**
  String mapSemanticsLabel(String mapId, int cols, int rows);

  /// No description provided for @mapInputHint.
  ///
  /// In en, this message translates to:
  /// **'Use WASD or arrow keys to pan the camera, Enter to select, M for movement, I to inspect, R to switch map views, brackets for pending actions, and Space for the next action or to end the turn. Use Tab to focus controls. Long press a hex to choose an object. To execute a movement preview, use Confirm; Tab and Enter activate the button.'**
  String get mapInputHint;

  /// No description provided for @locationOption.
  ///
  /// In en, this message translates to:
  /// **'Destination {index}'**
  String locationOption(int index);

  /// No description provided for @tileDetails.
  ///
  /// In en, this message translates to:
  /// **'Tile details'**
  String get tileDetails;

  /// No description provided for @unexploredTile.
  ///
  /// In en, this message translates to:
  /// **'Unexplored tile'**
  String get unexploredTile;

  /// No description provided for @turnNextUnit.
  ///
  /// In en, this message translates to:
  /// **'Next unit'**
  String get turnNextUnit;

  /// No description provided for @turnChooseProduction.
  ///
  /// In en, this message translates to:
  /// **'Choose production'**
  String get turnChooseProduction;

  /// No description provided for @turnSelectUnit.
  ///
  /// In en, this message translates to:
  /// **'Select unit'**
  String get turnSelectUnit;

  /// No description provided for @artifactOnMap.
  ///
  /// In en, this message translates to:
  /// **'On the map'**
  String get artifactOnMap;

  /// No description provided for @artifactExcavation.
  ///
  /// In en, this message translates to:
  /// **'Excavation · {remainingTurns, plural, one{1 turn remaining} other{{remainingTurns} turns remaining}}'**
  String artifactExcavation(int remainingTurns);

  /// No description provided for @objectiveSummary.
  ///
  /// In en, this message translates to:
  /// **'Required hold turns: {holdTurns} · Victory points: {victoryPoints} · Gold per turn: {goldPerTurn}'**
  String objectiveSummary(int holdTurns, int victoryPoints, int goldPerTurn);

  /// No description provided for @noHexSelected.
  ///
  /// In en, this message translates to:
  /// **'No hex selected'**
  String get noHexSelected;

  /// No description provided for @mapViewModeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Change map view mode'**
  String get mapViewModeTooltip;

  /// No description provided for @mapViewGraphicUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Graphic view is unavailable for this map.'**
  String get mapViewGraphicUnavailable;

  /// No description provided for @mapViewModeGraphic.
  ///
  /// In en, this message translates to:
  /// **'Graphic'**
  String get mapViewModeGraphic;

  /// No description provided for @mapViewModeTiles.
  ///
  /// In en, this message translates to:
  /// **'Tiles'**
  String get mapViewModeTiles;

  /// No description provided for @selectionTerrain.
  ///
  /// In en, this message translates to:
  /// **'Terrain'**
  String get selectionTerrain;

  /// No description provided for @unitLabel.
  ///
  /// In en, this message translates to:
  /// **'Unit {unitId}'**
  String unitLabel(String unitId);

  /// No description provided for @withdrawalTileCount.
  ///
  /// In en, this message translates to:
  /// **'Withdrawal tiles · {count}'**
  String withdrawalTileCount(int count);

  /// No description provided for @withdrawalTilePosition.
  ///
  /// In en, this message translates to:
  /// **'Withdrawal tile · {index}/{count}'**
  String withdrawalTilePosition(int index, int count);

  /// No description provided for @withdrawalPreviewFirst.
  ///
  /// In en, this message translates to:
  /// **'Preview the lowest-cost withdrawal route'**
  String get withdrawalPreviewFirst;

  /// No description provided for @withdrawalPreviewNext.
  ///
  /// In en, this message translates to:
  /// **'Preview the next withdrawal route'**
  String get withdrawalPreviewNext;

  /// No description provided for @withdrawalPreviewFocus.
  ///
  /// In en, this message translates to:
  /// **'Center the map on the withdrawal tile'**
  String get withdrawalPreviewFocus;

  /// No description provided for @withdrawalNoTile.
  ///
  /// In en, this message translates to:
  /// **'No withdrawal tile this turn'**
  String get withdrawalNoTile;

  /// No description provided for @withdrawalBlockReason.
  ///
  /// In en, this message translates to:
  /// **'{reason, select, noVisibleMove{No free, visible tile in reach} promise{Tiles too close to cities covered by promises} threat{All tiles are in range of visible enemies} mixed{Tiles are too close to cities or in enemy range} other{No safe tile in reach}}'**
  String withdrawalBlockReason(String reason);

  /// No description provided for @withdrawalFindRoute.
  ///
  /// In en, this message translates to:
  /// **'Find a longer route'**
  String get withdrawalFindRoute;

  /// No description provided for @withdrawalFindingRoute.
  ///
  /// In en, this message translates to:
  /// **'Checking routes…'**
  String get withdrawalFindingRoute;

  /// No description provided for @withdrawalNoRoute.
  ///
  /// In en, this message translates to:
  /// **'No route found to nearby visible tiles'**
  String get withdrawalNoRoute;

  /// No description provided for @withdrawalRouteFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not check routes. Try again.'**
  String get withdrawalRouteFailed;

  /// No description provided for @withdrawalPlanRisk.
  ///
  /// In en, this message translates to:
  /// **'{level, select, low{Suggested route · low risk} tight{Suggested route · tight deadline} high{Suggested route · high risk} other{Suggested route}}'**
  String withdrawalPlanRisk(String level);

  /// No description provided for @withdrawalPlanTiming.
  ///
  /// In en, this message translates to:
  /// **'{city} · leave the area on turn {exitTurn} · due on turn {due}'**
  String withdrawalPlanTiming(String city, int exitTurn, int due);

  /// No description provided for @withdrawalPlanThreat.
  ///
  /// In en, this message translates to:
  /// **'Stop in enemy range on turn {turn}'**
  String withdrawalPlanThreat(int turn);

  /// No description provided for @withdrawalPlanHelp.
  ///
  /// In en, this message translates to:
  /// **'Compares up to eight nearby destinations. The risk of breaking a promise depends on planned stops and visible cities. Conditions can change before arrival.'**
  String get withdrawalPlanHelp;

  /// No description provided for @withdrawalTileHelp.
  ///
  /// In en, this message translates to:
  /// **'Look for tiles within reach this turn, outside visible enemy range and more than 2 tiles from visible cities covered by your promises.'**
  String get withdrawalTileHelp;

  /// No description provided for @routeWithdrawalDestination.
  ///
  /// In en, this message translates to:
  /// **'Destination near {city}'**
  String routeWithdrawalDestination(String city);

  /// No description provided for @routeWithdrawalStop.
  ///
  /// In en, this message translates to:
  /// **'Stop near {city} on turn {stop}'**
  String routeWithdrawalStop(String city, int stop);

  /// No description provided for @routeWithdrawalDistance.
  ///
  /// In en, this message translates to:
  /// **'From turn {turn} onward, stay more than 2 tiles away.'**
  String routeWithdrawalDistance(int turn);

  /// No description provided for @routeSummary.
  ///
  /// In en, this message translates to:
  /// **'Route cost {totalCost} · {remaining} left'**
  String routeSummary(String totalCost, String remaining);

  /// No description provided for @confirmMove.
  ///
  /// In en, this message translates to:
  /// **'Confirm move'**
  String get confirmMove;

  /// No description provided for @moveTurnCost.
  ///
  /// In en, this message translates to:
  /// **'{turns, plural, one{1 turn} other{{turns} turns}}'**
  String moveTurnCost(int turns);

  /// No description provided for @chooseHighlightedDestination.
  ///
  /// In en, this message translates to:
  /// **'Choose a destination. Markers show this turn’s range.'**
  String get chooseHighlightedDestination;

  /// No description provided for @movingUnit.
  ///
  /// In en, this message translates to:
  /// **'Moving unit'**
  String get movingUnit;

  /// No description provided for @unitActionLabel.
  ///
  /// In en, this message translates to:
  /// **'{label, select, title{Unit actions} fortify{Fortify} skip{Skip} cancel{Cancel action} executing{Executing unit action} logisticsTitle{Logistics} logisticsLoading{Loading logistics options} logisticsEmpty{No logistics actions are currently available.} autoExplore{Auto explore} merchantRoute{Assign trade route} merchantTravel{Move to city} detachTroop{Detach troop} heal{Heal} stopHealing{Stop healing} stopFortifying{Stop fortifying} cancelAutoExplore{Cancel exploration} cancelAutoWork{Cancel auto work} cancelExcavation{Cancel artifact excavation} cancelAttack{Cancel attack} cancelWorkerBuild{Cancel improvement build} endWorkerAssignment{End work} cancelTradeRouteSelection{Cancel trade route selection} cancelMerchantMoveToCity{Cancel city travel} cancelCommanderMerge{Cancel troop merge} cancelMove{Cancel move} other{Unit action}}'**
  String unitActionLabel(String label);

  /// No description provided for @unitActionFailure.
  ///
  /// In en, this message translates to:
  /// **'{failure, select, requestFailed{The unit action request could not be completed.} responseIncompatible{The unit action response is incompatible with this client.} sessionUnavailable{The local game session is unavailable.} stale{The game state changed. Review the unit and try again.} matchFinished{The match has already finished.} unitUnavailable{That unit is no longer available to command.} unitBusy{That unit is busy and cannot perform this action now.} internal{The unit action could not be applied. Try again.} logisticsRequestFailed{The logistics request could not be completed.} logisticsResponseIncompatible{The logistics response is incompatible with this client.} logisticsOptionUnavailable{That logistics option is no longer available.} combatFailureRequestFailed{The combat request could not be completed.} combatFailureResponseIncompatible{The combat response is incompatible with this client.} combatFailureSessionUnavailable{The local game session is unavailable.} combatFailureTargetUnavailable{No attack preview is available for that target.} combatFailureStaleRevision{The game state changed. Review it and try again.} combatFailureMatchFinished{The match has already finished.} combatFailureAttackerNotFound{The attacking unit is no longer available.} combatFailureAttackerNotControlled{The attacking unit is not controlled by this player.} combatFailureAttackerUnavailable{The attacking unit is unavailable.} combatFailureAttackerExhausted{The attacking unit is exhausted.} combatFailureAttackerOutOfBounds{The attacking unit is outside the map.} combatFailureAttackerCannotAttack{That unit cannot attack.} combatFailureAttackTargetNotVisible{The target is not visible.} combatFailureAttackTargetOutOfBounds{The target is outside the map.} combatFailureAttackTargetNotFound{No target is present there.} combatFailureAttackTargetNotEnemy{That target is not an enemy.} combatFailureAttackTargetProtectedByTreaty{A treaty protects that target.} combatFailureAttackTargetOutOfRange{The target is out of range.} combatFailureAttackCityHasNoHealth{That city cannot be attacked.} combatFailureTurnPlayerNotActive{This player cannot act now.} combatFailureStateRevisionOverflow{The game state cannot advance further.} combatFailureUnitDefinitionMissing{That unit has no combat definition.} other{The unit action could not be completed.}}'**
  String unitActionFailure(String failure);

  /// No description provided for @activityNotificationGroup.
  ///
  /// In en, this message translates to:
  /// **'New events · {count}'**
  String activityNotificationGroup(int count);

  /// No description provided for @completedTurnSummary.
  ///
  /// In en, this message translates to:
  /// **'Turn {turn} recap'**
  String completedTurnSummary(int turn);

  /// No description provided for @completedTurnCount.
  ///
  /// In en, this message translates to:
  /// **'Recorded events · {count}'**
  String completedTurnCount(int count);

  /// No description provided for @completedTurnEmpty.
  ///
  /// In en, this message translates to:
  /// **'No events recorded for this turn.'**
  String get completedTurnEmpty;

  /// No description provided for @turnActionWithdrawalDue.
  ///
  /// In en, this message translates to:
  /// **'Withdrawal due on turn {turn}'**
  String turnActionWithdrawalDue(int turn);

  /// No description provided for @turnActionForeignContact.
  ///
  /// In en, this message translates to:
  /// **'Foreign unit in sight'**
  String get turnActionForeignContact;

  /// No description provided for @turnActionAwaitingOrders.
  ///
  /// In en, this message translates to:
  /// **'Awaiting orders'**
  String get turnActionAwaitingOrders;

  /// No description provided for @turnSummary.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, label{TURN {turn}} progress{Ready: {submitted} of {required}} other{TURN {turn}}}'**
  String turnSummary(String kind, int turn, int submitted, int required);

  /// No description provided for @turnText.
  ///
  /// In en, this message translates to:
  /// **'{value, select, statusActive{Your turn} statusFinished{Turn finished} statusSubmitted{Turn submitted} statusWaiting{Waiting} statusPendingAction{Action required} actionEnd{End turn} actionSubmit{Submit turn} actionSubmitting{Submitting turn} actionEnding{Ending turn} outcomeConquest{Conquest victory} outcomeDomination{Domination victory} outcomeCultural{Cultural victory} outcomeScore{Score victory} outcomeResignation{Match ended by resignation} outcomeDraw{Draw} outcomeOngoing{Match in progress} activityTitle{Activity} activityArtifact{Artifact activity} activityCity{City activity} activityResearch{Research progress} activityObjective{Strategic objective update} activityOutcome{Match outcome updated} activityCombat{Combat activity} activityDiplomacy{Diplomatic activity} activityUnit{Unit activity} activityTurn{Turn updated} activityWorker{Worker job completed} combatTitle{Combat} combatLoading{Loading combat preview} combatTarget{Target} combatDistance{Distance} combatOutgoing{Outgoing damage} combatRetaliation{Retaliation damage} combatNone{None} combatCapture{Capture city} combatDestroy{Destroy city} combatConfirm{Confirm attack} combatExecuting{Resolving combat} combatResolved{Combat resolved} combatAttackerHp{Attacker health} combatDefenderHp{Defender health} combatEventUnitAttacked{Unit attacked} combatEventCityAttacked{City attacked} combatEventCombatResolved{Combat resolved} combatEventUnitGainedExperience{Unit gained experience} combatEventUnitKilled{Unit defeated} combatEventUnitRetreated{Unit retreated} combatEventCityCaptured{City captured} combatEventCityDestroyed{City destroyed} combatEventDiplomaticScoreChanged{Diplomatic relation changed} other{Game activity}}'**
  String turnText(String value);

  /// No description provided for @turnFailure.
  ///
  /// In en, this message translates to:
  /// **'{failure, select, requestFailed{The turn request could not be completed.} responseIncompatible{The turn response is incompatible with this client.} sessionUnavailable{The local game session is unavailable.} stale_revision{The game state changed. Review it and try again.} match_finished{The match has already finished.} turn_player_not_controlled{This player cannot end the current turn.} turn_player_not_active{This player is not active.} turn_scope_invalid{The current turn scope is invalid.} turn_processor_unsupported{A required turn processor is unavailable.} turn_number_overflow{The next turn cannot be represented.} state_revision_overflow{The game revision cannot be advanced.} other{The turn could not be completed.}}'**
  String turnFailure(String failure);

  /// No description provided for @loadingMap.
  ///
  /// In en, this message translates to:
  /// **'Loading map'**
  String get loadingMap;

  /// No description provided for @mapLoadingFailed.
  ///
  /// In en, this message translates to:
  /// **'Map loading failed'**
  String get mapLoadingFailed;

  /// No description provided for @mapUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Map unavailable'**
  String get mapUnavailable;

  /// No description provided for @mapAdapterUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The native game adapter is unavailable on this platform.'**
  String get mapAdapterUnavailable;

  /// No description provided for @mapClientIncompatible.
  ///
  /// In en, this message translates to:
  /// **'The native game adapter is incompatible with this client.'**
  String get mapClientIncompatible;

  /// No description provided for @mapLoadSuperseded.
  ///
  /// In en, this message translates to:
  /// **'A newer map request replaced this one.'**
  String get mapLoadSuperseded;

  /// No description provided for @mapLoadFailure.
  ///
  /// In en, this message translates to:
  /// **'The map could not be loaded.'**
  String get mapLoadFailure;

  /// No description provided for @movementRequestFailed.
  ///
  /// In en, this message translates to:
  /// **'The movement request could not be completed.'**
  String get movementRequestFailed;

  /// No description provided for @movementResponseIncompatible.
  ///
  /// In en, this message translates to:
  /// **'The movement response is incompatible with this client.'**
  String get movementResponseIncompatible;

  /// No description provided for @movementSessionUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The local game session is unavailable.'**
  String get movementSessionUnavailable;

  /// No description provided for @moveRejectedStale.
  ///
  /// In en, this message translates to:
  /// **'The game state changed. Review the latest position and try again.'**
  String get moveRejectedStale;

  /// No description provided for @moveRejectedUnitUnavailable.
  ///
  /// In en, this message translates to:
  /// **'That unit is no longer available to move.'**
  String get moveRejectedUnitUnavailable;

  /// No description provided for @moveRejectedUnitBusy.
  ///
  /// In en, this message translates to:
  /// **'That unit is busy and cannot move now.'**
  String get moveRejectedUnitBusy;

  /// No description provided for @moveRejectedTargetUnavailable.
  ///
  /// In en, this message translates to:
  /// **'That destination is not available.'**
  String get moveRejectedTargetUnavailable;

  /// No description provided for @moveRejectedMovementInsufficient.
  ///
  /// In en, this message translates to:
  /// **'The unit does not have enough movement remaining.'**
  String get moveRejectedMovementInsufficient;

  /// No description provided for @moveRejectedPathUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No valid route to that destination is available.'**
  String get moveRejectedPathUnavailable;

  /// No description provided for @moveRejectedInternal.
  ///
  /// In en, this message translates to:
  /// **'The move could not be applied. Try again.'**
  String get moveRejectedInternal;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get openSettings;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @audioSettings.
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get audioSettings;

  /// No description provided for @cameraSettings.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get cameraSettings;

  /// No description provided for @cameraSensitivity.
  ///
  /// In en, this message translates to:
  /// **'Zoom sensitivity'**
  String get cameraSensitivity;

  /// No description provided for @animationSettings.
  ///
  /// In en, this message translates to:
  /// **'Animations'**
  String get animationSettings;

  /// No description provided for @showUnitMovementAnimations.
  ///
  /// In en, this message translates to:
  /// **'Show unit movement animations'**
  String get showUnitMovementAnimations;

  /// No description provided for @showUnitIdleAnimations.
  ///
  /// In en, this message translates to:
  /// **'Show unit idle animations'**
  String get showUnitIdleAnimations;

  /// No description provided for @showRouteAnimations.
  ///
  /// In en, this message translates to:
  /// **'Show planned route animations'**
  String get showRouteAnimations;

  /// No description provided for @showCombatAnimations.
  ///
  /// In en, this message translates to:
  /// **'Show combat animations'**
  String get showCombatAnimations;

  /// No description provided for @cinematicCamera.
  ///
  /// In en, this message translates to:
  /// **'Cinematic camera'**
  String get cinematicCamera;

  /// No description provided for @smoothCameraMovement.
  ///
  /// In en, this message translates to:
  /// **'Smooth camera movement'**
  String get smoothCameraMovement;

  /// No description provided for @mapSettings.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get mapSettings;

  /// No description provided for @mapGrid.
  ///
  /// In en, this message translates to:
  /// **'Hex borders'**
  String get mapGrid;

  /// No description provided for @mapGridDescription.
  ///
  /// In en, this message translates to:
  /// **'Show black borders around map hexes.'**
  String get mapGridDescription;

  /// No description provided for @mapResourceIcons.
  ///
  /// In en, this message translates to:
  /// **'Resource icons'**
  String get mapResourceIcons;

  /// No description provided for @mapResourceIconsDescription.
  ///
  /// In en, this message translates to:
  /// **'Show resources available on map hexes.'**
  String get mapResourceIconsDescription;

  /// No description provided for @mapTerrainIcons.
  ///
  /// In en, this message translates to:
  /// **'Terrain icons'**
  String get mapTerrainIcons;

  /// No description provided for @mapTerrainIconsDescription.
  ///
  /// In en, this message translates to:
  /// **'Show the terrain tags assigned to each hex.'**
  String get mapTerrainIconsDescription;

  /// No description provided for @mapHeightBadges.
  ///
  /// In en, this message translates to:
  /// **'Height labels'**
  String get mapHeightBadges;

  /// No description provided for @mapHeightBadgesDescription.
  ///
  /// In en, this message translates to:
  /// **'Show the authored height of raised hexes.'**
  String get mapHeightBadgesDescription;

  /// No description provided for @mapElevationWalls.
  ///
  /// In en, this message translates to:
  /// **'Elevation walls'**
  String get mapElevationWalls;

  /// No description provided for @mapElevationWallsDescription.
  ///
  /// In en, this message translates to:
  /// **'Show neighbor-aware depth on raised hexes.'**
  String get mapElevationWallsDescription;

  /// No description provided for @accessibilitySettings.
  ///
  /// In en, this message translates to:
  /// **'Accessibility'**
  String get accessibilitySettings;

  /// No description provided for @reducedMotion.
  ///
  /// In en, this message translates to:
  /// **'Reduce motion'**
  String get reducedMotion;

  /// No description provided for @reducedMotionDescription.
  ///
  /// In en, this message translates to:
  /// **'Avoid nonessential animations and transitions.'**
  String get reducedMotionDescription;

  /// No description provided for @highContrast.
  ///
  /// In en, this message translates to:
  /// **'High contrast'**
  String get highContrast;

  /// No description provided for @highContrastDescription.
  ///
  /// In en, this message translates to:
  /// **'Increase contrast in the application interface.'**
  String get highContrastDescription;

  /// No description provided for @resetSettings.
  ///
  /// In en, this message translates to:
  /// **'Restore defaults'**
  String get resetSettings;

  /// No description provided for @objectivesTitle.
  ///
  /// In en, this message translates to:
  /// **'Strategic objectives'**
  String get objectivesTitle;

  /// No description provided for @openObjectives.
  ///
  /// In en, this message translates to:
  /// **'Open objectives'**
  String get openObjectives;

  /// No description provided for @closeObjectives.
  ///
  /// In en, this message translates to:
  /// **'Close objectives'**
  String get closeObjectives;

  /// No description provided for @objectivesEmpty.
  ///
  /// In en, this message translates to:
  /// **'This map has no objectives.'**
  String get objectivesEmpty;

  /// No description provided for @objectiveControlProgress.
  ///
  /// In en, this message translates to:
  /// **'Controlled by {player}\nHold progress: {turns} / {required}'**
  String objectiveControlProgress(String player, int turns, int required);

  /// No description provided for @objectiveControlUnknown.
  ///
  /// In en, this message translates to:
  /// **'No known controller'**
  String get objectiveControlUnknown;

  /// No description provided for @objectivesAuthoredRules.
  ///
  /// In en, this message translates to:
  /// **'Control these locations and hold them for the required number of turns.'**
  String get objectivesAuthoredRules;

  /// No description provided for @objectiveType.
  ///
  /// In en, this message translates to:
  /// **'{type, select, ruins{Ruins} strategicPass{Strategic pass} holySite{Holy site} legendaryResource{Legendary resource} other{Strategic objective}}'**
  String objectiveType(String type);

  /// No description provided for @matchFinishedTitle.
  ///
  /// In en, this message translates to:
  /// **'Match finished'**
  String get matchFinishedTitle;

  /// No description provided for @outcomeWinner.
  ///
  /// In en, this message translates to:
  /// **'Winner: {playerId}'**
  String outcomeWinner(String playerId);

  /// No description provided for @outcomeNoWinner.
  ///
  /// In en, this message translates to:
  /// **'No winner'**
  String get outcomeNoWinner;

  /// No description provided for @outcomeFinalScore.
  ///
  /// In en, this message translates to:
  /// **'Final score'**
  String get outcomeFinalScore;

  /// No description provided for @outcomeScoreLine.
  ///
  /// In en, this message translates to:
  /// **'{playerId}: {score}'**
  String outcomeScoreLine(String playerId, int score);

  /// No description provided for @cityEconomyText.
  ///
  /// In en, this message translates to:
  /// **'{key, select, title{City economy} sources{Yield sources} gross{Before adjustments} net{Final yield} growth{Population growth} storedFood{Stored food} growthCost{Food needed for growth} populationUpkeep{Population upkeep} netFood{Food surplus} foodAfterBuildings{Food after buildings} stabilityFoodBonus{Stability food bonus} foodDeposit{Food deposited per turn} growthHalted{Growth halted} noGrowthEstimate{No growth at the current rate} estimateHint{The estimate assumes the current food deposit remains unchanged.} science{Science per turn} base{Base science} buildings{Buildings} specialization{Specialization} technology{Technology} capAdjustment{Science cap adjustment} artifacts{Artifacts} wonders{Wonders} project{Active project} total{Total} cohesion{Cohesion} coreCity{Core city} distance{Distance from core} connected{Connected to the core city} disconnected{Disconnected from the core city} cohesionCost{Cohesion cost} projectProduction{Production converted} projectOutput{Project output} before{Base} adjustment{Modifiers} after{Net} growthStabilityShort{Low stability} growthFoodShort{No growth} growthStabilityHint{Low stability stops food deposits. Improve empire stability to restart them.} growthFoodHint{No food goes into storage. Assign residents to tiles that yield more food.} growthEstimateUnavailable{Growth estimate unavailable} other{—}}'**
  String cityEconomyText(String key);

  /// No description provided for @cityEconomySource.
  ///
  /// In en, this message translates to:
  /// **'{key, select, center{City center} population{Worked by population} worker{Worked by units} passiveImprovement{Passive improvements} artifact{Artifacts} buildings{Buildings} wonders{Wonders} technology{Technology} specialization{Specialization} technologyGoldBonus{Technology gold bonus} wonderGoldBonus{Wonder gold bonus} stability{Stability adjustment} wonderProductionBonus{Wonder production bonus} populationUpkeep{Population upkeep} wealthProject{Wealth project} roadConnection{Road connection} other{—}}'**
  String cityEconomySource(String key);

  /// No description provided for @cityEconomyGrowthTurns.
  ///
  /// In en, this message translates to:
  /// **'{turns, plural, one{Growth in 1 turn at this rate} other{Growth in {turns} turns at this rate}}'**
  String cityEconomyGrowthTurns(int turns);

  /// No description provided for @cityText.
  ///
  /// In en, this message translates to:
  /// **'{key, select, title{City} foundingTitle{Found a city} loading{Loading city details} owner{Owner} unknownOwner{Unknown owner} completedStructures{Buildings and wonders} noCompletedStructures{No completed buildings or wonders.} health{Health} population{Population} territory{Territory} foundingSelection{Initial territory} foundingConfirm{Found city} foundingCancel{Cancel} foundingLocked{You cannot issue orders now.} foundingIncomplete{Choose valid city tiles first.} executing{Applying city action} cityYield{Yield} food{Food} production{Production} gold{Gold} defense{Defense} workedHexes{Worked hexes} workedHexSelect{Manage worked hexes} workedHexHint{Select a highlighted controlled hex on the map.} expansion{Preferred expansion} expansionSelect{Choose expansion} expansionHint{Select a highlighted expansion hex on the map.} managementCancel{Finish map selection} pinned{Pinned} automatic{Automatic} pinTiles{Select a tile to pin it. Select it again to release it.} pinLimit{Unpin a tile before assigning another.} noTiles{No tiles can be assigned yet.} finish{Done} perTurn{Per turn} tilePinned{Tile pinned} tileUnpinned{Tile unpinned} outputUnchanged{City output unchanged} currentTileOutput{Numbers on tiles show their current contribution.} other{City}}'**
  String cityText(String key);

  /// No description provided for @cityFailure.
  ///
  /// In en, this message translates to:
  /// **'{code, select, requestFailed{The city request could not be completed.} responseIncompatible{The city response is incompatible with this client.} sessionUnavailable{The local game session is unavailable.} staleRevision{The game state changed. Review the city and try again.} matchFinished{The match has already finished.} cityFounderNotFound{The founding unit is no longer available.} cityFounderNotControlled{The founding unit is not controlled by this player.} cityFounderBusy{The founding unit is busy.} cityFounderInvalid{That unit cannot found a city.} cityFounderNoSettlers{The founding unit has no settlers.} citySiteInvalid{A city cannot be founded at that site.} cityCenterOccupied{The city center is occupied.} cityCenterClaimed{The city center is already claimed.} cityCenterTooClose{The city center is too close to another city.} cityControlledHexesInvalid{The selected initial territory is invalid.} cityNotFound{That city is no longer available.} cityNotControlled{That city is not controlled by this player.} workedHexUnavailable{That worked hex is unavailable.} workedHexLimitReached{The city has reached its worked-hex limit.} cityExpansionHexUnavailable{That expansion hex is unavailable.} stateRevisionOverflow{The game state cannot advance further.} other{The city request could not be completed.}}'**
  String cityFailure(String code);

  /// No description provided for @workerText.
  ///
  /// In en, this message translates to:
  /// **'{key, select, title{Worker} loading{Loading worker options} empty{No worker action is currently available.} executing{Applying worker action} buildCharges{Build charges} progress{Progress} assigned{Assigned hex} openActions{Improve hex} closeActions{Cancel selection} selectImprovement{Select} confirmImprovement{Confirm improvement} cancelJob{Cancel construction} assign{Assign to hex} cancelAssignment{Cancel assignment} buildRoad{Build road} automate{Automate} plannedWork{Planned work} recommended{Recommended} selected{Selected} blocked{Unavailable} noChange{No change to yields} other{Worker}}'**
  String workerText(String key);

  /// No description provided for @workerImprovementBlock.
  ///
  /// In en, this message translates to:
  /// **'{reason, select, unavailable{Unavailable here} notControlled{Outside city territory} cityCenter{City center} alreadyImproved{Already improved} requiresResearch{Research required} requiresTerrain{Unsuitable terrain} requiresRiver{River required} requiresResource{Required resource missing} other{Unavailable here}}'**
  String workerImprovementBlock(String reason);

  /// No description provided for @roadPillageImpact.
  ///
  /// In en, this message translates to:
  /// **'Potential losses after withdrawal'**
  String get roadPillageImpact;

  /// No description provided for @roadRepairImpact.
  ///
  /// In en, this message translates to:
  /// **'Restored by this repair'**
  String get roadRepairImpact;

  /// No description provided for @roadImpactCities.
  ///
  /// In en, this message translates to:
  /// **'Cities with a connection bonus'**
  String get roadImpactCities;

  /// No description provided for @roadImpactUnits.
  ///
  /// In en, this message translates to:
  /// **'Supplied units'**
  String get roadImpactUnits;

  /// No description provided for @roadImpactEstimate.
  ///
  /// In en, this message translates to:
  /// **'Estimate based on visible roads and enemy forces. Other routes may exist.'**
  String get roadImpactEstimate;

  /// No description provided for @roadImpactUnknown.
  ///
  /// In en, this message translates to:
  /// **'Visible roads alone show no clear losses.'**
  String get roadImpactUnknown;

  /// No description provided for @roadDamageCount.
  ///
  /// In en, this message translates to:
  /// **'Damaged roads · {count}'**
  String roadDamageCount(int count);

  /// No description provided for @roadDamageFocus.
  ///
  /// In en, this message translates to:
  /// **'Show damage at {col}, {row}'**
  String roadDamageFocus(int col, int row);

  /// No description provided for @roadDamageHint.
  ///
  /// In en, this message translates to:
  /// **'An amber break marks a damaged road. Send a worker there to repair it.'**
  String get roadDamageHint;

  /// No description provided for @roadRepairFind.
  ///
  /// In en, this message translates to:
  /// **'Plan repairs'**
  String get roadRepairFind;

  /// No description provided for @roadRepairPriorityArmy.
  ///
  /// In en, this message translates to:
  /// **'Army'**
  String get roadRepairPriorityArmy;

  /// No description provided for @repairPriorityShortage.
  ///
  /// In en, this message translates to:
  /// **'Shortages'**
  String get repairPriorityShortage;

  /// No description provided for @repairRelievesShortage.
  ///
  /// In en, this message translates to:
  /// **'Helps with a shortage'**
  String get repairRelievesShortage;

  /// No description provided for @roadRepairPriorityEconomy.
  ///
  /// In en, this message translates to:
  /// **'Economy'**
  String get roadRepairPriorityEconomy;

  /// No description provided for @roadRepairUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No safe route to the damaged site. Check visibility and nearby enemies.'**
  String get roadRepairUnavailable;

  /// No description provided for @roadRepairActive.
  ///
  /// In en, this message translates to:
  /// **'Repairs in progress'**
  String get roadRepairActive;

  /// No description provided for @roadRepairStopped.
  ///
  /// In en, this message translates to:
  /// **'Repair halted'**
  String get roadRepairStopped;

  /// No description provided for @roadRepairConfirm.
  ///
  /// In en, this message translates to:
  /// **'Send worker'**
  String get roadRepairConfirm;

  /// No description provided for @roadRepairSafety.
  ///
  /// In en, this message translates to:
  /// **'The worker moves one hex per turn and makes the repair on the turn after arrival. The order stops if the route becomes unsafe.'**
  String get roadRepairSafety;

  /// No description provided for @roadRepairCities.
  ///
  /// In en, this message translates to:
  /// **'City bonuses restored'**
  String get roadRepairCities;

  /// No description provided for @roadRepairNow.
  ///
  /// In en, this message translates to:
  /// **'This turn'**
  String get roadRepairNow;

  /// No description provided for @roadRepairAllAssigned.
  ///
  /// In en, this message translates to:
  /// **'Every damaged site already has a worker assigned.'**
  String get roadRepairAllAssigned;

  /// No description provided for @pillageImprovement.
  ///
  /// In en, this message translates to:
  /// **'Pillage improvement'**
  String get pillageImprovement;

  /// No description provided for @repairImprovement.
  ///
  /// In en, this message translates to:
  /// **'Repair improvement'**
  String get repairImprovement;

  /// No description provided for @pillageImprovementEffect.
  ///
  /// In en, this message translates to:
  /// **'The tile loses its bonus until repaired. Any extraction here stops. City losses depend on how the tile is used.'**
  String get pillageImprovementEffect;

  /// No description provided for @repairImprovementEffect.
  ///
  /// In en, this message translates to:
  /// **'Restore the tile bonus without spending a build charge. The city’s gain depends on how the tile is used.'**
  String get repairImprovementEffect;

  /// No description provided for @improvementPerTurn.
  ///
  /// In en, this message translates to:
  /// **'{resource} per turn'**
  String improvementPerTurn(String resource);

  /// No description provided for @improvementDamageStatus.
  ///
  /// In en, this message translates to:
  /// **'Pillaged'**
  String get improvementDamageStatus;

  /// No description provided for @pillagedImprovement.
  ///
  /// In en, this message translates to:
  /// **'Pillaged. The tile bonus is inactive until a worker repairs this improvement.'**
  String get pillagedImprovement;

  /// No description provided for @improvementDamageCount.
  ///
  /// In en, this message translates to:
  /// **'Damaged improvements · {count}'**
  String improvementDamageCount(int count);

  /// No description provided for @improvementDamageHint.
  ///
  /// In en, this message translates to:
  /// **'Move a worker here to repair the damage.'**
  String get improvementDamageHint;

  /// No description provided for @pillageRoad.
  ///
  /// In en, this message translates to:
  /// **'Pillage road'**
  String get pillageRoad;

  /// No description provided for @repairRoad.
  ///
  /// In en, this message translates to:
  /// **'Repair road'**
  String get repairRoad;

  /// No description provided for @pillageRoadEffect.
  ///
  /// In en, this message translates to:
  /// **'This segment will stop carrying supplies and speeding up movement until repaired. Other routes may keep the enemy supplied. Tile improvements stay intact.'**
  String get pillageRoadEffect;

  /// No description provided for @repairRoadEffect.
  ///
  /// In en, this message translates to:
  /// **'This segment will speed up movement again. Supplies can return if there is an open route to your city.'**
  String get repairRoadEffect;

  /// No description provided for @workerRoadPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan road to city'**
  String get workerRoadPlan;

  /// No description provided for @workerRoadChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose a destination'**
  String get workerRoadChoose;

  /// No description provided for @workerRoadConfirm.
  ///
  /// In en, this message translates to:
  /// **'Build route'**
  String get workerRoadConfirm;

  /// No description provided for @workerRoadSegments.
  ///
  /// In en, this message translates to:
  /// **'New segments · {count}'**
  String workerRoadSegments(int count);

  /// No description provided for @workerRoadSafety.
  ///
  /// In en, this message translates to:
  /// **'The worker stops if the route becomes unsafe. Supply is shown before the map limit.'**
  String get workerRoadSafety;

  /// No description provided for @workerRoadActive.
  ///
  /// In en, this message translates to:
  /// **'Road to {city}'**
  String workerRoadActive(String city);

  /// No description provided for @workerRoadHint.
  ///
  /// In en, this message translates to:
  /// **'Start in or next to your city, or on a road linked to it. Scout a safe route to another city.'**
  String get workerRoadHint;

  /// No description provided for @workerFailure.
  ///
  /// In en, this message translates to:
  /// **'{code, select, requestFailed{The worker request could not be completed.} responseIncompatible{The worker response is incompatible with this client.} sessionUnavailable{The local game session is unavailable.} staleRevision{The game state changed. Review the worker and try again.} matchFinished{The match has already finished.} workerNotFound{The worker is no longer available.} workerNotControlled{The worker is not controlled by this player.} workerUnavailable{The worker is unavailable.} workerNoMovementPoints{The worker has no movement points.} workerQueuedPathActive{The worker has an active movement order.} workerImprovementNotSelected{Select an improvement first.} workerActionNotControlled{The pending worker action is not controlled.} workerImprovementUnavailable{That improvement is unavailable.} workerJobNotActive{The worker has no active construction.} workerAssignmentUnavailable{The worker cannot be assigned here.} workerAssignmentNotActive{The worker has no active assignment.} workerRoadUnavailable{Road construction is unavailable here.} roadConstructionExistingRoad{A road already exists here.} roadConstructionCity{A road cannot be built on a city center.} roadConstructionEnemyTerritory{A road cannot be built in enemy territory.} roadConstructionImpassableTerrain{A road cannot be built on this terrain.} workerAutomationNotActive{Worker automation is not active.} workerAutomationNoTarget{Worker automation found no target.} stateRevisionOverflow{The game state cannot advance further.} other{The worker request could not be completed.}}'**
  String workerFailure(String code);

  /// No description provided for @productionOneTimeCost.
  ///
  /// In en, this message translates to:
  /// **'One-time cost'**
  String get productionOneTimeCost;

  /// No description provided for @productionOilUpkeep.
  ///
  /// In en, this message translates to:
  /// **'Upkeep · {amount} oil/turn'**
  String productionOilUpkeep(int amount);

  /// No description provided for @productionText.
  ///
  /// In en, this message translates to:
  /// **'{key, select, title{Production and resources} loading{Loading production options} executing{Updating city production} current{Current production} invested{Invested} overflow{Overflow} resources{Strategic resources} buildings{Buildings} units{Units} projects{Projects} wonders{Wonders} specializations{Specializations} rush{Rush production} cost{cost} requires{requires} empty{No option is currently available.} choose{Choose a production target for this city.} ready{Ready to complete} spawnBlocked{Waiting for a free tile} noEstimate{No completion estimate} continuous{Continuous project} futureBuildings{Future buildings} futureBuildingsHint{Unlock these buildings through research.} completedBuildings{Completed buildings} produce{Produce} inProgress{In progress} details{Details} completed{Completed in this city} search{Search production} clearSearch{Clear search} noSearchResults{No matching production} other{Production}}'**
  String productionText(String key);

  /// No description provided for @productionFailure.
  ///
  /// In en, this message translates to:
  /// **'{code, select, requestFailed{The production request could not be completed.} responseIncompatible{The production response is incompatible.} sessionUnavailable{The local game session is unavailable.} staleRevision{The city changed. Review production and try again.} matchFinished{The match has already finished.} cityNotFound{The city is no longer available.} cityNotControlled{The city is not controlled by this player.} buildingNotAvailable{This building is unavailable.} unitProductionInvalidResourceOption{That resource option is invalid.} unitProductionNotAvailable{This unit is unavailable.} unitProductionRequiresResource{Select a resource option.} unitProductionMissingStrategicResource{Required resources are missing.} unitProductionRequiresCoast{This unit requires a coastal city.} unitSupplyLimitReached{The unit supply limit is reached.} wonderNotAvailable{This wonder is unavailable.} citySpecializationLocked{This specialization is locked.} citySpecializationUnchanged{This specialization is already active.} citySpecializationMissingBuilding{A required building is missing.} productionQueueEmpty{The production queue is empty.} projectCannotBeRushed{A continuous project cannot be rushed.} rushProductionUnavailable{Rush production is unavailable.} stateRevisionOverflow{The game state cannot advance further.} other{The production request could not be completed.}}'**
  String productionFailure(String code);

  /// No description provided for @artifactText.
  ///
  /// In en, this message translates to:
  /// **'{key, select, title{World artifacts} executing{Applying artifact action} startExcavation{Start excavation} storeInCity{Store in city} targetPlayer{Target player} onMap{On map at} carried{Carried by} stored{Stored in} excavation{Excavation at} turnsRemaining{turns remaining} excavateStep{Excavate} carryStep{Carry} storeStep{Store} bonus{Bonus when stored} distinct{Distinct artifacts} unknownUnit{Unknown unit} unknownCity{Unknown city} trade{Transfer artifact} offeredGold{Gold to include} other{Artifact}}'**
  String artifactText(String key);

  /// No description provided for @artifactName.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, ancientImperialCrown{Ancient Imperial Crown} astronomersTablets{Astronomer’s Tablets} prophetMask{Prophet’s Mask} heroSword{Hero’s Sword} merchantsSeal{Merchant’s Seal} firstPeoplesChronicle{First People’s Chronicle} templeReliquary{Temple Reliquary} queensMirror{Queen’s Mirror} other{World artifact}}'**
  String artifactName(String kind);

  /// No description provided for @artifactDescription.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, ancientImperialCrown{A symbol of power from a vanished dynasty.} astronomersTablets{Ancient star charts carved in stone.} prophetMask{A ceremonial mask once worn by oracles.} heroSword{The blade of a legendary commander.} merchantsSeal{The emblem of the first merchant guilds.} firstPeoplesChronicle{A record of the oldest settlements and borders.} templeReliquary{A sacred vessel from a long-lost temple.} queensMirror{A treasure passed down through the royal court.} other{}}'**
  String artifactDescription(String kind);

  /// No description provided for @artifactStorageBonus.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, ancientImperialCrown{+1 defense} astronomersTablets{+1 science} prophetMask{+1 gold} heroSword{+2 XP for units trained here} merchantsSeal{+2 gold} firstPeoplesChronicle{+1 food} templeReliquary{+1 food and +1 defense} queensMirror{+1 gold} other{}}'**
  String artifactStorageBonus(String kind);

  /// No description provided for @artifactTransferSummary.
  ///
  /// In en, this message translates to:
  /// **'{recipient} receives {artifact}{gold, plural, =0{} other{ and {gold} gold}} immediately.'**
  String artifactTransferSummary(String recipient, String artifact, int gold);

  /// No description provided for @artifactCarriedBy.
  ///
  /// In en, this message translates to:
  /// **'Carried by {unitName}'**
  String artifactCarriedBy(String unitName);

  /// No description provided for @artifactStoredIn.
  ///
  /// In en, this message translates to:
  /// **'Stored in {cityName}'**
  String artifactStoredIn(String cityName);

  /// No description provided for @artifactFailure.
  ///
  /// In en, this message translates to:
  /// **'{code, select, requestFailed{The artifact request could not be completed.} responseIncompatible{The artifact response is incompatible.} sessionUnavailable{The local game session is unavailable.} staleRevision{The game state changed. Review the artifact and try again.} matchFinished{The match has already finished.} unitNotFound{The unit is no longer available.} unitNotControlled{The unit is not controlled by this player.} unitUnavailable{The unit is unavailable.} unitAlreadyCarryingArtifact{The unit already carries an artifact.} artifactNotFound{The artifact is no longer available.} unitNotCarryingArtifact{The unit is not carrying an artifact.} cityNotFound{The city is no longer available.} cityNotControlled{The city is not controlled by this player.} unitNotInCity{The unit is not in that city.} cityArtifactSlotFull{The city artifact slot is full.} artifactTradeActorUnavailable{This player cannot trade artifacts.} artifactTradeTargetInvalid{The target player is invalid.} artifactTradeGoldInvalid{The gold offer is invalid.} artifactTradeBlockedByWar{Artifact trade is blocked by war.} artifactTradeGoldUnavailable{The offered gold is unavailable.} offeredArtifactUnavailable{The offered artifact is unavailable.} targetArtifactSlotUnavailable{The target has no artifact slot.} stateRevisionOverflow{The game state cannot advance further.} other{The artifact request could not be completed.}}'**
  String artifactFailure(String code);

  /// No description provided for @researchLocateActive.
  ///
  /// In en, this message translates to:
  /// **'Show active research'**
  String get researchLocateActive;

  /// No description provided for @researchLocateSelection.
  ///
  /// In en, this message translates to:
  /// **'Show selected technology'**
  String get researchLocateSelection;

  /// No description provided for @researchText.
  ///
  /// In en, this message translates to:
  /// **'{key, select, recommendations{Recommendations} title{Research} open{Open research} close{Close research} loading{Loading research options} retry{Retry} selecting{Selecting technology} selectionRequired{Select a technology to continue} sciencePerTurn{Science per turn} overflow{Stored science} active{Active technology} none{None} cost{Cost} progress{Progress} boost{Boost discount} prerequisites{Prerequisites} blockedBy{Blocked by} unlocks{Unlocks} choose{Select} tree{Technology tree} catalog{Research catalog} backToTree{Back to tree} treeUnavailable{The dependency diagram is unavailable.} other{Research}}'**
  String researchText(String key);

  /// No description provided for @researchAvailability.
  ///
  /// In en, this message translates to:
  /// **'{value, select, unlocked{Researched} active{Active} available{Available} lockedByPrerequisites{Prerequisites required} lockedByTechnology{Blocked by technology} other{Unavailable}}'**
  String researchAvailability(String value);

  /// No description provided for @researchUnlock.
  ///
  /// In en, this message translates to:
  /// **'{kind}: {target}'**
  String researchUnlock(String kind, String target);

  /// No description provided for @researchFailure.
  ///
  /// In en, this message translates to:
  /// **'{code, select, requestFailed{The research request could not be completed.} responseIncompatible{The research response is incompatible.} sessionUnavailable{The local game session is unavailable.} staleRevision{Research changed. Review the options and try again.} technologyPlayerNotControlled{This player cannot select research.} technologyNotAvailable{This technology is not available.} stateRevisionOverflow{The game state cannot advance further.} other{The research request could not be completed.}}'**
  String researchFailure(String code);

  /// No description provided for @diplomacyText.
  ///
  /// In en, this message translates to:
  /// **'{key, select, title{Diplomacy} open{Open diplomacy} close{Close diplomacy} noContacts{No contacts} compose{New action} target{Counterpart} action{Action} send{Send} invalid{Review the form terms.} pending{Sending diplomacy action} relations{Relations} proposals{Proposals} messages{Private messages} agreements{Resource agreements} accept{Accept} reject{Reject} amount{Amount} goldPerTurn{Gold per turn} duration{Turns} resource{Resource} offered{Offered resource} requested{Requested resource} topic{Topic} other{Diplomacy}}'**
  String diplomacyText(String key);

  /// No description provided for @diplomacyFailure.
  ///
  /// In en, this message translates to:
  /// **'{code, select, requestFailed{The diplomacy request could not be completed.} responseIncompatible{The diplomacy response is incompatible.} sessionUnavailable{The local game session is unavailable.} staleRevision{Diplomacy changed. Review the current state and try again.} matchFinished{The match has already finished.} diplomacyPlayerNotControlled{This player cannot issue diplomacy actions.} diplomacyTargetNotDiscovered{This counterpart is not available.} diplomacyProposalNotAllowed{This proposal is not allowed.} diplomacyDuplicateProposal{This proposal already exists.} diplomacyProposalNotFound{This proposal no longer exists.} diplomacyProposalPaymentUnavailable{The proposal payment is unavailable.} diplomacyMessageCooldown{A similar message was sent too recently.} diplomacyDuplicateMessage{This message already exists.} diplomacyMessageNotFound{This message no longer exists.} diplomacyMessageUnavailable{This message cannot be used now.} diplomacyTruceActive{A truce is active.} diplomacyWarAlreadyActive{War is already active.} diplomacyInvalidGoldAmount{The gold amount is invalid.} diplomacyGoldGiftBlockedByRelation{This relation blocks gold gifts.} diplomacyGoldUnavailable{The required gold is unavailable.} diplomacyGoldGiftUnavailable{This gold gift is unavailable.} invalidResourceTradeTarget{The resource trade target is invalid.} invalidResourceTradeResource{The selected resource is invalid.} invalidResourceTradeTerms{The resource trade terms are invalid.} resourceTradeBlockedByWar{War blocks this resource trade.} resourceTradeGoldUnavailable{Trade gold is unavailable.} resourceTradeAlreadyActive{This resource trade is already active.} invalidResourceTradeAgreementId{The agreement identity is invalid.} resourceTradeAgreementIdConflict{The agreement identity conflicts.} resourceTradeExportUnavailable{The resource export is unavailable.} resourceTradeOfferUnavailable{The offered resource is unavailable.} resourceTradeRequestUnavailable{The requested resource is unavailable.} stateRevisionOverflow{The game state cannot advance further.} other{The diplomacy request could not be completed.}}'**
  String diplomacyFailure(String code);

  /// No description provided for @presentationName.
  ///
  /// In en, this message translates to:
  /// **'{value, select, farm{Farm} riverFarm{River farm} mine{Mine} lumberMill{Lumber mill} pasture{Pasture} camp{Camp} quarry{Quarry} fishingBoats{Fishing boats} orchard{Orchard} plantation{Plantation} vineyard{Vineyard} tradingPost{Trading post} prospectorCamp{Prospector camp} horseRanch{Horse ranch} pearlDivers{Pearl divers} coalShaft{Coal shaft} oilWell{Oil well} bauxiteMine{Bauxite mine} uraniumMine{Uranium mine} wheat{Wheat} fish{Fish} deer{Deer} sheep{Sheep} rice{Rice} cow{Cow} apple{Apple} banana{Banana} citrus{Citrus} gold{Gold} silver{Silver} gems{Gems} silk{Silk} spices{Spices} cotton{Cotton} grapes{Grapes} ivory{Ivory} pearls{Pearls} coffee{Coffee} cocoa{Cocoa} tobacco{Tobacco} sugar{Sugar} iron{Iron} coal{Coal} oil{Oil} aluminium{Aluminium} uranium{Uranium} horses{Horses} marble{Marble} commander{Commander} warrior{Warrior} archer{Archer} settler{Settler} worker{Worker} merchant{Merchant} scout{Scout} spearman{Spearman} cavalry{Cavalry} catapult{Catapult} heavyInfantry{Heavy infantry} fieldCannon{Field cannon} rifleman{Rifleman} tank{Tank} scoutShip{Scout ship} warship{Warship} reconPlane{Recon plane} building{Building} improvement{Improvement} resourceVisibility{Resource visibility} unit{Unit} wonder{Wonder} friendly{Friendly} neutral{Neutral} hostile{Hostile} truce{Truce} war{War} warning{Warning} complaint{Complaint} request{Request} praise{Praise} threat{Threat} cooperation{Cooperation} troopsNearCities{Troops near cities} citiesTooClose{Cities too close} blockedRoutes{Blocked routes} withdrawScouts{Withdraw scouts} avoidEscalation{Avoid escalation} commonEnemy{Common enemy} expansionProvocation{Expansion provocation} peacefulPraise{Peaceful praise} conciliatory{Conciliatory} evasive{Evasive} aggressive{Aggressive} declareWar{Declare war} goldGift{Gold gift} friendshipProposal{Friendship proposal} truceProposal{Truce proposal} message{Message} resourceTrade{Resource trade} resourceExchange{Resource exchange} granary{Granary} workshop{Workshop} industry{Industry} other{{value}}}'**
  String presentationName(String value);

  /// No description provided for @technologyName.
  ///
  /// In en, this message translates to:
  /// **'{value, select, agriculture{Agriculture} woodworking{Woodworking} mining{Mining} animalHusbandry{Animal husbandry} hunting{Hunting} fishing{Fishing} craftsmanship{Craftsmanship} trade{Trade} storage{Storage} waterEngineering{Water engineering} stoneworking{Stoneworking} militaryOrganization{Military organization} advancedTrade{Advanced trade} construction{Construction} navigation{Navigation} irrigation{Irrigation} banking{Banking} engineering{Engineering} metallurgy{Metallurgy} horsebackRiding{Horseback riding} ironWorking{Iron working} coalMining{Coal mining} machinery{Machinery} administration{Administration} logistics{Logistics} shipbuilding{Shipbuilding} tactics{Tactics} economy{Economy} urbanization{Urbanization} fortifications{Fortifications} strategy{Strategy} specialization{Specialization} writing{Writing} mathematics{Mathematics} medicine{Medicine} civilService{Civil service} siegecraft{Siegecraft} cartography{Cartography} guilds{Guilds} law{Law} education{Education} urbanPlanning{Urban planning} navalDoctrine{Naval doctrine} steel{Steel} bureaucracy{Bureaucracy} nationalism{Nationalism} scientificMethod{Scientific method} steamPower{Steam power} electricity{Electricity} combustion{Combustion} flight{Flight} massProduction{Mass production} radio{Radio} nuclearPhysics{Nuclear physics} other{{value}}}'**
  String technologyName(String value);

  /// No description provided for @cityContentName.
  ///
  /// In en, this message translates to:
  /// **'{value, select, growth{Growth} industry{Industry} commerce{Commerce} science{Science} military{Military} wealth{Wealth} research{Research} granary{Granary} waterMill{Water mill} workshop{Workshop} storehouse{Storehouse} housing{Housing} merchantHall{Merchant hall} stonemason{Stonemason} barracks{Barracks} marketplace{Marketplace} port{Port} aqueduct{Aqueduct} forge{Forge} stable{Stable} bank{Bank} buildersGuild{Builders’ guild} factory{Factory} lighthouse{Lighthouse} trainingGrounds{Training grounds} townHall{Town hall} monument{Monument} archive{Archive} academy{Academy} university{University} observatory{Observatory} laboratory{Laboratory} reactor{Reactor} courthouse{Courthouse} court{Court} governorsOffice{Governor’s office} surveyorsOffice{Surveyors’ office} planningOffice{Planning office} apothecary{Apothecary} publicBaths{Public baths} hospital{Hospital} ministries{Ministries} walls{Walls} armory{Armory} siegeWorkshop{Siege workshop} citadel{Citadel} warCollege{War college} conscriptionOffice{Conscription office} borderFort{Border fort} airfield{Airfield} artisansGuild{Artisans’ guild} masterWorkshop{Master workshop} steelworks{Steelworks} railDepot{Rail depot} powerPlant{Power plant} assemblyPlant{Assembly plant} refinery{Refinery} mapRoom{Map room} shipyard{Shipyard} dryDock{Dry dock} navalAcademy{Naval academy} harborCustoms{Harbor customs} museum{Museum} parliament{Parliament} broadcastTower{Broadcast tower} worldFairGrounds{World fair grounds} greatLibrary{Great Library} hangingGardens{Hanging Gardens} greatWall{Great Wall} petra{Petra} centralBank{Central Bank} imperialUniversity{Imperial University} grandCathedral{Grand Cathedral} motherFactory{Mother Factory} nationalObservatory{National Observatory} svalbardSeedVault{Svalbard Seed Vault} grandExposition{Grand Exposition} other{Unknown city content}}'**
  String cityContentName(String value);

  /// No description provided for @diplomaticProposalName.
  ///
  /// In en, this message translates to:
  /// **'{value, select, friendship{Friendship} truce{Truce} other{Unknown proposal}}'**
  String diplomaticProposalName(String value);

  /// No description provided for @mapFeedbackText.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, roadCompleted{+Road} unitKilled{KO} unitRetreated{Retreat} artifactExcavationStarted{Excavate} artifactCarried{Artifact carried} artifactStored{Artifact stored} other{}}'**
  String mapFeedbackText(String kind);

  /// No description provided for @mapYieldShort.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, food{FOOD} production{PROD} gold{GOLD} defense{DEF} other{}}'**
  String mapYieldShort(String kind);

  /// No description provided for @focusOwnUnitMovement.
  ///
  /// In en, this message translates to:
  /// **'Focus camera on my unit movement'**
  String get focusOwnUnitMovement;

  /// No description provided for @followOwnUnitMovement.
  ///
  /// In en, this message translates to:
  /// **'Track my unit movement with camera'**
  String get followOwnUnitMovement;

  /// No description provided for @focusForeignUnitMovement.
  ///
  /// In en, this message translates to:
  /// **'Focus camera on enemy unit movement'**
  String get focusForeignUnitMovement;

  /// No description provided for @followForeignUnitMovement.
  ///
  /// In en, this message translates to:
  /// **'Track enemy unit movement with camera'**
  String get followForeignUnitMovement;

  /// No description provided for @gameSoundsLabel.
  ///
  /// In en, this message translates to:
  /// **'Game sounds'**
  String get gameSoundsLabel;

  /// No description provided for @soundVolumeLabel.
  ///
  /// In en, this message translates to:
  /// **'Sound volume'**
  String get soundVolumeLabel;

  /// No description provided for @gameMusicLabel.
  ///
  /// In en, this message translates to:
  /// **'Game music'**
  String get gameMusicLabel;

  /// No description provided for @musicVolumeLabel.
  ///
  /// In en, this message translates to:
  /// **'Music volume'**
  String get musicVolumeLabel;

  /// No description provided for @natureSoundsLabel.
  ///
  /// In en, this message translates to:
  /// **'Nature sounds'**
  String get natureSoundsLabel;

  /// No description provided for @natureVolumeLabel.
  ///
  /// In en, this message translates to:
  /// **'Nature volume'**
  String get natureVolumeLabel;

  /// No description provided for @hexInspectionKind.
  ///
  /// In en, this message translates to:
  /// **'{value, select, idealCitySite{Ideal city site} goodCitySite{Good city site} fertileField{Fertile field} fertilePlains{Fertile plains} richPlain{Rich plain} strategicBorderland{Strategic borderland} strategicField{Strategic field} defensivePosition{Defensive position} fertileForest{Fertile forest} forestBackline{Forest backline} forestForge{Forest forge} wildLand{Wild land} richWilds{Rich wilds} exoticBackline{Exotic backline} difficultStrategicTerrain{Difficult strategic terrain} highGround{High ground} riverHills{River hills} industrialStronghold{Industrial stronghold} richHills{Rich hills} barrenLand{Barren land} oasis{Oasis} tradeOasis{Trade oasis} desertDeposits{Desert deposits} harshLand{Harsh land} coldPastures{Cold pastures} resourceOutpost{Resource outpost} hostileLand{Hostile land} arcticDeposits{Arctic deposits} coast{Coast} fishingCoast{Fishing coast} richCoast{Rich coast} riverPort{River port} regionalPortHeart{Regional port hub} openSea{Open sea} naturalBarrier{Natural barrier} promisingLand{Promising land} weakLand{Weak land} ordinaryLand{Ordinary land} mapTile{Map tile} other{Map tile}}'**
  String hexInspectionKind(String value);

  /// No description provided for @hexInspectionDescription.
  ///
  /// In en, this message translates to:
  /// **'{value, select, idealCitySite{A high-value settlement tile with food, growth, and expansion pressure already lined up.} goodCitySite{Solid terrain for a city center with enough baseline value to support early growth.} fertileField{River-fed grassland that favors food, population growth, and worker improvements.} fertilePlains{Open plains with river support, useful for balanced food and production.} richPlain{A valuable open tile with luxury or trade value worth bringing inside borders.} strategicBorderland{Good land with strategic value, useful for expansion before rivals claim it.} strategicField{A plains tile tied to strategic resources or pressure on the frontier.} defensivePosition{Terrain that improves defensive control and helps hold nearby approaches.} fertileForest{A forest with river support, mixing growth potential with natural cover.} forestBackline{A safer forest tile that can support growth or hunting-oriented improvements.} forestForge{Forest with industrial resource value, promising for production once improved.} wildLand{Dense terrain with friction; useful only when you have a clear worker or expansion plan.} richWilds{Wild terrain with enough fertility or resources to justify careful development.} exoticBackline{A jungle or wetland tile carrying luxury value for later borders and trade.} difficultStrategicTerrain{Hard terrain with strategic resource value; powerful later, awkward early.} highGround{Hills that favor defense and map control more than fast growth.} riverHills{Hills beside a river, combining defense with better economic potential.} industrialStronghold{Hills with industrial resources, a strong production target for a city.} richHills{Hills with wealth resources, useful for gold or production-focused expansion.} barrenLand{Dry land with little immediate value unless later tech or borders change the plan.} oasis{Desert softened by river access, turning weak land into a usable growth tile.} tradeOasis{A desert trade pocket that can become valuable with the right improvement.} desertDeposits{Poor settlement land with a strategic deposit that matters more in later eras.} harshLand{Cold or rough land with limited early economy and slow development.} coldPastures{Cold terrain with enough pasture value to support a border city.} resourceOutpost{Remote cold land worth claiming mainly for the resource it protects.} hostileLand{Unfriendly ground with weak settlement value and few immediate returns.} arcticDeposits{Snowy resource land that is hard to use but can matter strategically.} coast{Coastal land that opens naval access and flexible city growth.} fishingCoast{Coast with food value, a strong reason to work or settle near the water.} richCoast{Coastal luxury or trade value worth folding into city borders.} riverPort{A river mouth with trade and movement value for a coastal city.} regionalPortHeart{A strong coastal center where river and resource value stack together.} openSea{Water that is useful for ships and scouting, but not for land settlement.} naturalBarrier{Blocked terrain that shapes movement and defense rather than economy.} promisingLand{A generally useful tile with enough value to inspect before moving on.} weakLand{Low-return terrain that rarely deserves early worker time.} ordinaryLand{A normal tile with no standout strength, useful when it fits the city plan.} mapTile{A plain map tile without enough information to make a strong judgment.} other{A plain map tile without enough information to make a strong judgment.}}'**
  String hexInspectionDescription(String value);

  /// No description provided for @hexInspectionRecommendation.
  ///
  /// In en, this message translates to:
  /// **'{value, select, foundCity{Good development site} defendHere{Good defensive position} exploitEconomy{Worth exploiting} avoid{Avoid without a plan} neutral{Inspect before moving} other{Inspect before moving}}'**
  String hexInspectionRecommendation(String value);

  /// No description provided for @hexInspectionRecommendationDetail.
  ///
  /// In en, this message translates to:
  /// **'{value, select, foundCity{If borders are free, consider founding or steering a settler here.} defendHere{Use it to anchor units, protect borders, or cover nearby cities.} exploitEconomy{Bring it inside borders and assign a worker when the city can benefit.} avoid{Skip it early unless a resource, route, or military need changes the value.} neutral{Scout neighboring tiles and compare resources before committing a worker or settler.} other{Scout neighboring tiles and compare resources before committing a worker or settler.}}'**
  String hexInspectionRecommendationDetail(String value);

  /// No description provided for @hexInspectionText.
  ///
  /// In en, this message translates to:
  /// **'{value, select, title{Hex inspection} close{Close inspection} loading{Inspecting hex…} requestFailed{The hex could not be inspected. Try again.} responseIncompatible{The hex inspection response is incompatible.} sessionUnavailable{The game session is unavailable.} description{Description} terrain{Terrain} resources{Resources} none{None} height{Height} improvements{Possible improvements} noImprovements{No matching improvements.} fromStart{Available from the start} unlocked{Technology unlocked} locked{Technology required} riverBonus{River bonus} defenseBonus{Defensive terrain} outsideCity{Outside controlled city borders} cityCenter{City center} alreadyImproved{This hex is already improved} objective{Map objective} other{Hex inspection}}'**
  String hexInspectionText(String value);

  /// No description provided for @hexInspectionCity.
  ///
  /// In en, this message translates to:
  /// **'Works for {city}'**
  String hexInspectionCity(String city);

  /// No description provided for @hexInspectionBuildTurns.
  ///
  /// In en, this message translates to:
  /// **'Build time: {turns} turns'**
  String hexInspectionBuildTurns(int turns);

  /// No description provided for @hexInspectionTerrain.
  ///
  /// In en, this message translates to:
  /// **'{value, select, ocean{Ocean} coast{Coast} lake{Lake} plains{Plains} grassland{Grassland} desert{Desert} tundra{Tundra} snow{Snow} mountain{Mountain} hills{Hills} wetlands{Wetlands} jungle{Jungle} forest{Forest} river{River} other{Plains}}'**
  String hexInspectionTerrain(String value);

  /// No description provided for @gamepadSettings.
  ///
  /// In en, this message translates to:
  /// **'Gamepad'**
  String get gamepadSettings;

  /// No description provided for @gamepadEnabled.
  ///
  /// In en, this message translates to:
  /// **'Gamepad input'**
  String get gamepadEnabled;

  /// No description provided for @gamepadDeadzone.
  ///
  /// In en, this message translates to:
  /// **'Gamepad deadzone'**
  String get gamepadDeadzone;

  /// No description provided for @gamepadCameraSensitivity.
  ///
  /// In en, this message translates to:
  /// **'Gamepad camera sensitivity'**
  String get gamepadCameraSensitivity;

  /// No description provided for @gamepadInvertCameraY.
  ///
  /// In en, this message translates to:
  /// **'Invert gamepad camera Y'**
  String get gamepadInvertCameraY;

  /// No description provided for @gamepadButtonBindings.
  ///
  /// In en, this message translates to:
  /// **'Button bindings'**
  String get gamepadButtonBindings;

  /// No description provided for @gamepadAxisBindings.
  ///
  /// In en, this message translates to:
  /// **'Axis bindings'**
  String get gamepadAxisBindings;

  /// No description provided for @gamepadResetBindings.
  ///
  /// In en, this message translates to:
  /// **'Reset bindings'**
  String get gamepadResetBindings;

  /// No description provided for @gamepadUnassigned.
  ///
  /// In en, this message translates to:
  /// **'Unassigned'**
  String get gamepadUnassigned;

  /// No description provided for @gamepadAssignedTo.
  ///
  /// In en, this message translates to:
  /// **'Assigned to: {action}'**
  String gamepadAssignedTo(String action);

  /// No description provided for @gamepadActionConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get gamepadActionConfirm;

  /// No description provided for @gamepadActionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get gamepadActionCancel;

  /// No description provided for @gamepadActionMoveMode.
  ///
  /// In en, this message translates to:
  /// **'Movement mode'**
  String get gamepadActionMoveMode;

  /// No description provided for @gamepadActionInspect.
  ///
  /// In en, this message translates to:
  /// **'Inspect hex'**
  String get gamepadActionInspect;

  /// No description provided for @gamepadActionHudPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous HUD section'**
  String get gamepadActionHudPrevious;

  /// No description provided for @gamepadActionHudNext.
  ///
  /// In en, this message translates to:
  /// **'Next HUD section'**
  String get gamepadActionHudNext;

  /// No description provided for @gamepadActionPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous pending action'**
  String get gamepadActionPrevious;

  /// No description provided for @gamepadActionNext.
  ///
  /// In en, this message translates to:
  /// **'Next pending action'**
  String get gamepadActionNext;

  /// No description provided for @gamepadActionPrimary.
  ///
  /// In en, this message translates to:
  /// **'Primary action'**
  String get gamepadActionPrimary;

  /// No description provided for @gamepadActionUp.
  ///
  /// In en, this message translates to:
  /// **'D-pad up'**
  String get gamepadActionUp;

  /// No description provided for @gamepadActionDown.
  ///
  /// In en, this message translates to:
  /// **'D-pad down'**
  String get gamepadActionDown;

  /// No description provided for @gamepadActionLeft.
  ///
  /// In en, this message translates to:
  /// **'D-pad left'**
  String get gamepadActionLeft;

  /// No description provided for @gamepadActionRight.
  ///
  /// In en, this message translates to:
  /// **'D-pad right'**
  String get gamepadActionRight;

  /// No description provided for @gamepadActionZoomIn.
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get gamepadActionZoomIn;

  /// No description provided for @gamepadActionZoomOut.
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get gamepadActionZoomOut;

  /// No description provided for @gamepadActionCursorX.
  ///
  /// In en, this message translates to:
  /// **'Cursor X'**
  String get gamepadActionCursorX;

  /// No description provided for @gamepadActionCursorY.
  ///
  /// In en, this message translates to:
  /// **'Cursor Y'**
  String get gamepadActionCursorY;

  /// No description provided for @gamepadActionCameraX.
  ///
  /// In en, this message translates to:
  /// **'Camera X'**
  String get gamepadActionCameraX;

  /// No description provided for @gamepadActionCameraY.
  ///
  /// In en, this message translates to:
  /// **'Camera Y'**
  String get gamepadActionCameraY;

  /// No description provided for @gamepadControlHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get gamepadControlHome;

  /// No description provided for @gamepadControlTouchpad.
  ///
  /// In en, this message translates to:
  /// **'Touchpad'**
  String get gamepadControlTouchpad;

  /// No description provided for @gamepadControlLeftStickX.
  ///
  /// In en, this message translates to:
  /// **'Left stick X'**
  String get gamepadControlLeftStickX;

  /// No description provided for @gamepadControlLeftStickY.
  ///
  /// In en, this message translates to:
  /// **'Left stick Y'**
  String get gamepadControlLeftStickY;

  /// No description provided for @gamepadControlRightStickX.
  ///
  /// In en, this message translates to:
  /// **'Right stick X'**
  String get gamepadControlRightStickX;

  /// No description provided for @gamepadControlRightStickY.
  ///
  /// In en, this message translates to:
  /// **'Right stick Y'**
  String get gamepadControlRightStickY;

  /// No description provided for @gamepadControlLeftTrigger.
  ///
  /// In en, this message translates to:
  /// **'Left trigger (LT)'**
  String get gamepadControlLeftTrigger;

  /// No description provided for @gamepadControlRightTrigger.
  ///
  /// In en, this message translates to:
  /// **'Right trigger (RT)'**
  String get gamepadControlRightTrigger;

  /// No description provided for @keyboardSettings.
  ///
  /// In en, this message translates to:
  /// **'Keyboard'**
  String get keyboardSettings;

  /// No description provided for @keyboardScope.
  ///
  /// In en, this message translates to:
  /// **'Map shortcuts work while the map has keyboard focus. Click the map to return focus to it.'**
  String get keyboardScope;

  /// No description provided for @keyboardPanKeys.
  ///
  /// In en, this message translates to:
  /// **'W / A / S / D or arrow keys'**
  String get keyboardPanKeys;

  /// No description provided for @keyboardPan.
  ///
  /// In en, this message translates to:
  /// **'Pan the camera'**
  String get keyboardPan;

  /// No description provided for @keyboardSelect.
  ///
  /// In en, this message translates to:
  /// **'Select the hex under the pointer, or the current selection'**
  String get keyboardSelect;

  /// No description provided for @keyboardMove.
  ///
  /// In en, this message translates to:
  /// **'Toggle movement targeting for the selected unit'**
  String get keyboardMove;

  /// No description provided for @keyboardInspect.
  ///
  /// In en, this message translates to:
  /// **'Inspect the hex under the pointer, the selected hex, or the center of the view'**
  String get keyboardInspect;

  /// No description provided for @keyboardMapMode.
  ///
  /// In en, this message translates to:
  /// **'Switch between graphic and tile map views'**
  String get keyboardMapMode;

  /// No description provided for @keyboardPending.
  ///
  /// In en, this message translates to:
  /// **'Previous / next pending turn action'**
  String get keyboardPending;

  /// No description provided for @keyboardSpace.
  ///
  /// In en, this message translates to:
  /// **'Space'**
  String get keyboardSpace;

  /// No description provided for @keyboardPrimary.
  ///
  /// In en, this message translates to:
  /// **'Go to the next pending action; end the turn when none remain'**
  String get keyboardPrimary;

  /// No description provided for @keyboardCancel.
  ///
  /// In en, this message translates to:
  /// **'Close the active panel or cancel the current interaction'**
  String get keyboardCancel;

  /// No description provided for @keyboardFocus.
  ///
  /// In en, this message translates to:
  /// **'Focus the next / previous control'**
  String get keyboardFocus;

  /// No description provided for @textSize.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get textSize;

  /// No description provided for @textSizeDescription.
  ///
  /// In en, this message translates to:
  /// **'Applied in addition to your system text size.'**
  String get textSizeDescription;

  /// No description provided for @textScaleStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard (100%)'**
  String get textScaleStandard;

  /// No description provided for @textScaleLarge.
  ///
  /// In en, this message translates to:
  /// **'Large (115%)'**
  String get textScaleLarge;

  /// No description provided for @textScaleExtraLarge.
  ///
  /// In en, this message translates to:
  /// **'Extra large (130%)'**
  String get textScaleExtraLarge;

  /// No description provided for @languageSettings.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageSettings;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System language'**
  String get languageSystem;

  /// No description provided for @windowSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Window'**
  String get windowSettingsTitle;

  /// No description provided for @windowModeFullscreen.
  ///
  /// In en, this message translates to:
  /// **'Full screen'**
  String get windowModeFullscreen;

  /// No description provided for @windowModeWindowed.
  ///
  /// In en, this message translates to:
  /// **'Windowed'**
  String get windowModeWindowed;

  /// No description provided for @windowSettingsBusy.
  ///
  /// In en, this message translates to:
  /// **'Changing window mode…'**
  String get windowSettingsBusy;

  /// No description provided for @windowSettingsFailure.
  ///
  /// In en, this message translates to:
  /// **'{failure, select, load{Window preferences could not be loaded. The default mode was requested.} apply{The window mode could not be changed. Try choosing a mode again.} save{The window preference could not be saved. Try choosing a mode again.} restore{The previous window mode could not be restored. Choose a mode again.} other{The window operation could not be completed.}}'**
  String windowSettingsFailure(String failure);

  /// No description provided for @automationSettings.
  ///
  /// In en, this message translates to:
  /// **'Automation'**
  String get automationSettings;

  /// No description provided for @advanceActions.
  ///
  /// In en, this message translates to:
  /// **'Advance to the next action'**
  String get advanceActions;

  /// No description provided for @advanceActionsDescription.
  ///
  /// In en, this message translates to:
  /// **'After completing an action, select the next unit, city or research that needs your attention.'**
  String get advanceActionsDescription;

  /// No description provided for @automaticEndTurn.
  ///
  /// In en, this message translates to:
  /// **'End turns automatically'**
  String get automaticEndTurn;

  /// No description provided for @automaticEndTurnDescription.
  ///
  /// In en, this message translates to:
  /// **'End your turn when no actions remain. Manual choices and open panels pause automation.'**
  String get automaticEndTurnDescription;

  /// No description provided for @performanceSettings.
  ///
  /// In en, this message translates to:
  /// **'Performance'**
  String get performanceSettings;

  /// No description provided for @showFps.
  ///
  /// In en, this message translates to:
  /// **'Show FPS'**
  String get showFps;

  /// No description provided for @showFpsDescription.
  ///
  /// In en, this message translates to:
  /// **'Show the frame rate throughout the app.'**
  String get showFpsDescription;

  /// No description provided for @showMapZoom.
  ///
  /// In en, this message translates to:
  /// **'Show map zoom'**
  String get showMapZoom;

  /// No description provided for @showMapZoomDescription.
  ///
  /// In en, this message translates to:
  /// **'Show the current zoom while the map is open.'**
  String get showMapZoomDescription;

  /// No description provided for @aiSettings.
  ///
  /// In en, this message translates to:
  /// **'AI'**
  String get aiSettings;

  /// No description provided for @aiBatterySaver.
  ///
  /// In en, this message translates to:
  /// **'AI battery saver'**
  String get aiBatterySaver;

  /// No description provided for @aiBatterySaverDescription.
  ///
  /// In en, this message translates to:
  /// **'Reduces tactical search work during local AI turns.'**
  String get aiBatterySaverDescription;

  /// No description provided for @mapAppearanceSettings.
  ///
  /// In en, this message translates to:
  /// **'Map appearance'**
  String get mapAppearanceSettings;

  /// No description provided for @mapMarkingsSettings.
  ///
  /// In en, this message translates to:
  /// **'Map markings'**
  String get mapMarkingsSettings;

  /// No description provided for @preferredMapViewMode.
  ///
  /// In en, this message translates to:
  /// **'Default map view'**
  String get preferredMapViewMode;

  /// No description provided for @preferredMapViewModeDescription.
  ///
  /// In en, this message translates to:
  /// **'Used when opening a game or replay.'**
  String get preferredMapViewModeDescription;

  /// No description provided for @mapCitySites.
  ///
  /// In en, this message translates to:
  /// **'City sites'**
  String get mapCitySites;

  /// No description provided for @mapCitySitesDescription.
  ///
  /// In en, this message translates to:
  /// **'Show potential city sites on discovered terrain.'**
  String get mapCitySitesDescription;

  /// No description provided for @mapCityGrowth.
  ///
  /// In en, this message translates to:
  /// **'City growth'**
  String get mapCityGrowth;

  /// No description provided for @mapCityGrowthDescription.
  ///
  /// In en, this message translates to:
  /// **'Show discovered tiles outside known city territory.'**
  String get mapCityGrowthDescription;

  /// No description provided for @resourceTurnsCompact.
  ///
  /// In en, this message translates to:
  /// **'{turns}T'**
  String resourceTurnsCompact(int turns);

  /// No description provided for @resourceText.
  ///
  /// In en, this message translates to:
  /// **'{key, select, enabled{Enabled} gold{Gold} science{Science} stability{Stability} resources{Resources} victory{Victory} turn{Turn} close{Close details} treasury{Treasury} income{Income} cityIncome{City income} projectIncome{Project income} upkeep{Unit upkeep} netPerTurn{Per turn} freeUnits{Free units} paidUnits{Paid units} nextWorker{Next worker upkeep} activeResearch{Active research} overflow{Stored science} sources{Sources} baseOrder{Base order} buildings{Buildings} luxuries{Luxuries} technologies{Technologies} artifacts{Artifacts} wonders{Wonders} cities{Cities} population{Population} cohesion{Cohesion} conqueredCities{Conquered cities} warWeariness{War weariness} hegemony{Hegemony tax} relativeStanding{Relative standing} totalSources{Total sources} totalCosts{Total costs} stockpile{Stockpile} output{Output per turn} empty{No sources} score{Score} conquest{Conquest} domination{Domination} culture{Culture} holdTurns{Hold turns} remainingTurns{Remaining turns} turnLimit{Turn limit} submitted{Submitted} required{Required submissions} content{Content} stable{Stable} strained{Strained} unrest{Unrest} warning{Warning} negativeBalance{The treasury is negative.} deficitWithinThreeTurns{At the current income, the treasury will be negative within three turns.} shortage{Insufficient resources for unlocked units} victoryCritical{A victory condition is approaching.} leader{Leader} noVictory{No victory condition} goalCompact{Goal} scoreCapCompact{CAP} summary{Summary} projects{Projects} wealth{Wealth} scienceTitle{Science and research} scienceRate{Science / turn} band{Current state} netStability{Net stability} costs{Costs} empireSize{Empire size} frontier{Frontier cohesion} hegemonyPressure{Hegemony pressure} other{Resources}}'**
  String resourceText(String key);

  /// No description provided for @automaticSave.
  ///
  /// In en, this message translates to:
  /// **'Autosave'**
  String get automaticSave;

  /// No description provided for @playerText.
  ///
  /// In en, this message translates to:
  /// **'{key, select, title{Players} active{Active} finished{Turn finished} submitted{Submitted} waiting{Waiting} ended{Match ended} privateStatus{Turn status is private} noContact{No diplomatic contact} other{Players}}'**
  String playerText(String key);

  /// No description provided for @historyText.
  ///
  /// In en, this message translates to:
  /// **'{key, select, title{Completed online matches} loading{Loading match history} empty{No completed matches yet.} failed{Match history could not be loaded. Try refreshing.} refresh{Refresh} previous{Previous page} next{Next page} turn{Final turn} won{You won} lost{You lost} resigned{You resigned} removed{You were removed from the match} other{Completed online matches}}'**
  String historyText(String key);

  /// No description provided for @profileText.
  ///
  /// In en, this message translates to:
  /// **'{value, select, title{Your profile} description{Changing your display name keeps your account and multiplayer matches.} save{Save name} saved{Display name saved.} taken{This display name is already taken.} changed{The account changed. Load the profile again.} other{Your profile}}'**
  String profileText(String value);

  /// No description provided for @researchDiscoveryTitle.
  ///
  /// In en, this message translates to:
  /// **'Technology discovered'**
  String get researchDiscoveryTitle;

  /// No description provided for @showResearchDiscoveries.
  ///
  /// In en, this message translates to:
  /// **'Show research discoveries'**
  String get showResearchDiscoveries;

  /// No description provided for @researchDiscoverySuppress.
  ///
  /// In en, this message translates to:
  /// **'Do not show again'**
  String get researchDiscoverySuppress;

  /// No description provided for @researchDiscoveryMinimize.
  ///
  /// In en, this message translates to:
  /// **'Minimize'**
  String get researchDiscoveryMinimize;

  /// No description provided for @researchDiscoveryRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore discovery'**
  String get researchDiscoveryRestore;

  /// No description provided for @researchDiscoveryContinue.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get researchDiscoveryContinue;

  /// No description provided for @researchRecommendationRank.
  ///
  /// In en, this message translates to:
  /// **'Recommendation {rank}'**
  String researchRecommendationRank(int rank);

  /// No description provided for @researchRecommendationTurns.
  ///
  /// In en, this message translates to:
  /// **'Estimated turns: {turns}'**
  String researchRecommendationTurns(int turns);

  /// No description provided for @researchRecommendationReason.
  ///
  /// In en, this message translates to:
  /// **'{key, select, boost{Active boost lowers the research cost.} workerYields{New tile improvements quickly turn resources into yield.} unlocks{New unlocks} effects{A permanent bonus applies to the whole economy.} nearCompletion{Near completion} other{Recommendations}}'**
  String researchRecommendationReason(String key);

  /// Authored technology descriptions from the reference catalog; quantitative unlocks remain supplied by Rust.
  ///
  /// In en, this message translates to:
  /// **'{technology, select, agriculture{Opens the basic growth path. Farms and river farms let population grow faster and stabilize the first city.} woodworking{Develops the production side of mining. Lumber mills turn forests into production without going deep into metallurgy.} mining{Opens the path of industry and infrastructure. Mines are the first major jump in city production.} animalHusbandry{Strengthens growth through animal resources. Pastures build a food economy and prepare the way to horseback riding.} hunting{Opens the military and exploration branch. Provides camps and the first ranged unit for city production.} fishing{Develops cities near water. Fishing boats help coastal cities grow faster and prepare the way to the port.} craftsmanship{The first city production upgrade. The workshop keeps later buildings and units from blocking the queue too long.} trade{The first step in the gold economy. The merchant hall gives a city a simple financial payoff after choosing a growth branch.} storage{Stabilizes city growth. Storage helps maintain food pace and reduces the risk of development stalls.} waterEngineering{Expands the water growth path. The water mill rewards cities that control rivers.} stoneworking{Combines production and defense. Quarries and the stonemason strengthen cities in the infrastructure branch.} militaryOrganization{Builds the first military core of a city. Barracks strengthen production and defense before later army bonuses appear.} advancedTrade{Develops the economy after trade. The marketplace is a stronger gold building and prepares the path to banking.} construction{Expands territory and city maturity. Housing increases tile control and leads to administration and engineering.} navigation{Opens a city payoff for the coast. The port requires coast/ocean access and rewards waterfront cities with food and gold.} irrigation{Specializes water-based growth. The aqueduct grants a strong food bonus and additional territorial control.} banking{Specializes the trade branch. The bank turns earlier markets into strong city income and unlocks the wider economy.} engineering{Construction specialization. The builders guild speeds production and increases the controlled tile limit.} metallurgy{A strong industrial payoff after stoneworking. The forge raises production and prepares the path to iron and coal.} horsebackRiding{A technology linking growth and war. The stable supports cities that invested earlier in animals and hunting.} ironWorking{An industrial resource effect. Each controlled iron resource increases city production.} coalMining{A later industrial resource effect. Controlled coal increases city production and supports the factory path.} machinery{A late infrastructure payoff. The factory gives a large production increase to cities that entered engineering.} administration{Links infrastructure with economy. Town halls and monuments strengthen mature cities and lead to urbanization.} logistics{Speeds unit production. This is the main technology for players who want to field armies from cities more often.} shipbuilding{Develops the coastal/exploration subbranch. The lighthouse requires coast access and strengthens waterfront cities.} tactics{Military city specialization. Training grounds add defense and production for military centers.} economy{A systemic payoff for banking. Increases gold generated by city economies.} urbanization{The final direction for large-city growth. Increases the population limit once the population system starts using hard caps.} fortifications{Strengthens city defense. Grants a defensive bonus to the city economy, with its full meaning growing after combat and siege expansion.} strategy{The final military direction. Strengthens army effectiveness as a late-game payoff after logistics.} specialization{The final civic/economy payoff. Unlocks city specializations, adds city science, and helps finish late technologies in longer matches.} writing{The first step toward science, law, and administration. The archive gives a city a permanent research base.} mathematics{Connects science with territorial planning. The surveyor office helps cities control borders more effectively.} medicine{Develops health and long-term growth in large cities through apothecaries, baths, and hospitals.} civilService{Improves management of a large empire and unlocks courts that stabilize cities.} siegecraft{Opens siege warfare. Catapults and siege workshops break fortress cities.} cartography{Develops exploration, maps, and the coast. Grants the map room and the first scout ships.} guilds{Gives production cities a stage between the workshop and industry.} law{Introduces order, policies, and civilian governance through courts.} education{Builds the full science path for cities through academies and universities.} urbanPlanning{Develops great cities and territorial control through spatial planning.} navalDoctrine{Turns ports into centers of fleets, shipyards, and force projection at sea.} steel{Introduces heavy industry and heavy infantry for the later front.} bureaucracy{Provides a major civic goal after administration: offices, ministries, museums, and parliament.} nationalism{Combines border defense, mobilization, and empire identity.} scientificMethod{Prepares late science, laboratories, observatories, and technology projects.} steamPower{Opens rail, heavier logistics, and steam industry.} electricity{Introduces power, infrastructure, and information reach.} combustion{Gives oil importance and unlocks modern frontline units.} flight{Introduces aviation, reconnaissance, and force projection over the front.} massProduction{Develops final industrial production, tanks, and assembly plants.} radio{Strengthens empire communication, visibility, and influence through broadcast towers.} nuclearPhysics{Opens the reactor, uranium, and late endgame projects.} other{}}'**
  String technologyDescription(String technology);

  /// No description provided for @gameOutcomeVictoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Victory'**
  String get gameOutcomeVictoryTitle;

  /// No description provided for @gameOutcomeDefeatTitle.
  ///
  /// In en, this message translates to:
  /// **'Defeat'**
  String get gameOutcomeDefeatTitle;

  /// No description provided for @gameOutcomeDrawTitle.
  ///
  /// In en, this message translates to:
  /// **'Draw'**
  String get gameOutcomeDrawTitle;

  /// No description provided for @gameOutcomeCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Game over'**
  String get gameOutcomeCompleteTitle;

  /// No description provided for @gameOutcomeConditionConquest.
  ///
  /// In en, this message translates to:
  /// **'Conquest'**
  String get gameOutcomeConditionConquest;

  /// No description provided for @gameOutcomeConditionScore.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get gameOutcomeConditionScore;

  /// No description provided for @gameOutcomeConditionScoreDraw.
  ///
  /// In en, this message translates to:
  /// **'Score draw'**
  String get gameOutcomeConditionScoreDraw;

  /// No description provided for @gameOutcomeConditionDomination.
  ///
  /// In en, this message translates to:
  /// **'Domination'**
  String get gameOutcomeConditionDomination;

  /// No description provided for @gameOutcomeConditionResignation.
  ///
  /// In en, this message translates to:
  /// **'Resignation'**
  String get gameOutcomeConditionResignation;

  /// No description provided for @gameOutcomeConquestNoWinner.
  ///
  /// In en, this message translates to:
  /// **'One empire remains on the map.'**
  String get gameOutcomeConquestNoWinner;

  /// No description provided for @gameOutcomeConquestWinner.
  ///
  /// In en, this message translates to:
  /// **'{winner} is the last empire on the map.'**
  String gameOutcomeConquestWinner(String winner);

  /// No description provided for @gameOutcomeScoreNoWinner.
  ///
  /// In en, this message translates to:
  /// **'The turn limit decided the result.'**
  String get gameOutcomeScoreNoWinner;

  /// No description provided for @gameOutcomeScoreWinner.
  ///
  /// In en, this message translates to:
  /// **'{winner} wins after the turn limit.'**
  String gameOutcomeScoreWinner(String winner);

  /// No description provided for @gameOutcomeScoreDrawSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Turn limit reached. The highest score is tied.'**
  String get gameOutcomeScoreDrawSubtitle;

  /// No description provided for @gameOutcomeDominationNoWinner.
  ///
  /// In en, this message translates to:
  /// **'Map control was held.'**
  String get gameOutcomeDominationNoWinner;

  /// No description provided for @gameOutcomeDominationWinner.
  ///
  /// In en, this message translates to:
  /// **'{winner} holds territorial domination.'**
  String gameOutcomeDominationWinner(String winner);

  /// No description provided for @gameOutcomeResignationNoWinner.
  ///
  /// In en, this message translates to:
  /// **'The match ended by resignation.'**
  String get gameOutcomeResignationNoWinner;

  /// No description provided for @gameOutcomeResignationWinner.
  ///
  /// In en, this message translates to:
  /// **'{winner} wins after the other empires resigned.'**
  String gameOutcomeResignationWinner(String winner);

  /// No description provided for @gameOutcomeWinnerMetric.
  ///
  /// In en, this message translates to:
  /// **'Winner'**
  String get gameOutcomeWinnerMetric;

  /// No description provided for @gameOutcomeConditionMetric.
  ///
  /// In en, this message translates to:
  /// **'Condition'**
  String get gameOutcomeConditionMetric;

  /// No description provided for @gameOutcomeEliminationMetric.
  ///
  /// In en, this message translates to:
  /// **'Elimination'**
  String get gameOutcomeEliminationMetric;

  /// No description provided for @gameOutcomeMapControlMetric.
  ///
  /// In en, this message translates to:
  /// **'Map control'**
  String get gameOutcomeMapControlMetric;

  /// No description provided for @gameOutcomeHoldMetric.
  ///
  /// In en, this message translates to:
  /// **'Hold'**
  String get gameOutcomeHoldMetric;

  /// No description provided for @gameOutcomeThresholdMetric.
  ///
  /// In en, this message translates to:
  /// **'Threshold'**
  String get gameOutcomeThresholdMetric;

  /// No description provided for @gameOutcomeTurnsValue.
  ///
  /// In en, this message translates to:
  /// **'{held}/{required} turns'**
  String gameOutcomeTurnsValue(int held, int required);

  /// No description provided for @returnToMenuAction.
  ///
  /// In en, this message translates to:
  /// **'Return to menu'**
  String get returnToMenuAction;

  /// No description provided for @researchDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get researchDetails;

  /// No description provided for @gameOutcomeExhibition.
  ///
  /// In en, this message translates to:
  /// **'Great Heritage Exhibition'**
  String get gameOutcomeExhibition;

  /// No description provided for @gameOutcomeCulturalWinner.
  ///
  /// In en, this message translates to:
  /// **'{winner} completed the Great Heritage Exhibition.'**
  String gameOutcomeCulturalWinner(String winner);

  /// No description provided for @gameOutcomeCulturalNoWinner.
  ///
  /// In en, this message translates to:
  /// **'The Great Heritage Exhibition has concluded.'**
  String get gameOutcomeCulturalNoWinner;

  /// No description provided for @outcomePresentationText.
  ///
  /// In en, this message translates to:
  /// **'{key, select, victory{Victory} defeat{Defeat} draw{Draw} complete{Match finished} control{Map control} threshold{Required control} other{Match finished}}'**
  String outcomePresentationText(String key);

  /// No description provided for @resourceInventoryText.
  ///
  /// In en, this message translates to:
  /// **'{key, select, barter{barter} importDirection{Importing} exportDirection{Exporting} title{Strategic economy} healthy{Strategic supply is stable.} resources{Strategic resources} alerts{Economic alerts} allocations{Production allocations} noAllocations{No strategic resources are allocated.} sources{Sources} noSources{No active strategic resource sources.} agreements{Active agreements} noAgreements{No active resource agreements.} partners{Trade partners} noPartners{No known civilization is available for resource trade.} openTrade{Open trade} goToCity{Go to city} stored{Stored} allocated{Allocated} controlled{Controlled deposits} available{Available} production{Domestic production} imports{Imports} exports{Exports} tankDemand{Tank fuel / turn} fuelCoverage{Fuel coverage} sustained{Stable} fuelShortfall{Shortfall next turn} fuelForecast{The forecast assumes the same number of tanks, oil production and deliveries.} fuelAdvice{If oil runs short after trade, each of your tanks loses 1 movement point for that turn.} fuelRecovery{Secure enough oil through production or imports to restore full movement next turn.} fuelLimited{Each of your tanks has 1 less movement point this turn.} inspectOil{Show deposit} importOil{Negotiate import} net{Net / turn} stockWarningDetail{New production that requires this resource is blocked.} tradeWarningDetail{Review the agreement before the strategic flow changes.} other{Strategic economy}}'**
  String resourceInventoryText(String key);

  /// No description provided for @resourceInventoryAttention.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 issue requires attention.} other{{count} issues require attention.}}'**
  String resourceInventoryAttention(int count);

  /// No description provided for @resourceInventoryFuelGap.
  ///
  /// In en, this message translates to:
  /// **'Tank fuel shortfall next turn · {amount} oil'**
  String resourceInventoryFuelGap(int amount);

  /// No description provided for @resourceInventoryNoFreeStock.
  ///
  /// In en, this message translates to:
  /// **'No free {resourceName}'**
  String resourceInventoryNoFreeStock(String resourceName);

  /// No description provided for @resourceInventoryInsufficientStock.
  ///
  /// In en, this message translates to:
  /// **'Not enough free {resourceName}'**
  String resourceInventoryInsufficientStock(String resourceName);

  /// No description provided for @resourceInventoryTradeExpiring.
  ///
  /// In en, this message translates to:
  /// **'{resourceName} agreement expires in {turns, plural, =1{1 turn} other{{turns} turns}}'**
  String resourceInventoryTradeExpiring(String resourceName, int turns);

  /// No description provided for @resourceInventoryTradeFlow.
  ///
  /// In en, this message translates to:
  /// **'{direction}: {amount} {resourceName}/turn · {price} · {remainingTurns, plural, =1{1 turn left} other{{remainingTurns} turns left}}'**
  String resourceInventoryTradeFlow(
    String direction,
    int amount,
    String resourceName,
    String price,
    int remainingTurns,
  );

  /// No description provided for @resourceInventoryTradeGold.
  ///
  /// In en, this message translates to:
  /// **'{goldPerTurn} gold/turn'**
  String resourceInventoryTradeGold(int goldPerTurn);

  /// No description provided for @productionBuildableNow.
  ///
  /// In en, this message translates to:
  /// **'Buildable now ({count})'**
  String productionBuildableNow(int count);

  /// No description provided for @productionStabilityBuildings.
  ///
  /// In en, this message translates to:
  /// **'Stability buildings'**
  String get productionStabilityBuildings;

  /// No description provided for @productionStabilityEmpty.
  ///
  /// In en, this message translates to:
  /// **'No buildings that improve stability can be started in this city right now.'**
  String get productionStabilityEmpty;

  /// No description provided for @productionShowFullCatalog.
  ///
  /// In en, this message translates to:
  /// **'Show full catalog'**
  String get productionShowFullCatalog;

  /// No description provided for @productionShowAllBuildings.
  ///
  /// In en, this message translates to:
  /// **'Show all buildings'**
  String get productionShowAllBuildings;

  /// No description provided for @productionComparisonTitle.
  ///
  /// In en, this message translates to:
  /// **'Building comparison'**
  String get productionComparisonTitle;

  /// No description provided for @productionComparisonReference.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get productionComparisonReference;

  /// No description provided for @productionComparisonCandidate.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get productionComparisonCandidate;

  /// No description provided for @productionPinBuilding.
  ///
  /// In en, this message translates to:
  /// **'Compare with another building'**
  String get productionPinBuilding;

  /// No description provided for @productionClearComparison.
  ///
  /// In en, this message translates to:
  /// **'End comparison'**
  String get productionClearComparison;

  /// No description provided for @productionProgress.
  ///
  /// In en, this message translates to:
  /// **'{invested} / {cost} production'**
  String productionProgress(int invested, int cost);

  /// No description provided for @productionRate.
  ///
  /// In en, this message translates to:
  /// **'{amount} production / turn'**
  String productionRate(int amount);

  /// No description provided for @cityProductionChangeTitle.
  ///
  /// In en, this message translates to:
  /// **'Change production?'**
  String get cityProductionChangeTitle;

  /// No description provided for @cityProductionChangeWarning.
  ///
  /// In en, this message translates to:
  /// **'The current production target will be replaced. All progress will carry over to the new target.'**
  String get cityProductionChangeWarning;

  /// No description provided for @cityProductionChangeRelease.
  ///
  /// In en, this message translates to:
  /// **'Releases: {resources}'**
  String cityProductionChangeRelease(String resources);

  /// No description provided for @cityProductionChangeAllocate.
  ///
  /// In en, this message translates to:
  /// **'Allocates: {resources}'**
  String cityProductionChangeAllocate(String resources);

  /// No description provided for @cityProductionChangeFreeAfter.
  ///
  /// In en, this message translates to:
  /// **'Free after change: {resources}'**
  String cityProductionChangeFreeAfter(String resources);

  /// No description provided for @cityProductionChangeAction.
  ///
  /// In en, this message translates to:
  /// **'Change production'**
  String get cityProductionChangeAction;

  /// No description provided for @productionRushPrice.
  ///
  /// In en, this message translates to:
  /// **'Rush +{production} production · {gold} gold'**
  String productionRushPrice(int production, int gold);

  /// No description provided for @productionTreasury.
  ///
  /// In en, this message translates to:
  /// **'Available gold: {gold}'**
  String productionTreasury(int gold);

  /// No description provided for @productionTurns.
  ///
  /// In en, this message translates to:
  /// **'{turns, plural, =1{About 1 turn} other{About {turns} turns}}'**
  String productionTurns(int turns);

  /// No description provided for @productionGoldOutput.
  ///
  /// In en, this message translates to:
  /// **'{amount} gold / turn'**
  String productionGoldOutput(int amount);

  /// No description provided for @productionScienceOutput.
  ///
  /// In en, this message translates to:
  /// **'{amount} science / turn'**
  String productionScienceOutput(int amount);

  /// Authored production description from the reference content catalog.
  ///
  /// In en, this message translates to:
  /// **'{key, select, academy{Strengthens science cities and prepares the path to higher education.} airfield{A military airfield for aviation, reconnaissance, and modern force projection.} apothecary{Early city health that helps maintain steady growth.} aqueduct{Delivers water, supporting growth and further city expansion.} archive{The first knowledge building, organizing records and supporting research.} armory{A better recruitment and equipment center for troops.} artisansGuild{A production stage before the factory, based on crafts and workshops.} assemblyPlant{An endgame industrial building for mass production.} bank{Centralizes finance and significantly increases city income.} barracks{Provides military infrastructure and additional defense.} borderFort{Strengthens defense and visibility on empire borders.} broadcastTower{Strengthens empire influence, visibility, and communication.} buildersGuild{Gathers construction specialists, accelerating production and territorial growth.} citadel{Late strategic defense for cities on important borders.} conscriptionOffice{Mobilizes the army and speeds preparation of new troops.} court{Develops law, city policies, and civilian control.} courthouse{Stabilizes large or captured cities through legal administration.} dryDock{A late naval port for larger warships.} factory{A later-game industrial building that grants a large production bonus.} forge{Concentrates metalworking and greatly increases production.} governorsOffice{Strengthens city specialization and territorial management.} granary{An early food building that stabilizes city growth.} harborCustoms{A port office strengthening trade and coastal control.} hospital{Late population infrastructure for long-term development.} housing{Expands living space and lets the city control more tiles.} laboratory{Support for late technology projects and modern science.} lighthouse{Strengthens the coastal economy through navigation and trade.} mapRoom{Supports exploration, visibility, and expedition planning.} marketplace{Develops urban trade and greatly increases gold income.} masterWorkshop{A specialized workshop for production-focused cities.} merchantHall{Organizes local trade and increases city income.} ministries{A limited empire building that strengthens administration and gold.} monument{A symbol of city prestige, providing gold and defense.} museum{A prestigious empire building that strengthens city influence.} navalAcademy{A naval military academy for specialized ports.} observatory{Links geography with science and supports advanced research.} parliament{A limited civic building for a mature state.} planningOffice{Develops the city through planning, production, and territorial control.} port{Opens the city to sea trade and coastal food.} powerPlant{Late energy infrastructure for strong industrial production.} publicBaths{Improve stability and growth in larger cities.} railDepot{A rail depot improving logistics and mobility between cities.} reactor{A powerful endgame building requiring uranium and strong infrastructure.} refinery{Processes oil for modern armies and late projects.} shipyard{Develops fleets and production in port cities.} siegeWorkshop{Produces and maintains the support base for siege engines.} stable{Supports breeding and logistics, adding food and production.} steelworks{Heavy industry based on iron or coal.} stonemason{Strengthens the city construction and defensive base.} storehouse{Improves harvest storage and increases stored food.} surveyorsOffice{Eases border planning and increases city control range.} townHall{The city administration center, strengthening economy and territorial control.} trainingGrounds{Develops military training and improves city defense.} university{A later science building for large, developed cities.} walls{Early city defense against the first attacks.} warCollege{A military academy that strengthens army and general coordination.} waterMill{Uses controlled river tiles to increase city food.} workshop{A basic craft center that raises city production.} worldFairGrounds{A peaceful prestige project for a rich, developed city.} other{}}'**
  String productionBuildingDescription(String key);

  /// Authored production description from the reference content catalog.
  ///
  /// In en, this message translates to:
  /// **'{key, select, archer{A ranged unit that attacks from farther away but defends poorly in melee.} catapult{A siege engine with longer range, effective against fortifications.} cavalry{A mobile strike unit that quickly responds to weak points on the front.} commander{A general commands an army, leads reconnaissance, and can act faster than regular troops.} fieldCannon{Modern field artillery for ranged bombardment.} heavyInfantry{Durable frontline infantry with high defense and solid attack.} merchant{Travels automatically between your cities along a trade route and can enter occupied friendly city centers.} reconPlane{A reconnaissance aircraft with long vision range and very high mobility.} rifleman{A modern line infantry unit, steady in attack and defense.} scout{A fast reconnaissance unit for exploring the map and detecting threats.} scoutShip{A light ship for coastal reconnaissance and protecting early sea routes.} settler{Founds new cities and expands the empire, but needs protection on the road.} spearman{Early defensive infantry, good for covering cities and stopping charges.} tank{A heavy armored unit with high strength and high mobility.} warrior{A basic combat unit for city defense and melee fighting.} warship{A strong combat ship for sea control and ranged bombardment.} worker{Improves tiles around cities, increasing food, production, and gold.} other{}}'**
  String productionUnitDescription(String key);

  /// Authored production description from the reference content catalog.
  ///
  /// In en, this message translates to:
  /// **'{key, select, centralBank{A financial institution that boosts empire gold and grants an immediate treasury reserve.} grandCathedral{A civic and spiritual landmark that adds stability when supported by marble.} grandExposition{A late cultural showcase that turns global attention into gold and stability.} greatLibrary{A world center of written knowledge. Adds science across the empire and completes the current research when finished.} greatWall{A defensive megaproject that strengthens every city\'s ability to withstand attacks.} hangingGardens{A legendary garden complex that turns a river city into a food engine for the whole empire.} imperialUniversity{A prestigious campus that lifts science in every city.} motherFactory{A heavy industrial complex that boosts empire production and surges the host city forward when finished.} nationalObservatory{A mountain-facing observatory that advances late scientific output across the empire.} petra{A stone-carved trade wonder that makes a desert host city productive and wealthy.} svalbardSeedVault{A polar preservation site that improves food security and empire stability.} other{}}'**
  String productionWonderDescription(String key);

  /// No description provided for @cityProductionSortLabel.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get cityProductionSortLabel;

  /// No description provided for @cityBuildingSortRecommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get cityBuildingSortRecommended;

  /// No description provided for @cityBuildingSortFastestImpact.
  ///
  /// In en, this message translates to:
  /// **'Fastest impact'**
  String get cityBuildingSortFastestImpact;

  /// No description provided for @cityBuildingSortBestReturn.
  ///
  /// In en, this message translates to:
  /// **'Best return'**
  String get cityBuildingSortBestReturn;

  /// No description provided for @cityBuildingSortGrowth.
  ///
  /// In en, this message translates to:
  /// **'Growth'**
  String get cityBuildingSortGrowth;

  /// No description provided for @cityBuildingSortIndustry.
  ///
  /// In en, this message translates to:
  /// **'Industry'**
  String get cityBuildingSortIndustry;

  /// No description provided for @cityBuildingSortScience.
  ///
  /// In en, this message translates to:
  /// **'Science'**
  String get cityBuildingSortScience;

  /// No description provided for @cityBuildingSortDefenseMilitary.
  ///
  /// In en, this message translates to:
  /// **'Defense / military'**
  String get cityBuildingSortDefenseMilitary;

  /// No description provided for @cityBuildingSortEconomy.
  ///
  /// In en, this message translates to:
  /// **'Economy'**
  String get cityBuildingSortEconomy;

  /// No description provided for @technologyDetailsStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get technologyDetailsStatus;

  /// No description provided for @technologyDetailsCost.
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get technologyDetailsCost;

  /// No description provided for @technologyDetailsProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get technologyDetailsProgress;

  /// No description provided for @technologyDetailsPrerequisites.
  ///
  /// In en, this message translates to:
  /// **'Requirements'**
  String get technologyDetailsPrerequisites;

  /// No description provided for @technologyDetailsEffects.
  ///
  /// In en, this message translates to:
  /// **'Effects'**
  String get technologyDetailsEffects;

  /// No description provided for @technologyDetailsNoEffects.
  ///
  /// In en, this message translates to:
  /// **'No passive effects'**
  String get technologyDetailsNoEffects;

  /// No description provided for @commonListOr.
  ///
  /// In en, this message translates to:
  /// **'{first} or {last}'**
  String commonListOr(String first, String last);

  /// No description provided for @buildingDetailsNoRequirements.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get buildingDetailsNoRequirements;

  /// No description provided for @buildingDetailsYieldImpact.
  ///
  /// In en, this message translates to:
  /// **'City impact'**
  String get buildingDetailsYieldImpact;

  /// No description provided for @buildingDetailsRequirementTechnology.
  ///
  /// In en, this message translates to:
  /// **'Technology: {technology}'**
  String buildingDetailsRequirementTechnology(String technology);

  /// No description provided for @buildingDetailsRequirementCoastalAccess.
  ///
  /// In en, this message translates to:
  /// **'Coastal access'**
  String get buildingDetailsRequirementCoastalAccess;

  /// No description provided for @buildingDetailsRequirementResources.
  ///
  /// In en, this message translates to:
  /// **'Resource: {resources}'**
  String buildingDetailsRequirementResources(String resources);

  /// No description provided for @buildingDetailsFlatYieldEffect.
  ///
  /// In en, this message translates to:
  /// **'{yield} to city yield'**
  String buildingDetailsFlatYieldEffect(String yield);

  /// No description provided for @buildingDetailsRiverHexYieldEffectWithMax.
  ///
  /// In en, this message translates to:
  /// **'{yield} per controlled river tile (max {maxApplications})'**
  String buildingDetailsRiverHexYieldEffectWithMax(
    String yield,
    int maxApplications,
  );

  /// No description provided for @buildingDetailsMaxControlledHexesEffect.
  ///
  /// In en, this message translates to:
  /// **'+{amount} city controlled tile limit'**
  String buildingDetailsMaxControlledHexesEffect(int amount);

  /// No description provided for @buildingDetailsFoodDepositMultiplierEffect.
  ///
  /// In en, this message translates to:
  /// **'+{percent}% food stored after turn'**
  String buildingDetailsFoodDepositMultiplierEffect(String percent);

  /// No description provided for @buildingDetailsYieldFood.
  ///
  /// In en, this message translates to:
  /// **'{value} food'**
  String buildingDetailsYieldFood(String value);

  /// No description provided for @buildingDetailsYieldProduction.
  ///
  /// In en, this message translates to:
  /// **'{value} production'**
  String buildingDetailsYieldProduction(String value);

  /// No description provided for @buildingDetailsYieldGold.
  ///
  /// In en, this message translates to:
  /// **'{value} gold'**
  String buildingDetailsYieldGold(String value);

  /// No description provided for @buildingDetailsYieldDefense.
  ///
  /// In en, this message translates to:
  /// **'{value} defense'**
  String buildingDetailsYieldDefense(String value);

  /// No description provided for @buildingDetailsYieldScience.
  ///
  /// In en, this message translates to:
  /// **'{value} science'**
  String buildingDetailsYieldScience(String value);

  /// No description provided for @buildingDetailsNoYieldChange.
  ///
  /// In en, this message translates to:
  /// **'No resource change'**
  String get buildingDetailsNoYieldChange;

  /// No description provided for @wonderDetailsStandingEffects.
  ///
  /// In en, this message translates to:
  /// **'Standing effects'**
  String get wonderDetailsStandingEffects;

  /// No description provided for @wonderDetailsCompletionEffects.
  ///
  /// In en, this message translates to:
  /// **'Completion effects'**
  String get wonderDetailsCompletionEffects;

  /// No description provided for @wonderDetailsNoStandingEffects.
  ///
  /// In en, this message translates to:
  /// **'No standing effects'**
  String get wonderDetailsNoStandingEffects;

  /// No description provided for @wonderDetailsNoCompletionEffects.
  ///
  /// In en, this message translates to:
  /// **'No completion effects'**
  String get wonderDetailsNoCompletionEffects;

  /// No description provided for @wonderDetailsRequirementAdjacentRiver.
  ///
  /// In en, this message translates to:
  /// **'Adjacent river'**
  String get wonderDetailsRequirementAdjacentRiver;

  /// No description provided for @wonderDetailsRequirementAdjacentMountain.
  ///
  /// In en, this message translates to:
  /// **'Adjacent mountain'**
  String get wonderDetailsRequirementAdjacentMountain;

  /// No description provided for @wonderDetailsRequirementTerrain.
  ///
  /// In en, this message translates to:
  /// **'Terrain: {terrain}'**
  String wonderDetailsRequirementTerrain(String terrain);

  /// No description provided for @wonderDetailsEmpireFlatYieldEffect.
  ///
  /// In en, this message translates to:
  /// **'{yield} in every city'**
  String wonderDetailsEmpireFlatYieldEffect(String yield);

  /// No description provided for @wonderDetailsHostCityFlatYieldEffect.
  ///
  /// In en, this message translates to:
  /// **'{yield} in the host city'**
  String wonderDetailsHostCityFlatYieldEffect(String yield);

  /// No description provided for @wonderDetailsEmpireScienceEffect.
  ///
  /// In en, this message translates to:
  /// **'{amount} science in every city'**
  String wonderDetailsEmpireScienceEffect(String amount);

  /// No description provided for @wonderDetailsEmpireGoldMultiplierEffect.
  ///
  /// In en, this message translates to:
  /// **'{percent} empire gold'**
  String wonderDetailsEmpireGoldMultiplierEffect(String percent);

  /// No description provided for @wonderDetailsEmpireProductionMultiplierEffect.
  ///
  /// In en, this message translates to:
  /// **'{percent} empire production'**
  String wonderDetailsEmpireProductionMultiplierEffect(String percent);

  /// No description provided for @wonderDetailsStabilityEffect.
  ///
  /// In en, this message translates to:
  /// **'{amount} stability'**
  String wonderDetailsStabilityEffect(String amount);

  /// No description provided for @wonderDetailsGrantFreeTechnology.
  ///
  /// In en, this message translates to:
  /// **'Completes the active research'**
  String get wonderDetailsGrantFreeTechnology;

  /// No description provided for @wonderDetailsProductionBurst.
  ///
  /// In en, this message translates to:
  /// **'+{amount} production overflow in the host city'**
  String wonderDetailsProductionBurst(int amount);

  /// No description provided for @wonderDetailsGrantGold.
  ///
  /// In en, this message translates to:
  /// **'+{amount} gold'**
  String wonderDetailsGrantGold(int amount);

  /// No description provided for @unitSelectionMovementSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Move {movement}'**
  String unitSelectionMovementSubtitle(String movement);

  /// Compact status for the current unit order on the map.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, skipped{Turn skipped} other{Order active}}'**
  String unitOrderStatus(String kind);

  /// Command explanation for a unit on the map.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, fortify{Hold position until cancelled.} cancelFirst{Cancel the current order first.} noTarget{No targets in range.} waiting{Waiting for the current action to finish.} other{Order unavailable.}}'**
  String unitOrderHint(String kind);

  /// Short captions for map selection commands. The tooltip provides details and availability.
  ///
  /// In en, this message translates to:
  /// **'{action, select, production{Production} economy{Economy} buildings{Buildings} artifacts{Artifacts} objectives{Goals} tiles{Work tiles} expand{Expand} improve{Improve} road{Road} assign{Assign} automate{Auto work} explore{Explore} trade{Trade} travel{Travel} stop{Stop} excavate{Dig} store{Store} units{Units} undoSkip{Undo skip} other{{action}}}'**
  String selectionAction(String action);

  /// No description provided for @moreUnitActions.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get moreUnitActions;

  /// No description provided for @unitSelectionMovementHpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Move {movement} • HP {hp}/{maxHp}'**
  String unitSelectionMovementHpSubtitle(String movement, int hp, int maxHp);

  /// No description provided for @unitRecoveryStatus.
  ///
  /// In en, this message translates to:
  /// **'Healing · +{amount} HP/turn'**
  String unitRecoveryStatus(int amount);

  /// No description provided for @unitRecoveryHint.
  ///
  /// In en, this message translates to:
  /// **'Hold position and recover {amount} HP per turn until fully healed.'**
  String unitRecoveryHint(int amount);

  /// No description provided for @endTurnSupplyRisk.
  ///
  /// In en, this message translates to:
  /// **'Wounded units out of supply'**
  String get endTurnSupplyRisk;

  /// No description provided for @endTurnSupplyHelp.
  ///
  /// In en, this message translates to:
  /// **'These units heal more slowly while fortified. Select a unit to check its route back to supply.'**
  String get endTurnSupplyHelp;

  /// No description provided for @endTurnCombinedRisk.
  ///
  /// In en, this message translates to:
  /// **'Before ending the turn'**
  String get endTurnCombinedRisk;

  /// No description provided for @supplyRecoveryTitle.
  ///
  /// In en, this message translates to:
  /// **'Resupply'**
  String get supplyRecoveryTitle;

  /// No description provided for @supplyRecoveryPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview route to supply'**
  String get supplyRecoveryPreview;

  /// No description provided for @supplyRecoveryStats.
  ///
  /// In en, this message translates to:
  /// **'Turns · {turns}   Movement · {cost}'**
  String supplyRecoveryStats(int turns, String cost);

  /// No description provided for @supplyRecoveryHealing.
  ///
  /// In en, this message translates to:
  /// **'Fortified healing · +{here} → +{there} HP/turn'**
  String supplyRecoveryHealing(int here, int there);

  /// No description provided for @supplyRecoveryNone.
  ///
  /// In en, this message translates to:
  /// **'No safe route through visible tiles.'**
  String get supplyRecoveryNone;

  /// No description provided for @supplyRecoveryBlocked.
  ///
  /// In en, this message translates to:
  /// **'Movement is unavailable or the unit already has orders.'**
  String get supplyRecoveryBlocked;

  /// No description provided for @supplyRecoveryChanged.
  ///
  /// In en, this message translates to:
  /// **'The route has changed. Select the unit again.'**
  String get supplyRecoveryChanged;

  /// No description provided for @supplyRecoveryHint.
  ///
  /// In en, this message translates to:
  /// **'Before each turn’s move, the unit checks the route and stops if it is unsafe or the destination loses supply.'**
  String get supplyRecoveryHint;

  /// No description provided for @supplyReturnStopped.
  ///
  /// In en, this message translates to:
  /// **'Return to supply halted'**
  String get supplyReturnStopped;

  /// No description provided for @supplyReturnStoppedHelp.
  ///
  /// In en, this message translates to:
  /// **'Select a unit to preview another route. The unit waits for your order.'**
  String get supplyReturnStoppedHelp;

  /// No description provided for @supplyReturnReason.
  ///
  /// In en, this message translates to:
  /// **'{reason, select, lostSight{Part of the route went out of sight.} occupied{A tile on the route was occupied.} blockade{A blockade cut off the route.} threatenedRoad{Enemy forces threatened a supply road.} enemyRange{Part of the route came within enemy attack range.} supplyLost{The destination lost its supply.} routeUnavailable{The unit could no longer follow the route.} other{The unit could no longer follow the route.}}'**
  String supplyReturnReason(String reason);

  /// No description provided for @supplyReturnFind.
  ///
  /// In en, this message translates to:
  /// **'Find another route to supply'**
  String get supplyReturnFind;

  /// No description provided for @supplyReturnGuard.
  ///
  /// In en, this message translates to:
  /// **'Return monitored each turn'**
  String get supplyReturnGuard;

  /// No description provided for @unitSupplyLost.
  ///
  /// In en, this message translates to:
  /// **'Supply lost · {count}'**
  String unitSupplyLost(int count);

  /// No description provided for @unitSupplyRestored.
  ///
  /// In en, this message translates to:
  /// **'Supply restored · {count}'**
  String unitSupplyRestored(int count);

  /// No description provided for @workerBypassPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan bypass'**
  String get workerBypassPlan;

  /// No description provided for @workerRoadRoutes.
  ///
  /// In en, this message translates to:
  /// **'Plan route'**
  String get workerRoadRoutes;

  /// No description provided for @workerBypassTarget.
  ///
  /// In en, this message translates to:
  /// **'Bypass ({col}, {row}) · {city}'**
  String workerBypassTarget(String city, int col, int row);

  /// No description provided for @workerBypassRestored.
  ///
  /// In en, this message translates to:
  /// **'Units resupplied · {count}'**
  String workerBypassRestored(int count);

  /// No description provided for @workerBypassChange.
  ///
  /// In en, this message translates to:
  /// **'Change bypass'**
  String get workerBypassChange;

  /// No description provided for @workerBypassReplace.
  ///
  /// In en, this message translates to:
  /// **'Confirm new route'**
  String get workerBypassReplace;

  /// No description provided for @workerBypassCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current route'**
  String get workerBypassCurrent;

  /// No description provided for @workerBypassAlternative.
  ///
  /// In en, this message translates to:
  /// **'Alternative route'**
  String get workerBypassAlternative;

  /// No description provided for @turnBypassTitle.
  ///
  /// In en, this message translates to:
  /// **'Bypass construction'**
  String get turnBypassTitle;

  /// No description provided for @turnBypassHelp.
  ///
  /// In en, this message translates to:
  /// **'Select a worker to inspect the road. Closing this window keeps all current orders.'**
  String get turnBypassHelp;

  /// No description provided for @turnBypassStop.
  ///
  /// In en, this message translates to:
  /// **'Stop construction'**
  String get turnBypassStop;

  /// No description provided for @turnBypassStopConfirm.
  ///
  /// In en, this message translates to:
  /// **'Stop building this bypass? Completed segments will remain. Progress on the unfinished segment will be lost.'**
  String get turnBypassStopConfirm;

  /// No description provided for @turnBypassKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep building'**
  String get turnBypassKeep;

  /// No description provided for @turnBypassPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview alternative'**
  String get turnBypassPreview;

  /// No description provided for @workerBypassStopReason.
  ///
  /// In en, this message translates to:
  /// **'{reason, select, lostSight{Part of the route went out of sight.} occupied{A tile on the route was occupied.} blockade{A blockade cut the road.} enemyRange{The route came within enemy attack range.} anchorLost{The supplying city was lost.} routeUnavailable{The worker could no longer follow the route.} displaced{The worker was forced off the construction site.} other{The worker could no longer follow the route.}}'**
  String workerBypassStopReason(String reason);

  /// No description provided for @workerBypassStoppedAt.
  ///
  /// In en, this message translates to:
  /// **'Bypass stopped · target ({col}, {row})'**
  String workerBypassStoppedAt(int col, int row);

  /// No description provided for @turnBypassResume.
  ///
  /// In en, this message translates to:
  /// **'Preview route to original target'**
  String get turnBypassResume;

  /// No description provided for @turnBypassUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No safe bypass is available from here.'**
  String get turnBypassUnavailable;

  /// No description provided for @turnBypassNoMoves.
  ///
  /// In en, this message translates to:
  /// **'The worker needs movement to start a new route.'**
  String get turnBypassNoMoves;

  /// No description provided for @workerBypassReason.
  ///
  /// In en, this message translates to:
  /// **'{reason, select, onTrack{Construction is on track.} unsafe{The remaining route may be unsafe.} unneeded{The bypass no longer improves the supply network.} betterRoute{A better bypass is available.} interrupted{Construction stopped before the bypass was complete.} other{The route could not be checked. Select the worker to try again.}}'**
  String workerBypassReason(String reason);

  /// No description provided for @workerBypassActive.
  ///
  /// In en, this message translates to:
  /// **'Bypass construction'**
  String get workerBypassActive;

  /// No description provided for @workerBypassConfirm.
  ///
  /// In en, this message translates to:
  /// **'Build bypass'**
  String get workerBypassConfirm;

  /// No description provided for @workerBypassSafety.
  ///
  /// In en, this message translates to:
  /// **'The forecast assumes units and blockades stay in place. The worker stops if the route becomes unsafe. Supply is shown before the map limit.'**
  String get workerBypassSafety;

  /// No description provided for @supplyBypassFind.
  ///
  /// In en, this message translates to:
  /// **'Find a bypass'**
  String get supplyBypassFind;

  /// No description provided for @supplyBypassMore.
  ///
  /// In en, this message translates to:
  /// **'Check more workers'**
  String get supplyBypassMore;

  /// No description provided for @supplyBypassWorkers.
  ///
  /// In en, this message translates to:
  /// **'Choose a worker to preview the route'**
  String get supplyBypassWorkers;

  /// No description provided for @supplyBypassUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No safe bypass found. Scout around the blockade and position a worker near a connected road.'**
  String get supplyBypassUnavailable;

  /// No description provided for @supplyBypassChanged.
  ///
  /// In en, this message translates to:
  /// **'Could not verify the bypass. Check the network and try again.'**
  String get supplyBypassChanged;

  /// No description provided for @supplyBypassNoWorkers.
  ///
  /// In en, this message translates to:
  /// **'No free worker with movement left this turn.'**
  String get supplyBypassNoWorkers;

  /// No description provided for @supplyDisruptions.
  ///
  /// In en, this message translates to:
  /// **'Supply disruptions'**
  String get supplyDisruptions;

  /// No description provided for @supplyPathBlockades.
  ///
  /// In en, this message translates to:
  /// **'Blockades on this route'**
  String get supplyPathBlockades;

  /// No description provided for @supplyDispatch.
  ///
  /// In en, this message translates to:
  /// **'Dispatch road'**
  String get supplyDispatch;

  /// No description provided for @supplyOtherBlockades.
  ///
  /// In en, this message translates to:
  /// **'Other blockades'**
  String get supplyOtherBlockades;

  /// No description provided for @supplyCutUnits.
  ///
  /// In en, this message translates to:
  /// **'Cut-off units'**
  String get supplyCutUnits;

  /// No description provided for @supplyDisconnectedRoads.
  ///
  /// In en, this message translates to:
  /// **'Disconnected roads'**
  String get supplyDisconnectedRoads;

  /// No description provided for @supplyThreatenedRoads.
  ///
  /// In en, this message translates to:
  /// **'Threatened roads'**
  String get supplyThreatenedRoads;

  /// No description provided for @supplyClearHint.
  ///
  /// In en, this message translates to:
  /// **'Clear the marked blockades to reopen this route, or move the unit back into supply.'**
  String get supplyClearHint;

  /// No description provided for @supplyThreatHint.
  ///
  /// In en, this message translates to:
  /// **'These roads still deliver supplies. Guard them against nearby enemies.'**
  String get supplyThreatHint;

  /// No description provided for @supplyDetourHint.
  ///
  /// In en, this message translates to:
  /// **'Clear the blockade to reopen the road. A bypass can restore deliveries to cut-off units.'**
  String get supplyDetourHint;

  /// No description provided for @supplyMapTitle.
  ///
  /// In en, this message translates to:
  /// **'Supply'**
  String get supplyMapTitle;

  /// No description provided for @supplyMapShow.
  ///
  /// In en, this message translates to:
  /// **'Show supply on map'**
  String get supplyMapShow;

  /// No description provided for @supplyMapHide.
  ///
  /// In en, this message translates to:
  /// **'Hide supply on map'**
  String get supplyMapHide;

  /// No description provided for @supplyMapKey.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, city{City} road{Road} blockade{Blockade} threat{Threat} other{Destination}}'**
  String supplyMapKey(String kind);

  /// No description provided for @supplyMapDestination.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, city{City supply} road{Road supply} none{Out of supply} lost{Supply lost} restored{Supply restored} other{Supply unknown}}'**
  String supplyMapDestination(String kind);

  /// No description provided for @unitSupplyStatus.
  ///
  /// In en, this message translates to:
  /// **'{status, select, city{City supply} road{Road supply} cut{Supply cut off by an enemy blockade} noRoad{Supply needs one of your open roads next to the city center} outOfRange{Out of supply range} other{Out of supply range}}'**
  String unitSupplyStatus(String status);

  /// No description provided for @unitSupplyRange.
  ///
  /// In en, this message translates to:
  /// **'Hex ({col}, {row}) · Distance {distance} · Range {range}'**
  String unitSupplyRange(int col, int row, int distance, int range);

  /// No description provided for @unitFortifiedRecovery.
  ///
  /// In en, this message translates to:
  /// **'While fortified · +{amount} HP/turn'**
  String unitFortifiedRecovery(int amount);

  /// No description provided for @unitDetailsMovement.
  ///
  /// In en, this message translates to:
  /// **'Movement'**
  String get unitDetailsMovement;

  /// No description provided for @unitDetailsCombat.
  ///
  /// In en, this message translates to:
  /// **'Combat'**
  String get unitDetailsCombat;

  /// No description provided for @unitDetailsPace.
  ///
  /// In en, this message translates to:
  /// **'Pace'**
  String get unitDetailsPace;

  /// No description provided for @visualCurrentLabel.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get visualCurrentLabel;

  /// No description provided for @visualAfterLabel.
  ///
  /// In en, this message translates to:
  /// **'After change'**
  String get visualAfterLabel;

  /// No description provided for @eventCombatStatAttack.
  ///
  /// In en, this message translates to:
  /// **'attack'**
  String get eventCombatStatAttack;

  /// No description provided for @eventCombatStatDefense.
  ///
  /// In en, this message translates to:
  /// **'defense'**
  String get eventCombatStatDefense;

  /// No description provided for @eventCombatStatHp.
  ///
  /// In en, this message translates to:
  /// **'HP'**
  String get eventCombatStatHp;

  /// No description provided for @eventCombatStatRange.
  ///
  /// In en, this message translates to:
  /// **'range'**
  String get eventCombatStatRange;

  /// No description provided for @productionDetailText.
  ///
  /// In en, this message translates to:
  /// **'{key, select, storedFood{Food deposited per turn} tileLimit{Controlled tile limit} base{Base} effective{With technology} upkeep{Base upkeep / turn} supplyUsed{Supply in use (excluding this queue)} supplyCost{Supply cost} resourceOptions{Strategic resource alternatives} riverApplications{Applied river tiles} movement{Movement points / turn} other{Base}}'**
  String productionDetailText(String key);

  /// No description provided for @objectiveStatus.
  ///
  /// In en, this message translates to:
  /// **'{status, select, neutral {No controller} contested {Contested} holding {Holding} completed {Completed} other {—}}'**
  String objectiveStatus(String status);

  /// No description provided for @undisclosedParticipant.
  ///
  /// In en, this message translates to:
  /// **'Undisclosed participant'**
  String get undisclosedParticipant;

  /// No description provided for @diplomacyRelationScore.
  ///
  /// In en, this message translates to:
  /// **'Relations: {score}'**
  String diplomacyRelationScore(int score);

  /// No description provided for @diplomacyScoreChange.
  ///
  /// In en, this message translates to:
  /// **'Relation change: {score}'**
  String diplomacyScoreChange(int score);

  /// No description provided for @diplomacyExpires.
  ///
  /// In en, this message translates to:
  /// **'Expires on turn {turn}'**
  String diplomacyExpires(int turn);

  /// No description provided for @diplomacyPeriod.
  ///
  /// In en, this message translates to:
  /// **'Created: turn {created} · Expires: turn {expires}'**
  String diplomacyPeriod(int created, int expires);

  /// No description provided for @diplomacyDirectory.
  ///
  /// In en, this message translates to:
  /// **'{key, select, contacts{Contacts} replies{Needs reply} wars{At war} treaties{Treaties} trade{Trade deals} search{Find a contact} clear{Clear search} empty{No matching contacts} back{Back to negotiations} due{Replies due} next{First expiry} free{No gold payment} other{}}'**
  String diplomacyDirectory(String key);

  /// No description provided for @diplomacyReview.
  ///
  /// In en, this message translates to:
  /// **'{key, select, war{War ends trade and clears proposals and messages between you. Mutual contacts may turn against you.} gift{The gold transfers immediately.} friendship{If accepted, relations become friendly.} truce{If accepted, a temporary truce begins and you pay the offered gold.} message{The other player can reply. Their response may change relations.} needConflict{A truce requires hostility or war.} needPeace{Friendship requires neutral or hostile relations or a truce.} other{}}'**
  String diplomacyReview(String key);

  /// No description provided for @diplomacyConfirmWar.
  ///
  /// In en, this message translates to:
  /// **'Declare war on {name}?'**
  String diplomacyConfirmWar(String name);

  /// No description provided for @diplomacyReceiveGold.
  ///
  /// In en, this message translates to:
  /// **'You receive {gold} gold if you accept.'**
  String diplomacyReceiveGold(int gold);

  /// No description provided for @diplomacyPayGold.
  ///
  /// In en, this message translates to:
  /// **'You pay {gold} gold if they accept.'**
  String diplomacyPayGold(int gold);

  /// No description provided for @diplomacyNeutralReply.
  ///
  /// In en, this message translates to:
  /// **'Neutral'**
  String get diplomacyNeutralReply;

  /// No description provided for @diplomacyReplyEffect.
  ///
  /// In en, this message translates to:
  /// **'{key, select, truce{A temporary truce begins. Both sides cancel planned attacks against each other.} friendship{Relations become friendly. Both sides cancel planned attacks against each other.} decline{Relations worsen. No gold changes hands.} conciliatory{Relations improve markedly.} neutral{Relations improve slightly.} evasive{Relations worsen.} aggressive{Relations worsen sharply.} withdrawal{A conciliatory reply promises to keep all your units more than 2 tiles from their cities. Breaking the promise harms relations.} later{You can reply in Diplomacy until the deadline.} other{}}'**
  String diplomacyReplyEffect(String key);

  /// No description provided for @diplomacyTradeTerms.
  ///
  /// In en, this message translates to:
  /// **'Units per turn: {amount} · Gold per turn: {gold} · Turns remaining: {turns}'**
  String diplomacyTradeTerms(int amount, int gold, int turns);

  /// No description provided for @diplomacyAwaitingResponse.
  ///
  /// In en, this message translates to:
  /// **'Awaiting response'**
  String get diplomacyAwaitingResponse;

  /// No description provided for @cityStoredArtifacts.
  ///
  /// In en, this message translates to:
  /// **'Stored artifacts'**
  String get cityStoredArtifacts;

  /// No description provided for @cityArtifactContribution.
  ///
  /// In en, this message translates to:
  /// **'Artifact contribution to this city'**
  String get cityArtifactContribution;

  /// No description provided for @commonEmpire.
  ///
  /// In en, this message translates to:
  /// **'Empire'**
  String get commonEmpire;

  /// No description provided for @globalHudCloseEmpire.
  ///
  /// In en, this message translates to:
  /// **'Close empire'**
  String get globalHudCloseEmpire;

  /// No description provided for @unitsSection.
  ///
  /// In en, this message translates to:
  /// **'Units'**
  String get unitsSection;

  /// No description provided for @commonCities.
  ///
  /// In en, this message translates to:
  /// **'Cities'**
  String get commonCities;

  /// No description provided for @empireReturn.
  ///
  /// In en, this message translates to:
  /// **'Return to empire'**
  String get empireReturn;

  /// No description provided for @empirePriorities.
  ///
  /// In en, this message translates to:
  /// **'Priorities'**
  String get empirePriorities;

  /// No description provided for @empireNoPriorities.
  ///
  /// In en, this message translates to:
  /// **'Nothing needs attention in this report.'**
  String get empireNoPriorities;

  /// No description provided for @empireMorePriorities.
  ///
  /// In en, this message translates to:
  /// **'More priorities'**
  String get empireMorePriorities;

  /// No description provided for @empireFewerPriorities.
  ///
  /// In en, this message translates to:
  /// **'Show fewer'**
  String get empireFewerPriorities;

  /// No description provided for @empireCommitments.
  ///
  /// In en, this message translates to:
  /// **'Commitments'**
  String get empireCommitments;

  /// No description provided for @saferRouteFind.
  ///
  /// In en, this message translates to:
  /// **'Find a safer route'**
  String get saferRouteFind;

  /// No description provided for @saferRouteTitle.
  ///
  /// In en, this message translates to:
  /// **'Compare routes'**
  String get saferRouteTitle;

  /// No description provided for @saferRouteCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current order'**
  String get saferRouteCurrent;

  /// No description provided for @saferRouteProposed.
  ///
  /// In en, this message translates to:
  /// **'Proposed route'**
  String get saferRouteProposed;

  /// No description provided for @saferRouteChanged.
  ///
  /// In en, this message translates to:
  /// **'The destination will change. The unit will stop at the new destination.'**
  String get saferRouteChanged;

  /// No description provided for @saferRouteSame.
  ///
  /// In en, this message translates to:
  /// **'The route will change, but the destination stays the same.'**
  String get saferRouteSame;

  /// No description provided for @saferRouteTrade.
  ///
  /// In en, this message translates to:
  /// **'The trade route will serve a different city.'**
  String get saferRouteTrade;

  /// No description provided for @saferRouteLower.
  ///
  /// In en, this message translates to:
  /// **'No known risks at planned stops'**
  String get saferRouteLower;

  /// No description provided for @saferRouteNone.
  ///
  /// In en, this message translates to:
  /// **'No safer route found among nearby visible tiles. Your order is unchanged.'**
  String get saferRouteNone;

  /// No description provided for @saferRouteMerchantNone.
  ///
  /// In en, this message translates to:
  /// **'No safe direct journey to another city is available. The merchant’s order is unchanged.'**
  String get saferRouteMerchantNone;

  /// No description provided for @saferRouteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Change order'**
  String get saferRouteConfirm;

  /// No description provided for @saferRouteBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get saferRouteBack;

  /// No description provided for @saferRouteInfo.
  ///
  /// In en, this message translates to:
  /// **'Compare the remaining travel time and movement cost. The assessment covers visible threats and active promises.'**
  String get saferRouteInfo;

  /// No description provided for @saferRouteChangeTarget.
  ///
  /// In en, this message translates to:
  /// **'Change destination'**
  String get saferRouteChangeTarget;

  /// No description provided for @saferRouteMapKey.
  ///
  /// In en, this message translates to:
  /// **'Current and proposed destinations'**
  String get saferRouteMapKey;

  /// No description provided for @routePrioritySafety.
  ///
  /// In en, this message translates to:
  /// **'Safety'**
  String get routePrioritySafety;

  /// No description provided for @routePrioritySpeed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get routePrioritySpeed;

  /// No description provided for @routePriorityCost.
  ///
  /// In en, this message translates to:
  /// **'Movement cost'**
  String get routePriorityCost;

  /// No description provided for @routePriorityLabel.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get routePriorityLabel;

  /// No description provided for @routePriorityHint.
  ///
  /// In en, this message translates to:
  /// **'Safety favors routes with fewer stops in or next to withdrawal zones or just outside enemy range.'**
  String get routePriorityHint;

  /// No description provided for @routeNearDanger.
  ///
  /// In en, this message translates to:
  /// **'Stops near danger · {count}'**
  String routeNearDanger(int count);

  /// No description provided for @routeTargetDistance.
  ///
  /// In en, this message translates to:
  /// **'Tiles from original destination · {count}'**
  String routeTargetDistance(int count);

  /// No description provided for @routeSameTarget.
  ///
  /// In en, this message translates to:
  /// **'Same destination'**
  String get routeSameTarget;

  /// No description provided for @routeSelected.
  ///
  /// In en, this message translates to:
  /// **'Selected route {number}'**
  String routeSelected(int number);

  /// No description provided for @routeRecommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get routeRecommended;

  /// No description provided for @routeAlternatives.
  ///
  /// In en, this message translates to:
  /// **'Alternatives · {count}'**
  String routeAlternatives(int count);

  /// No description provided for @routeShowMap.
  ///
  /// In en, this message translates to:
  /// **'Preview on map'**
  String get routeShowMap;

  /// No description provided for @routeMapAdd.
  ///
  /// In en, this message translates to:
  /// **'Add route'**
  String get routeMapAdd;

  /// No description provided for @routeMapRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove second route'**
  String get routeMapRemove;

  /// No description provided for @routeMapSwap.
  ///
  /// In en, this message translates to:
  /// **'Select route {number}'**
  String routeMapSwap(int number);

  /// No description provided for @routeMapNumber.
  ///
  /// In en, this message translates to:
  /// **'Route {number}'**
  String routeMapNumber(int number);

  /// No description provided for @routeMapShared.
  ///
  /// In en, this message translates to:
  /// **'Shared segment'**
  String get routeMapShared;

  /// No description provided for @routeMapEqual.
  ///
  /// In en, this message translates to:
  /// **'Same time'**
  String get routeMapEqual;

  /// No description provided for @routeMapClear.
  ///
  /// In en, this message translates to:
  /// **'No known danger'**
  String get routeMapClear;

  /// No description provided for @routeMapNearby.
  ///
  /// In en, this message translates to:
  /// **'Near danger'**
  String get routeMapNearby;

  /// No description provided for @routeMapBoth.
  ///
  /// In en, this message translates to:
  /// **'Both routes'**
  String get routeMapBoth;

  /// No description provided for @routeMapNextComparison.
  ///
  /// In en, this message translates to:
  /// **'Next comparison route'**
  String get routeMapNextComparison;

  /// No description provided for @routeMapPreviousComparison.
  ///
  /// In en, this message translates to:
  /// **'Previous comparison route'**
  String get routeMapPreviousComparison;

  /// No description provided for @routeMapBack.
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get routeMapBack;

  /// No description provided for @routeMapThreat.
  ///
  /// In en, this message translates to:
  /// **'Enemy range'**
  String get routeMapThreat;

  /// No description provided for @routeMapWithdrawal.
  ///
  /// In en, this message translates to:
  /// **'Withdrawal zone'**
  String get routeMapWithdrawal;

  /// No description provided for @routeMapAll.
  ///
  /// In en, this message translates to:
  /// **'Entire route'**
  String get routeMapAll;

  /// No description provided for @routeMapStop.
  ///
  /// In en, this message translates to:
  /// **'Stop {number} of {total}'**
  String routeMapStop(int number, int total);

  /// No description provided for @routeMapNext.
  ///
  /// In en, this message translates to:
  /// **'Next stop'**
  String get routeMapNext;

  /// No description provided for @routeMapPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous stop'**
  String get routeMapPrevious;

  /// No description provided for @routeMapNextRoute.
  ///
  /// In en, this message translates to:
  /// **'Next route'**
  String get routeMapNextRoute;

  /// No description provided for @routeMapPreviousRoute.
  ///
  /// In en, this message translates to:
  /// **'Previous route'**
  String get routeMapPreviousRoute;

  /// No description provided for @routeMapMerchant.
  ///
  /// In en, this message translates to:
  /// **'Only the destination is known.'**
  String get routeMapMerchant;

  /// No description provided for @routeMapTurns.
  ///
  /// In en, this message translates to:
  /// **'Numbers indicate arrival turns.'**
  String get routeMapTurns;

  /// No description provided for @routeMapDestination.
  ///
  /// In en, this message translates to:
  /// **'Destination'**
  String get routeMapDestination;

  /// No description provided for @routeTimeline.
  ///
  /// In en, this message translates to:
  /// **'Timeline'**
  String get routeTimeline;

  /// No description provided for @routeTimelineEvents.
  ///
  /// In en, this message translates to:
  /// **'Key events'**
  String get routeTimelineEvents;

  /// No description provided for @routeTimelineDanger.
  ///
  /// In en, this message translates to:
  /// **'First danger'**
  String get routeTimelineDanger;

  /// No description provided for @routeTimelineClear.
  ///
  /// In en, this message translates to:
  /// **'Clear of danger'**
  String get routeTimelineClear;

  /// No description provided for @routeTimelineDeadline.
  ///
  /// In en, this message translates to:
  /// **'Withdrawal deadline'**
  String get routeTimelineDeadline;

  /// No description provided for @routeTimelineArrival.
  ///
  /// In en, this message translates to:
  /// **'Arrival'**
  String get routeTimelineArrival;

  /// No description provided for @routeTimelineDeparture.
  ///
  /// In en, this message translates to:
  /// **'Leaving the withdrawal zone'**
  String get routeTimelineDeparture;

  /// No description provided for @routeTimelinePast.
  ///
  /// In en, this message translates to:
  /// **'Past turn'**
  String get routeTimelinePast;

  /// No description provided for @routeTimelinePlay.
  ///
  /// In en, this message translates to:
  /// **'Play simulation'**
  String get routeTimelinePlay;

  /// No description provided for @routeTimelinePause.
  ///
  /// In en, this message translates to:
  /// **'Pause simulation'**
  String get routeTimelinePause;

  /// No description provided for @routeTimelineRestart.
  ///
  /// In en, this message translates to:
  /// **'Replay simulation'**
  String get routeTimelineRestart;

  /// No description provided for @routeTimelineNext.
  ///
  /// In en, this message translates to:
  /// **'Next turn'**
  String get routeTimelineNext;

  /// No description provided for @routeTimelinePrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous turn'**
  String get routeTimelinePrevious;

  /// No description provided for @routeTimelineBack.
  ///
  /// In en, this message translates to:
  /// **'Back to routes'**
  String get routeTimelineBack;

  /// No description provided for @routeTimelineTurn.
  ///
  /// In en, this message translates to:
  /// **'End of turn {turn}'**
  String routeTimelineTurn(int turn);

  /// No description provided for @routeTimelineExit.
  ///
  /// In en, this message translates to:
  /// **'Clear of danger on turn {turn}'**
  String routeTimelineExit(int turn);

  /// No description provided for @routeTimelineAvoided.
  ///
  /// In en, this message translates to:
  /// **'Avoids the withdrawal zone'**
  String get routeTimelineAvoided;

  /// No description provided for @routeTimelineOutside.
  ///
  /// In en, this message translates to:
  /// **'Outside known danger'**
  String get routeTimelineOutside;

  /// No description provided for @routeTimelineMargin.
  ///
  /// In en, this message translates to:
  /// **'Buffer · {duration}'**
  String routeTimelineMargin(String duration);

  /// No description provided for @routeTimelineTight.
  ///
  /// In en, this message translates to:
  /// **'No time to spare'**
  String get routeTimelineTight;

  /// No description provided for @routeTimelineLate.
  ///
  /// In en, this message translates to:
  /// **'Late by {duration}'**
  String routeTimelineLate(String duration);

  /// No description provided for @routeTimelineDue.
  ///
  /// In en, this message translates to:
  /// **'{city} · due on turn {turn}'**
  String routeTimelineDue(String city, int turn);

  /// No description provided for @routeTimelinePosition.
  ///
  /// In en, this message translates to:
  /// **'Tile ({col}, {row})'**
  String routeTimelinePosition(int col, int row);

  /// No description provided for @turnRouteRiskTitle.
  ///
  /// In en, this message translates to:
  /// **'Routes at risk'**
  String get turnRouteRiskTitle;

  /// No description provided for @turnRouteRiskHelp.
  ///
  /// In en, this message translates to:
  /// **'A planned stop could put a unit in enemy range or break a withdrawal promise. Select a unit to review its route on the map.'**
  String get turnRouteRiskHelp;

  /// No description provided for @turnRouteRiskStop.
  ///
  /// In en, this message translates to:
  /// **'{city} · planned stop on turn {turn} · withdrawal due on turn {due}'**
  String turnRouteRiskStop(String city, int turn, int due);

  /// No description provided for @turnRouteRiskDestination.
  ///
  /// In en, this message translates to:
  /// **'{city} · destination on turn {turn} · withdrawal due on turn {due}'**
  String turnRouteRiskDestination(String city, int turn, int due);

  /// No description provided for @endTurnWithdrawalHelp.
  ///
  /// In en, this message translates to:
  /// **'Keep units more than 2 tiles from these cities to avoid harming relations. Select a unit to locate it on the map.'**
  String get endTurnWithdrawalHelp;

  /// No description provided for @endTurnAnyway.
  ///
  /// In en, this message translates to:
  /// **'End turn anyway'**
  String get endTurnAnyway;

  /// No description provided for @endTurnPlannedStop.
  ///
  /// In en, this message translates to:
  /// **'Planned stop'**
  String get endTurnPlannedStop;

  /// No description provided for @empireWithdrawalRisk.
  ///
  /// In en, this message translates to:
  /// **'Promise at risk'**
  String get empireWithdrawalRisk;

  /// No description provided for @empireWithdrawalRule.
  ///
  /// In en, this message translates to:
  /// **'From the due turn onward, keep all units more than 2 tiles from the other party’s cities. Warnings cover visible cities only.'**
  String get empireWithdrawalRule;

  /// No description provided for @empireWithdrawalClear.
  ///
  /// In en, this message translates to:
  /// **'No units near visible cities covered by a promise.'**
  String get empireWithdrawalClear;

  /// No description provided for @empirePromiseActive.
  ///
  /// In en, this message translates to:
  /// **'In force'**
  String get empirePromiseActive;

  /// No description provided for @empireByPartner.
  ///
  /// In en, this message translates to:
  /// **'By partner'**
  String get empireByPartner;

  /// No description provided for @empireExposure.
  ///
  /// In en, this message translates to:
  /// **'In enemy range'**
  String get empireExposure;

  /// No description provided for @empireExposureHint.
  ///
  /// In en, this message translates to:
  /// **'Visible hostile units can reach these locations with an attack. Select a city or unit to inspect it on the map.'**
  String get empireExposureHint;

  /// No description provided for @empireTreasuryNegative.
  ///
  /// In en, this message translates to:
  /// **'Treasury in deficit'**
  String get empireTreasuryNegative;

  /// No description provided for @empireTreasuryRisk.
  ///
  /// In en, this message translates to:
  /// **'Deficit projected within 3 turns'**
  String get empireTreasuryRisk;

  /// No description provided for @empireResourceShortage.
  ///
  /// In en, this message translates to:
  /// **'Resource shortages'**
  String get empireResourceShortage;

  /// No description provided for @empireStatsTitle.
  ///
  /// In en, this message translates to:
  /// **'Empire status'**
  String get empireStatsTitle;

  /// No description provided for @empireStatsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A quick read of readiness, composition, and city growth'**
  String get empireStatsSubtitle;

  /// No description provided for @empireStatsReadinessTitle.
  ///
  /// In en, this message translates to:
  /// **'Unit readiness'**
  String get empireStatsReadinessTitle;

  /// No description provided for @empireStatsUnitCompositionTitle.
  ///
  /// In en, this message translates to:
  /// **'Unit composition'**
  String get empireStatsUnitCompositionTitle;

  /// No description provided for @empireStatsCityComparisonTitle.
  ///
  /// In en, this message translates to:
  /// **'City comparison'**
  String get empireStatsCityComparisonTitle;

  /// No description provided for @empireStatsOrders.
  ///
  /// In en, this message translates to:
  /// **'With orders'**
  String get empireStatsOrders;

  /// No description provided for @empireStatsNoMovement.
  ///
  /// In en, this message translates to:
  /// **'No movement'**
  String get empireStatsNoMovement;

  /// No description provided for @empireStatsAveragePopulation.
  ///
  /// In en, this message translates to:
  /// **'Avg. pop.'**
  String get empireStatsAveragePopulation;

  /// No description provided for @empireStatsTotalBuildings.
  ///
  /// In en, this message translates to:
  /// **'Buildings'**
  String get empireStatsTotalBuildings;

  /// No description provided for @empireStatsStoredArtifacts.
  ///
  /// In en, this message translates to:
  /// **'Artifacts'**
  String get empireStatsStoredArtifacts;

  /// No description provided for @empireStatsTerritory.
  ///
  /// In en, this message translates to:
  /// **'Territory'**
  String get empireStatsTerritory;

  /// No description provided for @empireStatsCitiesProducing.
  ///
  /// In en, this message translates to:
  /// **'Production'**
  String get empireStatsCitiesProducing;

  /// No description provided for @empireStatsOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get empireStatsOther;

  /// No description provided for @empireStatsEmptyUnits.
  ///
  /// In en, this message translates to:
  /// **'No units to analyze'**
  String get empireStatsEmptyUnits;

  /// No description provided for @empireStatsEmptyCities.
  ///
  /// In en, this message translates to:
  /// **'No cities to analyze'**
  String get empireStatsEmptyCities;

  /// No description provided for @empireStatsMetricPopulation.
  ///
  /// In en, this message translates to:
  /// **'Pop.'**
  String get empireStatsMetricPopulation;

  /// No description provided for @empireStatsMetricProduction.
  ///
  /// In en, this message translates to:
  /// **'Prod.'**
  String get empireStatsMetricProduction;

  /// No description provided for @empireStatsMetricFood.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get empireStatsMetricFood;

  /// No description provided for @empireStatsMetricGold.
  ///
  /// In en, this message translates to:
  /// **'Gold'**
  String get empireStatsMetricGold;

  /// No description provided for @empireUnitsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No units'**
  String get empireUnitsEmptyTitle;

  /// No description provided for @empireUnitsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'New units will appear here after city production or event recruitment.'**
  String get empireUnitsEmptyBody;

  /// No description provided for @empireCitiesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No cities'**
  String get empireCitiesEmptyTitle;

  /// No description provided for @empireCitiesEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Found your first city with a settler to unlock production, science, and empire borders.'**
  String get empireCitiesEmptyBody;

  /// No description provided for @empireShowUnitTooltip.
  ///
  /// In en, this message translates to:
  /// **'Show unit on the map'**
  String get empireShowUnitTooltip;

  /// No description provided for @empireShowCityTooltip.
  ///
  /// In en, this message translates to:
  /// **'Show city on the map'**
  String get empireShowCityTooltip;

  /// No description provided for @empireNoFoodDeposit.
  ///
  /// In en, this message translates to:
  /// **'No food added to stores'**
  String get empireNoFoodDeposit;

  /// No description provided for @empireChooseProduction.
  ///
  /// In en, this message translates to:
  /// **'Choose production'**
  String get empireChooseProduction;

  /// No description provided for @empireCityGrowth.
  ///
  /// In en, this message translates to:
  /// **'Growth (food/turn)'**
  String get empireCityGrowth;

  /// No description provided for @empireSearchUnits.
  ///
  /// In en, this message translates to:
  /// **'Find by name or unit type'**
  String get empireSearchUnits;

  /// No description provided for @empireNoMatchingUnits.
  ///
  /// In en, this message translates to:
  /// **'No matching units'**
  String get empireNoMatchingUnits;

  /// No description provided for @empireAllUnits.
  ///
  /// In en, this message translates to:
  /// **'All units'**
  String get empireAllUnits;

  /// No description provided for @empireUnitStatus.
  ///
  /// In en, this message translates to:
  /// **'Unit status'**
  String get empireUnitStatus;

  /// No description provided for @empireGoldSources.
  ///
  /// In en, this message translates to:
  /// **'Income and expenses'**
  String get empireGoldSources;

  /// No description provided for @empireRoadNetwork.
  ///
  /// In en, this message translates to:
  /// **'Road network'**
  String get empireRoadNetwork;

  /// No description provided for @empireRoadBenefit.
  ///
  /// In en, this message translates to:
  /// **'+{gold} gold/turn · +{supply} supply'**
  String empireRoadBenefit(int gold, int supply);

  /// No description provided for @empireRoadIsolated.
  ///
  /// In en, this message translates to:
  /// **'No connection'**
  String get empireRoadIsolated;

  /// No description provided for @empireRoadBlockades.
  ///
  /// In en, this message translates to:
  /// **'Blockades · {count}'**
  String empireRoadBlockades(int count);

  /// No description provided for @empireRoadFocus.
  ///
  /// In en, this message translates to:
  /// **'Show blockade at {col}, {row}'**
  String empireRoadFocus(int col, int row);

  /// No description provided for @empireRoadLegend.
  ///
  /// In en, this message translates to:
  /// **'Link your cities with your own roads. Gold lines mark the network. Red bars mark roads blocked by enemy troops. Each city earns one bonus. Supply is shown before the map limit.'**
  String get empireRoadLegend;

  /// No description provided for @empireGoldBalance.
  ///
  /// In en, this message translates to:
  /// **'Gold per turn'**
  String get empireGoldBalance;

  /// No description provided for @empireReviewCities.
  ///
  /// In en, this message translates to:
  /// **'Cities to review'**
  String get empireReviewCities;

  /// No description provided for @empireNoCityIssues.
  ///
  /// In en, this message translates to:
  /// **'No cities need review.'**
  String get empireNoCityIssues;

  /// No description provided for @empireNoProductionOutput.
  ///
  /// In en, this message translates to:
  /// **'No production per turn'**
  String get empireNoProductionOutput;

  /// No description provided for @empireGoldNet.
  ///
  /// In en, this message translates to:
  /// **'Net balance'**
  String get empireGoldNet;

  /// No description provided for @empireStabilityResearch.
  ///
  /// In en, this message translates to:
  /// **'Stability research'**
  String get empireStabilityResearch;

  /// No description provided for @empireStabilityTruce.
  ///
  /// In en, this message translates to:
  /// **'Truce talks'**
  String get empireStabilityTruce;

  /// No description provided for @empireStabilityCityChoice.
  ///
  /// In en, this message translates to:
  /// **'Choose a city to see what you can build.'**
  String get empireStabilityCityChoice;

  /// No description provided for @empireStabilityApplied.
  ///
  /// In en, this message translates to:
  /// **'Stability used for current city yields'**
  String get empireStabilityApplied;

  /// No description provided for @empireStabilityAdvice.
  ///
  /// In en, this message translates to:
  /// **'How to maintain stability'**
  String get empireStabilityAdvice;

  /// No description provided for @empireStabilityForecast.
  ///
  /// In en, this message translates to:
  /// **'Stability forecast'**
  String get empireStabilityForecast;

  /// No description provided for @empireStabilityEffect.
  ///
  /// In en, this message translates to:
  /// **'{band, select, content{At this level, each city would store more food.} stable{This level leaves city yields unchanged.} strained{At this level, cities would earn less gold and store no new food.} unrest{At this level, cities would earn less gold, produce less and store no new food.} other{The effect of this level on city yields is unknown.}}'**
  String empireStabilityEffect(String band);

  /// No description provided for @empireStabilityHint.
  ///
  /// In en, this message translates to:
  /// **'{key, select, war{Consider a truce. War weariness falls once all wars end.} peace{In peacetime, war weariness falls automatically each turn.} frontier{Settle near your core city. Keep each city’s territory connected.} conqueredCities{Conquered cities cost extra stability. Strengthen order before your next conquest.} empireSize{Each additional city costs stability. Develop existing cities before expanding.} population{Large cities cost stability. Build structures that improve order.} hegemonyPressure{You control a large share of the land. Postpone further expansion.} relativeStanding{Controlling more than an equal share of land costs stability. Improve order to offset it.} buildings{Build a town hall or monument if available.} luxuries{Claim a tile with a new type of luxury. Extra copies give no stability bonus.} research{Check whether you can research Law or Administration.} other{Check which costs reduce stability the most.}}'**
  String empireStabilityHint(String key);

  /// No description provided for @empireSearchCities.
  ///
  /// In en, this message translates to:
  /// **'Find a city'**
  String get empireSearchCities;

  /// No description provided for @empireNoMatchingCities.
  ///
  /// In en, this message translates to:
  /// **'No matching cities'**
  String get empireNoMatchingCities;

  /// No description provided for @empireSortAscending.
  ///
  /// In en, this message translates to:
  /// **'Sort lowest first'**
  String get empireSortAscending;

  /// No description provided for @empireSortDescending.
  ///
  /// In en, this message translates to:
  /// **'Sort highest first'**
  String get empireSortDescending;

  /// No description provided for @empireText.
  ///
  /// In en, this message translates to:
  /// **'{key, select, loading{Loading empire overview} failed{The empire overview could not be loaded.} ready{Ready} population{Population} science{Science} defense{Defense} producing{Producing} idle{Idle} readyUnits{Ready units} idleCities{Cities without production} fortified{Fortified} autoExploring{Auto exploration} autoWorking{Automated work} building{Construction} working{Working} enRoute{En route} founding{Founding a city} excavating{Excavating} other{Empire}}'**
  String empireText(String key);

  /// No description provided for @diplomacyHistoryText.
  ///
  /// In en, this message translates to:
  /// **'{key, select, title{Relation history} loading{Loading relation history} retry{Try again} empty{No recorded changes.} earlier{Earlier changes} changes{Show changes} score{Score} other{Relation history}}'**
  String diplomacyHistoryText(String key);

  /// No description provided for @diplomacyScoreReason.
  ///
  /// In en, this message translates to:
  /// **'{reason, select, manual{Recorded adjustment} unitAttack{Unit attack} cityAttack{City attack} declarationOfWar{Declaration of war} warmongerPenalty{Warmonger penalty} proposalAccepted{Proposal accepted} proposalRejected{Proposal rejected} messageResponse{Message response} commonEnemyCooperation{Common enemy cooperation} goldGift{Gold gift} promiseBroken{Broken promise} other{Recorded adjustment}}'**
  String diplomacyScoreReason(String reason);

  /// No description provided for @diplomacyHistoryEntry.
  ///
  /// In en, this message translates to:
  /// **'Turn {turn} · change {delta} · score {score}'**
  String diplomacyHistoryEntry(int turn, int delta, int score);

  /// No description provided for @diplomacyHistoryTurns.
  ///
  /// In en, this message translates to:
  /// **'Turns {first}–{last}'**
  String diplomacyHistoryTurns(int first, int last);

  /// No description provided for @diplomacyNoticeText.
  ///
  /// In en, this message translates to:
  /// **'{key, select, title{Diplomatic request} minimize{Minimize} later{Later} expired{Response window closed} other{Diplomatic request}}'**
  String diplomacyNoticeText(String key);

  /// No description provided for @diplomacyNoticeCount.
  ///
  /// In en, this message translates to:
  /// **'Diplomacy ({count})'**
  String diplomacyNoticeCount(int count);

  /// No description provided for @diplomacyEventText.
  ///
  /// In en, this message translates to:
  /// **'{key, select, title{Diplomatic news} contact{You have established contact with this civilization.} accepted{Proposal accepted} rejected{Proposal rejected} expired{Proposal expired} promiseBroken{Promise broken} close{Close} truceExpired{Truce expired} other{Diplomatic news}}'**
  String diplomacyEventText(String key);

  /// No description provided for @diplomacyPromiseDue.
  ///
  /// In en, this message translates to:
  /// **'Promise due: turn {turn}'**
  String diplomacyPromiseDue(int turn);

  /// No description provided for @diplomacyObservedTurn.
  ///
  /// In en, this message translates to:
  /// **'Received: turn {turn}'**
  String diplomacyObservedTurn(int turn);

  /// No description provided for @victoryGuidanceText.
  ///
  /// In en, this message translates to:
  /// **'{key, select, goal{Your next goal} threat{Territorial pressure} other{Your next goal}}'**
  String victoryGuidanceText(String key);

  /// No description provided for @victoryGuidanceGoal.
  ///
  /// In en, this message translates to:
  /// **'{goal, select, none{No applicable victory goal.} conquest{Eliminate the remaining opponents.} expandTerritory{Additional passable hexes to control: {remaining}.} holdTerritory{Consecutive turns to hold control: {remaining}.} collectArtifacts{Additional distinct artifact types to store: {remaining}.} holdArtifacts{Consecutive turns to keep the collection: {remaining}.} awaitScore{Turns until score resolution: {remaining}.} ready{The threshold and hold requirement are satisfied.} other{No applicable victory goal.}}'**
  String victoryGuidanceGoal(String goal, int remaining);

  /// No description provided for @victoryGuidanceThreat.
  ///
  /// In en, this message translates to:
  /// **'{level, select, approaching{{player} is approaching the control threshold. Additional hexes: {hexes}.} holding{{player} is holding the control threshold. Break their control within {turns} turns.} imminent{{player} poses an imminent domination threat. Remaining hold turns: {turns}.} other{{player} is approaching the control threshold. Additional hexes: {hexes}.}}'**
  String victoryGuidanceThreat(
    String level,
    String player,
    int hexes,
    int turns,
  );

  /// No description provided for @resourceTradeOfferText.
  ///
  /// In en, this message translates to:
  /// **'{key, select, loading{Loading trade offers} retry{Try again} war{Trade is unavailable during war.} noPurchases{No resources available to purchase.} noExchanges{No resource exchanges available.} exchange{Resource exchange} other{Resource exchange}}'**
  String resourceTradeOfferText(String key);

  /// No description provided for @resourceTradeExchangePair.
  ///
  /// In en, this message translates to:
  /// **'Offer {offered} for {requested}'**
  String resourceTradeExchangePair(String offered, String requested);

  /// No description provided for @resourceTradeUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This partner does not currently offer {resourceName}. Choose another partner or resource.'**
  String resourceTradeUnavailable(String resourceName);

  /// No description provided for @resourceTradeGoldLimit.
  ///
  /// In en, this message translates to:
  /// **'Maximum payment: {gold} gold per turn'**
  String resourceTradeGoldLimit(int gold);

  /// No description provided for @firstTurnGuideTitle.
  ///
  /// In en, this message translates to:
  /// **'{key, select, selection{Your selection} resources{Resources and goals} menu{Game menu} orders{Unit orders} research{Research} city{Cities and production} nextAction{Next action} endTurn{End your turn} other{Your selection}}'**
  String firstTurnGuideTitle(String key);

  /// No description provided for @firstTurnGuideBody.
  ///
  /// In en, this message translates to:
  /// **'{key, select, selection{Select a unit or city to see its actions. Long press a hex, or use Inspect, to choose among its units, city and terrain.} resources{Open a resource in the top bar to inspect its breakdown. The goals panel shows the victory conditions and your current progress.} menu{Use the top-left menu to save a local game, open diplomacy, change map layers or adjust settings. The icons on the left open goals, research and your empire.} orders{Choose a tile to preview the route. Select it again or use Confirm move to start moving. To cancel the preview, use Cancel or Esc.} research{Open research to browse technologies, requirements and recommendations. Choose an available technology when research needs your attention.} city{Select one of your cities to inspect its economy and production. Choose from the available projects and review their costs before confirming.} nextAction{Use the turn button to find the next unit, city or research decision. Select the counter to see all pending actions.} endTurn{When you are ready, use the turn button. It ends your turn or submits your orders for simultaneous resolution. You can reopen this guide with the help button.} other{Select one of your units or cities. The selection panel shows its details and available actions.}}'**
  String firstTurnGuideBody(String key);

  /// No description provided for @firstTurnGuideText.
  ///
  /// In en, this message translates to:
  /// **'{key, select, restore{Open first-turn guide} minimize{Minimize guide} previous{Previous} next{Next} done{Finish} skip{Skip guide} disable{Turn off guide} other{Open first-turn guide}}'**
  String firstTurnGuideText(String key);

  /// No description provided for @activityText.
  ///
  /// In en, this message translates to:
  /// **'{value, select, road{Road} title{Activity log} close{Close activity log} loading{Loading activity…} failed{Activity could not be loaded.} empty{No recorded activity in this category.} earlier{Earlier activity} all{All} combat{Combat} city{Cities} diplomacy{Diplomacy} technology{Technology} artifactExcavationStarted{Excavation started} artifactCarried{Artifact picked up} artifactStored{Artifact stored} other{Other} timeline{Activity by turn} details{Details} focus{Show recorded location} truncated{Only the most recent activity is retained.} partial{Earlier activity is unavailable for this save.} production{Refunded production} delta{Relation change} score{Relation score} expires{Expires on turn} net{Stability balance} holdTurns{Turns held} requiredHoldTurns{Required turns} victoryPoints{Victory points} goldPerTurn{Gold per turn} controlPercent{Territory control (%)} requiredControlPercent{Required control (%)} unknownPlayer{Unknown participant} accepted{Accepted} rejected{Rejected} combatResolved{Combat resolved} unitKilled{Unit defeated} unitRetreated{Unit retreated} cityFounded{City founded} cityBuiltBuilding{Building completed} cityProducedUnit{Unit produced} cityBuiltWonder{Wonder completed} wonderProductionRefunded{Wonder production refunded} cityClaimedHex{City expanded} cityCaptured{City captured} cityDestroyed{City destroyed} workerCompletedJob{Worker job completed} technologyResearched{Technology discovered} diplomaticScoreChanged{Diplomatic relations changed} diplomaticProposalSent{Diplomatic proposal sent} diplomaticProposalResponded{Diplomatic proposal answered} diplomaticProposalExpired{Diplomatic proposal expired} diplomaticMessageSent{Diplomatic message sent} diplomaticMessageResponded{Diplomatic message answered} diplomaticPromiseBroken{Diplomatic promise broken} diplomaticRelationChanged{Diplomatic status changed} stabilityBandChanged{Stability changed} mapObjectiveSecured{Map objective secured} dominationThresholdReached{Domination threshold reached} matchEnded{Match ended} allPlayersSubmitted{All turns submitted} playerTimedOut{Turn timed out} playerKicked{Participant removed} playerResigned{Participant resigned}}'**
  String activityText(String value);

  /// No description provided for @activityTurn.
  ///
  /// In en, this message translates to:
  /// **'Turn {turn}'**
  String activityTurn(int turn);

  /// No description provided for @lobbyFlow.
  ///
  /// In en, this message translates to:
  /// **'{mode, select, quickplay{Quickplay} publicBrowse{Browse public matches} publicHost{Host a public match} privateHost{Host a private match} privateJoin{Join a private match} other{Quickplay}}'**
  String lobbyFlow(String mode);

  /// No description provided for @lobbyCopy.
  ///
  /// In en, this message translates to:
  /// **'{message, select, modeLabel{Multiplayer mode} name{Match name} publicEmpty{No public matches are available.} publicTitle{Public matches} more{More matches} code{Invitation code} joinPrivate{Join with invitation} copy{Copy invitation} copied{Invitation copied.} copyFailed{Could not copy the invitation.} inviteIntro{Share this code with your friends.} quickWait{Waiting for players. The match starts automatically when everyone is connected.} quickJoin{Find a match} quickPreferred{Your preferred civilization is used when available.} unnamed{Public match} privateDenied{The invitation is invalid or this lobby is no longer available.} full{The lobby is full. Refresh the list.} other{Public matches}}'**
  String lobbyCopy(String message);

  /// No description provided for @lobbySeatCount.
  ///
  /// In en, this message translates to:
  /// **'{occupied} / {total} players'**
  String lobbySeatCount(int occupied, int total);

  /// No description provided for @onlineReferenceHelp.
  ///
  /// In en, this message translates to:
  /// **'Online reference: sign in to the same account and server to resume or replay.'**
  String get onlineReferenceHelp;

  /// No description provided for @onlineReferenceCompleted.
  ///
  /// In en, this message translates to:
  /// **'Online match reference is ready.'**
  String get onlineReferenceCompleted;

  /// No description provided for @onlineReferenceAuthenticationRequired.
  ///
  /// In en, this message translates to:
  /// **'Sign in to the matching account and server before importing this online reference.'**
  String get onlineReferenceAuthenticationRequired;

  /// No description provided for @turnActionButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Action'**
  String get turnActionButtonLabel;

  /// No description provided for @endTurnButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'End turn'**
  String get endTurnButtonLabel;

  /// No description provided for @waitingTurnButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get waitingTurnButtonLabel;

  /// No description provided for @waitingForPlayersTooltip.
  ///
  /// In en, this message translates to:
  /// **'Waiting for other players'**
  String get waitingForPlayersTooltip;

  /// No description provided for @submitTurnTooltip.
  ///
  /// In en, this message translates to:
  /// **'Submit readiness on turn {turn}'**
  String submitTurnTooltip(int turn);

  /// No description provided for @endTurnTooltip.
  ///
  /// In en, this message translates to:
  /// **'End turn {turn}'**
  String endTurnTooltip(int turn);

  /// No description provided for @nextActionTooltip.
  ///
  /// In en, this message translates to:
  /// **'Go to the next action'**
  String get nextActionTooltip;

  /// No description provided for @nextActionWithCountTooltip.
  ///
  /// In en, this message translates to:
  /// **'Go to the next action ({count} left)'**
  String nextActionWithCountTooltip(int count);

  /// No description provided for @turnActionListTooltip.
  ///
  /// In en, this message translates to:
  /// **'Choose an action from the list'**
  String get turnActionListTooltip;

  /// No description provided for @turnActionUnitKind.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get turnActionUnitKind;

  /// No description provided for @turnActionCityProductionKind.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get turnActionCityProductionKind;

  /// No description provided for @turnActionResearchKind.
  ///
  /// In en, this message translates to:
  /// **'Research'**
  String get turnActionResearchKind;

  /// No description provided for @turnActionCityProductionLabel.
  ///
  /// In en, this message translates to:
  /// **'{cityName} production'**
  String turnActionCityProductionLabel(String cityName);

  /// No description provided for @turnActionResearchLabel.
  ///
  /// In en, this message translates to:
  /// **'Choose research'**
  String get turnActionResearchLabel;

  /// No description provided for @turnWorkLoadingTooltip.
  ///
  /// In en, this message translates to:
  /// **'Loading turn actions'**
  String get turnWorkLoadingTooltip;

  /// No description provided for @bottomToolbarResolvingTurn.
  ///
  /// In en, this message translates to:
  /// **'Resolving turn'**
  String get bottomToolbarResolvingTurn;

  /// No description provided for @armyTitle.
  ///
  /// In en, this message translates to:
  /// **'Army'**
  String get armyTitle;

  /// No description provided for @armyEmpty.
  ///
  /// In en, this message translates to:
  /// **'This army has no troops.'**
  String get armyEmpty;

  /// No description provided for @armyUndisclosed.
  ///
  /// In en, this message translates to:
  /// **'Army composition is undisclosed.'**
  String get armyUndisclosed;

  /// No description provided for @armyUnknownTroop.
  ///
  /// In en, this message translates to:
  /// **'Unknown troop'**
  String get armyUnknownTroop;

  /// No description provided for @armyClose.
  ///
  /// In en, this message translates to:
  /// **'Return to unit'**
  String get armyClose;

  /// No description provided for @armyDetachTroop.
  ///
  /// In en, this message translates to:
  /// **'Detach {troop}'**
  String armyDetachTroop(String troop);

  /// No description provided for @armyTroopCount.
  ///
  /// In en, this message translates to:
  /// **'{troop}: {count}'**
  String armyTroopCount(String troop, String count);

  /// No description provided for @merchantText.
  ///
  /// In en, this message translates to:
  /// **'{key, select, routeTitle{Trade route} travelTitle{Travel to a city} routeInstruction{Choose your destination city on the map or below. The merchant returns to the starting city automatically after arrival.} travelInstruction{Choose your destination city on the map or below. This journey ends at its city center.} cancelRoute{Cancel route selection} cancelTravel{Cancel journey selection} empty{No reachable destination cities.} cancelRouteOrder{Cancel trade route} cancelTravelOrder{Cancel current journey} sortName{City name} sortTime{Travel time} sortCost{Movement cost} other{Merchant}}'**
  String merchantText(String key);

  /// No description provided for @merchantAvailabilityReason.
  ///
  /// In en, this message translates to:
  /// **'{reason, select, working{This unit is working.} fortified{Cancel fortification first.} routeConflict{Cancel the current trade route first.} merchantNotInCity{Start the trade route from one of your city centers.} noDestination{There is no other destination city.} noPath{No route to a destination city.} matchFinished{The match has ended.} turnPlayerNotActive{Wait for your turn.} stateRevisionOverflow{This action is unavailable.} other{This action is unavailable.}}'**
  String merchantAvailabilityReason(String reason);

  /// No description provided for @merchantDestinationCost.
  ///
  /// In en, this message translates to:
  /// **'{points} movement points'**
  String merchantDestinationCost(String points);

  /// No description provided for @merchantDestinationCostCompact.
  ///
  /// In en, this message translates to:
  /// **'{points} MP'**
  String merchantDestinationCostCompact(String points);

  /// No description provided for @merchantDestinationEta.
  ///
  /// In en, this message translates to:
  /// **'{turns, plural, =1{1 turn} other{{turns} turns}}'**
  String merchantDestinationEta(int turns);

  /// No description provided for @diplomacyIncomingProposalTitle.
  ///
  /// In en, this message translates to:
  /// **'New proposal'**
  String get diplomacyIncomingProposalTitle;

  /// No description provided for @diplomacyIncomingMessageTitle.
  ///
  /// In en, this message translates to:
  /// **'New dispatch'**
  String get diplomacyIncomingMessageTitle;

  /// No description provided for @diplomacyIncomingFrom.
  ///
  /// In en, this message translates to:
  /// **'From: {playerName}'**
  String diplomacyIncomingFrom(String playerName);

  /// No description provided for @diplomacyEncounterEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Civilization encountered'**
  String get diplomacyEncounterEyebrow;

  /// No description provided for @diplomacyEncounterBody.
  ///
  /// In en, this message translates to:
  /// **'The civilization of {civilizationName} has appeared on the horizon. A new neighbor, rival, or future ally is now part of your world.'**
  String diplomacyEncounterBody(String civilizationName);

  /// No description provided for @diplomacyNoticeOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get diplomacyNoticeOk;

  /// No description provided for @diplomacyHideEncounters.
  ///
  /// In en, this message translates to:
  /// **'Hide encounters this game'**
  String get diplomacyHideEncounters;

  /// No description provided for @diplomacyEncounterLeader.
  ///
  /// In en, this message translates to:
  /// **'{value, select, poland{Casimir III the Great} ukraine{Yaroslav the Wise} germany{Otto von Bismarck} france{Napoleon Bonaparte} unitedKingdom{Queen Victoria} italy{Julius Caesar} spain{Isabella I} netherlands{William of Orange} sweden{Gustavus Adolphus} russia{Catherine the Great} unitedStates{Abraham Lincoln} canada{Wilfrid Laurier} china{Qin Shi Huang} korea{Sejong the Great} japan{Tokugawa Ieyasu} portugal{Henry the Navigator} india{Ashoka} brazil{Pedro II} indonesia{Gajah Mada} mexico{Benito Juarez} turkey{Suleiman the Magnificent} saudiArabia{Ibn Saud} egypt{Hatshepsut} greece{Pericles} other{}}'**
  String diplomacyEncounterLeader(String value);

  /// No description provided for @diplomacyProposalOffer.
  ///
  /// In en, this message translates to:
  /// **'{value, select, truce{Truce proposal} friendship{Friendship proposal} other{}}'**
  String diplomacyProposalOffer(String value);

  /// No description provided for @diplomacyDispatchBody.
  ///
  /// In en, this message translates to:
  /// **'{value, select, troopsNearCities{Too many troops are positioned near my cities.} citiesTooClose{You are founding cities too close to my borders.} blockedRoutes{Your units are blocking my routes.} withdrawScouts{Please withdraw your scouts from my territory.} avoidEscalation{Our civilizations should avoid further escalation.} commonEnemy{A common enemy threatens us both.} expansionProvocation{Your expansion is seen as a provocation.} peacefulPraise{We value the peaceful relations between our peoples.} other{}}'**
  String diplomacyDispatchBody(String value);

  /// No description provided for @turnCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{0 turns} =1{1 turn} other{{count} turns}}'**
  String turnCountLabel(int count);

  /// No description provided for @commonReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get commonReady;

  /// No description provided for @turnEtaNoProgress.
  ///
  /// In en, this message translates to:
  /// **'no progress'**
  String get turnEtaNoProgress;

  /// No description provided for @technologyUnlockEffect.
  ///
  /// In en, this message translates to:
  /// **'Effect'**
  String get technologyUnlockEffect;

  /// No description provided for @technologyButtonResearched.
  ///
  /// In en, this message translates to:
  /// **'RESEARCHED'**
  String get technologyButtonResearched;

  /// No description provided for @technologyButtonActive.
  ///
  /// In en, this message translates to:
  /// **'ACTIVE'**
  String get technologyButtonActive;

  /// No description provided for @technologyButtonResearch.
  ///
  /// In en, this message translates to:
  /// **'RESEARCH'**
  String get technologyButtonResearch;

  /// No description provided for @technologyButtonLocked.
  ///
  /// In en, this message translates to:
  /// **'LOCKED'**
  String get technologyButtonLocked;

  /// No description provided for @technologyTreeTitle.
  ///
  /// In en, this message translates to:
  /// **'TECHNOLOGY TREE'**
  String get technologyTreeTitle;

  /// No description provided for @technologyRecommendationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Recommended research'**
  String get technologyRecommendationsTitle;

  /// No description provided for @technologyShowTreeCountAction.
  ///
  /// In en, this message translates to:
  /// **'Show tree ({count})'**
  String technologyShowTreeCountAction(int count);

  /// No description provided for @technologyRecommendationReasonSection.
  ///
  /// In en, this message translates to:
  /// **'Why now'**
  String get technologyRecommendationReasonSection;

  /// No description provided for @technologyFullTreeTitle.
  ///
  /// In en, this message translates to:
  /// **'Full technology tree'**
  String get technologyFullTreeTitle;

  /// No description provided for @technologyRecommendationsBackAction.
  ///
  /// In en, this message translates to:
  /// **'Recommendations'**
  String get technologyRecommendationsBackAction;

  /// No description provided for @technologyPrerequisitesNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get technologyPrerequisitesNone;

  /// No description provided for @technologyStateCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get technologyStateCompleted;

  /// No description provided for @technologyStateInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get technologyStateInProgress;

  /// No description provided for @technologyStateAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get technologyStateAvailable;

  /// No description provided for @technologyDetailsUnlocks.
  ///
  /// In en, this message translates to:
  /// **'Unlocks'**
  String get technologyDetailsUnlocks;

  /// No description provided for @technologyUnlockFieldImprovementCategory.
  ///
  /// In en, this message translates to:
  /// **'Field improvement'**
  String get technologyUnlockFieldImprovementCategory;

  /// No description provided for @technologyBlockedBy.
  ///
  /// In en, this message translates to:
  /// **'Blocked by: {technology}'**
  String technologyBlockedBy(String technology);

  /// No description provided for @requirementTechnologyName.
  ///
  /// In en, this message translates to:
  /// **'Requires: {technology}'**
  String requirementTechnologyName(String technology);

  /// No description provided for @productionCategoryBuilding.
  ///
  /// In en, this message translates to:
  /// **'Building'**
  String get productionCategoryBuilding;

  /// No description provided for @productionCategoryUnit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get productionCategoryUnit;

  /// No description provided for @productionCategoryWonder.
  ///
  /// In en, this message translates to:
  /// **'Wonder'**
  String get productionCategoryWonder;

  /// No description provided for @technologyUnlocksNone.
  ///
  /// In en, this message translates to:
  /// **'No direct unlocks'**
  String get technologyUnlocksNone;

  /// No description provided for @objectivesMenuClosePrefix.
  ///
  /// In en, this message translates to:
  /// **'Close objectives'**
  String get objectivesMenuClosePrefix;

  /// No description provided for @objectivesMenuOpenPrefix.
  ///
  /// In en, this message translates to:
  /// **'Objectives'**
  String get objectivesMenuOpenPrefix;

  /// No description provided for @objectivesMenuTooltip.
  ///
  /// In en, this message translates to:
  /// **'{prefix}: {descriptor} - {title} ({progress}, {count})'**
  String objectivesMenuTooltip(
    String prefix,
    String descriptor,
    String title,
    String progress,
    String count,
  );

  /// No description provided for @objectivesMenuCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 objective} other{{count} objectives}}'**
  String objectivesMenuCount(int count);

  /// No description provided for @objectivesMenuBadgeScore.
  ///
  /// In en, this message translates to:
  /// **'PTS'**
  String get objectivesMenuBadgeScore;

  /// No description provided for @objectivesMenuBadgeDomination.
  ///
  /// In en, this message translates to:
  /// **'DOM'**
  String get objectivesMenuBadgeDomination;

  /// No description provided for @objectivesMenuDescriptorDomination.
  ///
  /// In en, this message translates to:
  /// **'domination'**
  String get objectivesMenuDescriptorDomination;

  /// No description provided for @objectivesMenuDescriptorDominationThreat.
  ///
  /// In en, this message translates to:
  /// **'domination threat'**
  String get objectivesMenuDescriptorDominationThreat;

  /// No description provided for @objectivesMenuDescriptorScoreLead.
  ///
  /// In en, this message translates to:
  /// **'lead defense'**
  String get objectivesMenuDescriptorScoreLead;

  /// No description provided for @objectivesMenuDescriptorScorePressure.
  ///
  /// In en, this message translates to:
  /// **'score pressure'**
  String get objectivesMenuDescriptorScorePressure;

  /// No description provided for @objectivesMenuDescriptorActiveObjective.
  ///
  /// In en, this message translates to:
  /// **'active objective'**
  String get objectivesMenuDescriptorActiveObjective;

  /// No description provided for @objectivesPanelTitle.
  ///
  /// In en, this message translates to:
  /// **'OBJECTIVES'**
  String get objectivesPanelTitle;

  /// No description provided for @objectiveMicroTooltipLabel.
  ///
  /// In en, this message translates to:
  /// **'Why'**
  String get objectiveMicroTooltipLabel;

  /// No description provided for @objectiveOverviewGuidanceLabel.
  ///
  /// In en, this message translates to:
  /// **'ACTIVE OBJECTIVE'**
  String get objectiveOverviewGuidanceLabel;

  /// No description provided for @objectiveOverviewStrategicLabel.
  ///
  /// In en, this message translates to:
  /// **'URGENT'**
  String get objectiveOverviewStrategicLabel;

  /// No description provided for @objectiveOverviewScoreCatchUpLabel.
  ///
  /// In en, this message translates to:
  /// **'SCORE PRESSURE'**
  String get objectiveOverviewScoreCatchUpLabel;

  /// No description provided for @objectiveOverviewScoreProtectLabel.
  ///
  /// In en, this message translates to:
  /// **'DEFEND LEAD'**
  String get objectiveOverviewScoreProtectLabel;

  /// No description provided for @objectiveOverviewDominationHoldLabel.
  ///
  /// In en, this message translates to:
  /// **'DOMINATION'**
  String get objectiveOverviewDominationHoldLabel;

  /// No description provided for @objectiveOverviewDominationThreatLabel.
  ///
  /// In en, this message translates to:
  /// **'DOMINATION THREAT'**
  String get objectiveOverviewDominationThreatLabel;

  /// No description provided for @objectiveOverviewTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Top priority: {title}'**
  String objectiveOverviewTitleLabel(String title);

  /// No description provided for @objectiveOverviewProgressLabel.
  ///
  /// In en, this message translates to:
  /// **'Progress {progress}'**
  String objectiveOverviewProgressLabel(String progress);

  /// No description provided for @objectivePhaseFoundation.
  ///
  /// In en, this message translates to:
  /// **'Foundation'**
  String get objectivePhaseFoundation;

  /// No description provided for @objectivePhaseExpansion.
  ///
  /// In en, this message translates to:
  /// **'Expansion'**
  String get objectivePhaseExpansion;

  /// No description provided for @objectivePhasePressure.
  ///
  /// In en, this message translates to:
  /// **'Pressure'**
  String get objectivePhasePressure;

  /// No description provided for @objectivePhaseEndgame.
  ///
  /// In en, this message translates to:
  /// **'Endgame'**
  String get objectivePhaseEndgame;

  /// No description provided for @objectiveBenefit.
  ///
  /// In en, this message translates to:
  /// **'{task, select, chooseResearch{+ science tempo} foundCapital{+ production base} exploreNearby{+ better decisions} queueWorker{+ field development} improveFirstHex{+ stronger economy} foundSecondCity{+ empire scale} buildFirstBuilding{+ lasting city advantage} improveThreeHexes{+ stable income} foundThirdCity{+ map scale} exploreRegion{+ strategic plan} buildCombatForce{+ border security} raiseStability{+ steady growth} holdDomination{+ map victory} breakDominationHold{+ countdown stopped} holdScoreLead{+ score-cap win} overtakeScoreLeader{+ score-cap chance} secureMapObjective{+ objective rewards} breakMapObjectiveHold{+ denied objective} other{}}'**
  String objectiveBenefit(String task);

  /// No description provided for @objectiveExplanation.
  ///
  /// In en, this message translates to:
  /// **'{task, select, chooseResearch{Research turns every following turn toward a specific development path.} foundCapital{The capital unlocks production, growth, and territorial reach.} exploreNearby{Early scouting helps choose city sites and avoid blind moves.} queueWorker{A worker turns good tiles into steady resource growth.} improveFirstHex{The first improvement shows which part of the city economy should grow fastest.} foundSecondCity{A second city increases production pace without waiting on one capital.} buildFirstBuilding{Buildings stay in the city and scale across many turns.} improveThreeHexes{Three improvements create a stable base for armies, research, or expansion.} foundThirdCity{A third city gives you a second development front and more decisions every turn.} exploreRegion{A wider map reveals rivals, strategic resources, and safe borders.} buildCombatForce{A steady screen protects settlers, workers, and developed cities.} raiseStability{Strained and unrest empires lose city growth and part of their yields until stability recovers.} holdDomination{Domination ends the game before the score cap if you hold the required map percentage for consecutive turns.} breakDominationHold{If a rival falls below the control threshold, their hold turns reset to zero.} holdScoreLead{The score cap decides the match when the turn limit passes, so the point lead must last to the end.} overtakeScoreLeader{Build cities, population, technologies, units, and improvements; if scores tie, the score cap ends in a draw.} secureMapObjective{Map objectives use triangle markers and grant their victory points or gold only after consecutive control.} breakMapObjectiveHold{Moving onto the objective with your own force contests control and resets the rival\'s progress.} other{}}'**
  String objectiveExplanation(String task);

  /// No description provided for @objectiveChooseResearchTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose research'**
  String get objectiveChooseResearchTitle;

  /// No description provided for @objectiveChooseResearchHint.
  ///
  /// In en, this message translates to:
  /// **'Set your development direction before the first turn ends.'**
  String get objectiveChooseResearchHint;

  /// No description provided for @objectiveFoundCapitalTitle.
  ///
  /// In en, this message translates to:
  /// **'Found your first city'**
  String get objectiveFoundCapitalTitle;

  /// No description provided for @objectiveFoundCapitalHint.
  ///
  /// In en, this message translates to:
  /// **'Your settler should quickly turn good terrain into a capital.'**
  String get objectiveFoundCapitalHint;

  /// No description provided for @objectiveExploreNearbyTitle.
  ///
  /// In en, this message translates to:
  /// **'Explore nearby land'**
  String get objectiveExploreNearbyTitle;

  /// No description provided for @objectiveExploreNearbyHint.
  ///
  /// In en, this message translates to:
  /// **'Your warrior should reveal nearby resources and city sites.'**
  String get objectiveExploreNearbyHint;

  /// No description provided for @objectiveQueueWorkerTitle.
  ///
  /// In en, this message translates to:
  /// **'Queue a worker'**
  String get objectiveQueueWorkerTitle;

  /// No description provided for @objectiveQueueWorkerHint.
  ///
  /// In en, this message translates to:
  /// **'A worker turns food and production on the map into a real advantage.'**
  String get objectiveQueueWorkerHint;

  /// No description provided for @objectiveImproveFirstHexTitle.
  ///
  /// In en, this message translates to:
  /// **'Improve your first tile'**
  String get objectiveImproveFirstHexTitle;

  /// No description provided for @objectiveImproveFirstHexHint.
  ///
  /// In en, this message translates to:
  /// **'The first improvement should support food, production, or gold.'**
  String get objectiveImproveFirstHexHint;

  /// No description provided for @objectiveFoundSecondCityTitle.
  ///
  /// In en, this message translates to:
  /// **'Found a second city'**
  String get objectiveFoundSecondCityTitle;

  /// No description provided for @objectiveFoundSecondCityHint.
  ///
  /// In en, this message translates to:
  /// **'A second settlement opens expansion without flooding the map with units.'**
  String get objectiveFoundSecondCityHint;

  /// No description provided for @objectiveBuildFirstBuildingTitle.
  ///
  /// In en, this message translates to:
  /// **'Build your first building'**
  String get objectiveBuildFirstBuildingTitle;

  /// No description provided for @objectiveBuildFirstBuildingHint.
  ///
  /// In en, this message translates to:
  /// **'The first building should strengthen food, production, or gold.'**
  String get objectiveBuildFirstBuildingHint;

  /// No description provided for @objectiveImproveThreeHexesTitle.
  ///
  /// In en, this message translates to:
  /// **'Improve three tiles'**
  String get objectiveImproveThreeHexesTitle;

  /// No description provided for @objectiveImproveThreeHexesHint.
  ///
  /// In en, this message translates to:
  /// **'Several improvements turn a starting camp into an economy.'**
  String get objectiveImproveThreeHexesHint;

  /// No description provided for @objectiveFoundThirdCityTitle.
  ///
  /// In en, this message translates to:
  /// **'Found a third city'**
  String get objectiveFoundThirdCityTitle;

  /// No description provided for @objectiveFoundThirdCityHint.
  ///
  /// In en, this message translates to:
  /// **'A third settlement creates a true empire and a second expansion direction.'**
  String get objectiveFoundThirdCityHint;

  /// No description provided for @objectiveExploreRegionTitle.
  ///
  /// In en, this message translates to:
  /// **'Explore the region'**
  String get objectiveExploreRegionTitle;

  /// No description provided for @objectiveExploreRegionHint.
  ///
  /// In en, this message translates to:
  /// **'A wider map reveals resources, rivals, and places worth defending.'**
  String get objectiveExploreRegionHint;

  /// No description provided for @objectiveBuildCombatForceTitle.
  ///
  /// In en, this message translates to:
  /// **'Build a defensive force'**
  String get objectiveBuildCombatForceTitle;

  /// No description provided for @objectiveBuildCombatForceHint.
  ///
  /// In en, this message translates to:
  /// **'Several troops let you protect expansion and pressure rivals.'**
  String get objectiveBuildCombatForceHint;

  /// No description provided for @objectiveRaiseStabilityTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore stability'**
  String get objectiveRaiseStabilityTitle;

  /// No description provided for @objectiveRaiseStabilityHint.
  ///
  /// In en, this message translates to:
  /// **'Your empire is strained. Add order buildings, connect luxuries, or consolidate before it slips into unrest.'**
  String get objectiveRaiseStabilityHint;

  /// No description provided for @objectiveHoldDominationTitle.
  ///
  /// In en, this message translates to:
  /// **'Hold domination'**
  String get objectiveHoldDominationTitle;

  /// No description provided for @objectiveHoldDominationHint.
  ///
  /// In en, this message translates to:
  /// **'You are above the map threshold. Keep control until the countdown ends.'**
  String get objectiveHoldDominationHint;

  /// No description provided for @objectiveBreakDominationHoldTitle.
  ///
  /// In en, this message translates to:
  /// **'Break a rival\'s domination'**
  String get objectiveBreakDominationHoldTitle;

  /// No description provided for @objectiveBreakDominationHoldHint.
  ///
  /// In en, this message translates to:
  /// **'A rival is above the map threshold. Take territory before they hold the objective.'**
  String get objectiveBreakDominationHoldHint;

  /// No description provided for @objectiveHoldScoreLeadTitle.
  ///
  /// In en, this message translates to:
  /// **'Hold the lead'**
  String get objectiveHoldScoreLeadTitle;

  /// No description provided for @objectiveHoldScoreLeadHint.
  ///
  /// In en, this message translates to:
  /// **'The turn limit is close. Protect your score and avoid losing your edge in the final turns.'**
  String get objectiveHoldScoreLeadHint;

  /// No description provided for @objectiveOvertakeScoreLeaderTitle.
  ///
  /// In en, this message translates to:
  /// **'Catch the score leader'**
  String get objectiveOvertakeScoreLeaderTitle;

  /// No description provided for @objectiveOvertakeScoreLeaderHint.
  ///
  /// In en, this message translates to:
  /// **'The turn limit is close. You need fast score growth or a weaker leader.'**
  String get objectiveOvertakeScoreLeaderHint;

  /// No description provided for @objectiveSecureMapObjectiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Secure the map objective'**
  String get objectiveSecureMapObjectiveTitle;

  /// No description provided for @objectiveSecureMapObjectiveHint.
  ///
  /// In en, this message translates to:
  /// **'Keep a unit on this tile or control it with a city for the required number of turns.'**
  String get objectiveSecureMapObjectiveHint;

  /// No description provided for @objectiveBreakMapObjectiveHoldTitle.
  ///
  /// In en, this message translates to:
  /// **'Interrupt rival control'**
  String get objectiveBreakMapObjectiveHoldTitle;

  /// No description provided for @objectiveBreakMapObjectiveHoldHint.
  ///
  /// In en, this message translates to:
  /// **'Move onto the marked tile before your rival claims the reward.'**
  String get objectiveBreakMapObjectiveHoldHint;

  /// No description provided for @helpPopupsTitle.
  ///
  /// In en, this message translates to:
  /// **'Hints'**
  String get helpPopupsTitle;

  /// No description provided for @autoTurnHintTitle.
  ///
  /// In en, this message translates to:
  /// **'Auto turn completion'**
  String get autoTurnHintTitle;

  /// No description provided for @autoTurnHintBody.
  ///
  /// In en, this message translates to:
  /// **'Auto turn completion submits the turn when no important actions remain. Auto action completion can be controlled separately in map options.'**
  String get autoTurnHintBody;

  /// No description provided for @autoTurnHintEnableAction.
  ///
  /// In en, this message translates to:
  /// **'Enable'**
  String get autoTurnHintEnableAction;

  /// No description provided for @autoTurnHintDisableAction.
  ///
  /// In en, this message translates to:
  /// **'Disable'**
  String get autoTurnHintDisableAction;

  /// No description provided for @autoTurnHintStatusOn.
  ///
  /// In en, this message translates to:
  /// **'Enabled'**
  String get autoTurnHintStatusOn;

  /// No description provided for @autoTurnHintStatusOff.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get autoTurnHintStatusOff;

  /// No description provided for @autoTurnHintMinimizedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Quick toggle for automatic turn flow.'**
  String get autoTurnHintMinimizedSubtitle;

  /// No description provided for @firstTurnTutorialPopupTitle.
  ///
  /// In en, this message translates to:
  /// **'Tutorial'**
  String get firstTurnTutorialPopupTitle;

  /// No description provided for @firstTurnTutorialPopupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'First-turn guide'**
  String get firstTurnTutorialPopupSubtitle;

  /// No description provided for @researchImprovementName.
  ///
  /// In en, this message translates to:
  /// **'{value, select, farm{Farm} riverFarm{River Farm} mine{Mine} lumberMill{Lumber Mill} pasture{Pasture} camp{Camp} quarry{Quarry} fishingBoats{Fishing Boats} orchard{Orchard} plantation{Plantation} vineyard{Vineyard} tradingPost{Trading Post} prospectorCamp{Prospector Camp} horseRanch{Horse Ranch} pearlDivers{Pearl Divers} coalShaft{Coal Shaft} oilWell{Oil Well} bauxiteMine{Bauxite Mine} uraniumMine{Uranium Mine} other{{value}}}'**
  String researchImprovementName(String value);

  /// No description provided for @modeBannerMoveTargetingTitle.
  ///
  /// In en, this message translates to:
  /// **'Movement mode'**
  String get modeBannerMoveTargetingTitle;

  /// No description provided for @cityProductionAvailableLabel.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get cityProductionAvailableLabel;

  /// No description provided for @cityProductionAvailableUnitLabel.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get cityProductionAvailableUnitLabel;

  /// No description provided for @cityProductionCostShort.
  ///
  /// In en, this message translates to:
  /// **'{production} prod.'**
  String cityProductionCostShort(int production);

  /// No description provided for @cityProductionPaceShort.
  ///
  /// In en, this message translates to:
  /// **'{production} prod./turn'**
  String cityProductionPaceShort(int production);

  /// No description provided for @productionButtonLocked.
  ///
  /// In en, this message translates to:
  /// **'LOCKED'**
  String get productionButtonLocked;

  /// No description provided for @resourceBreakdownNextWorkerUpkeepValue.
  ///
  /// In en, this message translates to:
  /// **'-{upkeep} gold/turn'**
  String resourceBreakdownNextWorkerUpkeepValue(int upkeep);

  /// No description provided for @combatModifierSource.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, terrain{terrain} fortification{fortification} technology{technology} counter{unit matchup} troopComposition{troop composition} veterancy{experience} other{—}}'**
  String combatModifierSource(String kind);

  /// No description provided for @combatPreviewAdvantageTitle.
  ///
  /// In en, this message translates to:
  /// **'Why this forecast?'**
  String get combatPreviewAdvantageTitle;

  /// No description provided for @combatPreviewNoSourcesLine.
  ///
  /// In en, this message translates to:
  /// **'No modifiers apply: base unit stats and the combat result decide this forecast.'**
  String get combatPreviewNoSourcesLine;

  /// No description provided for @unitDetailsMovementPerTurn.
  ///
  /// In en, this message translates to:
  /// **'{movement} tiles/turn'**
  String unitDetailsMovementPerTurn(String movement);

  /// No description provided for @modeBannerWorkerImproveTileInstruction.
  ///
  /// In en, this message translates to:
  /// **'Open the worker panel from the bottom toolbar. Select an improvement for this hex, then confirm construction.'**
  String get modeBannerWorkerImproveTileInstruction;

  /// No description provided for @modeBannerAttackTargetingTitle.
  ///
  /// In en, this message translates to:
  /// **'Attack'**
  String get modeBannerAttackTargetingTitle;

  /// No description provided for @technologyEraFoundation.
  ///
  /// In en, this message translates to:
  /// **'Foundation'**
  String get technologyEraFoundation;

  /// No description provided for @technologyEraSettlement.
  ///
  /// In en, this message translates to:
  /// **'Settlement'**
  String get technologyEraSettlement;

  /// No description provided for @technologyEraExpansion.
  ///
  /// In en, this message translates to:
  /// **'Expansion'**
  String get technologyEraExpansion;

  /// No description provided for @technologyEraSpecialization.
  ///
  /// In en, this message translates to:
  /// **'Specialization'**
  String get technologyEraSpecialization;

  /// No description provided for @technologyEraIndustry.
  ///
  /// In en, this message translates to:
  /// **'Industry'**
  String get technologyEraIndustry;

  /// No description provided for @technologyEraStrategy.
  ///
  /// In en, this message translates to:
  /// **'Strategy'**
  String get technologyEraStrategy;

  /// No description provided for @technologyEffectStrategicResourceProductionBonus.
  ///
  /// In en, this message translates to:
  /// **'+{production} production for each controlled resource: {resource}'**
  String technologyEffectStrategicResourceProductionBonus(
    int production,
    String resource,
  );

  /// No description provided for @technologyEffectGlobalGoldMultiplier.
  ///
  /// In en, this message translates to:
  /// **'+{percent} gold in city economy'**
  String technologyEffectGlobalGoldMultiplier(String percent);

  /// No description provided for @technologyEffectCityDefenseBonus.
  ///
  /// In en, this message translates to:
  /// **'+{amount} city defense'**
  String technologyEffectCityDefenseBonus(int amount);

  /// No description provided for @technologyEffectArmyProductionMultiplier.
  ///
  /// In en, this message translates to:
  /// **'+{percent} unit production in cities'**
  String technologyEffectArmyProductionMultiplier(String percent);

  /// No description provided for @technologyEffectArmyStrengthMultiplier.
  ///
  /// In en, this message translates to:
  /// **'+{percent} army strength'**
  String technologyEffectArmyStrengthMultiplier(String percent);

  /// No description provided for @technologyEffectMaxControlledHexesBonus.
  ///
  /// In en, this message translates to:
  /// **'+{amount} max city territory'**
  String technologyEffectMaxControlledHexesBonus(int amount);

  /// No description provided for @technologyEffectCityScienceBonus.
  ///
  /// In en, this message translates to:
  /// **'+{amount} science per city'**
  String technologyEffectCityScienceBonus(int amount);

  /// No description provided for @technologyBoostConditionHasImprovement.
  ///
  /// In en, this message translates to:
  /// **'Have {improvement}'**
  String technologyBoostConditionHasImprovement(String improvement);

  /// No description provided for @technologyBoostConditionControlsResource.
  ///
  /// In en, this message translates to:
  /// **'Control {resource}'**
  String technologyBoostConditionControlsResource(String resource);

  /// No description provided for @technologyResourceName.
  ///
  /// In en, this message translates to:
  /// **'{value, select, wheat{wheat} fish{fish} deer{deer} sheep{sheep} rice{rice} cow{cattle} apple{apples} banana{bananas} citrus{citrus} gold{gold} silver{silver} gems{gems} silk{silk} spices{spices} cotton{cotton} grapes{grapes} ivory{ivory} pearls{pearls} coffee{coffee} cocoa{cocoa} tobacco{tobacco} sugar{sugar} iron{iron} coal{coal} oil{oil} aluminium{aluminum} uranium{uranium} horses{horses} marble{marble} other{{value}}}'**
  String technologyResourceName(String value);

  /// No description provided for @technologyBoostConditionImprovementCount.
  ///
  /// In en, this message translates to:
  /// **'Have {count}x {improvement}'**
  String technologyBoostConditionImprovementCount(
    int count,
    String improvement,
  );

  /// No description provided for @technologyBoostConditionControlsAnyResource.
  ///
  /// In en, this message translates to:
  /// **'Control: {resources}'**
  String technologyBoostConditionControlsAnyResource(String resources);

  /// No description provided for @technologyEffectAttackBonus.
  ///
  /// In en, this message translates to:
  /// **'{value} attack'**
  String technologyEffectAttackBonus(String value);

  /// No description provided for @technologyEffectDefenseBonus.
  ///
  /// In en, this message translates to:
  /// **'{value} defense'**
  String technologyEffectDefenseBonus(String value);

  /// No description provided for @technologyEffectNoArmyStatsBonus.
  ///
  /// In en, this message translates to:
  /// **'No army stat bonus'**
  String get technologyEffectNoArmyStatsBonus;

  /// No description provided for @technologyEffectArmyStatsBonus.
  ///
  /// In en, this message translates to:
  /// **'{parts} for armies'**
  String technologyEffectArmyStatsBonus(String parts);

  /// No description provided for @technologyDetailsBoosts.
  ///
  /// In en, this message translates to:
  /// **'Boosts'**
  String get technologyDetailsBoosts;

  /// No description provided for @technologyDetailsNoBoosts.
  ///
  /// In en, this message translates to:
  /// **'No boosts'**
  String get technologyDetailsNoBoosts;

  /// No description provided for @technologyBoostActiveBest.
  ///
  /// In en, this message translates to:
  /// **'The best available boost is active.'**
  String get technologyBoostActiveBest;

  /// No description provided for @technologyBoostLine.
  ///
  /// In en, this message translates to:
  /// **'{condition} (-{discount} cost)'**
  String technologyBoostLine(String condition, String discount);

  /// No description provided for @firstTurnMovementTip.
  ///
  /// In en, this message translates to:
  /// **'Choose a tile to plan your move.'**
  String get firstTurnMovementTip;
}

class _AonwLocalizationsDelegate
    extends LocalizationsDelegate<AonwLocalizations> {
  const _AonwLocalizationsDelegate();

  @override
  Future<AonwLocalizations> load(Locale locale) {
    return SynchronousFuture<AonwLocalizations>(
      lookupAonwLocalizations(locale),
    );
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'de',
    'en',
    'es',
    'fr',
    'nl',
    'pl',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AonwLocalizationsDelegate old) => false;
}

AonwLocalizations lookupAonwLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AonwLocalizationsDe();
    case 'en':
      return AonwLocalizationsEn();
    case 'es':
      return AonwLocalizationsEs();
    case 'fr':
      return AonwLocalizationsFr();
    case 'nl':
      return AonwLocalizationsNl();
    case 'pl':
      return AonwLocalizationsPl();
  }

  throw FlutterError(
    'AonwLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

import 'package:flutter/widgets.dart';
import 'settings.dart';

/// All user-facing UI strings, per language. Terminology mirrors the web
/// app's `i18n/bs.ts` so both clients speak the same "Quivro Bosnian".
class AppStrings {
  const AppStrings({
    required this.tagline,
    required this.madeBy,
    required this.splashTaglines,
    required this.offlineContinuing,
    required this.bootErrorTitle,
    required this.bootErrorBody,
    required this.tryAgain,
    required this.offline,
    required this.online,
    required this._playingAs,
    required this.joinARoom,
    required this.codeHint,
    required this.joining,
    required this.join,
    required this.editNicknameAvatar,
    required this.enterRoomCode,
    required this.roomNotFound,
    required this.gameInProgress,
    required this.couldNotJoin,
    required this.rejoiningRoom,
    required this.cancel,
    required this.chooseNicknameAvatar,
    required this.nickname,
    required this.saving,
    required this.continueLabel,
    required this.enterNickname,
    required this.roomEnded,
    required this.roomClosed,
    required this.connectionLost,
    required this.leaveGameTitle,
    required this.leaveGameBody,
    required this.leave,
    required this.couldNotSendAnswer,
    required this.couldNotUsePowerUp,
    required this.fiftyFifty,
    required this.secondChance,
    required this.doubleIt,
    required this.lockUp,
    required this.couldNotJoinRematch,
    required this._connectionError,
    required this.connecting,
    required this.roundStartedWithoutYou,
    required this.room,
    required this.waitingForHost,
    required this._questionCounter,
    required this.quit,
    required this.tvBadge,
    required this.lockedBadge,
    required this.lookAtTv,
    required this.tapToChange,
    required this.tapToCheck,
    required this.tapToLock,
    required this.lockedGuess,
    required this.lockedOut,
    required this.answersLocked,
    required this.finalLeaderboard,
    required this.winnerPrefix,
    required this.tiedWinners,
    required this._winsShort,
    required this.rematchOptedIn,
    required this.ready,
    required this.joiningRematch,
    required this.playAgain,
    required this.home,
    required this.youBadge,
    required this.language,
    required this.chooseLanguage,
    required this.themeDay,
    required this.themeNight,
    required this.creditsTitle,
    required this.creditsLeadDev,
    required this.creditsQuestionCurator,
    required this.creditsMom,
    required this.close,
    required this.hostBannerTitle,
    required this.hostBannerDescription,
    required this.newsWhatsNew,
    required this.newsPrev,
    required this.newsNext,
    required this.newsGotIt,
    required this.coachTitles,
    required this.coachBodies,
    required this.coachSkip,
    required this._coachStep,
    required this.updateDownloading,
    required this.updateReady,
    required this.updateInstalling,
    required this.updateDownloadFailed,
    required this.updateInstallFailed,
    required this.updateSaveFailed,
    required this.updateDownloadingBody,
    required this.updateReadyBody,
    required this.updateInstallingBody,
    required this.updateDownloadFailedBody,
    required this.updateInstallFailedBody,
    required this.updateSaveFailedBody,
    required this.updateHide,
    required this.updateLater,
    required this.updateRestart,
  });

  // Splash.
  final String tagline;
  final String madeBy;
  final List<String> splashTaglines;
  final String offlineContinuing;
  final String bootErrorTitle;
  final String bootErrorBody;
  final String tryAgain;

  // Connectivity chip.
  final String offline;
  final String online;

  // Home.
  final String _playingAs;
  final String joinARoom;
  final String codeHint;
  final String joining;
  final String join;
  final String editNicknameAvatar;
  final String enterRoomCode;
  final String roomNotFound;
  final String gameInProgress;
  final String couldNotJoin;
  final String rejoiningRoom;

  // Setup.
  final String cancel;
  final String chooseNicknameAvatar;
  final String nickname;
  final String saving;
  final String continueLabel;
  final String enterNickname;

  // Room.
  final String roomEnded;
  final String roomClosed;
  final String connectionLost;
  final String leaveGameTitle;
  final String leaveGameBody;
  final String leave;
  final String couldNotSendAnswer;
  final String couldNotUsePowerUp;
  final String fiftyFifty;
  final String secondChance;
  final String doubleIt;
  final String lockUp;
  final String couldNotJoinRematch;
  final String _connectionError;
  final String connecting;
  final String roundStartedWithoutYou;
  final String room;
  final String waitingForHost;
  final String _questionCounter;
  final String quit;
  final String tvBadge;
  final String lockedBadge;
  final String lookAtTv;
  final String tapToChange;
  final String tapToCheck;
  final String tapToLock;
  final String lockedGuess;
  final String lockedOut;
  final String answersLocked;
  final String finalLeaderboard;
  final String winnerPrefix;
  final String tiedWinners;
  final String _winsShort;
  final String rematchOptedIn;
  final String ready;
  final String joiningRematch;
  final String playAgain;
  final String home;
  final String youBadge;

  // Settings.
  final String language;
  final String chooseLanguage;
  final String themeDay;
  final String themeNight;

  // Credits.
  final String creditsTitle;
  final String creditsLeadDev;
  final String creditsQuestionCurator;
  final String creditsMom;
  final String close;

  // Hosting banner on the home screen.
  final String hostBannerTitle;
  final String hostBannerDescription;
  final String newsWhatsNew;
  final String newsPrev;
  final String newsNext;
  final String newsGotIt;

  // Google Play updates.
  final String updateDownloading;
  final String updateReady;
  final String updateInstalling;
  final String updateDownloadFailed;
  final String updateInstallFailed;
  final String updateSaveFailed;
  final String updateDownloadingBody;
  final String updateReadyBody;
  final String updateInstallingBody;
  final String updateDownloadFailedBody;
  final String updateInstallFailedBody;
  final String updateSaveFailedBody;
  final String updateHide;
  final String updateLater;
  final String updateRestart;

  // First-open home tour.
  final List<String> coachTitles;
  final List<String> coachBodies;
  final String coachSkip;
  final String _coachStep;

  String coachStep(int step) => _coachStep.replaceAll('{n}', '$step');

  String playingAs(String name) => _playingAs.replaceAll('{name}', name);

  String connectionError(Object error) =>
      _connectionError.replaceAll('{error}', '$error');

  String questionCounter(int number, int total) => _questionCounter
      .replaceAll('{n}', '$number')
      .replaceAll('{total}', '$total');

  String winsShort(int wins) => _winsShort.replaceAll('{n}', '$wins');

  static AppStrings forLanguage(AppLanguage language) =>
      language == AppLanguage.bs ? bosnian : english;

  static const english = AppStrings(
    tagline: 'The party quiz game',
    madeBy: 'Made by',
    splashTaglines: [
      'Sharpening pencils…',
      'Shuffling questions…',
      'Warming up the buzzers…',
      'Polishing trophies…',
      'Herding quiz masters…',
      'Counting brain cells…',
    ],
    offlineContinuing: 'No internet — continuing offline',
    bootErrorTitle: 'Something went wrong',
    bootErrorBody: "We couldn't get Quivro started.",
    tryAgain: 'Try again',
    offline: 'Offline',
    online: 'Online',
    playingAs: 'Playing as {name}',
    joinARoom: 'Join a room',
    codeHint: 'CODE',
    joining: 'Joining…',
    join: 'Join',
    editNicknameAvatar: 'Edit nickname & avatar',
    enterRoomCode: 'Enter the room code',
    roomNotFound: 'Room not found. Check the code on the TV.',
    gameInProgress: 'Game already in progress. Wait for the next round.',
    couldNotJoin: 'Could not join. Check your connection.',
    rejoiningRoom: 'Rejoining your room…',
    cancel: 'Cancel',
    chooseNicknameAvatar: 'Choose a nickname & avatar',
    nickname: 'Nickname',
    saving: 'Saving…',
    continueLabel: 'Continue',
    enterNickname: 'Enter a nickname',
    roomEnded: 'This room has ended',
    roomClosed: 'Room closed',
    connectionLost: 'Connection lost',
    leaveGameTitle: 'Leave this game?',
    leaveGameBody: 'You will be removed from the room.',
    leave: 'Leave',
    couldNotSendAnswer: 'Could not send answer',
    couldNotUsePowerUp: 'Could not use power-up',
    fiftyFifty: '50/50',
    secondChance: 'Second Chance',
    doubleIt: 'Double It',
    lockUp: 'Lock Up',
    couldNotJoinRematch: 'Could not join rematch',
    connectionError: 'Connection error: {error}',
    connecting: 'Connecting…',
    roundStartedWithoutYou: 'Round started without you',
    room: 'Room',
    waitingForHost: 'Waiting for the host to start…',
    questionCounter: 'Q {n} / {total}',
    quit: 'Quit',
    tvBadge: 'TV',
    lockedBadge: 'Locked',
    lookAtTv: 'Look at the TV…',
    tapToChange: 'Tap another answer to change',
    tapToCheck: 'Tap an answer to check it',
    tapToLock: 'Tap again to lock it in',
    lockedGuess: 'Answer locked',
    lockedOut: "You can't answer",
    answersLocked: 'Answers locked',
    finalLeaderboard: 'Final leaderboard',
    winnerPrefix: 'Winner: ',
    tiedWinners: 'Tied winners:',
    winsShort: '{n}W',
    rematchOptedIn: "You're in for another round — waiting for the host…",
    ready: 'Ready!',
    joiningRematch: 'Joining…',
    playAgain: 'Play again',
    home: 'Home',
    youBadge: 'YOU',
    language: 'Language',
    chooseLanguage: 'Choose language',
    themeDay: 'Day',
    themeNight: 'Night',
    creditsTitle: 'Team Credits',
    creditsLeadDev: 'Lead Developer',
    creditsQuestionCurator: 'Question editor',
    creditsMom: 'Mom',
    close: 'Close',
    hostBannerTitle: 'Host rooms on',
    hostBannerDescription:
        'Open this website on your PC or laptop to create a room. For the best experience, display the game on the largest screen available.',
    newsWhatsNew: "What's new?",
    newsPrev: 'Previous',
    newsNext: 'Next',
    newsGotIt: 'Got it',
    coachTitles: [
      'Catch up anytime',
      'Make it day or night',
      'Choose your language',
      'Create a room on the big screen',
      "Enter the host's room code",
    ],
    coachBodies: [
      "Tap here to revisit news and discover what's new in Quivro.",
      'Tap here to switch between day and night themes.',
      "Tap here to change Quivro's language.",
      'Open this website on your PC or laptop to create a room. For the best experience, display the game on the largest screen available.',
      'After the host creates a room, type the code shown on their screen here. Then tap Join.',
    ],
    coachSkip: 'Skip',
    coachStep: 'Step {n} of 5',
    updateDownloading: 'Downloading update…',
    updateReady: 'Update ready',
    updateInstalling: 'Installing update…',
    updateDownloadFailed: 'Download interrupted',
    updateInstallFailed: 'Could not install update',
    updateSaveFailed: 'Could not save your settings',
    updateDownloadingBody: 'The update downloads in the background.',
    updateReadyBody: 'Restart Quivro to finish updating.',
    updateInstallingBody: 'Saving your settings and finishing the update.',
    updateDownloadFailedBody: 'Check your connection and try again.',
    updateInstallFailedBody: 'Try restarting the app again.',
    updateSaveFailedBody:
        'Your update is ready. Retry saving before restarting.',
    updateHide: 'Hide update',
    updateLater: 'Later',
    updateRestart: 'Restart',
  );

  static const bosnian = AppStrings(
    tagline: 'Kviz za cijelu ekipu',
    madeBy: 'Napravio',
    splashTaglines: [
      'Oštrimo olovke…',
      'Miješamo pitanja…',
      'Zagrijavamo tastere…',
      'Poliramo pehare…',
      'Skupljamo kvizadžije…',
      'Brojimo moždane ćelije…',
    ],
    offlineContinuing: 'Nema interneta — nastavljamo',
    bootErrorTitle: 'Nešto je pošlo po zlu',
    bootErrorBody: 'Nismo uspjeli pokrenuti Quivro.',
    tryAgain: 'Pokušaj ponovo',
    offline: 'Bez interneta',
    online: 'Povezano',
    playingAs: 'Igraš kao {name}',
    joinARoom: 'Pridruži se sobi',
    codeHint: 'KOD',
    joining: 'Pridruživanje…',
    join: 'Pridruži se',
    editNicknameAvatar: 'Uredi nadimak i avatar',
    enterRoomCode: 'Unesi kod sobe',
    roomNotFound: 'Soba nije pronađena. Provjeri kod na TV-u.',
    gameInProgress: 'Igra je već u toku. Sačekaj sljedeću rundu.',
    couldNotJoin: 'Pridruživanje nije uspjelo. Provjeri konekciju.',
    rejoiningRoom: 'Vraćamo te u sobu…',
    cancel: 'Otkaži',
    chooseNicknameAvatar: 'Odaberi nadimak i avatar',
    nickname: 'Nadimak',
    saving: 'Snimanje…',
    continueLabel: 'Nastavi',
    enterNickname: 'Unesi nadimak',
    roomEnded: 'Ova soba je završena',
    roomClosed: 'Soba je zatvorena',
    connectionLost: 'Veza je prekinuta',
    leaveGameTitle: 'Napustiti igru?',
    leaveGameBody: 'Bit ćeš uklonjen iz sobe.',
    leave: 'Napusti',
    couldNotSendAnswer: 'Slanje odgovora nije uspjelo',
    couldNotUsePowerUp: 'Pojačanje nije iskorišteno',
    fiftyFifty: '50/50',
    secondChance: 'Druga šansa',
    doubleIt: 'Uduplaj',
    lockUp: 'Zaključaj',
    couldNotJoinRematch: 'Prijava za novu rundu nije uspjela',
    connectionError: 'Greška u konekciji: {error}',
    connecting: 'Povezivanje…',
    roundStartedWithoutYou: 'Runda je počela bez tebe',
    room: 'Soba',
    waitingForHost: 'Čeka se da početak runde…',
    questionCounter: 'P {n} / {total}',
    quit: 'Izađi',
    tvBadge: 'TV',
    lockedBadge: 'Zaključano',
    lookAtTv: 'Pogledaj na TV…',
    tapToChange: 'Dodirni drugi odgovor za promjenu',
    tapToCheck: 'Dodirni odgovor da ga provjeriš',
    tapToLock: 'Dodirni ponovo da zaključaš',
    lockedGuess: 'Odgovor je zaključan',
    lockedOut: 'Ne možeš odgovoriti',
    answersLocked: 'Odgovori su zaključani',
    finalLeaderboard: 'Konačna rang lista',
    winnerPrefix: 'Pobjednik: ',
    tiedWinners: 'Neriješeno — pobjednici:',
    winsShort: '{n}P',
    rematchOptedIn: 'Prijavljen si za novu rundu — čeka se početak…',
    ready: 'Spreman!',
    joiningRematch: 'Prijava…',
    playAgain: 'Igraj ponovo',
    home: 'Početna',
    youBadge: 'TI',
    language: 'Jezik',
    chooseLanguage: 'Odaberi jezik',
    themeDay: 'Dan',
    themeNight: 'Noć',
    creditsTitle: 'Tim',
    creditsLeadDev: 'Glavni programer',
    creditsQuestionCurator: 'Urednik pitanja',
    creditsMom: 'Mama',
    close: 'Zatvori',
    hostBannerTitle: 'Kreiraj sobu na',
    hostBannerDescription:
        'Otvori ovu web stranicu na računaru ili laptopu i napravi sobu. Za najbolji doživljaj prikaži igru na što većem ekranu.',
    newsWhatsNew: 'Šta je novo?',
    newsPrev: 'Prethodno',
    newsNext: 'Sljedeće',
    newsGotIt: 'U redu',
    coachTitles: [
      'Novosti su uvijek tu',
      'Odaberi dan ili noć',
      'Odaberi svoj jezik',
      'Napravi sobu na velikom ekranu',
      'Unesi kod sobe',
    ],
    coachBodies: [
      'Dodirni ovdje da ponovo pogledaš novosti i otkriješ šta je novo u Quivru.',
      'Dodirni ovdje da promijeniš dnevnu ili noćnu temu.',
      'Dodirni ovdje da promijeniš jezik Quivra.',
      'Otvori ovu web stranicu na računaru ili laptopu i napravi sobu. Za najbolji doživljaj prikaži igru na što većem ekranu.',
      'Kada se napravi soba, ovdje unesi kod prikazan na ekranu. Zatim dodirni Pridruži se.',
    ],
    coachSkip: 'Preskoči',
    coachStep: 'Korak {n} od 5',
    updateDownloading: 'Preuzimanje ažuriranja…',
    updateReady: 'Ažuriranje je spremno',
    updateInstalling: 'Instaliranje ažuriranja…',
    updateDownloadFailed: 'Preuzimanje je prekinuto',
    updateInstallFailed: 'Ažuriranje nije instalirano',
    updateSaveFailed: 'Postavke nisu sačuvane',
    updateDownloadingBody: 'Ažuriranje se preuzima u pozadini.',
    updateReadyBody: 'Ponovo pokreni Quivro za dovršetak ažuriranja.',
    updateInstallingBody: 'Čuvanje postavki i dovršavanje ažuriranja.',
    updateDownloadFailedBody: 'Provjeri vezu i pokušaj ponovo.',
    updateInstallFailedBody: 'Pokušaj ponovo pokrenuti aplikaciju.',
    updateSaveFailedBody:
        'Ažuriranje je spremno. Pokušaj ponovo sačuvati postavke prije pokretanja.',
    updateHide: 'Sakrij ažuriranje',
    updateLater: 'Kasnije',
    updateRestart: 'Ponovo pokreni',
  );
}

extension StringsX on BuildContext {
  /// Strings for the currently selected language. Reading this also
  /// subscribes the widget to language changes.
  AppStrings get strings => AppStrings.forLanguage(Settings.of(this).language);
}

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get settingsLanguageTitle => 'LANGUAGE';

  @override
  String get languageAutomatic => 'Automatic';

  @override
  String get languageAutomaticHint => 'Uses your phone\'s language';

  @override
  String get menuMisiones => 'Missions';

  @override
  String get menuLogros => 'Achievements';

  @override
  String get menuMundos => 'Worlds';

  @override
  String get menuAcademia => 'Academy';

  @override
  String get menuEstadisticas => 'Stats';

  @override
  String get menuDatos => 'Data';

  @override
  String get menuTienda => 'Shop';

  @override
  String get menuPersonalizar => 'Customize';

  @override
  String get menuEstilo => 'Style';

  @override
  String get menuPerfil => 'Profile';

  @override
  String get menuComenzarAventura => 'START ADVENTURE';

  @override
  String get menuCampanaNivel1 => 'Campaign · Level 1';

  @override
  String get menuReanudar => 'RESUME';

  @override
  String get menuNivelEnProgreso => 'Level in progress';

  @override
  String get menuContinuar => 'CONTINUE';

  @override
  String menuNivel(Object activeRunLevel) {
    return 'Level $activeRunLevel';
  }

  @override
  String get menuCampanaAlDia => '🏆  CAMPAIGN COMPLETE';

  @override
  String get menuNuevosMundosProximamente => 'New worlds · Coming soon';

  @override
  String menuNivelCompletados(Object nextLevel, Object count, Object total) {
    return 'Level $nextLevel  ·  $count / $total completed';
  }

  @override
  String get menuAjustes => 'Settings';

  @override
  String get menuMiPerfil => 'My profile';

  @override
  String get menuSugardoku => 'SUGARDOKU';

  @override
  String get menuSudokuDulce => 'SWEET SUDOKU';

  @override
  String get menuTrofeos => 'TROPHIES';

  @override
  String get menuGratis => 'FREE!';

  @override
  String get menuRuleta => 'Wheel';

  @override
  String get difficultyEligeTuReto => 'CHOOSE YOUR CHALLENGE';

  @override
  String difficultyError(Object err) {
    return 'Error: $err';
  }

  @override
  String get difficultyContinuarPartida => 'CONTINUE GAME';

  @override
  String difficultyErrores(
    Object difficulty,
    Object completionPercent,
    Object timeStr,
    Object mistakes,
  ) {
    return '$difficulty · $completionPercent% · $timeStr · $mistakes mistakes';
  }

  @override
  String get campaignVolverAlInicio => 'BACK TO START';

  @override
  String get campaignSalirDelNivel => 'LEAVE LEVEL';

  @override
  String get campaignGuardaParaSeguirDespues =>
      'Save to pick up later where you left off.\nIf you give up, you lose the level\'s progress.';

  @override
  String get campaignGuardarYSalir => 'SAVE AND EXIT';

  @override
  String get campaignAbandonar => 'GIVE UP';

  @override
  String get campaignSeguirJugando => 'KEEP PLAYING';

  @override
  String campaignNivelPausado(Object level) {
    return 'LEVEL $level PAUSED';
  }

  @override
  String get campaignMundos => 'WORLDS';

  @override
  String campaignNivelesCompletados(Object completedCount, Object totalCount) {
    return '$completedCount/$totalCount levels completed';
  }

  @override
  String get campaignJackpot => 'JACKPOT!';

  @override
  String get campaignRecoger => 'COLLECT';

  @override
  String get campaignCofreDesbloqueado => 'CHEST UNLOCKED!';

  @override
  String get campaignAbrirAhora => 'OPEN NOW';

  @override
  String get campaignMasTarde => 'Later';

  @override
  String get campaignTecnicaDescubierta => 'TECHNIQUE DISCOVERED';

  @override
  String campaignTierTotalseen(int tier, int seen, int length) {
    return 'Tier $tier · $seen/$length';
  }

  @override
  String get campaignFilas => 'ROWS';

  @override
  String campaignCadaFilaTieneLos(Object size) {
    return 'Each row has the numbers 1 to $size with no repeats';
  }

  @override
  String get campaignEnSudokuCadaFila =>
      'In Sudoku, each ROW must contain every number exactly once.\n\nIf you see a repeated number in the same row, it\'s a mistake.';

  @override
  String get campaignColumnas => 'COLUMNS';

  @override
  String campaignCadaColumnaTambienTiene(Object size) {
    return 'Each column also has the numbers 1 to $size with no repeats';
  }

  @override
  String get campaignLoMismoAplicaPara =>
      'The same applies to every COLUMN.\n\nYou can\'t repeat the same number in a column.';

  @override
  String get campaignBloques => 'BOXES';

  @override
  String campaignLosBloquesDeX(Object subgridWidth, Object subgridHeight) {
    return 'The ${subgridWidth}x$subgridHeight boxes too';
  }

  @override
  String campaignCadaBloqueSubgridDebe(Object size) {
    return 'Each BOX (subgrid) must have the numbers 1 to $size with no repeats.\n\nIt\'s the most important rule in Sudoku.';
  }

  @override
  String campaignJefeNivel(Object level) {
    return 'BOSS · LEVEL $level';
  }

  @override
  String get campaignReglasDelCombate => 'BATTLE RULES';

  @override
  String get campaignComenzar => 'START';

  @override
  String campaignRecompensa(Object multiplier) {
    return 'REWARD $multiplier';
  }

  @override
  String campaignHastaXpFichasGemas(Object xp, Object tokens, Object gems) {
    return 'Up to +$xp XP · +$tokens tokens · +$gems gems';
  }

  @override
  String campaignNivel(Object level) {
    return 'LEVEL $level';
  }

  @override
  String campaignJefe(Object label, Object level) {
    return 'BOSS · $label $level';
  }

  @override
  String get campaignProximamente => 'COMING SOON';

  @override
  String get campaignSaltar => 'Skip';

  @override
  String get campaignReintentar => 'RETRY';

  @override
  String get campaignMapa => 'MAP';

  @override
  String get campaignAbrirSiguienteNivel => 'Open next level';

  @override
  String get campaignPlatinar => 'GO PLATINUM';

  @override
  String get campaignJefeDerrotado => 'BOSS DEFEATED';

  @override
  String get campaignPerfecto => 'PERFECT';

  @override
  String campaignNivel2(Object level, Object stageName) {
    return 'Level $level · $stageName';
  }

  @override
  String get campaignNivelSuperado => 'LEVEL CLEARED';

  @override
  String get campaignTodaviaPodesMejorarEste =>
      'You can still improve this level';

  @override
  String get campaignProximo => 'NEXT';

  @override
  String campaignNivel3(Object nextLevel) {
    return 'Level $nextLevel';
  }

  @override
  String campaignCompletado(Object stageName) {
    return '$stageName completed';
  }

  @override
  String campaignCapituloCompletado(Object chapterNumber) {
    return 'CHAPTER $chapterNumber COMPLETED';
  }

  @override
  String campaignMejor(Object filled, Object empty) {
    return 'Best: $filled$empty';
  }

  @override
  String get campaignSinRecompensaNuevaSolo =>
      'No new reward: only the stars you improve pay out';

  @override
  String get campaignGemas => 'GEMS';

  @override
  String get campaignFichas => 'TOKENS';

  @override
  String get campaignXp => 'XP';

  @override
  String campaignXp2(Object xpEarned) {
    return '+$xpEarned XP';
  }

  @override
  String campaignXpParaNivel(Object pct, Object remaining, Object level) {
    return '$pct% · $remaining XP to level $level';
  }

  @override
  String get campaignObjetivoPerdido => 'GOAL MISSED';

  @override
  String get campaignTiempo => 'Time';

  @override
  String get campaignSinErrores => 'No mistakes';

  @override
  String get campaignSinAyudas => 'No hints';

  @override
  String get campaignSinReinicios => 'No restarts';

  @override
  String get campaignSinContinuar => 'No continues';

  @override
  String get campaignReintentaParaConseguirPlatino => 'Retry to earn PLATINUM';

  @override
  String get campaignErrores => 'Mistakes';

  @override
  String get campaignAyudas => 'Hints';

  @override
  String get campaignPlatinado => 'PLATINUM';

  @override
  String get campaignJuga => 'PLAY!';

  @override
  String get campaignMundoCompletado => 'WORLD COMPLETED';

  @override
  String get campaignJugar => 'PLAY';

  @override
  String campaignNiveles(Object done, Object levelCount) {
    return '$done/$levelCount levels';
  }

  @override
  String get challengeCargandoDesafioDiario => 'Loading daily challenge…';

  @override
  String get challengeDesafioDiario => 'DAILY CHALLENGE';

  @override
  String get challengeDesafioCompletado => 'Challenge completed!';

  @override
  String get challengeMananaTeEsperaUn => 'A new board awaits you tomorrow.';

  @override
  String get challengeVolverAlMenu => 'BACK TO MENU';

  @override
  String get challengeRachaDiaria => 'DAILY STREAK';

  @override
  String challengeDia(Object streak) {
    return 'DAY $streak';
  }

  @override
  String challengeDiaConsecutivo(int streak) {
    String _temp0 = intl.Intl.pluralLogic(
      streak,
      locale: localeName,
      other: '$streak days in a row',
      one: '$streak day in a row',
    );
    return '$_temp0';
  }

  @override
  String challengeMejorRacha(Object bestStreak) {
    return 'Best streak: $bestStreak';
  }

  @override
  String challengePara(Object currentStreak, Object label) {
    return '$currentStreak for $label';
  }

  @override
  String get challengeCadaProtectorCubre1 =>
      'Each shield covers 1 day without playing and is used automatically';

  @override
  String get challengeProtectores => 'SHIELDS';

  @override
  String challengeSinBonusActivosLlega(Object days, Object what) {
    return 'No active bonuses: reach $days days to earn $what';
  }

  @override
  String get challengeBonusActivos => 'ACTIVE BONUSES';

  @override
  String challengeGemas(Object round) {
    return 'Gems +$round %';
  }

  @override
  String challengeXp(Object round) {
    return 'XP +$round %';
  }

  @override
  String get challengeHitoDeLaRacha => 'DAILY STREAK MILESTONE';

  @override
  String challengeRachaDeDias(Object days) {
    return '$days-DAY STREAK!';
  }

  @override
  String get challengeRecibiste => 'You received';

  @override
  String get challengeGenial => 'AWESOME!';

  @override
  String get challengeRecompensasDeLaRacha => 'DAILY STREAK REWARDS';

  @override
  String challengeDias(Object days) {
    return '$days days';
  }

  @override
  String challengeEnD(Object daysLeft) {
    return 'In $daysLeft d';
  }

  @override
  String get challengeProximoHito => 'NEXT MILESTONE';

  @override
  String get challengeCompletasteTodosLosHitos =>
      'You completed every daily streak milestone';

  @override
  String get challengeRecuperarDesafio => 'RECOVER CHALLENGE';

  @override
  String get challengePuedesVolverAJugar =>
      'You can replay this missed daily challenge.';

  @override
  String get challengeCancelar => 'CANCEL';

  @override
  String get challengeCerrar => 'Close';

  @override
  String get cosmeticsPersonalizar => 'CUSTOMIZE';

  @override
  String get cosmeticsComunes => 'COMMON';

  @override
  String get cosmeticsRaros => 'RARE';

  @override
  String get cosmeticsEpicos => 'EPIC';

  @override
  String get cosmeticsLegendarios => 'LEGENDARY';

  @override
  String get cosmeticsMiticos => 'MYTHIC';

  @override
  String cosmeticsSeDesbloqueaEnNivel(Object unlockLevel) {
    return 'Unlocks at level $unlockLevel';
  }

  @override
  String get cosmeticsSinFondo => 'No background';

  @override
  String get cosmeticsFondosDePantalla => 'WALLPAPERS';

  @override
  String get cosmeticsActivo => 'ACTIVE';

  @override
  String get cosmeticsTocaParaMasInfo => 'TAP FOR MORE INFO';

  @override
  String get cosmeticsPaletasDeColor => 'COLOR PALETTES';

  @override
  String get cosmeticsActiva => 'ACTIVE';

  @override
  String cosmeticsEspeciales(Object earned, Object length) {
    return 'SPECIAL  $earned / $length';
  }

  @override
  String get economyComprar => 'BUY';

  @override
  String get economyAhoraNo => 'Not now';

  @override
  String get economyCasiLoTienes => 'ALMOST THERE!';

  @override
  String get economyGanarEnLaRuleta => 'WIN ON THE WHEEL';

  @override
  String get economyPacks => 'PACKS';

  @override
  String get economyGemasYFichas => 'GEMS AND TOKENS';

  @override
  String get economyColecciones => 'COLLECTIONS';

  @override
  String get economyFondosPremium => 'PREMIUM BACKGROUNDS';

  @override
  String get economyMarcosPremium => 'PREMIUM FRAMES';

  @override
  String get economyAvatares => 'AVATARS';

  @override
  String get economyMarcosDeAvatar => 'AVATAR FRAMES';

  @override
  String get economyConsumibles => 'CONSUMABLES';

  @override
  String get economyProtectoresDeRacha => 'STREAK SHIELDS';

  @override
  String get economyConsumiblesPremium => 'PREMIUM CONSUMABLES';

  @override
  String get economyDestacados => 'FEATURED';

  @override
  String get economySets => 'SETS';

  @override
  String get economyEstilo => 'STYLE';

  @override
  String get economyObjetos => 'ITEMS';

  @override
  String get economyUsar => 'USE';

  @override
  String get economyEquipado => 'Equipped!';

  @override
  String get economyLleno => 'FULL';

  @override
  String get economyOfertasDelDia => 'DAILY DEALS';

  @override
  String economyCambianEnHMin(Object inHours, Object inMinutes) {
    return 'Refresh in $inHours h $inMinutes min';
  }

  @override
  String get economyTuyo => 'YOURS!';

  @override
  String get economyLasComprasConDinero =>
      'Real-money purchases are not active yet';

  @override
  String get economyMiMochila => 'MY BACKPACK';

  @override
  String economyAhorras(Object saved) {
    return 'YOU SAVE $saved %';
  }

  @override
  String get economyPropiedad => 'OWNED';

  @override
  String get economyTienda => 'SHOP';

  @override
  String get gameDerrota => 'DEFEAT';

  @override
  String get gameLlegasteAlMaximoDe =>
      'You reached the maximum number of mistakes.\nNext time!';

  @override
  String get gameMenu => 'MENU';

  @override
  String get gameAutoCompletar => 'AUTO-COMPLETE';

  @override
  String gameNivel(Object level) {
    return 'LEVEL $level';
  }

  @override
  String gameXp(Object earnedXp) {
    return '+$earnedXp XP';
  }

  @override
  String gameXp2(Object currentXp, Object xpForNext) {
    return '$currentXp / $xpForNext XP';
  }

  @override
  String get gameResultado => 'RESULT';

  @override
  String get gameHeatmap => 'HEATMAP';

  @override
  String get gameDeshacer => 'UNDO';

  @override
  String get gameBorrar => 'ERASE';

  @override
  String get gameSinPistas => 'NO HINTS';

  @override
  String get gameSeleccionaUnaCasilla => 'Select a cell';

  @override
  String get gameLlegasteAlLimiteDe =>
      'You reached the hint limit for this game';

  @override
  String get gamePausa => 'PAUSE';

  @override
  String gameJefeNoSePueden(Object boss, Object what) {
    return 'Boss $boss: $what can\'t be used on this level';
  }

  @override
  String get gameNoTeQuedanPistas => 'You have no hints left.';

  @override
  String get gameSinNotasAvanzadas => 'NO ADVANCED NOTES';

  @override
  String get gameNoTeQuedanNotas =>
      'You have no advanced notes left.\nBuy more in the shop.';

  @override
  String get gameSalir => 'Exit';

  @override
  String get gameRevivir => 'REVIVE?';

  @override
  String get gameNoGracias => 'NO, THANKS';

  @override
  String get gameRecompensas => 'REWARDS';

  @override
  String gamePartidaPerfectaGemasY(int round, int gamePerfectBonusTokens) {
    String _temp0 = intl.Intl.pluralLogic(
      gamePerfectBonusTokens,
      locale: localeName,
      other: '$gamePerfectBonusTokens tokens',
      one: '1 token',
    );
    return 'Perfect game: +$round% gems and +$_temp0';
  }

  @override
  String gameNivel2(Object level) {
    return 'LEVEL $level!';
  }

  @override
  String gameDesbloqueaste(Object name, Object label) {
    return 'Unlocked: $name ($label)';
  }

  @override
  String gameMision(Object title) {
    return 'Mission: $title';
  }

  @override
  String get gameTableroCompletado => 'Board completed!';

  @override
  String get learningVolver => 'Back';

  @override
  String learningTecnicasDominadas(Object completed, Object total) {
    return '$completed / $total techniques mastered';
  }

  @override
  String learningXp(Object xp) {
    return '+$xp XP';
  }

  @override
  String get learningRepeticionDePracticaSin => 'Practice repeat — no extra XP';

  @override
  String get learningVolverALaAcademia => 'BACK TO THE ACADEMY';

  @override
  String get learningLeccionNoEncontrada => 'Lesson not found';

  @override
  String get learningVerDemostracion => 'WATCH DEMO';

  @override
  String learningDemostracion(int demoStep, int length) {
    return 'DEMO · $demoStep/$length';
  }

  @override
  String get learningAnterior => 'PREVIOUS';

  @override
  String get learningNoHayEjerciciosDisponibles => 'No exercises available';

  @override
  String get learningPractica => 'PRACTICE';

  @override
  String get learningConfirmar => 'CONFIRM';

  @override
  String get learningIntentarDeNuevo => 'TRY AGAIN';

  @override
  String get notificationsTeAvisamos => 'SHALL WE REMIND YOU?';

  @override
  String get notificationsPocosAvisosNuncaMas =>
      'Just a few reminders, never more than two a day. You can change this in Settings.';

  @override
  String get notificationsActivar => 'TURN ON';

  @override
  String get onboardingDesbloqueado => 'UNLOCKED';

  @override
  String get onboardingVolver => 'BACK';

  @override
  String get onboardingNuevosDesafiosDesbloqueados => 'New challenges unlocked';

  @override
  String get onboardingDesafioDiario => 'Daily Challenge';

  @override
  String get onboardingPersonalizacion => 'Customization';

  @override
  String get onboardingTutorialCompletado => 'TUTORIAL COMPLETED!';

  @override
  String get onboardingHasGanado => 'You earned:';

  @override
  String get onboardingT100Gemas => '100 GEMS';

  @override
  String get onboardingT25Fichas => '25 Tokens';

  @override
  String get onboardingFondoHorizonteCelestial =>
      'Background: Celestial Horizon';

  @override
  String get onboardingInsigniaIniciado => 'Badge: Beginner';

  @override
  String get onboardingIrAlInicio => 'GO TO START';

  @override
  String get onboardingBienvenido => 'WELCOME!';

  @override
  String get onboardingTocaParaSeguir => 'Tap to continue';

  @override
  String get onboardingColocaUnNumero => 'Place a number';

  @override
  String get onboardingTocaUnaCeldaVacia =>
      'Tap an empty cell,\nthen the number on the keypad.';

  @override
  String get onboardingFilasYColumnas => 'Rows and columns';

  @override
  String get onboardingCadaNumeroApareceUna =>
      'Each number appears\nonce per row and column.';

  @override
  String get onboardingBloques => 'Boxes';

  @override
  String get onboardingTambienUnaVezPor => 'Also once per\n2×2 box.';

  @override
  String get onboardingNotas => 'Notes';

  @override
  String get onboardingUsaNotasParaMarcar =>
      'Use notes to mark\npossible candidates.';

  @override
  String get onboardingFlujoCompleto => 'Full flow';

  @override
  String get onboardingCombinaTodoNotasFilas =>
      'Combine it all:\nnotes, rows, boxes.';

  @override
  String get profilePerfil => 'PROFILE';

  @override
  String profileError(Object e) {
    return 'Error: $e';
  }

  @override
  String profileNivel(Object level) {
    return 'LEVEL $level';
  }

  @override
  String profileXpTotal(Object totalXp) {
    return '$totalXp XP total';
  }

  @override
  String profileXp(Object currentXp, Object xpForNext) {
    return '$currentXp / $xpForNext XP';
  }

  @override
  String get profileEstadisticas => 'STATS';

  @override
  String get profileProgresion => 'PROGRESSION';

  @override
  String get profileVictoriasEnClasicoY =>
      'Wins in classic and daily challenge';

  @override
  String get progressionMisiones => 'MISSIONS';

  @override
  String get progressionNoHayMisionesHoy => 'No missions today';

  @override
  String get progressionVuelveMananaParaNuevos =>
      'Come back tomorrow for new challenges.';

  @override
  String get progressionMisionesDiarias => 'DAILY MISSIONS';

  @override
  String get progressionCompletaDesafiosParaGanar =>
      'Complete challenges to earn XP, gems and tokens';

  @override
  String progressionDeCompletadas(Object done, Object total) {
    return '$done of $total completed';
  }

  @override
  String get progressionCompletada => 'COMPLETED!';

  @override
  String progressionXp(Object xp) {
    return '+$xp XP';
  }

  @override
  String rewardsMasEnTuArmario(Object length) {
    return '+$length more in your wardrobe';
  }

  @override
  String get settingsModoDeAsistencia => 'ASSIST MODE';

  @override
  String get settingsElBonoUsaEl =>
      'The bonus uses the easiest mode you had during the game. In the campaign, the level\'s rules apply.';

  @override
  String get settingsSonidoYVibracion => 'SOUND AND VIBRATION';

  @override
  String get settingsSonido => 'Sound';

  @override
  String get settingsEfectosAlJugar => 'Effects while playing';

  @override
  String get settingsMusica => 'Music';

  @override
  String get settingsMelodiasDelMenuY => 'Menu and in-game melodies';

  @override
  String get settingsVibrarAlError => 'Vibrate on mistake';

  @override
  String get settingsTableroYAyudas => 'BOARD AND HELP';

  @override
  String get settingsResaltarRegionSeleccionada => 'Highlight selected region';

  @override
  String get settingsIluminarFilaColumnaY =>
      'Light up the row, column and box of the active cell';

  @override
  String get settingsResaltarIguales => 'Highlight matches';

  @override
  String get settingsIluminarTodasLasCeldas =>
      'Light up every cell with the same number';

  @override
  String get settingsAnimacionesTablero => 'Board animations';

  @override
  String get settingsEfectosVisualesAlCompletar =>
      'Visual effects when completing rows, columns and boxes';

  @override
  String get settingsSubcuadrosIntensos => 'Bold boxes';

  @override
  String get settingsMayorContrasteEnBordes =>
      'Higher contrast on box borders for better legibility';

  @override
  String get settingsMostrarAutocompletar => 'Show auto-complete';

  @override
  String get settingsBotonParaCompletarAutomaticamente =>
      'Button to automatically fill in the remaining cells';

  @override
  String get settingsAutoCandidatos => 'Auto candidates';

  @override
  String get settingsConLasNotasAvanzadas =>
      'With advanced notes on, it keeps them up to date';

  @override
  String get settingsDatos => 'DATA';

  @override
  String get settingsResetTablerosJugados => 'Reset played boards';

  @override
  String get settingsPermiteVolverAJugar =>
      'Lets you replay boards you already completed';

  @override
  String get settingsResetearHistorialDeTableros => 'Reset board history';

  @override
  String get settingsSeBorraraElRegistro =>
      'The record of played boards will be deleted. Stats won\'t change.';

  @override
  String get settingsHistorialDeTablerosReseteado => 'Board history reset';

  @override
  String get settingsResetDeEstadisticas => 'Reset stats';

  @override
  String get settingsBorraTablerosJugadosEstadisticas =>
      'Deletes played boards, stats and game cache';

  @override
  String get settingsResetearEstadisticas => 'Reset stats';

  @override
  String get settingsSeBorraranEstadisticasY =>
      'Stats and played boards will be deleted. Your level, coins and purchases are kept. This can\'t be undone.';

  @override
  String get settingsEstadisticasReseteadas => 'Stats reset';

  @override
  String get settingsAvisos => 'REMINDERS';

  @override
  String get settingsRecordatorios => 'Reminders';

  @override
  String get settingsPocosAvisosNuncaMas =>
      'Just a few, never more than two a day';

  @override
  String get settingsGiroGratisDeLa => 'Free wheel spin';

  @override
  String get settingsCuandoVuelveAEstar => 'When it\'s available again';

  @override
  String get settingsDesafioDiario => 'Daily challenge';

  @override
  String get settingsSiTodaviaNoHas => 'If you haven\'t won yet today';

  @override
  String get settingsRachaEnRiesgo => 'Streak at risk';

  @override
  String get settingsAntesDeQueSe => 'Before the day runs out';

  @override
  String get settingsLegalYAyuda => 'LEGAL AND HELP';

  @override
  String get settingsPoliticaDePrivacidad => 'Privacy policy';

  @override
  String get settingsQueDatosUsaEl => 'What data the game uses and your rights';

  @override
  String get settingsTerminosDeUso => 'Terms of use';

  @override
  String get settingsReglasDelJuegoY => 'Game rules and virtual currencies';

  @override
  String get settingsProbabilidades => 'Odds';

  @override
  String get settingsQuePuedeSalirEn =>
      'What can come out of the wheel and chests';

  @override
  String get settingsComprasYReembolsos => 'Purchases and refunds';

  @override
  String get settingsPagosRetractoYReversion =>
      'Payments, withdrawal and reversal';

  @override
  String get settingsAnuncios => 'Ads';

  @override
  String get settingsAnunciosConRecompensaY => 'Rewarded ads and your choice';

  @override
  String get settingsLicencias => 'Licenses';

  @override
  String get settingsFuentesYBibliotecasDe => 'Third-party fonts and libraries';

  @override
  String settingsContacto(Object appName, Object version, Object contact) {
    return '$appName $version · Contact: $contact';
  }

  @override
  String get settingsAjustes => 'SETTINGS';

  @override
  String get settingsCancelar => 'Cancel';

  @override
  String get settingsContinuar => 'Continue';

  @override
  String get settingsClasico => 'Classic';

  @override
  String get settingsCasual => 'Casual';

  @override
  String get settingsExperto => 'Expert';

  @override
  String get settingsExtremo => 'Extreme';

  @override
  String get settingsIntensidad => 'Intensity';

  @override
  String get statsLogros => 'ACHIEVEMENTS';

  @override
  String statsError(Object e) {
    return 'Error: $e';
  }

  @override
  String get statsPartidasJugadas => 'Games played';

  @override
  String get statsPartidasIniciadas => 'Games started';

  @override
  String get statsVictorias => 'Wins';

  @override
  String get statsDerrotas => 'Defeats';

  @override
  String get statsAbandonadas => 'Abandoned';

  @override
  String get statsVictorias2 => 'Win %';

  @override
  String get statsTiempoTotalJugado => 'Total time played';

  @override
  String get statsMejorTiempoGlobal => 'Best overall time';

  @override
  String get statsRachaActual => 'Current streak';

  @override
  String get statsRachaMaxima => 'Longest streak';

  @override
  String get statsVictoriasConPistas => 'Wins with hints';

  @override
  String get statsVictoriasPerfectas => 'Perfect wins';

  @override
  String get statsCompletadasConAutocomplete => 'Completed with auto-complete';

  @override
  String get statsCompletadasConPistas => 'Completed with hints';

  @override
  String get statsTotalPistasUsadas => 'Total hints used';

  @override
  String get statsComboMaximo => 'Max combo';

  @override
  String get statsNotasUsadas => 'Notes used';

  @override
  String get statsResetEstadisticas => 'RESET STATS';

  @override
  String get statsResetearEstadisticas => 'Reset stats';

  @override
  String get statsSeBorraranTodasLas => 'All stats will be deleted.';

  @override
  String get statsResetear => 'Reset';

  @override
  String get statsCompletaLosRequisitosPara =>
      'Meet the requirements to unlock';

  @override
  String statsVictoriasEn(Object sourceDifficulty) {
    return 'wins on $sourceDifficulty';
  }

  @override
  String get statsMejorTiempo => 'Best time';

  @override
  String get statsTiempoTotal => 'Total time';

  @override
  String get statsTiempoPromedio => 'Average time';

  @override
  String get statsPistasUsadas => 'Hints used';

  @override
  String get statsAutocomplete => 'Auto-complete';

  @override
  String get statsConPistas => 'With hints';

  @override
  String get statsProgresoDesbloqueoSiguiente => 'Next unlock progress';

  @override
  String get statsProgresoDeDesbloqueo => 'UNLOCK PROGRESS';

  @override
  String get statsRachaDiaria => 'Daily streak';

  @override
  String get statsMejorRachaDiaria => 'Best daily streak';

  @override
  String get statsErroresTotales => 'Total mistakes';

  @override
  String get statsPerfectas => 'Perfect';

  @override
  String get statsProgreso => 'PROGRESS';

  @override
  String get statsCompletados => 'Completed';

  @override
  String get statsEstrellas => 'Stars';

  @override
  String get statsPlatinados => 'Platinum (★★★)';

  @override
  String get statsCompletado => '% Completed';

  @override
  String get statsBatalla => 'BATTLE';

  @override
  String get statsJefesDerrotados => 'Bosses Defeated';

  @override
  String get statsJefesPerfectos => 'Perfect Bosses';

  @override
  String get statsRachaActual2 => 'Current Streak';

  @override
  String get statsMejorRacha => 'Best Streak';

  @override
  String get statsErroresTotales2 => 'Total Mistakes';

  @override
  String get statsStatsBossGuardadas => 'Boss Stats (saved)';

  @override
  String get statsCampana => 'CAMPAIGN';

  @override
  String statsNivelesCompletados(Object completed, Object totalLevels) {
    return '$completed / $totalLevels levels completed';
  }

  @override
  String get statsTokens => 'Tokens';

  @override
  String get statsGemas => 'Gems';

  @override
  String get wheelNoTienesGirosDisponibles =>
      'You have no spins available. Come back tomorrow.';

  @override
  String get wheelRuletaDeLaSuerte => 'LUCKY WHEEL';

  @override
  String get wheelX2ActivoTuProximo =>
      '✨ x2 ACTIVE: your next prize is doubled';

  @override
  String get wheelRuleta => 'WHEEL';

  @override
  String get wheelSinConexion => 'No connection';

  @override
  String wheelLimiteGirosAlmacenadosUsa(Object wheelMaxStoredSpins) {
    return 'Limit: $wheelMaxStoredSpins stored spins. Use some before buying more.';
  }

  @override
  String get wheelX2ActivoTuProximo2 =>
      '✨ x2 ACTIVE · your next prize is doubled';

  @override
  String get wheelVerAnuncio => 'Watch ad';

  @override
  String get wheelT1Giro => '+1 spin';

  @override
  String get wheelComprarGiros => 'Buy spins';

  @override
  String wheelXActivo(Object shownMultiplier) {
    return '✨ x$shownMultiplier ACTIVE';
  }

  @override
  String get wheelTuProximoPremioSe => 'Your next prize is doubled';

  @override
  String get wheelComprarConFichas => 'BUY WITH TOKENS';

  @override
  String wheelGiro(int spins) {
    String _temp0 = intl.Intl.pluralLogic(
      spins,
      locale: localeName,
      other: '+$spins spins',
      one: '+1 spin',
    );
    return '$_temp0';
  }

  @override
  String wheelAhorras(Object saving) {
    return 'You save $saving%';
  }

  @override
  String get wheelSinTiradas => 'NO SPINS';

  @override
  String get sharedPartidaGuardada => 'SAVED GAME';

  @override
  String sharedTienesUnaPartidaGuardada(String mode) {
    return 'You have a saved game in $mode.';
  }

  @override
  String get sharedPartidaEncontrada => 'GAME FOUND';

  @override
  String sharedTienesUnaPartidaSin(String mode) {
    return 'You have an unfinished game in $mode.';
  }

  @override
  String get sharedSalirDePartida => 'LEAVE GAME';

  @override
  String get sharedProgreso => 'Progress';

  @override
  String get sharedPistas => 'Hints';

  @override
  String get sharedPuedesGuardarTuProgreso =>
      'You can save your progress before leaving';

  @override
  String get sharedGuardarPartida => 'SAVE GAME';

  @override
  String get sharedContinuarJugando => 'KEEP PLAYING';

  @override
  String get sharedNuevaPartida => 'NEW GAME';

  @override
  String get sharedReiniciar => 'RESTART';

  @override
  String get sharedSalir => 'EXIT';

  @override
  String get sharedPartidaGuardadaDetectada => 'SAVED GAME DETECTED';

  @override
  String get sharedTienesUnaPartidaGuardada2 =>
      'You have a saved game in progress';

  @override
  String get sharedEmpezarNueva => 'START NEW';

  @override
  String get campaignProximamente2 => 'Coming soon';

  @override
  String get campaignCompletaElMundoAnterior => 'Complete the previous world';

  @override
  String get campaignCofreListo => '🎁 Chest ready!';

  @override
  String campaignCofres(Object opened, Object length) {
    return '🎁 $opened/$length chests';
  }

  @override
  String get campaignCofrePequeno => 'Small chest';

  @override
  String get campaignCofreDelMundo => 'World chest';

  @override
  String get campaignCofreDeJefe => 'Boss chest';

  @override
  String get campaignCofreDeLaCorona => 'Crown chest!';

  @override
  String get campaignAJugar => 'LET\'S PLAY!';

  @override
  String get campaignSiguiente => 'NEXT';

  @override
  String campaignJefe2(Object bossLabel) {
    return 'BOSS · $bossLabel';
  }

  @override
  String get campaignPistasInventarioLleno => 'Hints: inventory full';

  @override
  String get campaignNotasAvanzadasInventarioLleno =>
      'Advanced notes: inventory full';

  @override
  String get campaignToca3Veces => 'Tap 3 times!';

  @override
  String get campaignToca2VecesMas => 'Tap 2 more times!';

  @override
  String get campaignUnaMas => 'One more!';

  @override
  String get campaignTocaParaSeguir => 'Tap to continue';

  @override
  String get campaignVolverAlMapa => 'BACK TO MAP';

  @override
  String get campaignSiguienteNivel => 'NEXT LEVEL';

  @override
  String get campaignMiniSudoku => 'Mini Sudoku';

  @override
  String get campaignSudoku66 => 'Sudoku 6×6';

  @override
  String get campaignSudoku88 => 'Sudoku 8×8';

  @override
  String get campaignSudokuClasico => 'Classic Sudoku';

  @override
  String get campaignAbriTuCofre => 'Open your chest!';

  @override
  String get campaignFalta1Nivel => '1 level to go!';

  @override
  String campaignFaltanNiveles(Object left) {
    return '$left levels to go!';
  }

  @override
  String get campaignAbierto => 'OPEN';

  @override
  String get campaignAbrir => 'OPEN!';

  @override
  String get campaignFalta1 => '1 TO GO!';

  @override
  String campaignFaltan(Object left) {
    return '$left TO GO!';
  }

  @override
  String get campaignGranCofre => 'GRAND CHEST';

  @override
  String get campaignCofre => 'CHEST';

  @override
  String challengeRachaDiariaHoyYa(Object days) {
    return 'Daily streak: $days. You already scored today';
  }

  @override
  String get challengeRacha => 'STREAK';

  @override
  String get challengeFalta1Dia => '1 day to go';

  @override
  String challengeFaltanDias(Object daysLeft) {
    return '$daysLeft days to go';
  }

  @override
  String challengeProtectorDeRachaUsado(Object remaining) {
    return 'Streak shield used! You have $remaining left.';
  }

  @override
  String get challengePerdisteTuRachaDiaria =>
      'You lost your daily streak! You didn\'t have enough shields.';

  @override
  String challengeFaltanDias2(Object left) {
    return '$left days to go';
  }

  @override
  String challengeDias3(Object previousDays) {
    return '$previousDays days';
  }

  @override
  String get challengeInicio => 'Start';

  @override
  String get challengeGratisHoy => 'FREE TODAY';

  @override
  String challengeFichas(Object recoveryTokenCost) {
    return '$recoveryTokenCost TOKENS';
  }

  @override
  String cosmeticsSeDesbloqueaEnEl(Object name, Object level) {
    return '$name unlocks at level $level';
  }

  @override
  String cosmeticsSeEncuentraEnLos(Object name) {
    return '$name can be found in chests';
  }

  @override
  String cosmeticsEsUnSecreto(Object label) {
    return 'It\'s a secret… $label';
  }

  @override
  String get cosmeticsConseguido => 'Got it!';

  @override
  String get difficultyLocked => 'Locked';

  @override
  String economyTeFaltanGemas(Object missing) {
    return 'You need $missing more gems';
  }

  @override
  String economyTeQuedaranGemas(Object price) {
    return 'You\'ll have $price gems left';
  }

  @override
  String get economyComprarPronto => 'BUY · SOON';

  @override
  String economyTienes(
    Object quantity,
    Object item,
    Object newCount,
    Object cap,
  ) {
    return '+$quantity $item · you have $newCount/$cap';
  }

  @override
  String economyAnadidoATuInventario(Object name) {
    return '$name added to your inventory!';
  }

  @override
  String get economyFondo => 'Background';

  @override
  String get economyMarco => 'Frame';

  @override
  String get gameVictoriaPerfecta => 'PERFECT VICTORY!';

  @override
  String get gameVictoria => 'VICTORY';

  @override
  String get gameSuperado => 'CLEARED!';

  @override
  String get gameCompletado => 'COMPLETED';

  @override
  String get gameSinErroresSinPistas => 'No mistakes, no hints';

  @override
  String get gameCompletadoConPistas => 'Completed with hints';

  @override
  String get gameLoLograsteAPesar => 'You made it despite the mistakes!';

  @override
  String get gameCompletadoConAutoComplete => 'Completed with auto-complete';

  @override
  String get gameSudokuResuelto => 'Sudoku solved';

  @override
  String get gameSinErroresNiPistas => 'No mistakes or hints';

  @override
  String get gameDentroDelTiempoObjetivo => 'Within the target time';

  @override
  String get gameVelocidad => 'Speed';

  @override
  String get gameCombo => 'Combo';

  @override
  String get gameAutoComplete => 'Auto-complete';

  @override
  String get gameSi => 'Yes';

  @override
  String get gameNo => 'No';

  @override
  String get gamePistaIlim => 'UNLIM. HINT';

  @override
  String get gameSinNotas => 'NO NOTES';

  @override
  String get gameLapiz => 'PENCIL';

  @override
  String get gameNotas => 'NOTES+';

  @override
  String get gameEscudoOn => 'SHIELD ON';

  @override
  String gameEscudo(Object shieldStock) {
    return 'SHIELD $shieldStock';
  }

  @override
  String get gameCongelado => 'FROZEN';

  @override
  String gameCongelar(Object freezeStock) {
    return 'FREEZE $freezeStock';
  }

  @override
  String get gameSeguiEstaPartidaDonde =>
      'Pick this game up where you left off.';

  @override
  String gameNoTeQuedanCompra(Object gems) {
    return 'You have none left. Buy one and keep playing. You have $gems gems.';
  }

  @override
  String gameRevivir2(Object stock) {
    return 'REVIVE ($stock)';
  }

  @override
  String gameComprarYRevivir(Object price) {
    return 'BUY AND REVIVE · $price';
  }

  @override
  String gameGemasX(String multiplier) {
    return ' · gems x$multiplier';
  }

  @override
  String get learningTecnicaDominada => 'Technique Mastered!';

  @override
  String get learningTecnicaPracticada => 'Technique Practiced';

  @override
  String get learningIrALaPractica => 'GO TO PRACTICE';

  @override
  String get learningCorrecto => 'Correct!';

  @override
  String get learningIncorrecto => 'Incorrect';

  @override
  String get menuRuletaTienesUnGiro => 'Wheel: you have a free spin';

  @override
  String get rewardsNuevoDesbloqueo => 'NEW UNLOCK!';

  @override
  String rewardsDesbloqueos(Object length) {
    return '$length UNLOCKS!';
  }

  @override
  String get rewardsEquipado => 'EQUIPPED';

  @override
  String get rewardsEquipar => 'EQUIP';

  @override
  String get settingsEsteDispositivoNoTiene =>
      'This device has no vibration motor';

  @override
  String get settingsErroresIlimitadosYPistas =>
      'Unlimited mistakes and hints. With 6 or more mistakes, gems and tokens are halved.';

  @override
  String get settingsMaximo3ErroresCon =>
      'Max 3 mistakes, with hints and auto-complete. Normal reward.';

  @override
  String get settingsT3ErroresSinPistas =>
      '3 mistakes, no hints, auto-complete or vibration. Bonus: +10 % XP.';

  @override
  String get settingsT1VidaSinPausa =>
      '1 life, no pause, hints or auto-complete. Bonus: +25 % XP and +20 % gems.';

  @override
  String get statsSigueJugandoParaDescubrir =>
      'Keep playing to discover this achievement...';

  @override
  String get statsMitico => 'MYTHIC';

  @override
  String statsGanaMasEn(Object current, Object sourceDifficulty) {
    return 'Win $current more on $sourceDifficulty';
  }

  @override
  String get wheelGiraParaGanar => 'Spin to win!';

  @override
  String get wheelYaGirasteHoy => 'You already spun today';

  @override
  String get wheelGirando => 'SPINNING...';

  @override
  String get wheelGirar => '🎡 SPIN';

  @override
  String get wheelListo => '✅ DONE';

  @override
  String get wheelAceptar => 'OK';

  @override
  String get wheelRecompensa => 'REWARD';

  @override
  String get wheelBuenPremio => 'NICE PRIZE';

  @override
  String get wheelPremioRaro => 'RARE PRIZE';

  @override
  String get wheelCasi => 'SO CLOSE!';

  @override
  String get wheelRecoger => 'COLLECT!';

  @override
  String get wheelGirar2 => 'SPIN!';

  @override
  String get campaignCadaIntentoMejoraTu => 'Every attempt improves your route';

  @override
  String get campaignLas3EstrellasSiguen =>
      'The 3 stars are still up for grabs';

  @override
  String get campaignVuelvePorElPlatino => 'Come back for the platinum';

  @override
  String get campaignLaPracticaLlevaA => 'Practice makes perfect';

  @override
  String get campaignSeguiMejorandoNivelPor => 'Keep improving, level by level';

  @override
  String get campaignElProximoIntentoSera =>
      'Your next attempt will be the best';

  @override
  String get campaignNuevoNivel => 'New level';

  @override
  String campaignNiveles2(Object done, Object levelCount, Object stars) {
    return '$done/$levelCount levels · $stars ⭐';
  }

  @override
  String campaignErroresIntentos(
    Object timeStr,
    Object bestMistakes,
    Object attempts,
  ) {
    return '$timeStr · $bestMistakes mistakes · $attempts attempts';
  }

  @override
  String campaignSinJugarHastaXp(Object xp) {
    return 'Not played · up to +$xp XP';
  }

  @override
  String campaignIntentos(Object attempts) {
    return '$attempts attempts';
  }

  @override
  String get campaignCeldas => 'CELLS';

  @override
  String get campaignErrores2 => 'MISTAKES';

  @override
  String get campaignCombo => 'COMBO';

  @override
  String get campaignPrecision => 'ACCURACY';

  @override
  String campaignFichas2(Object tokens) {
    return '+$tokens tokens';
  }

  @override
  String campaignGemas2(Object gems) {
    return '+$gems gems';
  }

  @override
  String campaignGirosDeRuleta(Object spins) {
    return '+$spins wheel spins';
  }

  @override
  String campaignYaTeniasGemas(Object name, Object refundGems) {
    return 'You already had $name: +$refundGems gems';
  }

  @override
  String get campaignCofreGarantizadoCosmeticoEpico =>
      'Guaranteed chest: EPIC cosmetic';

  @override
  String get campaignIntentaloDeNuevo => 'TRY AGAIN';

  @override
  String campaignNivelReintentaParaAvanzar(Object level) {
    return 'Level $level · Retry to advance';
  }

  @override
  String get campaignMuyBien => 'WELL DONE!';

  @override
  String get campaignIncreible => 'INCREDIBLE!';

  @override
  String get challengeRachaDiariaGanaHoy =>
      'Daily streak: win today to start one';

  @override
  String challengeRachaDiariaGanaHoy2(Object days) {
    return 'Daily streak: $days. Win today to keep it';
  }

  @override
  String get challengeHoyYaSumasteTu => 'You already scored your day today';

  @override
  String get challengeGanaHoyUnDesafio =>
      'Win a daily challenge or a campaign level today to keep your streak going';

  @override
  String get challengePerdisteTuRachaGana =>
      'You lost your streak. Win today to start a new one!';

  @override
  String get challengeGanaHoyUnDesafio2 =>
      'Win a daily challenge or a campaign level today to start your streak';

  @override
  String get challengeReclamado => 'CLAIMED';

  @override
  String challengeUsasteProtectoresDeRacha(Object consumed, Object remaining) {
    return 'You used $consumed streak shields! You have $remaining left.';
  }

  @override
  String get challengeEnero => 'JANUARY';

  @override
  String get challengeFebrero => 'FEBRUARY';

  @override
  String get challengeMarzo => 'MARCH';

  @override
  String get challengeAbril => 'APRIL';

  @override
  String get challengeMayo => 'MAY';

  @override
  String get challengeJunio => 'JUNE';

  @override
  String get challengeJulio => 'JULY';

  @override
  String get challengeAgosto => 'AUGUST';

  @override
  String get challengeSeptiembre => 'SEPTEMBER';

  @override
  String get challengeOctubre => 'OCTOBER';

  @override
  String get challengeNoviembre => 'NOVEMBER';

  @override
  String get challengeDiciembre => 'DECEMBER';

  @override
  String get challengeCompletaPrimeroElDesafio =>
      'Complete today\'s challenge first to unlock past challenges.';

  @override
  String challengeDebesRecuperarPrimeroEl(Object oldestStr) {
    return 'You must recover the challenge from $oldestStr first.';
  }

  @override
  String challengeDificultad(Object diffLabel) {
    return 'Difficulty: $diffLabel';
  }

  @override
  String challengeRecompensaHasta(Object reward) {
    return 'Reward: up to $reward 💎';
  }

  @override
  String get challengeMesAnterior => 'Previous month';

  @override
  String get challengeMesSiguiente => 'Next month';

  @override
  String get challengeCompletado => 'Completed';

  @override
  String get challengeHoy => 'Today';

  @override
  String get challengeRecuperable => 'Recoverable';

  @override
  String get cosmeticsAvatares => 'Avatars';

  @override
  String get cosmeticsMarcos => 'Frames';

  @override
  String get cosmeticsFondos => 'Backgrounds';

  @override
  String get cosmeticsPantalla => 'Screen';

  @override
  String get cosmeticsPaletas => 'Palettes';

  @override
  String get cosmeticsTablero => 'Board';

  @override
  String get cosmeticsTodos => 'All';

  @override
  String get cosmeticsPersonajes => 'Characters';

  @override
  String get cosmeticsPaisajes => 'Landscapes';

  @override
  String get cosmeticsComida => 'Food';

  @override
  String get cosmeticsObjetos => 'Objects';

  @override
  String get cosmeticsAnimados => 'Animated';

  @override
  String get cosmeticsColores => 'Colors';

  @override
  String get cosmeticsNaturaleza => 'Nature';

  @override
  String get cosmeticsElementos => 'Elements';

  @override
  String get cosmeticsFantasia => 'Fantasy';

  @override
  String get cosmeticsDiversion => 'Fun';

  @override
  String get cosmeticsCristal => 'Crystal';

  @override
  String get cosmeticsMios => 'Mine';

  @override
  String economyTeFaltan(Object missing, Object currency) {
    return 'You need $missing more $currency';
  }

  @override
  String economyTeFaltanParaComprar(
    Object missing,
    Object currency,
    Object label,
  ) {
    return 'You need $missing more $currency to buy $label';
  }

  @override
  String economyYaTienesElMaximo(Object pluralLabel, Object count, Object cap) {
    return 'You already have the maximum of $pluralLabel ($count/$cap)';
  }

  @override
  String economyNoHayEspacioPara(
    Object quantity,
    Object item,
    Object count,
    Object cap,
  ) {
    return 'No room for $quantity $item: you have $count/$cap';
  }

  @override
  String economyNoHayEspacioPara2(
    Object name,
    Object count,
    Object cap,
    Object pluralLabel,
  ) {
    return 'No room for $name: you have $count/$cap $pluralLabel';
  }

  @override
  String economyTeFaltanParaComprar2(
    Object balance,
    Object currency,
    Object name,
  ) {
    return 'You need $balance more $currency to buy $name';
  }

  @override
  String get economyPunadoDeGemas => 'Handful of gems';

  @override
  String get economyT300Gemas => '300 gems';

  @override
  String get economyCofreDeGemas => 'Gem chest';

  @override
  String get economyT1500Gemas => '1500 gems';

  @override
  String get economyMontanaDeGemas => 'Mountain of gems';

  @override
  String get economyT5000Gemas => '5000 gems';

  @override
  String get economyBolsaDeFichas => 'Bag of tokens';

  @override
  String get economyT500Fichas => '500 tokens';

  @override
  String get economyPackInicial => 'Starter pack';

  @override
  String get economyT500Gemas200Fichas => '500 gems + 200 tokens';

  @override
  String get gamePartida => 'GAME';

  @override
  String gameBase(String difficulty) {
    return '$difficulty — Base';
  }

  @override
  String get gameBonusDiario => 'Daily Bonus';

  @override
  String get gameT1erVictoriaDelDia => '1st Win of the Day';

  @override
  String get gameBonusPorModo => 'Mode Bonus';

  @override
  String get gameTotalXp => 'TOTAL XP';

  @override
  String get gamePrecision => 'Accuracy';

  @override
  String get gameRachaMaxima => 'Longest streak';

  @override
  String get gameCeldasCompletadas => 'Cells completed';

  @override
  String get gameVelocidadPromedio => 'Average speed';

  @override
  String gameCeldasS(String speed) {
    return '$speed cells/s';
  }

  @override
  String get gameRapido => 'Fast';

  @override
  String get gameLento => 'Slow';

  @override
  String get gameError => 'Mistake';

  @override
  String get gameReplay => 'REPLAY';

  @override
  String get gameNotasAvanzadas => 'advanced notes';

  @override
  String gameCombinacionX(Object lines) {
    return 'COMBO x$lines!';
  }

  @override
  String get gameFilaCompletada => 'Row completed!';

  @override
  String get gameColumnaCompletada => 'Column completed!';

  @override
  String get gameBloqueCompletado => 'Box completed!';

  @override
  String gameTodosLos(Object digit) {
    return 'All the ${digit}s!';
  }

  @override
  String gameComboX(int combo) {
    return 'Combo x$combo!';
  }

  @override
  String get gameFacil => 'EASY';

  @override
  String get gameIntermedio => 'INTERMEDIATE';

  @override
  String get gameMalvado => 'EVIL';

  @override
  String get gameDiario => 'DAILY';

  @override
  String get gameMedio => 'MEDIUM';

  @override
  String get gameDificil => 'HARD';

  @override
  String get gameExperto => 'EXPERT';

  @override
  String get gameExtremo => 'EXTREME';

  @override
  String get gameMaestro => 'MASTER';

  @override
  String gameNoTeQuedanY(Object gems, Object price) {
    return 'You have none left and you\'re short on gems ($gems of $price).';
  }

  @override
  String gameRachaPerfectaRotaLlevabas(Object streakBefore) {
    return 'Perfect streak broken (you had $streakBefore)';
  }

  @override
  String gameRachaPerfecta(Object streakAfter, Object bonus) {
    return 'Perfect streak: $streakAfter$bonus';
  }

  @override
  String get gameFelicidades => 'CONGRATULATIONS!';

  @override
  String get learningAcademia => 'ACADEMY';

  @override
  String get learningSudoku => 'SUDOKU';

  @override
  String get notificationsTuGiroGratisDe => 'Your free wheel spin is ready';

  @override
  String get notificationsHayUnDesafioDiario =>
      'There\'s a new daily challenge';

  @override
  String get notificationsTuRachaEstaEn => 'Your streak is at risk';

  @override
  String get onboardingAprendiz => 'Apprentice';

  @override
  String get onboardingIntermedio => 'Intermediate';

  @override
  String get onboardingAvanzado => 'Advanced';

  @override
  String get onboardingCaos => 'Chaos';

  @override
  String get onboardingLegendario => 'Legendary';

  @override
  String get onboardingPerfectoParaEmpezarResuelve =>
      'Perfect to start. Solve boards with pre-filled cells, you only need basic logic.';

  @override
  String get onboardingNuevasTecnicasAparecenPares =>
      'New techniques appear. Hidden and naked pairs will make you think before placing.';

  @override
  String get onboardingParesSenaladoresYReduccion =>
      'Pointing pairs and box-line reduction. The board demands more of your focus.';

  @override
  String get onboardingXwingYSwordfishPatrones =>
      'X-Wing and Swordfish. Advanced patterns few master. Welcome to the next level.';

  @override
  String get onboardingXywingCadaMovimientoCuenta =>
      'XY-Wing. Every move counts. One mistake and the board turns against you.';

  @override
  String get onboardingCadenasForzadasSoloLos =>
      'Forcing chains. Only the best legends beat this challenge.';

  @override
  String get onboardingHasCompletadoElTutorial =>
      'You\'ve completed the tutorial.\nNew modes await you.';

  @override
  String get onboardingUnRetoNuevoCada =>
      'A new challenge every day.\nComplete every day of the month.';

  @override
  String get onboardingConsigueCosmeticosYVentajas =>
      'Earn cosmetics and perks\nby playing.';

  @override
  String get onboardingHazElJuegoTuyo =>
      'Make the game yours.\nBackgrounds, colors and more.';

  @override
  String get onboardingSudokuNoEsSolo => 'SUDOKU isn\'t just numbers.';

  @override
  String get onboardingEsConcentracion => 'It\'s concentration.';

  @override
  String get onboardingPatrones => 'Patterns.';

  @override
  String get onboardingVelocidad => 'Speed.';

  @override
  String get onboardingDominio => 'Mastery.';

  @override
  String get onboardingAquiComienzaTuViaje => 'Your journey starts here.';

  @override
  String get onboardingBien => 'Good.';

  @override
  String get onboardingLasLineasGuianEl => 'The lines guide the way.';

  @override
  String get onboardingElBloqueCompletaLa => 'The box completes the rule.';

  @override
  String get onboardingAnotarEsPensar => 'Taking notes is thinking.';

  @override
  String get onboardingAhoraEntiendesElPatron =>
      'Now you understand the pattern.';

  @override
  String get profileWinrate => 'Win rate';

  @override
  String get profileFacil => 'Easy';

  @override
  String get profileMedio => 'Medium';

  @override
  String get profileDificil => 'Hard';

  @override
  String get profileMalvado => 'Evil';

  @override
  String get progressionElite => 'ELITE';

  @override
  String get settingsAlErrarUnNumero =>
      'When you get a number wrong (no vibration in Expert mode)';

  @override
  String get statsGeneral => 'General';

  @override
  String get statsCampana2 => 'CAMPAIGN';

  @override
  String get statsBloqueado => 'Locked';

  @override
  String statsDerrotadosPerfectos(
    Object storedBosses,
    Object storedBossPerfect,
  ) {
    return '$storedBosses defeated / $storedBossPerfect perfect';
  }

  @override
  String get wheelConectateParaSincronizarRecompensas =>
      'Connect to sync rewards';

  @override
  String get wheelSinConexion2 => 'NO CONNECTION';

  @override
  String get wheelTiradaGratis => 'FREE SPIN';

  @override
  String get wheelGirosDisponibles => 'SPINS AVAILABLE';

  @override
  String wheelRestantes(Object extraSpins) {
    return '$extraSpins left';
  }

  @override
  String get wheelGiroPublicitario => 'AD SPIN';

  @override
  String wheelDisponible(Object adSpins) {
    return '$adSpins available';
  }

  @override
  String get sharedRacha => 'Streak';

  @override
  String get appPrivacidad => 'PRIVACY';

  @override
  String get appTerminos => 'TERMS';

  @override
  String get appCompras => 'PURCHASES';

  @override
  String get appAnuncios => 'ADS';

  @override
  String challengeMissedDaysCovered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'days',
      one: 'day',
    );
    return 'You missed $count $_temp0: your shields will cover them when you win today';
  }

  @override
  String campaignHintsAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hints',
      one: 'hint',
    );
    return '+$count $_temp0';
  }

  @override
  String campaignHintsAddedFull(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hints',
      one: 'hint',
    );
    return '+$count $_temp0 (inventory full)';
  }

  @override
  String campaignNotesAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'advanced notes',
      one: 'advanced note',
    );
    return '+$count $_temp0';
  }

  @override
  String campaignNotesAddedFull(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'advanced notes',
      one: 'advanced note',
    );
    return '+$count $_temp0 (inventory full)';
  }

  @override
  String sharedTienesUnaPartidaGuardadaDel(String mode, String date) {
    return 'You have a saved game in $mode from $date.';
  }

  @override
  String campaignErroresN(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mistakes',
      one: '$count mistake',
    );
    return '$_temp0';
  }

  @override
  String campaignAyudasN(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hints',
      one: '$count hint',
    );
    return '$_temp0';
  }

  @override
  String campaignReiniciosN(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count restarts',
      one: '$count restart',
    );
    return '$_temp0';
  }

  @override
  String campaignContinuacionesN(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count continues',
      one: '$count continue',
    );
    return '$_temp0';
  }

  @override
  String challengeDiasN(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '$count day',
    );
    return '$_temp0';
  }

  @override
  String get commonAnd => ' and ';

  @override
  String challengeDiaDeMes(int day, String month) {
    return '$month $day';
  }

  @override
  String gamePistaN(int count) {
    return 'HINT $count';
  }

  @override
  String get kittyEtiqueta => 'Gomi, your candy kitty';

  @override
  String get kittyFelicitacion => 'You did it!';

  @override
  String get kittyConsuelo => 'So close! Next time.';
}

import '../../features/customization/domain/game_background_theme.dart';

/// Rendered land that goes under a sky (made with tool/scenery).
String sceneryArt(GameBackgroundTheme sky) => 'assets/scenery/${_sceneryOf(sky)}.webp';

String _sceneryOf(GameBackgroundTheme sky) => switch (sky) {
      GameBackgroundTheme.darkSpace ||
      GameBackgroundTheme.cottonCandy ||
      GameBackgroundTheme.royalCrimson ||
      GameBackgroundTheme.spStreak30 ||
      GameBackgroundTheme.colFresa ||
      GameBackgroundTheme.colChicle ||
      GameBackgroundTheme.colCereza ||
      GameBackgroundTheme.colRubi ||
      GameBackgroundTheme.colCacao ||
      GameBackgroundTheme.colUva =>
        'candy',
      GameBackgroundTheme.emeraldMist ||
      GameBackgroundTheme.springMeadow ||
      GameBackgroundTheme.spEasy100 ||
      GameBackgroundTheme.colMenta ||
      GameBackgroundTheme.colLimon ||
      GameBackgroundTheme.colKiwi ||
      GameBackgroundTheme.colSelva =>
        'forest',
      GameBackgroundTheme.arcticDawn ||
      GameBackgroundTheme.spStreak365 ||
      GameBackgroundTheme.spHard50 ||
      GameBackgroundTheme.colGlaciar ||
      GameBackgroundTheme.colPerla =>
        'snow',
      GameBackgroundTheme.warmAmber ||
      GameBackgroundTheme.sunsetBlaze ||
      GameBackgroundTheme.goldenHour ||
      GameBackgroundTheme.spStreak14 ||
      GameBackgroundTheme.spStreak60 ||
      GameBackgroundTheme.spStreak180 ||
      GameBackgroundTheme.spStreak500 ||
      GameBackgroundTheme.colMango ||
      GameBackgroundTheme.colCoco ||
      GameBackgroundTheme.colDesierto ||
      GameBackgroundTheme.colCrepusculo =>
        'beach',
      GameBackgroundTheme.lavaGlow ||
      GameBackgroundTheme.spStreak7 ||
      GameBackgroundTheme.spEvil25 ||
      GameBackgroundTheme.colVolcan =>
        'volcano',
      GameBackgroundTheme.deepOcean ||
      GameBackgroundTheme.spInter100 ||
      GameBackgroundTheme.spWins500 ||
      GameBackgroundTheme.colOceano ||
      GameBackgroundTheme.colMora =>
        'ocean',
      GameBackgroundTheme.midnightBlue ||
      GameBackgroundTheme.aurora ||
      GameBackgroundTheme.starryNight ||
      GameBackgroundTheme.spExpert50 ||
      GameBackgroundTheme.spMythic10 ||
      GameBackgroundTheme.colGalaxia ||
      GameBackgroundTheme.colNeon ||
      GameBackgroundTheme.colAurora ||
      GameBackgroundTheme.colMedianoche =>
        'night',
      GameBackgroundTheme.cosmicPurple ||
      GameBackgroundTheme.lavender ||
      GameBackgroundTheme.spStreak100 ||
      GameBackgroundTheme.spPerfect100 ||
      GameBackgroundTheme.colAlgodon =>
        'clouds',
    };

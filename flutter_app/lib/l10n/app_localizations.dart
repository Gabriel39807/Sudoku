import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_pt.dart';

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
    Locale('en'),
    Locale('es'),
    Locale('pt'),
  ];

  /// Settings section title
  ///
  /// In es, this message translates to:
  /// **'IDIOMA'**
  String get settingsLanguageTitle;

  /// No description provided for @languageAutomatic.
  ///
  /// In es, this message translates to:
  /// **'Automático'**
  String get languageAutomatic;

  /// No description provided for @languageAutomaticHint.
  ///
  /// In es, this message translates to:
  /// **'Usa el idioma de tu teléfono'**
  String get languageAutomaticHint;

  /// No description provided for @menuMisiones.
  ///
  /// In es, this message translates to:
  /// **'Misiones'**
  String get menuMisiones;

  /// No description provided for @menuLogros.
  ///
  /// In es, this message translates to:
  /// **'Logros'**
  String get menuLogros;

  /// No description provided for @menuMundos.
  ///
  /// In es, this message translates to:
  /// **'Mundos'**
  String get menuMundos;

  /// No description provided for @menuAcademia.
  ///
  /// In es, this message translates to:
  /// **'Academia'**
  String get menuAcademia;

  /// No description provided for @menuEstadisticas.
  ///
  /// In es, this message translates to:
  /// **'Estadísticas'**
  String get menuEstadisticas;

  /// No description provided for @menuDatos.
  ///
  /// In es, this message translates to:
  /// **'Datos'**
  String get menuDatos;

  /// No description provided for @menuTienda.
  ///
  /// In es, this message translates to:
  /// **'Tienda'**
  String get menuTienda;

  /// No description provided for @menuPersonalizar.
  ///
  /// In es, this message translates to:
  /// **'Personalizar'**
  String get menuPersonalizar;

  /// No description provided for @menuEstilo.
  ///
  /// In es, this message translates to:
  /// **'Estilo'**
  String get menuEstilo;

  /// No description provided for @menuPerfil.
  ///
  /// In es, this message translates to:
  /// **'Perfil'**
  String get menuPerfil;

  /// No description provided for @menuComenzarAventura.
  ///
  /// In es, this message translates to:
  /// **'COMENZAR AVENTURA'**
  String get menuComenzarAventura;

  /// No description provided for @menuCampanaNivel1.
  ///
  /// In es, this message translates to:
  /// **'Campaña · Nivel 1'**
  String get menuCampanaNivel1;

  /// No description provided for @menuReanudar.
  ///
  /// In es, this message translates to:
  /// **'REANUDAR'**
  String get menuReanudar;

  /// No description provided for @menuNivelEnProgreso.
  ///
  /// In es, this message translates to:
  /// **'Nivel en progreso'**
  String get menuNivelEnProgreso;

  /// No description provided for @menuContinuar.
  ///
  /// In es, this message translates to:
  /// **'CONTINUAR'**
  String get menuContinuar;

  /// No description provided for @menuNivel.
  ///
  /// In es, this message translates to:
  /// **'Nivel {activeRunLevel}'**
  String menuNivel(Object activeRunLevel);

  /// No description provided for @menuCampanaAlDia.
  ///
  /// In es, this message translates to:
  /// **'🏆  CAMPAÑA AL DÍA'**
  String get menuCampanaAlDia;

  /// No description provided for @menuNuevosMundosProximamente.
  ///
  /// In es, this message translates to:
  /// **'Nuevos mundos · Próximamente'**
  String get menuNuevosMundosProximamente;

  /// No description provided for @menuNivelCompletados.
  ///
  /// In es, this message translates to:
  /// **'Nivel {nextLevel}  ·  {count} / {total} completados'**
  String menuNivelCompletados(Object nextLevel, Object count, Object total);

  /// No description provided for @menuAjustes.
  ///
  /// In es, this message translates to:
  /// **'Ajustes'**
  String get menuAjustes;

  /// No description provided for @menuMiPerfil.
  ///
  /// In es, this message translates to:
  /// **'Mi perfil'**
  String get menuMiPerfil;

  /// No description provided for @menuSugardoku.
  ///
  /// In es, this message translates to:
  /// **'SUGARDOKU'**
  String get menuSugardoku;

  /// No description provided for @menuSudokuDulce.
  ///
  /// In es, this message translates to:
  /// **'SUDOKU DULCE'**
  String get menuSudokuDulce;

  /// No description provided for @menuTrofeos.
  ///
  /// In es, this message translates to:
  /// **'TROFEOS'**
  String get menuTrofeos;

  /// No description provided for @menuGratis.
  ///
  /// In es, this message translates to:
  /// **'¡GRATIS!'**
  String get menuGratis;

  /// No description provided for @menuRuleta.
  ///
  /// In es, this message translates to:
  /// **'Ruleta'**
  String get menuRuleta;

  /// No description provided for @difficultyEligeTuReto.
  ///
  /// In es, this message translates to:
  /// **'ELIGE TU RETO'**
  String get difficultyEligeTuReto;

  /// No description provided for @difficultyError.
  ///
  /// In es, this message translates to:
  /// **'Error: {err}'**
  String difficultyError(Object err);

  /// No description provided for @difficultyContinuarPartida.
  ///
  /// In es, this message translates to:
  /// **'CONTINUAR PARTIDA'**
  String get difficultyContinuarPartida;

  /// No description provided for @difficultyErrores.
  ///
  /// In es, this message translates to:
  /// **'{difficulty} · {completionPercent}% · {timeStr} · {mistakes} errores'**
  String difficultyErrores(
    Object difficulty,
    Object completionPercent,
    Object timeStr,
    Object mistakes,
  );

  /// No description provided for @campaignVolverAlInicio.
  ///
  /// In es, this message translates to:
  /// **'VOLVER AL INICIO'**
  String get campaignVolverAlInicio;

  /// No description provided for @campaignSalirDelNivel.
  ///
  /// In es, this message translates to:
  /// **'SALIR DEL NIVEL'**
  String get campaignSalirDelNivel;

  /// No description provided for @campaignGuardaParaSeguirDespues.
  ///
  /// In es, this message translates to:
  /// **'Guarda para seguir después donde lo dejaste.\nSi abandonas, pierdes el progreso del nivel.'**
  String get campaignGuardaParaSeguirDespues;

  /// No description provided for @campaignGuardarYSalir.
  ///
  /// In es, this message translates to:
  /// **'GUARDAR Y SALIR'**
  String get campaignGuardarYSalir;

  /// No description provided for @campaignAbandonar.
  ///
  /// In es, this message translates to:
  /// **'ABANDONAR'**
  String get campaignAbandonar;

  /// No description provided for @campaignSeguirJugando.
  ///
  /// In es, this message translates to:
  /// **'SEGUIR JUGANDO'**
  String get campaignSeguirJugando;

  /// No description provided for @campaignNivelPausado.
  ///
  /// In es, this message translates to:
  /// **'NIVEL {level} PAUSADO'**
  String campaignNivelPausado(Object level);

  /// No description provided for @campaignMundos.
  ///
  /// In es, this message translates to:
  /// **'MUNDOS'**
  String get campaignMundos;

  /// No description provided for @campaignNivelesCompletados.
  ///
  /// In es, this message translates to:
  /// **'{completedCount}/{totalCount} niveles completados'**
  String campaignNivelesCompletados(Object completedCount, Object totalCount);

  /// No description provided for @campaignJackpot.
  ///
  /// In es, this message translates to:
  /// **'¡JACKPOT!'**
  String get campaignJackpot;

  /// No description provided for @campaignRecoger.
  ///
  /// In es, this message translates to:
  /// **'RECOGER'**
  String get campaignRecoger;

  /// No description provided for @campaignCofreDesbloqueado.
  ///
  /// In es, this message translates to:
  /// **'¡COFRE DESBLOQUEADO!'**
  String get campaignCofreDesbloqueado;

  /// No description provided for @campaignAbrirAhora.
  ///
  /// In es, this message translates to:
  /// **'ABRIR AHORA'**
  String get campaignAbrirAhora;

  /// No description provided for @campaignMasTarde.
  ///
  /// In es, this message translates to:
  /// **'Más tarde'**
  String get campaignMasTarde;

  /// No description provided for @campaignTecnicaDescubierta.
  ///
  /// In es, this message translates to:
  /// **'TÉCNICA DESCUBIERTA'**
  String get campaignTecnicaDescubierta;

  /// No description provided for @campaignTierTotalseen.
  ///
  /// In es, this message translates to:
  /// **'Nivel {tier} · {seen}/{length}'**
  String campaignTierTotalseen(int tier, int seen, int length);

  /// No description provided for @campaignFilas.
  ///
  /// In es, this message translates to:
  /// **'FILAS'**
  String get campaignFilas;

  /// No description provided for @campaignCadaFilaTieneLos.
  ///
  /// In es, this message translates to:
  /// **'Cada fila tiene los números del 1 al {size} sin repetir'**
  String campaignCadaFilaTieneLos(Object size);

  /// No description provided for @campaignEnSudokuCadaFila.
  ///
  /// In es, this message translates to:
  /// **'En Sudoku, cada FILA debe contener todos los números exactamente una vez.\n\nSi ves un número repetido en la misma fila, es un error.'**
  String get campaignEnSudokuCadaFila;

  /// No description provided for @campaignColumnas.
  ///
  /// In es, this message translates to:
  /// **'COLUMNAS'**
  String get campaignColumnas;

  /// No description provided for @campaignCadaColumnaTambienTiene.
  ///
  /// In es, this message translates to:
  /// **'Cada columna también tiene los números del 1 al {size} sin repetir'**
  String campaignCadaColumnaTambienTiene(Object size);

  /// No description provided for @campaignLoMismoAplicaPara.
  ///
  /// In es, this message translates to:
  /// **'Lo mismo aplica para cada COLUMNA.\n\nNo puedes repetir el mismo número en una columna.'**
  String get campaignLoMismoAplicaPara;

  /// No description provided for @campaignBloques.
  ///
  /// In es, this message translates to:
  /// **'BLOQUES'**
  String get campaignBloques;

  /// No description provided for @campaignLosBloquesDeX.
  ///
  /// In es, this message translates to:
  /// **'Los bloques de {subgridWidth}x{subgridHeight} también'**
  String campaignLosBloquesDeX(Object subgridWidth, Object subgridHeight);

  /// No description provided for @campaignCadaBloqueSubgridDebe.
  ///
  /// In es, this message translates to:
  /// **'Cada BLOQUE (subgrid) debe tener los números del 1 al {size} sin repetir.\n\nEs la regla más importante del Sudoku.'**
  String campaignCadaBloqueSubgridDebe(Object size);

  /// No description provided for @campaignJefeNivel.
  ///
  /// In es, this message translates to:
  /// **'JEFE · NIVEL {level}'**
  String campaignJefeNivel(Object level);

  /// No description provided for @campaignReglasDelCombate.
  ///
  /// In es, this message translates to:
  /// **'REGLAS DEL COMBATE'**
  String get campaignReglasDelCombate;

  /// No description provided for @campaignComenzar.
  ///
  /// In es, this message translates to:
  /// **'COMENZAR'**
  String get campaignComenzar;

  /// No description provided for @campaignRecompensa.
  ///
  /// In es, this message translates to:
  /// **'RECOMPENSA {multiplier}'**
  String campaignRecompensa(Object multiplier);

  /// No description provided for @campaignHastaXpFichasGemas.
  ///
  /// In es, this message translates to:
  /// **'Hasta +{xp} XP · +{tokens} fichas · +{gems} gemas'**
  String campaignHastaXpFichasGemas(Object xp, Object tokens, Object gems);

  /// No description provided for @campaignNivel.
  ///
  /// In es, this message translates to:
  /// **'NIVEL {level}'**
  String campaignNivel(Object level);

  /// No description provided for @campaignJefe.
  ///
  /// In es, this message translates to:
  /// **'JEFE · {label} {level}'**
  String campaignJefe(Object label, Object level);

  /// No description provided for @campaignProximamente.
  ///
  /// In es, this message translates to:
  /// **'PRÓXIMAMENTE'**
  String get campaignProximamente;

  /// No description provided for @campaignSaltar.
  ///
  /// In es, this message translates to:
  /// **'Saltar'**
  String get campaignSaltar;

  /// No description provided for @campaignReintentar.
  ///
  /// In es, this message translates to:
  /// **'REINTENTAR'**
  String get campaignReintentar;

  /// No description provided for @campaignMapa.
  ///
  /// In es, this message translates to:
  /// **'MAPA'**
  String get campaignMapa;

  /// No description provided for @campaignAbrirSiguienteNivel.
  ///
  /// In es, this message translates to:
  /// **'Abrir siguiente nivel'**
  String get campaignAbrirSiguienteNivel;

  /// No description provided for @campaignPlatinar.
  ///
  /// In es, this message translates to:
  /// **'PLATINAR'**
  String get campaignPlatinar;

  /// No description provided for @campaignJefeDerrotado.
  ///
  /// In es, this message translates to:
  /// **'JEFE DERROTADO'**
  String get campaignJefeDerrotado;

  /// No description provided for @campaignPerfecto.
  ///
  /// In es, this message translates to:
  /// **'PERFECTO'**
  String get campaignPerfecto;

  /// No description provided for @campaignNivel2.
  ///
  /// In es, this message translates to:
  /// **'Nivel {level} · {stageName}'**
  String campaignNivel2(Object level, Object stageName);

  /// No description provided for @campaignNivelSuperado.
  ///
  /// In es, this message translates to:
  /// **'NIVEL SUPERADO'**
  String get campaignNivelSuperado;

  /// No description provided for @campaignTodaviaPodesMejorarEste.
  ///
  /// In es, this message translates to:
  /// **'Todavía puedes mejorar este nivel'**
  String get campaignTodaviaPodesMejorarEste;

  /// No description provided for @campaignProximo.
  ///
  /// In es, this message translates to:
  /// **'PRÓXIMO'**
  String get campaignProximo;

  /// No description provided for @campaignNivel3.
  ///
  /// In es, this message translates to:
  /// **'Nivel {nextLevel}'**
  String campaignNivel3(Object nextLevel);

  /// No description provided for @campaignCompletado.
  ///
  /// In es, this message translates to:
  /// **'{stageName} completado'**
  String campaignCompletado(Object stageName);

  /// No description provided for @campaignCapituloCompletado.
  ///
  /// In es, this message translates to:
  /// **'CAPÍTULO {chapterNumber} COMPLETADO'**
  String campaignCapituloCompletado(Object chapterNumber);

  /// No description provided for @campaignMejor.
  ///
  /// In es, this message translates to:
  /// **'Mejor: {filled}{empty}'**
  String campaignMejor(Object filled, Object empty);

  /// No description provided for @campaignSinRecompensaNuevaSolo.
  ///
  /// In es, this message translates to:
  /// **'Sin recompensa nueva: solo pagan las estrellas que mejoras'**
  String get campaignSinRecompensaNuevaSolo;

  /// No description provided for @campaignGemas.
  ///
  /// In es, this message translates to:
  /// **'GEMAS'**
  String get campaignGemas;

  /// No description provided for @campaignFichas.
  ///
  /// In es, this message translates to:
  /// **'FICHAS'**
  String get campaignFichas;

  /// No description provided for @campaignXp.
  ///
  /// In es, this message translates to:
  /// **'XP'**
  String get campaignXp;

  /// No description provided for @campaignXp2.
  ///
  /// In es, this message translates to:
  /// **'+{xpEarned} XP'**
  String campaignXp2(Object xpEarned);

  /// No description provided for @campaignXpParaNivel.
  ///
  /// In es, this message translates to:
  /// **'{pct}% · {remaining} XP para nivel {level}'**
  String campaignXpParaNivel(Object pct, Object remaining, Object level);

  /// No description provided for @campaignObjetivoPerdido.
  ///
  /// In es, this message translates to:
  /// **'OBJETIVO PERDIDO'**
  String get campaignObjetivoPerdido;

  /// No description provided for @campaignTiempo.
  ///
  /// In es, this message translates to:
  /// **'Tiempo'**
  String get campaignTiempo;

  /// No description provided for @campaignSinErrores.
  ///
  /// In es, this message translates to:
  /// **'Sin errores'**
  String get campaignSinErrores;

  /// No description provided for @campaignSinAyudas.
  ///
  /// In es, this message translates to:
  /// **'Sin ayudas'**
  String get campaignSinAyudas;

  /// No description provided for @campaignSinReinicios.
  ///
  /// In es, this message translates to:
  /// **'Sin reinicios'**
  String get campaignSinReinicios;

  /// No description provided for @campaignSinContinuar.
  ///
  /// In es, this message translates to:
  /// **'Sin continuar'**
  String get campaignSinContinuar;

  /// No description provided for @campaignReintentaParaConseguirPlatino.
  ///
  /// In es, this message translates to:
  /// **'Reintenta para conseguir PLATINO'**
  String get campaignReintentaParaConseguirPlatino;

  /// No description provided for @campaignErrores.
  ///
  /// In es, this message translates to:
  /// **'Errores'**
  String get campaignErrores;

  /// No description provided for @campaignAyudas.
  ///
  /// In es, this message translates to:
  /// **'Ayudas'**
  String get campaignAyudas;

  /// No description provided for @campaignPlatinado.
  ///
  /// In es, this message translates to:
  /// **'PLATINADO'**
  String get campaignPlatinado;

  /// No description provided for @campaignJuga.
  ///
  /// In es, this message translates to:
  /// **'¡JUEGA!'**
  String get campaignJuga;

  /// No description provided for @campaignMundoCompletado.
  ///
  /// In es, this message translates to:
  /// **'MUNDO COMPLETADO'**
  String get campaignMundoCompletado;

  /// No description provided for @campaignJugar.
  ///
  /// In es, this message translates to:
  /// **'JUGAR'**
  String get campaignJugar;

  /// No description provided for @campaignNiveles.
  ///
  /// In es, this message translates to:
  /// **'{done}/{levelCount} niveles'**
  String campaignNiveles(Object done, Object levelCount);

  /// No description provided for @challengeCargandoDesafioDiario.
  ///
  /// In es, this message translates to:
  /// **'Cargando desafío diario…'**
  String get challengeCargandoDesafioDiario;

  /// No description provided for @challengeDesafioDiario.
  ///
  /// In es, this message translates to:
  /// **'DESAFÍO DIARIO'**
  String get challengeDesafioDiario;

  /// No description provided for @challengeDesafioCompletado.
  ///
  /// In es, this message translates to:
  /// **'¡Desafío completado!'**
  String get challengeDesafioCompletado;

  /// No description provided for @challengeMananaTeEsperaUn.
  ///
  /// In es, this message translates to:
  /// **'Mañana te espera un tablero nuevo.'**
  String get challengeMananaTeEsperaUn;

  /// No description provided for @challengeVolverAlMenu.
  ///
  /// In es, this message translates to:
  /// **'VOLVER AL MENÚ'**
  String get challengeVolverAlMenu;

  /// No description provided for @challengeRachaDiaria.
  ///
  /// In es, this message translates to:
  /// **'RACHA DIARIA'**
  String get challengeRachaDiaria;

  /// No description provided for @challengeDia.
  ///
  /// In es, this message translates to:
  /// **'DÍA {streak}'**
  String challengeDia(Object streak);

  /// No description provided for @challengeDiaConsecutivo.
  ///
  /// In es, this message translates to:
  /// **'{streak, plural, =1{{streak} día consecutivo} other{{streak} días consecutivos}}'**
  String challengeDiaConsecutivo(int streak);

  /// No description provided for @challengeMejorRacha.
  ///
  /// In es, this message translates to:
  /// **'Mejor racha: {bestStreak}'**
  String challengeMejorRacha(Object bestStreak);

  /// No description provided for @challengePara.
  ///
  /// In es, this message translates to:
  /// **'{currentStreak} para {label}'**
  String challengePara(Object currentStreak, Object label);

  /// No description provided for @challengeCadaProtectorCubre1.
  ///
  /// In es, this message translates to:
  /// **'Cada protector cubre 1 día sin jugar y se usa solo'**
  String get challengeCadaProtectorCubre1;

  /// No description provided for @challengeProtectores.
  ///
  /// In es, this message translates to:
  /// **'PROTECTORES'**
  String get challengeProtectores;

  /// No description provided for @challengeSinBonusActivosLlega.
  ///
  /// In es, this message translates to:
  /// **'Sin bonus activos: llega a {days} días para ganar {what}'**
  String challengeSinBonusActivosLlega(Object days, Object what);

  /// No description provided for @challengeBonusActivos.
  ///
  /// In es, this message translates to:
  /// **'BONUS ACTIVOS'**
  String get challengeBonusActivos;

  /// No description provided for @challengeGemas.
  ///
  /// In es, this message translates to:
  /// **'Gemas +{round} %'**
  String challengeGemas(Object round);

  /// No description provided for @challengeXp.
  ///
  /// In es, this message translates to:
  /// **'XP +{round} %'**
  String challengeXp(Object round);

  /// No description provided for @challengeHitoDeLaRacha.
  ///
  /// In es, this message translates to:
  /// **'HITO DE LA RACHA DIARIA'**
  String get challengeHitoDeLaRacha;

  /// No description provided for @challengeRachaDeDias.
  ///
  /// In es, this message translates to:
  /// **'¡RACHA DE {days} DÍAS!'**
  String challengeRachaDeDias(Object days);

  /// No description provided for @challengeRecibiste.
  ///
  /// In es, this message translates to:
  /// **'Recibiste'**
  String get challengeRecibiste;

  /// No description provided for @challengeGenial.
  ///
  /// In es, this message translates to:
  /// **'¡GENIAL!'**
  String get challengeGenial;

  /// No description provided for @challengeRecompensasDeLaRacha.
  ///
  /// In es, this message translates to:
  /// **'RECOMPENSAS DE LA RACHA DIARIA'**
  String get challengeRecompensasDeLaRacha;

  /// No description provided for @challengeDias.
  ///
  /// In es, this message translates to:
  /// **'{days} días'**
  String challengeDias(Object days);

  /// No description provided for @challengeEnD.
  ///
  /// In es, this message translates to:
  /// **'En {daysLeft} d'**
  String challengeEnD(Object daysLeft);

  /// No description provided for @challengeProximoHito.
  ///
  /// In es, this message translates to:
  /// **'PRÓXIMO HITO'**
  String get challengeProximoHito;

  /// No description provided for @challengeCompletasteTodosLosHitos.
  ///
  /// In es, this message translates to:
  /// **'Completaste todos los hitos de la racha diaria'**
  String get challengeCompletasteTodosLosHitos;

  /// No description provided for @challengeRecuperarDesafio.
  ///
  /// In es, this message translates to:
  /// **'RECUPERAR DESAFÍO'**
  String get challengeRecuperarDesafio;

  /// No description provided for @challengePuedesVolverAJugar.
  ///
  /// In es, this message translates to:
  /// **'Puedes volver a jugar este desafío diario perdido.'**
  String get challengePuedesVolverAJugar;

  /// No description provided for @challengeCancelar.
  ///
  /// In es, this message translates to:
  /// **'CANCELAR'**
  String get challengeCancelar;

  /// No description provided for @challengeCerrar.
  ///
  /// In es, this message translates to:
  /// **'Cerrar'**
  String get challengeCerrar;

  /// No description provided for @cosmeticsPersonalizar.
  ///
  /// In es, this message translates to:
  /// **'PERSONALIZAR'**
  String get cosmeticsPersonalizar;

  /// No description provided for @cosmeticsComunes.
  ///
  /// In es, this message translates to:
  /// **'COMUNES'**
  String get cosmeticsComunes;

  /// No description provided for @cosmeticsRaros.
  ///
  /// In es, this message translates to:
  /// **'RAROS'**
  String get cosmeticsRaros;

  /// No description provided for @cosmeticsEpicos.
  ///
  /// In es, this message translates to:
  /// **'ÉPICOS'**
  String get cosmeticsEpicos;

  /// No description provided for @cosmeticsLegendarios.
  ///
  /// In es, this message translates to:
  /// **'LEGENDARIOS'**
  String get cosmeticsLegendarios;

  /// No description provided for @cosmeticsMiticos.
  ///
  /// In es, this message translates to:
  /// **'MÍTICOS'**
  String get cosmeticsMiticos;

  /// No description provided for @cosmeticsSeDesbloqueaEnNivel.
  ///
  /// In es, this message translates to:
  /// **'Se desbloquea en nivel {unlockLevel}'**
  String cosmeticsSeDesbloqueaEnNivel(Object unlockLevel);

  /// No description provided for @cosmeticsSinFondo.
  ///
  /// In es, this message translates to:
  /// **'Sin fondo'**
  String get cosmeticsSinFondo;

  /// No description provided for @cosmeticsFondosDePantalla.
  ///
  /// In es, this message translates to:
  /// **'FONDOS DE PANTALLA'**
  String get cosmeticsFondosDePantalla;

  /// No description provided for @cosmeticsActivo.
  ///
  /// In es, this message translates to:
  /// **'ACTIVO'**
  String get cosmeticsActivo;

  /// No description provided for @cosmeticsTocaParaMasInfo.
  ///
  /// In es, this message translates to:
  /// **'TOCA PARA MÁS INFO'**
  String get cosmeticsTocaParaMasInfo;

  /// No description provided for @cosmeticsPaletasDeColor.
  ///
  /// In es, this message translates to:
  /// **'PALETAS DE COLOR'**
  String get cosmeticsPaletasDeColor;

  /// No description provided for @cosmeticsActiva.
  ///
  /// In es, this message translates to:
  /// **'ACTIVA'**
  String get cosmeticsActiva;

  /// No description provided for @cosmeticsEspeciales.
  ///
  /// In es, this message translates to:
  /// **'ESPECIALES  {earned} / {length}'**
  String cosmeticsEspeciales(Object earned, Object length);

  /// No description provided for @economyComprar.
  ///
  /// In es, this message translates to:
  /// **'COMPRAR'**
  String get economyComprar;

  /// No description provided for @economyAhoraNo.
  ///
  /// In es, this message translates to:
  /// **'Ahora no'**
  String get economyAhoraNo;

  /// No description provided for @economyCasiLoTienes.
  ///
  /// In es, this message translates to:
  /// **'¡CASI LO TIENES!'**
  String get economyCasiLoTienes;

  /// No description provided for @economyGanarEnLaRuleta.
  ///
  /// In es, this message translates to:
  /// **'GANAR EN LA RULETA'**
  String get economyGanarEnLaRuleta;

  /// No description provided for @economyPacks.
  ///
  /// In es, this message translates to:
  /// **'PACKS'**
  String get economyPacks;

  /// No description provided for @economyGemasYFichas.
  ///
  /// In es, this message translates to:
  /// **'GEMAS Y FICHAS'**
  String get economyGemasYFichas;

  /// No description provided for @economyColecciones.
  ///
  /// In es, this message translates to:
  /// **'COLECCIONES'**
  String get economyColecciones;

  /// No description provided for @economyFondosPremium.
  ///
  /// In es, this message translates to:
  /// **'FONDOS PREMIUM'**
  String get economyFondosPremium;

  /// No description provided for @economyMarcosPremium.
  ///
  /// In es, this message translates to:
  /// **'MARCOS PREMIUM'**
  String get economyMarcosPremium;

  /// No description provided for @economyAvatares.
  ///
  /// In es, this message translates to:
  /// **'AVATARES'**
  String get economyAvatares;

  /// No description provided for @economyMarcosDeAvatar.
  ///
  /// In es, this message translates to:
  /// **'MARCOS DE AVATAR'**
  String get economyMarcosDeAvatar;

  /// No description provided for @economyConsumibles.
  ///
  /// In es, this message translates to:
  /// **'CONSUMIBLES'**
  String get economyConsumibles;

  /// No description provided for @economyProtectoresDeRacha.
  ///
  /// In es, this message translates to:
  /// **'PROTECTORES DE RACHA'**
  String get economyProtectoresDeRacha;

  /// No description provided for @economyConsumiblesPremium.
  ///
  /// In es, this message translates to:
  /// **'CONSUMIBLES PREMIUM'**
  String get economyConsumiblesPremium;

  /// No description provided for @economyDestacados.
  ///
  /// In es, this message translates to:
  /// **'DESTACADOS'**
  String get economyDestacados;

  /// No description provided for @economySets.
  ///
  /// In es, this message translates to:
  /// **'SETS'**
  String get economySets;

  /// No description provided for @economyEstilo.
  ///
  /// In es, this message translates to:
  /// **'ESTILO'**
  String get economyEstilo;

  /// No description provided for @economyObjetos.
  ///
  /// In es, this message translates to:
  /// **'OBJETOS'**
  String get economyObjetos;

  /// No description provided for @economyUsar.
  ///
  /// In es, this message translates to:
  /// **'USAR'**
  String get economyUsar;

  /// No description provided for @economyEquipado.
  ///
  /// In es, this message translates to:
  /// **'¡Equipado!'**
  String get economyEquipado;

  /// No description provided for @economyLleno.
  ///
  /// In es, this message translates to:
  /// **'LLENO'**
  String get economyLleno;

  /// No description provided for @economyOfertasDelDia.
  ///
  /// In es, this message translates to:
  /// **'OFERTAS DEL DÍA'**
  String get economyOfertasDelDia;

  /// No description provided for @economyCambianEnHMin.
  ///
  /// In es, this message translates to:
  /// **'Cambian en {inHours} h {inMinutes} min'**
  String economyCambianEnHMin(Object inHours, Object inMinutes);

  /// No description provided for @economyTuyo.
  ///
  /// In es, this message translates to:
  /// **'¡TUYO!'**
  String get economyTuyo;

  /// No description provided for @economyLasComprasConDinero.
  ///
  /// In es, this message translates to:
  /// **'Las compras con dinero real todavía no están activas'**
  String get economyLasComprasConDinero;

  /// No description provided for @economyMiMochila.
  ///
  /// In es, this message translates to:
  /// **'MI MOCHILA'**
  String get economyMiMochila;

  /// No description provided for @economyAhorras.
  ///
  /// In es, this message translates to:
  /// **'AHORRAS {saved} %'**
  String economyAhorras(Object saved);

  /// No description provided for @economyPropiedad.
  ///
  /// In es, this message translates to:
  /// **'PROPIEDAD'**
  String get economyPropiedad;

  /// No description provided for @economyTienda.
  ///
  /// In es, this message translates to:
  /// **'TIENDA'**
  String get economyTienda;

  /// No description provided for @gameDerrota.
  ///
  /// In es, this message translates to:
  /// **'DERROTA'**
  String get gameDerrota;

  /// No description provided for @gameLlegasteAlMaximoDe.
  ///
  /// In es, this message translates to:
  /// **'Llegaste al máximo de errores.\n¡La próxima sale!'**
  String get gameLlegasteAlMaximoDe;

  /// No description provided for @gameMenu.
  ///
  /// In es, this message translates to:
  /// **'MENÚ'**
  String get gameMenu;

  /// No description provided for @gameAutoCompletar.
  ///
  /// In es, this message translates to:
  /// **'AUTO COMPLETAR'**
  String get gameAutoCompletar;

  /// No description provided for @gameNivel.
  ///
  /// In es, this message translates to:
  /// **'NIVEL {level}'**
  String gameNivel(Object level);

  /// No description provided for @gameXp.
  ///
  /// In es, this message translates to:
  /// **'+{earnedXp} XP'**
  String gameXp(Object earnedXp);

  /// No description provided for @gameXp2.
  ///
  /// In es, this message translates to:
  /// **'{currentXp} / {xpForNext} XP'**
  String gameXp2(Object currentXp, Object xpForNext);

  /// No description provided for @gameResultado.
  ///
  /// In es, this message translates to:
  /// **'RESULTADO'**
  String get gameResultado;

  /// No description provided for @gameHeatmap.
  ///
  /// In es, this message translates to:
  /// **'HEATMAP'**
  String get gameHeatmap;

  /// No description provided for @gameDeshacer.
  ///
  /// In es, this message translates to:
  /// **'DESHACER'**
  String get gameDeshacer;

  /// No description provided for @gameBorrar.
  ///
  /// In es, this message translates to:
  /// **'BORRAR'**
  String get gameBorrar;

  /// No description provided for @gameSinPistas.
  ///
  /// In es, this message translates to:
  /// **'SIN PISTAS'**
  String get gameSinPistas;

  /// No description provided for @gameSeleccionaUnaCasilla.
  ///
  /// In es, this message translates to:
  /// **'Selecciona una casilla'**
  String get gameSeleccionaUnaCasilla;

  /// No description provided for @gameLlegasteAlLimiteDe.
  ///
  /// In es, this message translates to:
  /// **'Llegaste al límite de pistas de esta partida'**
  String get gameLlegasteAlLimiteDe;

  /// No description provided for @gamePausa.
  ///
  /// In es, this message translates to:
  /// **'PAUSA'**
  String get gamePausa;

  /// No description provided for @gameJefeNoSePueden.
  ///
  /// In es, this message translates to:
  /// **'Jefe {boss}: no se pueden usar {what} en este nivel'**
  String gameJefeNoSePueden(Object boss, Object what);

  /// No description provided for @gameNoTeQuedanPistas.
  ///
  /// In es, this message translates to:
  /// **'No te quedan pistas disponibles.'**
  String get gameNoTeQuedanPistas;

  /// No description provided for @gameSinNotasAvanzadas.
  ///
  /// In es, this message translates to:
  /// **'SIN NOTAS AVANZADAS'**
  String get gameSinNotasAvanzadas;

  /// No description provided for @gameNoTeQuedanNotas.
  ///
  /// In es, this message translates to:
  /// **'No te quedan notas avanzadas.\nCompra más en la tienda.'**
  String get gameNoTeQuedanNotas;

  /// No description provided for @gameSalir.
  ///
  /// In es, this message translates to:
  /// **'Salir'**
  String get gameSalir;

  /// No description provided for @gameRevivir.
  ///
  /// In es, this message translates to:
  /// **'¿REVIVIR?'**
  String get gameRevivir;

  /// No description provided for @gameNoGracias.
  ///
  /// In es, this message translates to:
  /// **'NO, GRACIAS'**
  String get gameNoGracias;

  /// No description provided for @gameRecompensas.
  ///
  /// In es, this message translates to:
  /// **'RECOMPENSAS'**
  String get gameRecompensas;

  /// No description provided for @gamePartidaPerfectaGemasY.
  ///
  /// In es, this message translates to:
  /// **'Partida perfecta: +{round}% gemas y +{gamePerfectBonusTokens, plural, =1{1 ficha} other{{gamePerfectBonusTokens} fichas}}'**
  String gamePartidaPerfectaGemasY(int round, int gamePerfectBonusTokens);

  /// No description provided for @gameNivel2.
  ///
  /// In es, this message translates to:
  /// **'¡NIVEL {level}!'**
  String gameNivel2(Object level);

  /// No description provided for @gameDesbloqueaste.
  ///
  /// In es, this message translates to:
  /// **'Desbloqueaste: {name} ({label})'**
  String gameDesbloqueaste(Object name, Object label);

  /// No description provided for @gameMision.
  ///
  /// In es, this message translates to:
  /// **'Misión: {title}'**
  String gameMision(Object title);

  /// No description provided for @gameTableroCompletado.
  ///
  /// In es, this message translates to:
  /// **'¡Tablero completado!'**
  String get gameTableroCompletado;

  /// No description provided for @learningVolver.
  ///
  /// In es, this message translates to:
  /// **'Volver'**
  String get learningVolver;

  /// No description provided for @learningTecnicasDominadas.
  ///
  /// In es, this message translates to:
  /// **'{completed} / {total} técnicas dominadas'**
  String learningTecnicasDominadas(Object completed, Object total);

  /// No description provided for @learningXp.
  ///
  /// In es, this message translates to:
  /// **'+{xp} XP'**
  String learningXp(Object xp);

  /// No description provided for @learningRepeticionDePracticaSin.
  ///
  /// In es, this message translates to:
  /// **'Repetición de práctica — sin XP adicional'**
  String get learningRepeticionDePracticaSin;

  /// No description provided for @learningVolverALaAcademia.
  ///
  /// In es, this message translates to:
  /// **'VOLVER A LA ACADEMIA'**
  String get learningVolverALaAcademia;

  /// No description provided for @learningLeccionNoEncontrada.
  ///
  /// In es, this message translates to:
  /// **'Lección no encontrada'**
  String get learningLeccionNoEncontrada;

  /// No description provided for @learningVerDemostracion.
  ///
  /// In es, this message translates to:
  /// **'VER DEMOSTRACIÓN'**
  String get learningVerDemostracion;

  /// No description provided for @learningDemostracion.
  ///
  /// In es, this message translates to:
  /// **'DEMOSTRACIÓN · {demoStep}/{length}'**
  String learningDemostracion(int demoStep, int length);

  /// No description provided for @learningAnterior.
  ///
  /// In es, this message translates to:
  /// **'ANTERIOR'**
  String get learningAnterior;

  /// No description provided for @learningNoHayEjerciciosDisponibles.
  ///
  /// In es, this message translates to:
  /// **'No hay ejercicios disponibles'**
  String get learningNoHayEjerciciosDisponibles;

  /// No description provided for @learningPractica.
  ///
  /// In es, this message translates to:
  /// **'PRÁCTICA'**
  String get learningPractica;

  /// No description provided for @learningConfirmar.
  ///
  /// In es, this message translates to:
  /// **'CONFIRMAR'**
  String get learningConfirmar;

  /// No description provided for @learningIntentarDeNuevo.
  ///
  /// In es, this message translates to:
  /// **'INTENTAR DE NUEVO'**
  String get learningIntentarDeNuevo;

  /// No description provided for @notificationsTeAvisamos.
  ///
  /// In es, this message translates to:
  /// **'¿TE AVISAMOS?'**
  String get notificationsTeAvisamos;

  /// No description provided for @notificationsPocosAvisosNuncaMas.
  ///
  /// In es, this message translates to:
  /// **'Pocos avisos, nunca más de dos al día. Puedes cambiarlo en Ajustes.'**
  String get notificationsPocosAvisosNuncaMas;

  /// No description provided for @notificationsActivar.
  ///
  /// In es, this message translates to:
  /// **'ACTIVAR'**
  String get notificationsActivar;

  /// No description provided for @onboardingDesbloqueado.
  ///
  /// In es, this message translates to:
  /// **'DESBLOQUEADO'**
  String get onboardingDesbloqueado;

  /// No description provided for @onboardingVolver.
  ///
  /// In es, this message translates to:
  /// **'VOLVER'**
  String get onboardingVolver;

  /// No description provided for @onboardingNuevosDesafiosDesbloqueados.
  ///
  /// In es, this message translates to:
  /// **'Nuevos desafíos desbloqueados'**
  String get onboardingNuevosDesafiosDesbloqueados;

  /// No description provided for @onboardingDesafioDiario.
  ///
  /// In es, this message translates to:
  /// **'Desafío Diario'**
  String get onboardingDesafioDiario;

  /// No description provided for @onboardingPersonalizacion.
  ///
  /// In es, this message translates to:
  /// **'Personalización'**
  String get onboardingPersonalizacion;

  /// No description provided for @onboardingTutorialCompletado.
  ///
  /// In es, this message translates to:
  /// **'¡TUTORIAL COMPLETADO!'**
  String get onboardingTutorialCompletado;

  /// No description provided for @onboardingHasGanado.
  ///
  /// In es, this message translates to:
  /// **'Has ganado:'**
  String get onboardingHasGanado;

  /// No description provided for @onboardingT100Gemas.
  ///
  /// In es, this message translates to:
  /// **'100 GEMAS'**
  String get onboardingT100Gemas;

  /// No description provided for @onboardingT25Fichas.
  ///
  /// In es, this message translates to:
  /// **'25 Fichas'**
  String get onboardingT25Fichas;

  /// No description provided for @onboardingFondoHorizonteCelestial.
  ///
  /// In es, this message translates to:
  /// **'Fondo: Horizonte Celestial'**
  String get onboardingFondoHorizonteCelestial;

  /// No description provided for @onboardingInsigniaIniciado.
  ///
  /// In es, this message translates to:
  /// **'Insignia: Iniciado'**
  String get onboardingInsigniaIniciado;

  /// No description provided for @onboardingIrAlInicio.
  ///
  /// In es, this message translates to:
  /// **'IR AL INICIO'**
  String get onboardingIrAlInicio;

  /// No description provided for @onboardingBienvenido.
  ///
  /// In es, this message translates to:
  /// **'¡BIENVENIDO!'**
  String get onboardingBienvenido;

  /// No description provided for @onboardingTocaParaSeguir.
  ///
  /// In es, this message translates to:
  /// **'Toca para seguir'**
  String get onboardingTocaParaSeguir;

  /// No description provided for @onboardingColocaUnNumero.
  ///
  /// In es, this message translates to:
  /// **'Coloca un número'**
  String get onboardingColocaUnNumero;

  /// No description provided for @onboardingTocaUnaCeldaVacia.
  ///
  /// In es, this message translates to:
  /// **'Toca una celda vacía,\nluego el número en el teclado.'**
  String get onboardingTocaUnaCeldaVacia;

  /// No description provided for @onboardingFilasYColumnas.
  ///
  /// In es, this message translates to:
  /// **'Filas y columnas'**
  String get onboardingFilasYColumnas;

  /// No description provided for @onboardingCadaNumeroApareceUna.
  ///
  /// In es, this message translates to:
  /// **'Cada número aparece\nuna vez por fila y columna.'**
  String get onboardingCadaNumeroApareceUna;

  /// No description provided for @onboardingBloques.
  ///
  /// In es, this message translates to:
  /// **'Bloques'**
  String get onboardingBloques;

  /// No description provided for @onboardingTambienUnaVezPor.
  ///
  /// In es, this message translates to:
  /// **'También una vez por\ncada bloque 2×2.'**
  String get onboardingTambienUnaVezPor;

  /// No description provided for @onboardingNotas.
  ///
  /// In es, this message translates to:
  /// **'Notas'**
  String get onboardingNotas;

  /// No description provided for @onboardingUsaNotasParaMarcar.
  ///
  /// In es, this message translates to:
  /// **'Usa notas para marcar\nposibles candidatos.'**
  String get onboardingUsaNotasParaMarcar;

  /// No description provided for @onboardingFlujoCompleto.
  ///
  /// In es, this message translates to:
  /// **'Flujo completo'**
  String get onboardingFlujoCompleto;

  /// No description provided for @onboardingCombinaTodoNotasFilas.
  ///
  /// In es, this message translates to:
  /// **'Combina todo:\nnotas, filas, bloques.'**
  String get onboardingCombinaTodoNotasFilas;

  /// No description provided for @profilePerfil.
  ///
  /// In es, this message translates to:
  /// **'PERFIL'**
  String get profilePerfil;

  /// No description provided for @profileError.
  ///
  /// In es, this message translates to:
  /// **'Error: {e}'**
  String profileError(Object e);

  /// No description provided for @profileNivel.
  ///
  /// In es, this message translates to:
  /// **'NIVEL {level}'**
  String profileNivel(Object level);

  /// No description provided for @profileXpTotal.
  ///
  /// In es, this message translates to:
  /// **'{totalXp} XP total'**
  String profileXpTotal(Object totalXp);

  /// No description provided for @profileXp.
  ///
  /// In es, this message translates to:
  /// **'{currentXp} / {xpForNext} XP'**
  String profileXp(Object currentXp, Object xpForNext);

  /// No description provided for @profileEstadisticas.
  ///
  /// In es, this message translates to:
  /// **'ESTADÍSTICAS'**
  String get profileEstadisticas;

  /// No description provided for @profileProgresion.
  ///
  /// In es, this message translates to:
  /// **'PROGRESIÓN'**
  String get profileProgresion;

  /// No description provided for @profileVictoriasEnClasicoY.
  ///
  /// In es, this message translates to:
  /// **'Victorias en clásico y desafío diario'**
  String get profileVictoriasEnClasicoY;

  /// No description provided for @progressionMisiones.
  ///
  /// In es, this message translates to:
  /// **'MISIONES'**
  String get progressionMisiones;

  /// No description provided for @progressionNoHayMisionesHoy.
  ///
  /// In es, this message translates to:
  /// **'No hay misiones hoy'**
  String get progressionNoHayMisionesHoy;

  /// No description provided for @progressionVuelveMananaParaNuevos.
  ///
  /// In es, this message translates to:
  /// **'Vuelve mañana para nuevos desafíos.'**
  String get progressionVuelveMananaParaNuevos;

  /// No description provided for @progressionMisionesDiarias.
  ///
  /// In es, this message translates to:
  /// **'MISIONES DIARIAS'**
  String get progressionMisionesDiarias;

  /// No description provided for @progressionCompletaDesafiosParaGanar.
  ///
  /// In es, this message translates to:
  /// **'Completa desafíos para ganar XP, gemas y fichas'**
  String get progressionCompletaDesafiosParaGanar;

  /// No description provided for @progressionDeCompletadas.
  ///
  /// In es, this message translates to:
  /// **'{done} de {total} completadas'**
  String progressionDeCompletadas(Object done, Object total);

  /// No description provided for @progressionCompletada.
  ///
  /// In es, this message translates to:
  /// **'¡COMPLETADA!'**
  String get progressionCompletada;

  /// No description provided for @progressionXp.
  ///
  /// In es, this message translates to:
  /// **'+{xp} XP'**
  String progressionXp(Object xp);

  /// No description provided for @rewardsMasEnTuArmario.
  ///
  /// In es, this message translates to:
  /// **'+{length} más en tu armario'**
  String rewardsMasEnTuArmario(Object length);

  /// No description provided for @settingsModoDeAsistencia.
  ///
  /// In es, this message translates to:
  /// **'MODO DE ASISTENCIA'**
  String get settingsModoDeAsistencia;

  /// No description provided for @settingsElBonoUsaEl.
  ///
  /// In es, this message translates to:
  /// **'El bono usa el modo más fácil que tuviste durante la partida. En la campaña mandan las reglas del nivel.'**
  String get settingsElBonoUsaEl;

  /// No description provided for @settingsSonidoYVibracion.
  ///
  /// In es, this message translates to:
  /// **'SONIDO Y VIBRACIÓN'**
  String get settingsSonidoYVibracion;

  /// No description provided for @settingsSonido.
  ///
  /// In es, this message translates to:
  /// **'Sonido'**
  String get settingsSonido;

  /// No description provided for @settingsEfectosAlJugar.
  ///
  /// In es, this message translates to:
  /// **'Efectos al jugar'**
  String get settingsEfectosAlJugar;

  /// No description provided for @settingsMusica.
  ///
  /// In es, this message translates to:
  /// **'Música'**
  String get settingsMusica;

  /// No description provided for @settingsMelodiasDelMenuY.
  ///
  /// In es, this message translates to:
  /// **'Melodías del menú y de la partida'**
  String get settingsMelodiasDelMenuY;

  /// No description provided for @settingsVibrarAlError.
  ///
  /// In es, this message translates to:
  /// **'Vibrar al error'**
  String get settingsVibrarAlError;

  /// No description provided for @settingsTableroYAyudas.
  ///
  /// In es, this message translates to:
  /// **'TABLERO Y AYUDAS'**
  String get settingsTableroYAyudas;

  /// No description provided for @settingsResaltarRegionSeleccionada.
  ///
  /// In es, this message translates to:
  /// **'Resaltar región seleccionada'**
  String get settingsResaltarRegionSeleccionada;

  /// No description provided for @settingsIluminarFilaColumnaY.
  ///
  /// In es, this message translates to:
  /// **'Iluminar fila, columna y bloque de la celda activa'**
  String get settingsIluminarFilaColumnaY;

  /// No description provided for @settingsResaltarIguales.
  ///
  /// In es, this message translates to:
  /// **'Resaltar iguales'**
  String get settingsResaltarIguales;

  /// No description provided for @settingsIluminarTodasLasCeldas.
  ///
  /// In es, this message translates to:
  /// **'Iluminar todas las celdas con el mismo número'**
  String get settingsIluminarTodasLasCeldas;

  /// No description provided for @settingsAnimacionesTablero.
  ///
  /// In es, this message translates to:
  /// **'Animaciones tablero'**
  String get settingsAnimacionesTablero;

  /// No description provided for @settingsEfectosVisualesAlCompletar.
  ///
  /// In es, this message translates to:
  /// **'Efectos visuales al completar filas, columnas y bloques'**
  String get settingsEfectosVisualesAlCompletar;

  /// No description provided for @settingsSubcuadrosIntensos.
  ///
  /// In es, this message translates to:
  /// **'Subcuadros intensos'**
  String get settingsSubcuadrosIntensos;

  /// No description provided for @settingsMayorContrasteEnBordes.
  ///
  /// In es, this message translates to:
  /// **'Mayor contraste en bordes de bloques para mejor legibilidad'**
  String get settingsMayorContrasteEnBordes;

  /// No description provided for @settingsMostrarAutocompletar.
  ///
  /// In es, this message translates to:
  /// **'Mostrar autocompletar'**
  String get settingsMostrarAutocompletar;

  /// No description provided for @settingsBotonParaCompletarAutomaticamente.
  ///
  /// In es, this message translates to:
  /// **'Botón para completar automáticamente las celdas restantes'**
  String get settingsBotonParaCompletarAutomaticamente;

  /// No description provided for @settingsAutoCandidatos.
  ///
  /// In es, this message translates to:
  /// **'Auto candidatos'**
  String get settingsAutoCandidatos;

  /// No description provided for @settingsConLasNotasAvanzadas.
  ///
  /// In es, this message translates to:
  /// **'Con las notas avanzadas activas, las mantiene al día'**
  String get settingsConLasNotasAvanzadas;

  /// No description provided for @settingsDatos.
  ///
  /// In es, this message translates to:
  /// **'DATOS'**
  String get settingsDatos;

  /// No description provided for @settingsResetTablerosJugados.
  ///
  /// In es, this message translates to:
  /// **'Reset tableros jugados'**
  String get settingsResetTablerosJugados;

  /// No description provided for @settingsPermiteVolverAJugar.
  ///
  /// In es, this message translates to:
  /// **'Permite volver a jugar tableros ya completados'**
  String get settingsPermiteVolverAJugar;

  /// No description provided for @settingsResetearHistorialDeTableros.
  ///
  /// In es, this message translates to:
  /// **'Resetear historial de tableros'**
  String get settingsResetearHistorialDeTableros;

  /// No description provided for @settingsSeBorraraElRegistro.
  ///
  /// In es, this message translates to:
  /// **'Se borrará el registro de tableros jugados. Las estadísticas no se modificarán.'**
  String get settingsSeBorraraElRegistro;

  /// No description provided for @settingsHistorialDeTablerosReseteado.
  ///
  /// In es, this message translates to:
  /// **'Historial de tableros reseteado'**
  String get settingsHistorialDeTablerosReseteado;

  /// No description provided for @settingsResetDeEstadisticas.
  ///
  /// In es, this message translates to:
  /// **'Reset de estadísticas'**
  String get settingsResetDeEstadisticas;

  /// No description provided for @settingsBorraTablerosJugadosEstadisticas.
  ///
  /// In es, this message translates to:
  /// **'Borra tableros jugados, estadísticas y caché de partidas'**
  String get settingsBorraTablerosJugadosEstadisticas;

  /// No description provided for @settingsResetearEstadisticas.
  ///
  /// In es, this message translates to:
  /// **'Resetear estadísticas'**
  String get settingsResetearEstadisticas;

  /// No description provided for @settingsSeBorraranEstadisticasY.
  ///
  /// In es, this message translates to:
  /// **'Se borrarán estadísticas y tableros jugados. Tu nivel, monedas y compras se conservan. No se puede deshacer.'**
  String get settingsSeBorraranEstadisticasY;

  /// No description provided for @settingsEstadisticasReseteadas.
  ///
  /// In es, this message translates to:
  /// **'Estadísticas reseteadas'**
  String get settingsEstadisticasReseteadas;

  /// No description provided for @settingsAvisos.
  ///
  /// In es, this message translates to:
  /// **'AVISOS'**
  String get settingsAvisos;

  /// No description provided for @settingsRecordatorios.
  ///
  /// In es, this message translates to:
  /// **'Recordatorios'**
  String get settingsRecordatorios;

  /// No description provided for @settingsPocosAvisosNuncaMas.
  ///
  /// In es, this message translates to:
  /// **'Pocos avisos, nunca más de dos al día'**
  String get settingsPocosAvisosNuncaMas;

  /// No description provided for @settingsGiroGratisDeLa.
  ///
  /// In es, this message translates to:
  /// **'Giro gratis de la ruleta'**
  String get settingsGiroGratisDeLa;

  /// No description provided for @settingsCuandoVuelveAEstar.
  ///
  /// In es, this message translates to:
  /// **'Cuando vuelve a estar disponible'**
  String get settingsCuandoVuelveAEstar;

  /// No description provided for @settingsDesafioDiario.
  ///
  /// In es, this message translates to:
  /// **'Desafío diario'**
  String get settingsDesafioDiario;

  /// No description provided for @settingsSiTodaviaNoHas.
  ///
  /// In es, this message translates to:
  /// **'Si todavía no has ganado hoy'**
  String get settingsSiTodaviaNoHas;

  /// No description provided for @settingsRachaEnRiesgo.
  ///
  /// In es, this message translates to:
  /// **'Racha en riesgo'**
  String get settingsRachaEnRiesgo;

  /// No description provided for @settingsAntesDeQueSe.
  ///
  /// In es, this message translates to:
  /// **'Antes de que se acabe el día'**
  String get settingsAntesDeQueSe;

  /// No description provided for @settingsLegalYAyuda.
  ///
  /// In es, this message translates to:
  /// **'LEGAL Y AYUDA'**
  String get settingsLegalYAyuda;

  /// No description provided for @settingsPoliticaDePrivacidad.
  ///
  /// In es, this message translates to:
  /// **'Política de privacidad'**
  String get settingsPoliticaDePrivacidad;

  /// No description provided for @settingsQueDatosUsaEl.
  ///
  /// In es, this message translates to:
  /// **'Qué datos usa el juego y tus derechos'**
  String get settingsQueDatosUsaEl;

  /// No description provided for @settingsTerminosDeUso.
  ///
  /// In es, this message translates to:
  /// **'Términos de uso'**
  String get settingsTerminosDeUso;

  /// No description provided for @settingsReglasDelJuegoY.
  ///
  /// In es, this message translates to:
  /// **'Reglas del juego y monedas virtuales'**
  String get settingsReglasDelJuegoY;

  /// No description provided for @settingsProbabilidades.
  ///
  /// In es, this message translates to:
  /// **'Probabilidades'**
  String get settingsProbabilidades;

  /// No description provided for @settingsQuePuedeSalirEn.
  ///
  /// In es, this message translates to:
  /// **'Qué puede salir en la ruleta y los cofres'**
  String get settingsQuePuedeSalirEn;

  /// No description provided for @settingsComprasYReembolsos.
  ///
  /// In es, this message translates to:
  /// **'Compras y reembolsos'**
  String get settingsComprasYReembolsos;

  /// No description provided for @settingsPagosRetractoYReversion.
  ///
  /// In es, this message translates to:
  /// **'Pagos, retracto y reversión'**
  String get settingsPagosRetractoYReversion;

  /// No description provided for @settingsAnuncios.
  ///
  /// In es, this message translates to:
  /// **'Anuncios'**
  String get settingsAnuncios;

  /// No description provided for @settingsAnunciosConRecompensaY.
  ///
  /// In es, this message translates to:
  /// **'Anuncios con recompensa y tu elección'**
  String get settingsAnunciosConRecompensaY;

  /// No description provided for @settingsLicencias.
  ///
  /// In es, this message translates to:
  /// **'Licencias'**
  String get settingsLicencias;

  /// No description provided for @settingsFuentesYBibliotecasDe.
  ///
  /// In es, this message translates to:
  /// **'Fuentes y bibliotecas de terceros'**
  String get settingsFuentesYBibliotecasDe;

  /// No description provided for @settingsContacto.
  ///
  /// In es, this message translates to:
  /// **'{appName} {version} · Contacto: {contact}'**
  String settingsContacto(Object appName, Object version, Object contact);

  /// No description provided for @settingsAjustes.
  ///
  /// In es, this message translates to:
  /// **'AJUSTES'**
  String get settingsAjustes;

  /// No description provided for @settingsCancelar.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get settingsCancelar;

  /// No description provided for @settingsContinuar.
  ///
  /// In es, this message translates to:
  /// **'Continuar'**
  String get settingsContinuar;

  /// No description provided for @settingsClasico.
  ///
  /// In es, this message translates to:
  /// **'Clásico'**
  String get settingsClasico;

  /// No description provided for @settingsCasual.
  ///
  /// In es, this message translates to:
  /// **'Casual'**
  String get settingsCasual;

  /// No description provided for @settingsExperto.
  ///
  /// In es, this message translates to:
  /// **'Experto'**
  String get settingsExperto;

  /// No description provided for @settingsExtremo.
  ///
  /// In es, this message translates to:
  /// **'Extremo'**
  String get settingsExtremo;

  /// No description provided for @settingsIntensidad.
  ///
  /// In es, this message translates to:
  /// **'Intensidad'**
  String get settingsIntensidad;

  /// No description provided for @statsLogros.
  ///
  /// In es, this message translates to:
  /// **'LOGROS'**
  String get statsLogros;

  /// No description provided for @statsError.
  ///
  /// In es, this message translates to:
  /// **'Error: {e}'**
  String statsError(Object e);

  /// No description provided for @statsPartidasJugadas.
  ///
  /// In es, this message translates to:
  /// **'Partidas jugadas'**
  String get statsPartidasJugadas;

  /// No description provided for @statsPartidasIniciadas.
  ///
  /// In es, this message translates to:
  /// **'Partidas iniciadas'**
  String get statsPartidasIniciadas;

  /// No description provided for @statsVictorias.
  ///
  /// In es, this message translates to:
  /// **'Victorias'**
  String get statsVictorias;

  /// No description provided for @statsDerrotas.
  ///
  /// In es, this message translates to:
  /// **'Derrotas'**
  String get statsDerrotas;

  /// No description provided for @statsAbandonadas.
  ///
  /// In es, this message translates to:
  /// **'Abandonadas'**
  String get statsAbandonadas;

  /// No description provided for @statsVictorias2.
  ///
  /// In es, this message translates to:
  /// **'Victorias %'**
  String get statsVictorias2;

  /// No description provided for @statsTiempoTotalJugado.
  ///
  /// In es, this message translates to:
  /// **'Tiempo total jugado'**
  String get statsTiempoTotalJugado;

  /// No description provided for @statsMejorTiempoGlobal.
  ///
  /// In es, this message translates to:
  /// **'Mejor tiempo global'**
  String get statsMejorTiempoGlobal;

  /// No description provided for @statsRachaActual.
  ///
  /// In es, this message translates to:
  /// **'Racha actual'**
  String get statsRachaActual;

  /// No description provided for @statsRachaMaxima.
  ///
  /// In es, this message translates to:
  /// **'Racha maxima'**
  String get statsRachaMaxima;

  /// No description provided for @statsVictoriasConPistas.
  ///
  /// In es, this message translates to:
  /// **'Victorias con pistas'**
  String get statsVictoriasConPistas;

  /// No description provided for @statsVictoriasPerfectas.
  ///
  /// In es, this message translates to:
  /// **'Victorias perfectas'**
  String get statsVictoriasPerfectas;

  /// No description provided for @statsCompletadasConAutocomplete.
  ///
  /// In es, this message translates to:
  /// **'Completadas con autocomplete'**
  String get statsCompletadasConAutocomplete;

  /// No description provided for @statsCompletadasConPistas.
  ///
  /// In es, this message translates to:
  /// **'Completadas con pistas'**
  String get statsCompletadasConPistas;

  /// No description provided for @statsTotalPistasUsadas.
  ///
  /// In es, this message translates to:
  /// **'Total pistas usadas'**
  String get statsTotalPistasUsadas;

  /// No description provided for @statsComboMaximo.
  ///
  /// In es, this message translates to:
  /// **'Combo máximo'**
  String get statsComboMaximo;

  /// No description provided for @statsNotasUsadas.
  ///
  /// In es, this message translates to:
  /// **'Notas usadas'**
  String get statsNotasUsadas;

  /// No description provided for @statsResetEstadisticas.
  ///
  /// In es, this message translates to:
  /// **'RESET ESTADÍSTICAS'**
  String get statsResetEstadisticas;

  /// No description provided for @statsResetearEstadisticas.
  ///
  /// In es, this message translates to:
  /// **'Resetear estadisticas'**
  String get statsResetearEstadisticas;

  /// No description provided for @statsSeBorraranTodasLas.
  ///
  /// In es, this message translates to:
  /// **'Se borraran todas las estadisticas.'**
  String get statsSeBorraranTodasLas;

  /// No description provided for @statsResetear.
  ///
  /// In es, this message translates to:
  /// **'Resetear'**
  String get statsResetear;

  /// No description provided for @statsCompletaLosRequisitosPara.
  ///
  /// In es, this message translates to:
  /// **'Completa los requisitos para desbloquear'**
  String get statsCompletaLosRequisitosPara;

  /// No description provided for @statsVictoriasEn.
  ///
  /// In es, this message translates to:
  /// **'victorias en {sourceDifficulty}'**
  String statsVictoriasEn(Object sourceDifficulty);

  /// No description provided for @statsMejorTiempo.
  ///
  /// In es, this message translates to:
  /// **'Mejor tiempo'**
  String get statsMejorTiempo;

  /// No description provided for @statsTiempoTotal.
  ///
  /// In es, this message translates to:
  /// **'Tiempo total'**
  String get statsTiempoTotal;

  /// No description provided for @statsTiempoPromedio.
  ///
  /// In es, this message translates to:
  /// **'Tiempo promedio'**
  String get statsTiempoPromedio;

  /// No description provided for @statsPistasUsadas.
  ///
  /// In es, this message translates to:
  /// **'Pistas usadas'**
  String get statsPistasUsadas;

  /// No description provided for @statsAutocomplete.
  ///
  /// In es, this message translates to:
  /// **'Autocomplete'**
  String get statsAutocomplete;

  /// No description provided for @statsConPistas.
  ///
  /// In es, this message translates to:
  /// **'Con pistas'**
  String get statsConPistas;

  /// No description provided for @statsProgresoDesbloqueoSiguiente.
  ///
  /// In es, this message translates to:
  /// **'Progreso desbloqueo siguiente'**
  String get statsProgresoDesbloqueoSiguiente;

  /// No description provided for @statsProgresoDeDesbloqueo.
  ///
  /// In es, this message translates to:
  /// **'PROGRESO DE DESBLOQUEO'**
  String get statsProgresoDeDesbloqueo;

  /// No description provided for @statsRachaDiaria.
  ///
  /// In es, this message translates to:
  /// **'Racha diaria'**
  String get statsRachaDiaria;

  /// No description provided for @statsMejorRachaDiaria.
  ///
  /// In es, this message translates to:
  /// **'Mejor racha diaria'**
  String get statsMejorRachaDiaria;

  /// No description provided for @statsErroresTotales.
  ///
  /// In es, this message translates to:
  /// **'Errores totales'**
  String get statsErroresTotales;

  /// No description provided for @statsPerfectas.
  ///
  /// In es, this message translates to:
  /// **'Perfectas'**
  String get statsPerfectas;

  /// No description provided for @statsProgreso.
  ///
  /// In es, this message translates to:
  /// **'PROGRESO'**
  String get statsProgreso;

  /// No description provided for @statsCompletados.
  ///
  /// In es, this message translates to:
  /// **'Completados'**
  String get statsCompletados;

  /// No description provided for @statsEstrellas.
  ///
  /// In es, this message translates to:
  /// **'Estrellas'**
  String get statsEstrellas;

  /// No description provided for @statsPlatinados.
  ///
  /// In es, this message translates to:
  /// **'Platinados (★★★)'**
  String get statsPlatinados;

  /// No description provided for @statsCompletado.
  ///
  /// In es, this message translates to:
  /// **'% Completado'**
  String get statsCompletado;

  /// No description provided for @statsBatalla.
  ///
  /// In es, this message translates to:
  /// **'BATALLA'**
  String get statsBatalla;

  /// No description provided for @statsJefesDerrotados.
  ///
  /// In es, this message translates to:
  /// **'Jefes Derrotados'**
  String get statsJefesDerrotados;

  /// No description provided for @statsJefesPerfectos.
  ///
  /// In es, this message translates to:
  /// **'Jefes Perfectos'**
  String get statsJefesPerfectos;

  /// No description provided for @statsRachaActual2.
  ///
  /// In es, this message translates to:
  /// **'Racha Actual'**
  String get statsRachaActual2;

  /// No description provided for @statsMejorRacha.
  ///
  /// In es, this message translates to:
  /// **'Mejor Racha'**
  String get statsMejorRacha;

  /// No description provided for @statsErroresTotales2.
  ///
  /// In es, this message translates to:
  /// **'Errores Totales'**
  String get statsErroresTotales2;

  /// No description provided for @statsStatsBossGuardadas.
  ///
  /// In es, this message translates to:
  /// **'Stats Boss (guardadas)'**
  String get statsStatsBossGuardadas;

  /// No description provided for @statsCampana.
  ///
  /// In es, this message translates to:
  /// **'CAMPAÑA'**
  String get statsCampana;

  /// No description provided for @statsNivelesCompletados.
  ///
  /// In es, this message translates to:
  /// **'{completed} / {totalLevels} niveles completados'**
  String statsNivelesCompletados(Object completed, Object totalLevels);

  /// No description provided for @statsTokens.
  ///
  /// In es, this message translates to:
  /// **'Tokens'**
  String get statsTokens;

  /// No description provided for @statsGemas.
  ///
  /// In es, this message translates to:
  /// **'Gemas'**
  String get statsGemas;

  /// No description provided for @wheelNoTienesGirosDisponibles.
  ///
  /// In es, this message translates to:
  /// **'No tienes giros disponibles. Vuelve mañana.'**
  String get wheelNoTienesGirosDisponibles;

  /// No description provided for @wheelRuletaDeLaSuerte.
  ///
  /// In es, this message translates to:
  /// **'RULETA DE LA SUERTE'**
  String get wheelRuletaDeLaSuerte;

  /// No description provided for @wheelX2ActivoTuProximo.
  ///
  /// In es, this message translates to:
  /// **'✨ x2 ACTIVO: tu próximo premio se duplica'**
  String get wheelX2ActivoTuProximo;

  /// No description provided for @wheelRuleta.
  ///
  /// In es, this message translates to:
  /// **'RULETA'**
  String get wheelRuleta;

  /// No description provided for @wheelSinConexion.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión'**
  String get wheelSinConexion;

  /// No description provided for @wheelLimiteGirosAlmacenadosUsa.
  ///
  /// In es, this message translates to:
  /// **'Límite: {wheelMaxStoredSpins} giros almacenados. Usa algunos antes de comprar más.'**
  String wheelLimiteGirosAlmacenadosUsa(Object wheelMaxStoredSpins);

  /// No description provided for @wheelX2ActivoTuProximo2.
  ///
  /// In es, this message translates to:
  /// **'✨ x2 ACTIVO · tu próximo premio se duplica'**
  String get wheelX2ActivoTuProximo2;

  /// No description provided for @wheelVerAnuncio.
  ///
  /// In es, this message translates to:
  /// **'Ver anuncio'**
  String get wheelVerAnuncio;

  /// No description provided for @wheelT1Giro.
  ///
  /// In es, this message translates to:
  /// **'+1 giro'**
  String get wheelT1Giro;

  /// No description provided for @wheelComprarGiros.
  ///
  /// In es, this message translates to:
  /// **'Comprar giros'**
  String get wheelComprarGiros;

  /// No description provided for @wheelXActivo.
  ///
  /// In es, this message translates to:
  /// **'✨ x{shownMultiplier} ACTIVO'**
  String wheelXActivo(Object shownMultiplier);

  /// No description provided for @wheelTuProximoPremioSe.
  ///
  /// In es, this message translates to:
  /// **'Tu próximo premio se duplica'**
  String get wheelTuProximoPremioSe;

  /// No description provided for @wheelComprarConFichas.
  ///
  /// In es, this message translates to:
  /// **'COMPRAR CON FICHAS'**
  String get wheelComprarConFichas;

  /// No description provided for @wheelGiro.
  ///
  /// In es, this message translates to:
  /// **'{spins, plural, =1{+1 giro} other{+{spins} giros}}'**
  String wheelGiro(int spins);

  /// No description provided for @wheelAhorras.
  ///
  /// In es, this message translates to:
  /// **'Ahorras {saving}%'**
  String wheelAhorras(Object saving);

  /// No description provided for @wheelSinTiradas.
  ///
  /// In es, this message translates to:
  /// **'SIN TIRADAS'**
  String get wheelSinTiradas;

  /// No description provided for @sharedPartidaGuardada.
  ///
  /// In es, this message translates to:
  /// **'PARTIDA GUARDADA'**
  String get sharedPartidaGuardada;

  /// No description provided for @sharedTienesUnaPartidaGuardada.
  ///
  /// In es, this message translates to:
  /// **'Tienes una partida guardada en {mode}.'**
  String sharedTienesUnaPartidaGuardada(String mode);

  /// No description provided for @sharedPartidaEncontrada.
  ///
  /// In es, this message translates to:
  /// **'PARTIDA ENCONTRADA'**
  String get sharedPartidaEncontrada;

  /// No description provided for @sharedTienesUnaPartidaSin.
  ///
  /// In es, this message translates to:
  /// **'Tienes una partida sin terminar en {mode}.'**
  String sharedTienesUnaPartidaSin(String mode);

  /// No description provided for @sharedSalirDePartida.
  ///
  /// In es, this message translates to:
  /// **'SALIR DE PARTIDA'**
  String get sharedSalirDePartida;

  /// No description provided for @sharedProgreso.
  ///
  /// In es, this message translates to:
  /// **'Progreso'**
  String get sharedProgreso;

  /// No description provided for @sharedPistas.
  ///
  /// In es, this message translates to:
  /// **'Pistas'**
  String get sharedPistas;

  /// No description provided for @sharedPuedesGuardarTuProgreso.
  ///
  /// In es, this message translates to:
  /// **'Puedes guardar tu progreso antes de salir'**
  String get sharedPuedesGuardarTuProgreso;

  /// No description provided for @sharedGuardarPartida.
  ///
  /// In es, this message translates to:
  /// **'GUARDAR PARTIDA'**
  String get sharedGuardarPartida;

  /// No description provided for @sharedContinuarJugando.
  ///
  /// In es, this message translates to:
  /// **'CONTINUAR JUGANDO'**
  String get sharedContinuarJugando;

  /// No description provided for @sharedNuevaPartida.
  ///
  /// In es, this message translates to:
  /// **'NUEVA PARTIDA'**
  String get sharedNuevaPartida;

  /// No description provided for @sharedReiniciar.
  ///
  /// In es, this message translates to:
  /// **'REINICIAR'**
  String get sharedReiniciar;

  /// No description provided for @sharedSalir.
  ///
  /// In es, this message translates to:
  /// **'SALIR'**
  String get sharedSalir;

  /// No description provided for @sharedPartidaGuardadaDetectada.
  ///
  /// In es, this message translates to:
  /// **'PARTIDA GUARDADA DETECTADA'**
  String get sharedPartidaGuardadaDetectada;

  /// No description provided for @sharedTienesUnaPartidaGuardada2.
  ///
  /// In es, this message translates to:
  /// **'Tienes una partida guardada en curso'**
  String get sharedTienesUnaPartidaGuardada2;

  /// No description provided for @sharedEmpezarNueva.
  ///
  /// In es, this message translates to:
  /// **'EMPEZAR NUEVA'**
  String get sharedEmpezarNueva;

  /// No description provided for @campaignProximamente2.
  ///
  /// In es, this message translates to:
  /// **'Próximamente'**
  String get campaignProximamente2;

  /// No description provided for @campaignCompletaElMundoAnterior.
  ///
  /// In es, this message translates to:
  /// **'Completa el mundo anterior'**
  String get campaignCompletaElMundoAnterior;

  /// No description provided for @campaignCofreListo.
  ///
  /// In es, this message translates to:
  /// **'🎁 ¡Cofre listo!'**
  String get campaignCofreListo;

  /// No description provided for @campaignCofres.
  ///
  /// In es, this message translates to:
  /// **'🎁 {opened}/{length} cofres'**
  String campaignCofres(Object opened, Object length);

  /// No description provided for @campaignCofrePequeno.
  ///
  /// In es, this message translates to:
  /// **'Cofre pequeño'**
  String get campaignCofrePequeno;

  /// No description provided for @campaignCofreDelMundo.
  ///
  /// In es, this message translates to:
  /// **'Cofre del mundo'**
  String get campaignCofreDelMundo;

  /// No description provided for @campaignCofreDeJefe.
  ///
  /// In es, this message translates to:
  /// **'Cofre de jefe'**
  String get campaignCofreDeJefe;

  /// No description provided for @campaignCofreDeLaCorona.
  ///
  /// In es, this message translates to:
  /// **'¡Cofre de la corona!'**
  String get campaignCofreDeLaCorona;

  /// No description provided for @campaignAJugar.
  ///
  /// In es, this message translates to:
  /// **'¡A JUGAR!'**
  String get campaignAJugar;

  /// No description provided for @campaignSiguiente.
  ///
  /// In es, this message translates to:
  /// **'SIGUIENTE'**
  String get campaignSiguiente;

  /// No description provided for @campaignJefe2.
  ///
  /// In es, this message translates to:
  /// **'JEFE · {bossLabel}'**
  String campaignJefe2(Object bossLabel);

  /// No description provided for @campaignPistasInventarioLleno.
  ///
  /// In es, this message translates to:
  /// **'Pistas: inventario lleno'**
  String get campaignPistasInventarioLleno;

  /// No description provided for @campaignNotasAvanzadasInventarioLleno.
  ///
  /// In es, this message translates to:
  /// **'Notas avanzadas: inventario lleno'**
  String get campaignNotasAvanzadasInventarioLleno;

  /// No description provided for @campaignToca3Veces.
  ///
  /// In es, this message translates to:
  /// **'¡Toca 3 veces!'**
  String get campaignToca3Veces;

  /// No description provided for @campaignToca2VecesMas.
  ///
  /// In es, this message translates to:
  /// **'¡Toca 2 veces más!'**
  String get campaignToca2VecesMas;

  /// No description provided for @campaignUnaMas.
  ///
  /// In es, this message translates to:
  /// **'¡Una más!'**
  String get campaignUnaMas;

  /// No description provided for @campaignTocaParaSeguir.
  ///
  /// In es, this message translates to:
  /// **'Toca para seguir'**
  String get campaignTocaParaSeguir;

  /// No description provided for @campaignVolverAlMapa.
  ///
  /// In es, this message translates to:
  /// **'VOLVER AL MAPA'**
  String get campaignVolverAlMapa;

  /// No description provided for @campaignSiguienteNivel.
  ///
  /// In es, this message translates to:
  /// **'SIGUIENTE NIVEL'**
  String get campaignSiguienteNivel;

  /// No description provided for @campaignMiniSudoku.
  ///
  /// In es, this message translates to:
  /// **'Mini Sudoku'**
  String get campaignMiniSudoku;

  /// No description provided for @campaignSudoku66.
  ///
  /// In es, this message translates to:
  /// **'Sudoku 6×6'**
  String get campaignSudoku66;

  /// No description provided for @campaignSudoku88.
  ///
  /// In es, this message translates to:
  /// **'Sudoku 8×8'**
  String get campaignSudoku88;

  /// No description provided for @campaignSudokuClasico.
  ///
  /// In es, this message translates to:
  /// **'Sudoku Clásico'**
  String get campaignSudokuClasico;

  /// No description provided for @campaignAbriTuCofre.
  ///
  /// In es, this message translates to:
  /// **'¡Abre tu cofre!'**
  String get campaignAbriTuCofre;

  /// No description provided for @campaignFalta1Nivel.
  ///
  /// In es, this message translates to:
  /// **'¡Falta 1 nivel!'**
  String get campaignFalta1Nivel;

  /// No description provided for @campaignFaltanNiveles.
  ///
  /// In es, this message translates to:
  /// **'¡Faltan {left} niveles!'**
  String campaignFaltanNiveles(Object left);

  /// No description provided for @campaignAbierto.
  ///
  /// In es, this message translates to:
  /// **'ABIERTO'**
  String get campaignAbierto;

  /// No description provided for @campaignAbrir.
  ///
  /// In es, this message translates to:
  /// **'¡ABRIR!'**
  String get campaignAbrir;

  /// No description provided for @campaignFalta1.
  ///
  /// In es, this message translates to:
  /// **'¡FALTA 1!'**
  String get campaignFalta1;

  /// No description provided for @campaignFaltan.
  ///
  /// In es, this message translates to:
  /// **'¡FALTAN {left}!'**
  String campaignFaltan(Object left);

  /// No description provided for @campaignGranCofre.
  ///
  /// In es, this message translates to:
  /// **'GRAN COFRE'**
  String get campaignGranCofre;

  /// No description provided for @campaignCofre.
  ///
  /// In es, this message translates to:
  /// **'COFRE'**
  String get campaignCofre;

  /// No description provided for @challengeRachaDiariaHoyYa.
  ///
  /// In es, this message translates to:
  /// **'Racha diaria: {days}. Hoy ya sumaste'**
  String challengeRachaDiariaHoyYa(Object days);

  /// No description provided for @challengeRacha.
  ///
  /// In es, this message translates to:
  /// **'RACHA'**
  String get challengeRacha;

  /// No description provided for @challengeFalta1Dia.
  ///
  /// In es, this message translates to:
  /// **'Falta 1 día'**
  String get challengeFalta1Dia;

  /// No description provided for @challengeFaltanDias.
  ///
  /// In es, this message translates to:
  /// **'Faltan {daysLeft} días'**
  String challengeFaltanDias(Object daysLeft);

  /// No description provided for @challengeProtectorDeRachaUsado.
  ///
  /// In es, this message translates to:
  /// **'¡Protector de racha usado! Te quedan {remaining}.'**
  String challengeProtectorDeRachaUsado(Object remaining);

  /// No description provided for @challengePerdisteTuRachaDiaria.
  ///
  /// In es, this message translates to:
  /// **'¡Perdiste tu racha diaria! No tenías suficientes protectores.'**
  String get challengePerdisteTuRachaDiaria;

  /// No description provided for @challengeFaltanDias2.
  ///
  /// In es, this message translates to:
  /// **'Faltan {left} días'**
  String challengeFaltanDias2(Object left);

  /// No description provided for @challengeDias3.
  ///
  /// In es, this message translates to:
  /// **'{previousDays} días'**
  String challengeDias3(Object previousDays);

  /// No description provided for @challengeInicio.
  ///
  /// In es, this message translates to:
  /// **'Inicio'**
  String get challengeInicio;

  /// No description provided for @challengeGratisHoy.
  ///
  /// In es, this message translates to:
  /// **'GRATIS HOY'**
  String get challengeGratisHoy;

  /// No description provided for @challengeFichas.
  ///
  /// In es, this message translates to:
  /// **'{recoveryTokenCost} FICHAS'**
  String challengeFichas(Object recoveryTokenCost);

  /// No description provided for @cosmeticsSeDesbloqueaEnEl.
  ///
  /// In es, this message translates to:
  /// **'{name} se desbloquea en el nivel {level}'**
  String cosmeticsSeDesbloqueaEnEl(Object name, Object level);

  /// No description provided for @cosmeticsSeEncuentraEnLos.
  ///
  /// In es, this message translates to:
  /// **'{name} se encuentra en los cofres'**
  String cosmeticsSeEncuentraEnLos(Object name);

  /// No description provided for @cosmeticsEsUnSecreto.
  ///
  /// In es, this message translates to:
  /// **'Es un secreto… {label}'**
  String cosmeticsEsUnSecreto(Object label);

  /// No description provided for @cosmeticsConseguido.
  ///
  /// In es, this message translates to:
  /// **'¡Conseguido!'**
  String get cosmeticsConseguido;

  /// No description provided for @difficultyLocked.
  ///
  /// In es, this message translates to:
  /// **'Locked'**
  String get difficultyLocked;

  /// No description provided for @economyTeFaltanGemas.
  ///
  /// In es, this message translates to:
  /// **'Te faltan {missing} gemas'**
  String economyTeFaltanGemas(Object missing);

  /// No description provided for @economyTeQuedaranGemas.
  ///
  /// In es, this message translates to:
  /// **'Te quedarán {price} gemas'**
  String economyTeQuedaranGemas(Object price);

  /// No description provided for @economyComprarPronto.
  ///
  /// In es, this message translates to:
  /// **'COMPRAR · PRONTO'**
  String get economyComprarPronto;

  /// No description provided for @economyTienes.
  ///
  /// In es, this message translates to:
  /// **'+{quantity} {item} · tienes {newCount}/{cap}'**
  String economyTienes(
    Object quantity,
    Object item,
    Object newCount,
    Object cap,
  );

  /// No description provided for @economyAnadidoATuInventario.
  ///
  /// In es, this message translates to:
  /// **'¡{name} añadido a tu inventario!'**
  String economyAnadidoATuInventario(Object name);

  /// No description provided for @economyFondo.
  ///
  /// In es, this message translates to:
  /// **'Fondo'**
  String get economyFondo;

  /// No description provided for @economyMarco.
  ///
  /// In es, this message translates to:
  /// **'Marco'**
  String get economyMarco;

  /// No description provided for @gameVictoriaPerfecta.
  ///
  /// In es, this message translates to:
  /// **'¡VICTORIA PERFECTA!'**
  String get gameVictoriaPerfecta;

  /// No description provided for @gameVictoria.
  ///
  /// In es, this message translates to:
  /// **'VICTORIA'**
  String get gameVictoria;

  /// No description provided for @gameSuperado.
  ///
  /// In es, this message translates to:
  /// **'¡SUPERADO!'**
  String get gameSuperado;

  /// No description provided for @gameCompletado.
  ///
  /// In es, this message translates to:
  /// **'COMPLETADO'**
  String get gameCompletado;

  /// No description provided for @gameSinErroresSinPistas.
  ///
  /// In es, this message translates to:
  /// **'Sin errores, sin pistas'**
  String get gameSinErroresSinPistas;

  /// No description provided for @gameCompletadoConPistas.
  ///
  /// In es, this message translates to:
  /// **'Completado con pistas'**
  String get gameCompletadoConPistas;

  /// No description provided for @gameLoLograsteAPesar.
  ///
  /// In es, this message translates to:
  /// **'¡Lo lograste a pesar de los errores!'**
  String get gameLoLograsteAPesar;

  /// No description provided for @gameCompletadoConAutoComplete.
  ///
  /// In es, this message translates to:
  /// **'Completado con auto complete'**
  String get gameCompletadoConAutoComplete;

  /// No description provided for @gameSudokuResuelto.
  ///
  /// In es, this message translates to:
  /// **'Sudoku resuelto'**
  String get gameSudokuResuelto;

  /// No description provided for @gameSinErroresNiPistas.
  ///
  /// In es, this message translates to:
  /// **'Sin errores ni pistas'**
  String get gameSinErroresNiPistas;

  /// No description provided for @gameDentroDelTiempoObjetivo.
  ///
  /// In es, this message translates to:
  /// **'Dentro del tiempo objetivo'**
  String get gameDentroDelTiempoObjetivo;

  /// No description provided for @gameVelocidad.
  ///
  /// In es, this message translates to:
  /// **'Velocidad'**
  String get gameVelocidad;

  /// No description provided for @gameCombo.
  ///
  /// In es, this message translates to:
  /// **'Combo'**
  String get gameCombo;

  /// No description provided for @gameAutoComplete.
  ///
  /// In es, this message translates to:
  /// **'Auto Complete'**
  String get gameAutoComplete;

  /// No description provided for @gameSi.
  ///
  /// In es, this message translates to:
  /// **'Sí'**
  String get gameSi;

  /// No description provided for @gameNo.
  ///
  /// In es, this message translates to:
  /// **'No'**
  String get gameNo;

  /// No description provided for @gamePistaIlim.
  ///
  /// In es, this message translates to:
  /// **'PISTA ILIM'**
  String get gamePistaIlim;

  /// No description provided for @gameSinNotas.
  ///
  /// In es, this message translates to:
  /// **'SIN NOTAS'**
  String get gameSinNotas;

  /// No description provided for @gameLapiz.
  ///
  /// In es, this message translates to:
  /// **'LÁPIZ'**
  String get gameLapiz;

  /// No description provided for @gameNotas.
  ///
  /// In es, this message translates to:
  /// **'NOTAS+'**
  String get gameNotas;

  /// No description provided for @gameEscudoOn.
  ///
  /// In es, this message translates to:
  /// **'ESCUDO ON'**
  String get gameEscudoOn;

  /// No description provided for @gameEscudo.
  ///
  /// In es, this message translates to:
  /// **'ESCUDO {shieldStock}'**
  String gameEscudo(Object shieldStock);

  /// No description provided for @gameCongelado.
  ///
  /// In es, this message translates to:
  /// **'CONGELADO'**
  String get gameCongelado;

  /// No description provided for @gameCongelar.
  ///
  /// In es, this message translates to:
  /// **'CONGELAR {freezeStock}'**
  String gameCongelar(Object freezeStock);

  /// No description provided for @gameSeguiEstaPartidaDonde.
  ///
  /// In es, this message translates to:
  /// **'Sigue esta partida donde la dejaste.'**
  String get gameSeguiEstaPartidaDonde;

  /// No description provided for @gameNoTeQuedanCompra.
  ///
  /// In es, this message translates to:
  /// **'No te quedan. Compra uno y sigue la partida. Tienes {gems} gemas.'**
  String gameNoTeQuedanCompra(Object gems);

  /// No description provided for @gameRevivir2.
  ///
  /// In es, this message translates to:
  /// **'REVIVIR ({stock})'**
  String gameRevivir2(Object stock);

  /// No description provided for @gameComprarYRevivir.
  ///
  /// In es, this message translates to:
  /// **'COMPRAR Y REVIVIR · {price}'**
  String gameComprarYRevivir(Object price);

  /// No description provided for @gameGemasX.
  ///
  /// In es, this message translates to:
  /// **' · gemas x{multiplier}'**
  String gameGemasX(String multiplier);

  /// No description provided for @learningTecnicaDominada.
  ///
  /// In es, this message translates to:
  /// **'¡Técnica Dominada!'**
  String get learningTecnicaDominada;

  /// No description provided for @learningTecnicaPracticada.
  ///
  /// In es, this message translates to:
  /// **'Técnica Practicada'**
  String get learningTecnicaPracticada;

  /// No description provided for @learningIrALaPractica.
  ///
  /// In es, this message translates to:
  /// **'IR A LA PRÁCTICA'**
  String get learningIrALaPractica;

  /// No description provided for @learningCorrecto.
  ///
  /// In es, this message translates to:
  /// **'¡Correcto!'**
  String get learningCorrecto;

  /// No description provided for @learningIncorrecto.
  ///
  /// In es, this message translates to:
  /// **'Incorrecto'**
  String get learningIncorrecto;

  /// No description provided for @menuRuletaTienesUnGiro.
  ///
  /// In es, this message translates to:
  /// **'Ruleta: tienes un giro gratis'**
  String get menuRuletaTienesUnGiro;

  /// No description provided for @rewardsNuevoDesbloqueo.
  ///
  /// In es, this message translates to:
  /// **'¡NUEVO DESBLOQUEO!'**
  String get rewardsNuevoDesbloqueo;

  /// No description provided for @rewardsDesbloqueos.
  ///
  /// In es, this message translates to:
  /// **'¡{length} DESBLOQUEOS!'**
  String rewardsDesbloqueos(Object length);

  /// No description provided for @rewardsEquipado.
  ///
  /// In es, this message translates to:
  /// **'EQUIPADO'**
  String get rewardsEquipado;

  /// No description provided for @rewardsEquipar.
  ///
  /// In es, this message translates to:
  /// **'EQUIPAR'**
  String get rewardsEquipar;

  /// No description provided for @settingsEsteDispositivoNoTiene.
  ///
  /// In es, this message translates to:
  /// **'Este dispositivo no tiene motor de vibración'**
  String get settingsEsteDispositivoNoTiene;

  /// No description provided for @settingsErroresIlimitadosYPistas.
  ///
  /// In es, this message translates to:
  /// **'Errores ilimitados y pistas. Con 6 o más errores, gemas y fichas a la mitad.'**
  String get settingsErroresIlimitadosYPistas;

  /// No description provided for @settingsMaximo3ErroresCon.
  ///
  /// In es, this message translates to:
  /// **'Máximo 3 errores, con pistas y autocompletar. Recompensa normal.'**
  String get settingsMaximo3ErroresCon;

  /// No description provided for @settingsT3ErroresSinPistas.
  ///
  /// In es, this message translates to:
  /// **'3 errores, sin pistas, autocompletar ni vibración. Bono: +10 % XP.'**
  String get settingsT3ErroresSinPistas;

  /// No description provided for @settingsT1VidaSinPausa.
  ///
  /// In es, this message translates to:
  /// **'1 vida, sin pausa, pistas ni autocompletar. Bono: +25 % XP y +20 % gemas.'**
  String get settingsT1VidaSinPausa;

  /// No description provided for @statsSigueJugandoParaDescubrir.
  ///
  /// In es, this message translates to:
  /// **'Sigue jugando para descubrir este logro...'**
  String get statsSigueJugandoParaDescubrir;

  /// No description provided for @statsMitico.
  ///
  /// In es, this message translates to:
  /// **'MÍTICO'**
  String get statsMitico;

  /// No description provided for @statsGanaMasEn.
  ///
  /// In es, this message translates to:
  /// **'Gana {current} más en {sourceDifficulty}'**
  String statsGanaMasEn(Object current, Object sourceDifficulty);

  /// No description provided for @wheelGiraParaGanar.
  ///
  /// In es, this message translates to:
  /// **'¡Gira para ganar!'**
  String get wheelGiraParaGanar;

  /// No description provided for @wheelYaGirasteHoy.
  ///
  /// In es, this message translates to:
  /// **'Ya giraste hoy'**
  String get wheelYaGirasteHoy;

  /// No description provided for @wheelGirando.
  ///
  /// In es, this message translates to:
  /// **'GIRANDO...'**
  String get wheelGirando;

  /// No description provided for @wheelGirar.
  ///
  /// In es, this message translates to:
  /// **'🎡 GIRAR'**
  String get wheelGirar;

  /// No description provided for @wheelListo.
  ///
  /// In es, this message translates to:
  /// **'✅ LISTO'**
  String get wheelListo;

  /// No description provided for @wheelAceptar.
  ///
  /// In es, this message translates to:
  /// **'ACEPTAR'**
  String get wheelAceptar;

  /// No description provided for @wheelRecompensa.
  ///
  /// In es, this message translates to:
  /// **'RECOMPENSA'**
  String get wheelRecompensa;

  /// No description provided for @wheelBuenPremio.
  ///
  /// In es, this message translates to:
  /// **'BUEN PREMIO'**
  String get wheelBuenPremio;

  /// No description provided for @wheelPremioRaro.
  ///
  /// In es, this message translates to:
  /// **'PREMIO RARO'**
  String get wheelPremioRaro;

  /// No description provided for @wheelCasi.
  ///
  /// In es, this message translates to:
  /// **'¡CASI!'**
  String get wheelCasi;

  /// No description provided for @wheelRecoger.
  ///
  /// In es, this message translates to:
  /// **'¡RECOGER!'**
  String get wheelRecoger;

  /// No description provided for @wheelGirar2.
  ///
  /// In es, this message translates to:
  /// **'¡GIRAR!'**
  String get wheelGirar2;

  /// No description provided for @campaignCadaIntentoMejoraTu.
  ///
  /// In es, this message translates to:
  /// **'Cada intento mejora tu ruta'**
  String get campaignCadaIntentoMejoraTu;

  /// No description provided for @campaignLas3EstrellasSiguen.
  ///
  /// In es, this message translates to:
  /// **'Las 3 estrellas siguen disponibles'**
  String get campaignLas3EstrellasSiguen;

  /// No description provided for @campaignVuelvePorElPlatino.
  ///
  /// In es, this message translates to:
  /// **'Vuelve por el platino'**
  String get campaignVuelvePorElPlatino;

  /// No description provided for @campaignLaPracticaLlevaA.
  ///
  /// In es, this message translates to:
  /// **'La práctica lleva a la perfección'**
  String get campaignLaPracticaLlevaA;

  /// No description provided for @campaignSeguiMejorandoNivelPor.
  ///
  /// In es, this message translates to:
  /// **'Sigue mejorando, nivel por nivel'**
  String get campaignSeguiMejorandoNivelPor;

  /// No description provided for @campaignElProximoIntentoSera.
  ///
  /// In es, this message translates to:
  /// **'El próximo intento será el mejor'**
  String get campaignElProximoIntentoSera;

  /// No description provided for @campaignNuevoNivel.
  ///
  /// In es, this message translates to:
  /// **'Nuevo nivel'**
  String get campaignNuevoNivel;

  /// No description provided for @campaignNiveles2.
  ///
  /// In es, this message translates to:
  /// **'{done}/{levelCount} niveles · {stars} ⭐'**
  String campaignNiveles2(Object done, Object levelCount, Object stars);

  /// No description provided for @campaignErroresIntentos.
  ///
  /// In es, this message translates to:
  /// **'{timeStr} · {bestMistakes} errores · {attempts} intentos'**
  String campaignErroresIntentos(
    Object timeStr,
    Object bestMistakes,
    Object attempts,
  );

  /// No description provided for @campaignSinJugarHastaXp.
  ///
  /// In es, this message translates to:
  /// **'Sin jugar · hasta +{xp} XP'**
  String campaignSinJugarHastaXp(Object xp);

  /// No description provided for @campaignIntentos.
  ///
  /// In es, this message translates to:
  /// **'{attempts} intentos'**
  String campaignIntentos(Object attempts);

  /// No description provided for @campaignCeldas.
  ///
  /// In es, this message translates to:
  /// **'CELDAS'**
  String get campaignCeldas;

  /// No description provided for @campaignErrores2.
  ///
  /// In es, this message translates to:
  /// **'ERRORES'**
  String get campaignErrores2;

  /// No description provided for @campaignCombo.
  ///
  /// In es, this message translates to:
  /// **'COMBO'**
  String get campaignCombo;

  /// No description provided for @campaignPrecision.
  ///
  /// In es, this message translates to:
  /// **'PRECISIÓN'**
  String get campaignPrecision;

  /// No description provided for @campaignFichas2.
  ///
  /// In es, this message translates to:
  /// **'+{tokens} fichas'**
  String campaignFichas2(Object tokens);

  /// No description provided for @campaignGemas2.
  ///
  /// In es, this message translates to:
  /// **'+{gems} gemas'**
  String campaignGemas2(Object gems);

  /// No description provided for @campaignGirosDeRuleta.
  ///
  /// In es, this message translates to:
  /// **'+{spins} giros de ruleta'**
  String campaignGirosDeRuleta(Object spins);

  /// No description provided for @campaignYaTeniasGemas.
  ///
  /// In es, this message translates to:
  /// **'Ya tenías {name}: +{refundGems} gemas'**
  String campaignYaTeniasGemas(Object name, Object refundGems);

  /// No description provided for @campaignCofreGarantizadoCosmeticoEpico.
  ///
  /// In es, this message translates to:
  /// **'Cofre garantizado: cosmético ÉPICO'**
  String get campaignCofreGarantizadoCosmeticoEpico;

  /// No description provided for @campaignIntentaloDeNuevo.
  ///
  /// In es, this message translates to:
  /// **'INTÉNTALO DE NUEVO'**
  String get campaignIntentaloDeNuevo;

  /// No description provided for @campaignNivelReintentaParaAvanzar.
  ///
  /// In es, this message translates to:
  /// **'Nivel {level} · Reintenta para avanzar'**
  String campaignNivelReintentaParaAvanzar(Object level);

  /// No description provided for @campaignMuyBien.
  ///
  /// In es, this message translates to:
  /// **'¡MUY BIEN!'**
  String get campaignMuyBien;

  /// No description provided for @campaignIncreible.
  ///
  /// In es, this message translates to:
  /// **'¡INCREÍBLE!'**
  String get campaignIncreible;

  /// No description provided for @challengeRachaDiariaGanaHoy.
  ///
  /// In es, this message translates to:
  /// **'Racha diaria: gana hoy para empezar'**
  String get challengeRachaDiariaGanaHoy;

  /// No description provided for @challengeRachaDiariaGanaHoy2.
  ///
  /// In es, this message translates to:
  /// **'Racha diaria: {days}. Gana hoy para mantenerla'**
  String challengeRachaDiariaGanaHoy2(Object days);

  /// No description provided for @challengeHoyYaSumasteTu.
  ///
  /// In es, this message translates to:
  /// **'Hoy ya sumaste tu día'**
  String get challengeHoyYaSumasteTu;

  /// No description provided for @challengeGanaHoyUnDesafio.
  ///
  /// In es, this message translates to:
  /// **'Gana hoy un desafío diario o un nivel de campaña para seguir con tu racha'**
  String get challengeGanaHoyUnDesafio;

  /// No description provided for @challengePerdisteTuRachaGana.
  ///
  /// In es, this message translates to:
  /// **'Perdiste tu racha. ¡Gana hoy para empezar otra!'**
  String get challengePerdisteTuRachaGana;

  /// No description provided for @challengeGanaHoyUnDesafio2.
  ///
  /// In es, this message translates to:
  /// **'Gana hoy un desafío diario o un nivel de campaña para empezar tu racha'**
  String get challengeGanaHoyUnDesafio2;

  /// No description provided for @challengeReclamado.
  ///
  /// In es, this message translates to:
  /// **'RECLAMADO'**
  String get challengeReclamado;

  /// No description provided for @challengeUsasteProtectoresDeRacha.
  ///
  /// In es, this message translates to:
  /// **'¡Usaste {consumed} protectores de racha! Te quedan {remaining}.'**
  String challengeUsasteProtectoresDeRacha(Object consumed, Object remaining);

  /// No description provided for @challengeEnero.
  ///
  /// In es, this message translates to:
  /// **'ENERO'**
  String get challengeEnero;

  /// No description provided for @challengeFebrero.
  ///
  /// In es, this message translates to:
  /// **'FEBRERO'**
  String get challengeFebrero;

  /// No description provided for @challengeMarzo.
  ///
  /// In es, this message translates to:
  /// **'MARZO'**
  String get challengeMarzo;

  /// No description provided for @challengeAbril.
  ///
  /// In es, this message translates to:
  /// **'ABRIL'**
  String get challengeAbril;

  /// No description provided for @challengeMayo.
  ///
  /// In es, this message translates to:
  /// **'MAYO'**
  String get challengeMayo;

  /// No description provided for @challengeJunio.
  ///
  /// In es, this message translates to:
  /// **'JUNIO'**
  String get challengeJunio;

  /// No description provided for @challengeJulio.
  ///
  /// In es, this message translates to:
  /// **'JULIO'**
  String get challengeJulio;

  /// No description provided for @challengeAgosto.
  ///
  /// In es, this message translates to:
  /// **'AGOSTO'**
  String get challengeAgosto;

  /// No description provided for @challengeSeptiembre.
  ///
  /// In es, this message translates to:
  /// **'SEPTIEMBRE'**
  String get challengeSeptiembre;

  /// No description provided for @challengeOctubre.
  ///
  /// In es, this message translates to:
  /// **'OCTUBRE'**
  String get challengeOctubre;

  /// No description provided for @challengeNoviembre.
  ///
  /// In es, this message translates to:
  /// **'NOVIEMBRE'**
  String get challengeNoviembre;

  /// No description provided for @challengeDiciembre.
  ///
  /// In es, this message translates to:
  /// **'DICIEMBRE'**
  String get challengeDiciembre;

  /// No description provided for @challengeCompletaPrimeroElDesafio.
  ///
  /// In es, this message translates to:
  /// **'Completa primero el desafío de hoy para desbloquear desafíos atrasados.'**
  String get challengeCompletaPrimeroElDesafio;

  /// No description provided for @challengeDebesRecuperarPrimeroEl.
  ///
  /// In es, this message translates to:
  /// **'Debes recuperar primero el desafío del {oldestStr}.'**
  String challengeDebesRecuperarPrimeroEl(Object oldestStr);

  /// No description provided for @challengeDificultad.
  ///
  /// In es, this message translates to:
  /// **'Dificultad: {diffLabel}'**
  String challengeDificultad(Object diffLabel);

  /// No description provided for @challengeRecompensaHasta.
  ///
  /// In es, this message translates to:
  /// **'Recompensa: hasta {reward} 💎'**
  String challengeRecompensaHasta(Object reward);

  /// No description provided for @challengeMesAnterior.
  ///
  /// In es, this message translates to:
  /// **'Mes anterior'**
  String get challengeMesAnterior;

  /// No description provided for @challengeMesSiguiente.
  ///
  /// In es, this message translates to:
  /// **'Mes siguiente'**
  String get challengeMesSiguiente;

  /// No description provided for @challengeCompletado.
  ///
  /// In es, this message translates to:
  /// **'Completado'**
  String get challengeCompletado;

  /// No description provided for @challengeHoy.
  ///
  /// In es, this message translates to:
  /// **'Hoy'**
  String get challengeHoy;

  /// No description provided for @challengeRecuperable.
  ///
  /// In es, this message translates to:
  /// **'Recuperable'**
  String get challengeRecuperable;

  /// No description provided for @cosmeticsAvatares.
  ///
  /// In es, this message translates to:
  /// **'Avatares'**
  String get cosmeticsAvatares;

  /// No description provided for @cosmeticsMarcos.
  ///
  /// In es, this message translates to:
  /// **'Marcos'**
  String get cosmeticsMarcos;

  /// No description provided for @cosmeticsFondos.
  ///
  /// In es, this message translates to:
  /// **'Fondos'**
  String get cosmeticsFondos;

  /// No description provided for @cosmeticsPantalla.
  ///
  /// In es, this message translates to:
  /// **'Pantalla'**
  String get cosmeticsPantalla;

  /// No description provided for @cosmeticsPaletas.
  ///
  /// In es, this message translates to:
  /// **'Paletas'**
  String get cosmeticsPaletas;

  /// No description provided for @cosmeticsTablero.
  ///
  /// In es, this message translates to:
  /// **'Tablero'**
  String get cosmeticsTablero;

  /// No description provided for @cosmeticsTodos.
  ///
  /// In es, this message translates to:
  /// **'Todos'**
  String get cosmeticsTodos;

  /// No description provided for @cosmeticsPersonajes.
  ///
  /// In es, this message translates to:
  /// **'Personajes'**
  String get cosmeticsPersonajes;

  /// No description provided for @cosmeticsPaisajes.
  ///
  /// In es, this message translates to:
  /// **'Paisajes'**
  String get cosmeticsPaisajes;

  /// No description provided for @cosmeticsComida.
  ///
  /// In es, this message translates to:
  /// **'Comida'**
  String get cosmeticsComida;

  /// No description provided for @cosmeticsObjetos.
  ///
  /// In es, this message translates to:
  /// **'Objetos'**
  String get cosmeticsObjetos;

  /// No description provided for @cosmeticsAnimados.
  ///
  /// In es, this message translates to:
  /// **'Animados'**
  String get cosmeticsAnimados;

  /// No description provided for @cosmeticsColores.
  ///
  /// In es, this message translates to:
  /// **'Colores'**
  String get cosmeticsColores;

  /// No description provided for @cosmeticsNaturaleza.
  ///
  /// In es, this message translates to:
  /// **'Naturaleza'**
  String get cosmeticsNaturaleza;

  /// No description provided for @cosmeticsElementos.
  ///
  /// In es, this message translates to:
  /// **'Elementos'**
  String get cosmeticsElementos;

  /// No description provided for @cosmeticsFantasia.
  ///
  /// In es, this message translates to:
  /// **'Fantasía'**
  String get cosmeticsFantasia;

  /// No description provided for @cosmeticsDiversion.
  ///
  /// In es, this message translates to:
  /// **'Diversión'**
  String get cosmeticsDiversion;

  /// No description provided for @cosmeticsCristal.
  ///
  /// In es, this message translates to:
  /// **'Cristal'**
  String get cosmeticsCristal;

  /// No description provided for @cosmeticsMios.
  ///
  /// In es, this message translates to:
  /// **'Míos'**
  String get cosmeticsMios;

  /// No description provided for @economyTeFaltan.
  ///
  /// In es, this message translates to:
  /// **'Te faltan {missing} {currency}'**
  String economyTeFaltan(Object missing, Object currency);

  /// No description provided for @economyTeFaltanParaComprar.
  ///
  /// In es, this message translates to:
  /// **'Te faltan {missing} {currency} para comprar {label}'**
  String economyTeFaltanParaComprar(
    Object missing,
    Object currency,
    Object label,
  );

  /// No description provided for @economyYaTienesElMaximo.
  ///
  /// In es, this message translates to:
  /// **'Ya tienes el máximo de {pluralLabel} ({count}/{cap})'**
  String economyYaTienesElMaximo(Object pluralLabel, Object count, Object cap);

  /// No description provided for @economyNoHayEspacioPara.
  ///
  /// In es, this message translates to:
  /// **'No hay espacio para {quantity} {item}: tienes {count}/{cap}'**
  String economyNoHayEspacioPara(
    Object quantity,
    Object item,
    Object count,
    Object cap,
  );

  /// No description provided for @economyNoHayEspacioPara2.
  ///
  /// In es, this message translates to:
  /// **'No hay espacio para {name}: tienes {count}/{cap} {pluralLabel}'**
  String economyNoHayEspacioPara2(
    Object name,
    Object count,
    Object cap,
    Object pluralLabel,
  );

  /// No description provided for @economyTeFaltanParaComprar2.
  ///
  /// In es, this message translates to:
  /// **'Te faltan {balance} {currency} para comprar {name}'**
  String economyTeFaltanParaComprar2(
    Object balance,
    Object currency,
    Object name,
  );

  /// No description provided for @economyPunadoDeGemas.
  ///
  /// In es, this message translates to:
  /// **'Puñado de gemas'**
  String get economyPunadoDeGemas;

  /// No description provided for @economyT300Gemas.
  ///
  /// In es, this message translates to:
  /// **'300 gemas'**
  String get economyT300Gemas;

  /// No description provided for @economyCofreDeGemas.
  ///
  /// In es, this message translates to:
  /// **'Cofre de gemas'**
  String get economyCofreDeGemas;

  /// No description provided for @economyT1500Gemas.
  ///
  /// In es, this message translates to:
  /// **'1500 gemas'**
  String get economyT1500Gemas;

  /// No description provided for @economyMontanaDeGemas.
  ///
  /// In es, this message translates to:
  /// **'Montaña de gemas'**
  String get economyMontanaDeGemas;

  /// No description provided for @economyT5000Gemas.
  ///
  /// In es, this message translates to:
  /// **'5000 gemas'**
  String get economyT5000Gemas;

  /// No description provided for @economyBolsaDeFichas.
  ///
  /// In es, this message translates to:
  /// **'Bolsa de fichas'**
  String get economyBolsaDeFichas;

  /// No description provided for @economyT500Fichas.
  ///
  /// In es, this message translates to:
  /// **'500 fichas'**
  String get economyT500Fichas;

  /// No description provided for @economyPackInicial.
  ///
  /// In es, this message translates to:
  /// **'Pack inicial'**
  String get economyPackInicial;

  /// No description provided for @economyT500Gemas200Fichas.
  ///
  /// In es, this message translates to:
  /// **'500 gemas + 200 fichas'**
  String get economyT500Gemas200Fichas;

  /// No description provided for @gamePartida.
  ///
  /// In es, this message translates to:
  /// **'PARTIDA'**
  String get gamePartida;

  /// No description provided for @gameBase.
  ///
  /// In es, this message translates to:
  /// **'{difficulty} — Base'**
  String gameBase(String difficulty);

  /// No description provided for @gameBonusDiario.
  ///
  /// In es, this message translates to:
  /// **'Bonus Diario'**
  String get gameBonusDiario;

  /// No description provided for @gameT1erVictoriaDelDia.
  ///
  /// In es, this message translates to:
  /// **'1er Victoria del Día'**
  String get gameT1erVictoriaDelDia;

  /// No description provided for @gameBonusPorModo.
  ///
  /// In es, this message translates to:
  /// **'Bonus por modo'**
  String get gameBonusPorModo;

  /// No description provided for @gameTotalXp.
  ///
  /// In es, this message translates to:
  /// **'TOTAL XP'**
  String get gameTotalXp;

  /// No description provided for @gamePrecision.
  ///
  /// In es, this message translates to:
  /// **'Precisión'**
  String get gamePrecision;

  /// No description provided for @gameRachaMaxima.
  ///
  /// In es, this message translates to:
  /// **'Racha máxima'**
  String get gameRachaMaxima;

  /// No description provided for @gameCeldasCompletadas.
  ///
  /// In es, this message translates to:
  /// **'Celdas completadas'**
  String get gameCeldasCompletadas;

  /// No description provided for @gameVelocidadPromedio.
  ///
  /// In es, this message translates to:
  /// **'Velocidad promedio'**
  String get gameVelocidadPromedio;

  /// No description provided for @gameCeldasS.
  ///
  /// In es, this message translates to:
  /// **'{speed} celdas/s'**
  String gameCeldasS(String speed);

  /// No description provided for @gameRapido.
  ///
  /// In es, this message translates to:
  /// **'Rápido'**
  String get gameRapido;

  /// No description provided for @gameLento.
  ///
  /// In es, this message translates to:
  /// **'Lento'**
  String get gameLento;

  /// No description provided for @gameError.
  ///
  /// In es, this message translates to:
  /// **'Error'**
  String get gameError;

  /// No description provided for @gameReplay.
  ///
  /// In es, this message translates to:
  /// **'REPLAY'**
  String get gameReplay;

  /// No description provided for @gameNotasAvanzadas.
  ///
  /// In es, this message translates to:
  /// **'notas avanzadas'**
  String get gameNotasAvanzadas;

  /// No description provided for @gameCombinacionX.
  ///
  /// In es, this message translates to:
  /// **'¡COMBINACIÓN x{lines}!'**
  String gameCombinacionX(Object lines);

  /// No description provided for @gameFilaCompletada.
  ///
  /// In es, this message translates to:
  /// **'¡Fila completada!'**
  String get gameFilaCompletada;

  /// No description provided for @gameColumnaCompletada.
  ///
  /// In es, this message translates to:
  /// **'¡Columna completada!'**
  String get gameColumnaCompletada;

  /// No description provided for @gameBloqueCompletado.
  ///
  /// In es, this message translates to:
  /// **'¡Bloque completado!'**
  String get gameBloqueCompletado;

  /// No description provided for @gameTodosLos.
  ///
  /// In es, this message translates to:
  /// **'¡Todos los {digit}!'**
  String gameTodosLos(Object digit);

  /// No description provided for @gameComboX.
  ///
  /// In es, this message translates to:
  /// **'¡Combo x{combo}!'**
  String gameComboX(int combo);

  /// No description provided for @gameFacil.
  ///
  /// In es, this message translates to:
  /// **'FÁCIL'**
  String get gameFacil;

  /// No description provided for @gameIntermedio.
  ///
  /// In es, this message translates to:
  /// **'INTERMEDIO'**
  String get gameIntermedio;

  /// No description provided for @gameMalvado.
  ///
  /// In es, this message translates to:
  /// **'MALVADO'**
  String get gameMalvado;

  /// No description provided for @gameDiario.
  ///
  /// In es, this message translates to:
  /// **'DIARIO'**
  String get gameDiario;

  /// No description provided for @gameMedio.
  ///
  /// In es, this message translates to:
  /// **'MEDIO'**
  String get gameMedio;

  /// No description provided for @gameDificil.
  ///
  /// In es, this message translates to:
  /// **'DIFÍCIL'**
  String get gameDificil;

  /// No description provided for @gameExperto.
  ///
  /// In es, this message translates to:
  /// **'EXPERTO'**
  String get gameExperto;

  /// No description provided for @gameExtremo.
  ///
  /// In es, this message translates to:
  /// **'EXTREMO'**
  String get gameExtremo;

  /// No description provided for @gameMaestro.
  ///
  /// In es, this message translates to:
  /// **'MAESTRO'**
  String get gameMaestro;

  /// No description provided for @gameNoTeQuedanY.
  ///
  /// In es, this message translates to:
  /// **'No te quedan y te faltan gemas ({gems} de {price}).'**
  String gameNoTeQuedanY(Object gems, Object price);

  /// No description provided for @gameRachaPerfectaRotaLlevabas.
  ///
  /// In es, this message translates to:
  /// **'Racha perfecta rota (llevabas {streakBefore})'**
  String gameRachaPerfectaRotaLlevabas(Object streakBefore);

  /// No description provided for @gameRachaPerfecta.
  ///
  /// In es, this message translates to:
  /// **'Racha perfecta: {streakAfter}{bonus}'**
  String gameRachaPerfecta(Object streakAfter, Object bonus);

  /// No description provided for @gameFelicidades.
  ///
  /// In es, this message translates to:
  /// **'¡FELICIDADES!'**
  String get gameFelicidades;

  /// No description provided for @learningAcademia.
  ///
  /// In es, this message translates to:
  /// **'ACADEMIA'**
  String get learningAcademia;

  /// No description provided for @learningSudoku.
  ///
  /// In es, this message translates to:
  /// **'SUDOKU'**
  String get learningSudoku;

  /// No description provided for @notificationsTuGiroGratisDe.
  ///
  /// In es, this message translates to:
  /// **'Tu giro gratis de la ruleta ya está listo'**
  String get notificationsTuGiroGratisDe;

  /// No description provided for @notificationsHayUnDesafioDiario.
  ///
  /// In es, this message translates to:
  /// **'Hay un desafío diario nuevo'**
  String get notificationsHayUnDesafioDiario;

  /// No description provided for @notificationsTuRachaEstaEn.
  ///
  /// In es, this message translates to:
  /// **'Tu racha está en riesgo'**
  String get notificationsTuRachaEstaEn;

  /// No description provided for @onboardingAprendiz.
  ///
  /// In es, this message translates to:
  /// **'Aprendiz'**
  String get onboardingAprendiz;

  /// No description provided for @onboardingIntermedio.
  ///
  /// In es, this message translates to:
  /// **'Intermedio'**
  String get onboardingIntermedio;

  /// No description provided for @onboardingAvanzado.
  ///
  /// In es, this message translates to:
  /// **'Avanzado'**
  String get onboardingAvanzado;

  /// No description provided for @onboardingCaos.
  ///
  /// In es, this message translates to:
  /// **'Caos'**
  String get onboardingCaos;

  /// No description provided for @onboardingLegendario.
  ///
  /// In es, this message translates to:
  /// **'Legendario'**
  String get onboardingLegendario;

  /// No description provided for @onboardingPerfectoParaEmpezarResuelve.
  ///
  /// In es, this message translates to:
  /// **'Perfecto para empezar. Resuelve tableros con celdas predefinidas, solo necesitas lógica básica.'**
  String get onboardingPerfectoParaEmpezarResuelve;

  /// No description provided for @onboardingNuevasTecnicasAparecenPares.
  ///
  /// In es, this message translates to:
  /// **'Nuevas técnicas aparecen. Pares descubiertos y ocultos te harán pensar antes de colocar.'**
  String get onboardingNuevasTecnicasAparecenPares;

  /// No description provided for @onboardingParesSenaladoresYReduccion.
  ///
  /// In es, this message translates to:
  /// **'Pares señaladores y reducción de caja-línea. El tablero exige más de tu concentración.'**
  String get onboardingParesSenaladoresYReduccion;

  /// No description provided for @onboardingXwingYSwordfishPatrones.
  ///
  /// In es, this message translates to:
  /// **'XWing y Swordfish. Patrones avanzados que pocos dominan. Bienvenido al siguiente nivel.'**
  String get onboardingXwingYSwordfishPatrones;

  /// No description provided for @onboardingXywingCadaMovimientoCuenta.
  ///
  /// In es, this message translates to:
  /// **'XYWing. Cada movimiento cuenta. Un error y el tablero se vuelve contra ti.'**
  String get onboardingXywingCadaMovimientoCuenta;

  /// No description provided for @onboardingCadenasForzadasSoloLos.
  ///
  /// In es, this message translates to:
  /// **'Cadenas forzadas. Solo los mejores leyendarios superan este desafío.'**
  String get onboardingCadenasForzadasSoloLos;

  /// No description provided for @onboardingHasCompletadoElTutorial.
  ///
  /// In es, this message translates to:
  /// **'Has completado el tutorial.\nNuevos modos te esperan.'**
  String get onboardingHasCompletadoElTutorial;

  /// No description provided for @onboardingUnRetoNuevoCada.
  ///
  /// In es, this message translates to:
  /// **'Un reto nuevo cada día.\nCompleta todos los días del mes.'**
  String get onboardingUnRetoNuevoCada;

  /// No description provided for @onboardingConsigueCosmeticosYVentajas.
  ///
  /// In es, this message translates to:
  /// **'Consigue cosméticos y ventajas\njugando.'**
  String get onboardingConsigueCosmeticosYVentajas;

  /// No description provided for @onboardingHazElJuegoTuyo.
  ///
  /// In es, this message translates to:
  /// **'Haz el juego tuyo.\nFondos, colores y más.'**
  String get onboardingHazElJuegoTuyo;

  /// No description provided for @onboardingSudokuNoEsSolo.
  ///
  /// In es, this message translates to:
  /// **'SUDOKU no es solo números.'**
  String get onboardingSudokuNoEsSolo;

  /// No description provided for @onboardingEsConcentracion.
  ///
  /// In es, this message translates to:
  /// **'Es concentración.'**
  String get onboardingEsConcentracion;

  /// No description provided for @onboardingPatrones.
  ///
  /// In es, this message translates to:
  /// **'Patrones.'**
  String get onboardingPatrones;

  /// No description provided for @onboardingVelocidad.
  ///
  /// In es, this message translates to:
  /// **'Velocidad.'**
  String get onboardingVelocidad;

  /// No description provided for @onboardingDominio.
  ///
  /// In es, this message translates to:
  /// **'Dominio.'**
  String get onboardingDominio;

  /// No description provided for @onboardingAquiComienzaTuViaje.
  ///
  /// In es, this message translates to:
  /// **'Aquí comienza tu viaje.'**
  String get onboardingAquiComienzaTuViaje;

  /// No description provided for @onboardingBien.
  ///
  /// In es, this message translates to:
  /// **'Bien.'**
  String get onboardingBien;

  /// No description provided for @onboardingLasLineasGuianEl.
  ///
  /// In es, this message translates to:
  /// **'Las líneas guían el camino.'**
  String get onboardingLasLineasGuianEl;

  /// No description provided for @onboardingElBloqueCompletaLa.
  ///
  /// In es, this message translates to:
  /// **'El bloque completa la regla.'**
  String get onboardingElBloqueCompletaLa;

  /// No description provided for @onboardingAnotarEsPensar.
  ///
  /// In es, this message translates to:
  /// **'Anotar es pensar.'**
  String get onboardingAnotarEsPensar;

  /// No description provided for @onboardingAhoraEntiendesElPatron.
  ///
  /// In es, this message translates to:
  /// **'Ahora entiendes el patrón.'**
  String get onboardingAhoraEntiendesElPatron;

  /// No description provided for @profileWinrate.
  ///
  /// In es, this message translates to:
  /// **'Winrate'**
  String get profileWinrate;

  /// No description provided for @profileFacil.
  ///
  /// In es, this message translates to:
  /// **'Fácil'**
  String get profileFacil;

  /// No description provided for @profileMedio.
  ///
  /// In es, this message translates to:
  /// **'Medio'**
  String get profileMedio;

  /// No description provided for @profileDificil.
  ///
  /// In es, this message translates to:
  /// **'Difícil'**
  String get profileDificil;

  /// No description provided for @profileMalvado.
  ///
  /// In es, this message translates to:
  /// **'Malvado'**
  String get profileMalvado;

  /// No description provided for @progressionElite.
  ///
  /// In es, this message translates to:
  /// **'ÉLITE'**
  String get progressionElite;

  /// No description provided for @settingsAlErrarUnNumero.
  ///
  /// In es, this message translates to:
  /// **'Al errar un número (en modo Experto no vibra)'**
  String get settingsAlErrarUnNumero;

  /// No description provided for @statsGeneral.
  ///
  /// In es, this message translates to:
  /// **'General'**
  String get statsGeneral;

  /// No description provided for @statsCampana2.
  ///
  /// In es, this message translates to:
  /// **'CAMPANA'**
  String get statsCampana2;

  /// No description provided for @statsBloqueado.
  ///
  /// In es, this message translates to:
  /// **'Bloqueado'**
  String get statsBloqueado;

  /// No description provided for @statsDerrotadosPerfectos.
  ///
  /// In es, this message translates to:
  /// **'{storedBosses} derrotados / {storedBossPerfect} perfectos'**
  String statsDerrotadosPerfectos(
    Object storedBosses,
    Object storedBossPerfect,
  );

  /// No description provided for @wheelConectateParaSincronizarRecompensas.
  ///
  /// In es, this message translates to:
  /// **'Conéctate para sincronizar recompensas'**
  String get wheelConectateParaSincronizarRecompensas;

  /// No description provided for @wheelSinConexion2.
  ///
  /// In es, this message translates to:
  /// **'SIN CONEXIÓN'**
  String get wheelSinConexion2;

  /// No description provided for @wheelTiradaGratis.
  ///
  /// In es, this message translates to:
  /// **'TIRADA GRATIS'**
  String get wheelTiradaGratis;

  /// No description provided for @wheelGirosDisponibles.
  ///
  /// In es, this message translates to:
  /// **'GIROS DISPONIBLES'**
  String get wheelGirosDisponibles;

  /// No description provided for @wheelRestantes.
  ///
  /// In es, this message translates to:
  /// **'{extraSpins} restantes'**
  String wheelRestantes(Object extraSpins);

  /// No description provided for @wheelGiroPublicitario.
  ///
  /// In es, this message translates to:
  /// **'GIRO PUBLICITARIO'**
  String get wheelGiroPublicitario;

  /// No description provided for @wheelDisponible.
  ///
  /// In es, this message translates to:
  /// **'{adSpins} disponible'**
  String wheelDisponible(Object adSpins);

  /// No description provided for @sharedRacha.
  ///
  /// In es, this message translates to:
  /// **'Racha'**
  String get sharedRacha;

  /// No description provided for @appPrivacidad.
  ///
  /// In es, this message translates to:
  /// **'PRIVACIDAD'**
  String get appPrivacidad;

  /// No description provided for @appTerminos.
  ///
  /// In es, this message translates to:
  /// **'TÉRMINOS'**
  String get appTerminos;

  /// No description provided for @appCompras.
  ///
  /// In es, this message translates to:
  /// **'COMPRAS'**
  String get appCompras;

  /// No description provided for @appAnuncios.
  ///
  /// In es, this message translates to:
  /// **'ANUNCIOS'**
  String get appAnuncios;

  /// No description provided for @challengeMissedDaysCovered.
  ///
  /// In es, this message translates to:
  /// **'Faltaste {count} {count, plural, one{día} other{días}}: tus protectores los cubrirán al ganar hoy'**
  String challengeMissedDaysCovered(int count);

  /// No description provided for @campaignHintsAdded.
  ///
  /// In es, this message translates to:
  /// **'+{count} {count, plural, one{pista} other{pistas}}'**
  String campaignHintsAdded(int count);

  /// No description provided for @campaignHintsAddedFull.
  ///
  /// In es, this message translates to:
  /// **'+{count} {count, plural, one{pista} other{pistas}} (inventario lleno)'**
  String campaignHintsAddedFull(int count);

  /// No description provided for @campaignNotesAdded.
  ///
  /// In es, this message translates to:
  /// **'+{count} {count, plural, one{nota avanzada} other{notas avanzadas}}'**
  String campaignNotesAdded(int count);

  /// No description provided for @campaignNotesAddedFull.
  ///
  /// In es, this message translates to:
  /// **'+{count} {count, plural, one{nota avanzada} other{notas avanzadas}} (inventario lleno)'**
  String campaignNotesAddedFull(int count);

  /// No description provided for @sharedTienesUnaPartidaGuardadaDel.
  ///
  /// In es, this message translates to:
  /// **'Tienes una partida guardada en {mode} del {date}.'**
  String sharedTienesUnaPartidaGuardadaDel(String mode, String date);

  /// No description provided for @campaignErroresN.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{{count} error} other{{count} errores}}'**
  String campaignErroresN(int count);

  /// No description provided for @campaignAyudasN.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{{count} ayuda} other{{count} ayudas}}'**
  String campaignAyudasN(int count);

  /// No description provided for @campaignReiniciosN.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{{count} reinicio} other{{count} reinicios}}'**
  String campaignReiniciosN(int count);

  /// No description provided for @campaignContinuacionesN.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{{count} continuación} other{{count} continuaciones}}'**
  String campaignContinuacionesN(int count);

  /// No description provided for @challengeDiasN.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{{count} día} other{{count} días}}'**
  String challengeDiasN(int count);

  /// No description provided for @commonAnd.
  ///
  /// In es, this message translates to:
  /// **' y '**
  String get commonAnd;

  /// No description provided for @challengeDiaDeMes.
  ///
  /// In es, this message translates to:
  /// **'{day} de {month}'**
  String challengeDiaDeMes(int day, String month);

  /// No description provided for @gamePistaN.
  ///
  /// In es, this message translates to:
  /// **'PISTA {count}'**
  String gamePistaN(int count);

  /// No description provided for @kittyEtiqueta.
  ///
  /// In es, this message translates to:
  /// **'Gomi, tu gatito de caramelo'**
  String get kittyEtiqueta;

  /// No description provided for @kittyFelicitacion.
  ///
  /// In es, this message translates to:
  /// **'¡Lo lograste!'**
  String get kittyFelicitacion;

  /// No description provided for @kittyConsuelo.
  ///
  /// In es, this message translates to:
  /// **'¡Casi! La próxima sale.'**
  String get kittyConsuelo;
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
      <String>['en', 'es', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

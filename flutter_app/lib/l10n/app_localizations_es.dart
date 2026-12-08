// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get settingsLanguageTitle => 'IDIOMA';

  @override
  String get languageAutomatic => 'Automático';

  @override
  String get languageAutomaticHint => 'Usa el idioma de tu teléfono';

  @override
  String get menuMisiones => 'Misiones';

  @override
  String get menuLogros => 'Logros';

  @override
  String get menuMundos => 'Mundos';

  @override
  String get menuAcademia => 'Academia';

  @override
  String get menuEstadisticas => 'Estadísticas';

  @override
  String get menuDatos => 'Datos';

  @override
  String get menuTienda => 'Tienda';

  @override
  String get menuPersonalizar => 'Personalizar';

  @override
  String get menuEstilo => 'Estilo';

  @override
  String get menuPerfil => 'Perfil';

  @override
  String get menuComenzarAventura => 'COMENZAR AVENTURA';

  @override
  String get menuCampanaNivel1 => 'Campaña · Nivel 1';

  @override
  String get menuReanudar => 'REANUDAR';

  @override
  String get menuNivelEnProgreso => 'Nivel en progreso';

  @override
  String get menuContinuar => 'CONTINUAR';

  @override
  String menuNivel(Object activeRunLevel) {
    return 'Nivel $activeRunLevel';
  }

  @override
  String get menuCampanaAlDia => '🏆  CAMPAÑA AL DÍA';

  @override
  String get menuNuevosMundosProximamente => 'Nuevos mundos · Próximamente';

  @override
  String menuNivelCompletados(Object nextLevel, Object count, Object total) {
    return 'Nivel $nextLevel  ·  $count / $total completados';
  }

  @override
  String get menuAjustes => 'Ajustes';

  @override
  String get menuMiPerfil => 'Mi perfil';

  @override
  String get menuSugardoku => 'SUGARDOKU';

  @override
  String get menuSudokuDulce => 'SUDOKU DULCE';

  @override
  String get menuTrofeos => 'TROFEOS';

  @override
  String get menuGratis => '¡GRATIS!';

  @override
  String get menuRuleta => 'Ruleta';

  @override
  String get difficultyEligeTuReto => 'ELIGE TU RETO';

  @override
  String difficultyError(Object err) {
    return 'Error: $err';
  }

  @override
  String get difficultyContinuarPartida => 'CONTINUAR PARTIDA';

  @override
  String difficultyErrores(
    Object difficulty,
    Object completionPercent,
    Object timeStr,
    Object mistakes,
  ) {
    return '$difficulty · $completionPercent% · $timeStr · $mistakes errores';
  }

  @override
  String get campaignVolverAlInicio => 'VOLVER AL INICIO';

  @override
  String get campaignSalirDelNivel => 'SALIR DEL NIVEL';

  @override
  String get campaignGuardaParaSeguirDespues =>
      'Guarda para seguir después donde lo dejaste.\nSi abandonas, pierdes el progreso del nivel.';

  @override
  String get campaignGuardarYSalir => 'GUARDAR Y SALIR';

  @override
  String get campaignAbandonar => 'ABANDONAR';

  @override
  String get campaignSeguirJugando => 'SEGUIR JUGANDO';

  @override
  String campaignNivelPausado(Object level) {
    return 'NIVEL $level PAUSADO';
  }

  @override
  String get campaignMundos => 'MUNDOS';

  @override
  String campaignNivelesCompletados(Object completedCount, Object totalCount) {
    return '$completedCount/$totalCount niveles completados';
  }

  @override
  String get campaignJackpot => '¡JACKPOT!';

  @override
  String get campaignRecoger => 'RECOGER';

  @override
  String get campaignCofreDesbloqueado => '¡COFRE DESBLOQUEADO!';

  @override
  String get campaignAbrirAhora => 'ABRIR AHORA';

  @override
  String get campaignMasTarde => 'Más tarde';

  @override
  String get campaignTecnicaDescubierta => 'TÉCNICA DESCUBIERTA';

  @override
  String campaignTierTotalseen(int tier, int seen, int length) {
    return 'Nivel $tier · $seen/$length';
  }

  @override
  String get campaignFilas => 'FILAS';

  @override
  String campaignCadaFilaTieneLos(Object size) {
    return 'Cada fila tiene los números del 1 al $size sin repetir';
  }

  @override
  String get campaignEnSudokuCadaFila =>
      'En Sudoku, cada FILA debe contener todos los números exactamente una vez.\n\nSi ves un número repetido en la misma fila, es un error.';

  @override
  String get campaignColumnas => 'COLUMNAS';

  @override
  String campaignCadaColumnaTambienTiene(Object size) {
    return 'Cada columna también tiene los números del 1 al $size sin repetir';
  }

  @override
  String get campaignLoMismoAplicaPara =>
      'Lo mismo aplica para cada COLUMNA.\n\nNo puedes repetir el mismo número en una columna.';

  @override
  String get campaignBloques => 'BLOQUES';

  @override
  String campaignLosBloquesDeX(Object subgridWidth, Object subgridHeight) {
    return 'Los bloques de ${subgridWidth}x$subgridHeight también';
  }

  @override
  String campaignCadaBloqueSubgridDebe(Object size) {
    return 'Cada BLOQUE (subgrid) debe tener los números del 1 al $size sin repetir.\n\nEs la regla más importante del Sudoku.';
  }

  @override
  String campaignJefeNivel(Object level) {
    return 'JEFE · NIVEL $level';
  }

  @override
  String get campaignReglasDelCombate => 'REGLAS DEL COMBATE';

  @override
  String get campaignComenzar => 'COMENZAR';

  @override
  String campaignRecompensa(Object multiplier) {
    return 'RECOMPENSA $multiplier';
  }

  @override
  String campaignHastaXpFichasGemas(Object xp, Object tokens, Object gems) {
    return 'Hasta +$xp XP · +$tokens fichas · +$gems gemas';
  }

  @override
  String campaignNivel(Object level) {
    return 'NIVEL $level';
  }

  @override
  String campaignJefe(Object label, Object level) {
    return 'JEFE · $label $level';
  }

  @override
  String get campaignProximamente => 'PRÓXIMAMENTE';

  @override
  String get campaignSaltar => 'Saltar';

  @override
  String get campaignReintentar => 'REINTENTAR';

  @override
  String get campaignMapa => 'MAPA';

  @override
  String get campaignAbrirSiguienteNivel => 'Abrir siguiente nivel';

  @override
  String get campaignPlatinar => 'PLATINAR';

  @override
  String get campaignJefeDerrotado => 'JEFE DERROTADO';

  @override
  String get campaignPerfecto => 'PERFECTO';

  @override
  String campaignNivel2(Object level, Object stageName) {
    return 'Nivel $level · $stageName';
  }

  @override
  String get campaignNivelSuperado => 'NIVEL SUPERADO';

  @override
  String get campaignTodaviaPodesMejorarEste =>
      'Todavía puedes mejorar este nivel';

  @override
  String get campaignProximo => 'PRÓXIMO';

  @override
  String campaignNivel3(Object nextLevel) {
    return 'Nivel $nextLevel';
  }

  @override
  String campaignCompletado(Object stageName) {
    return '$stageName completado';
  }

  @override
  String campaignCapituloCompletado(Object chapterNumber) {
    return 'CAPÍTULO $chapterNumber COMPLETADO';
  }

  @override
  String campaignMejor(Object filled, Object empty) {
    return 'Mejor: $filled$empty';
  }

  @override
  String get campaignSinRecompensaNuevaSolo =>
      'Sin recompensa nueva: solo pagan las estrellas que mejoras';

  @override
  String get campaignGemas => 'GEMAS';

  @override
  String get campaignFichas => 'FICHAS';

  @override
  String get campaignXp => 'XP';

  @override
  String campaignXp2(Object xpEarned) {
    return '+$xpEarned XP';
  }

  @override
  String campaignXpParaNivel(Object pct, Object remaining, Object level) {
    return '$pct% · $remaining XP para nivel $level';
  }

  @override
  String get campaignObjetivoPerdido => 'OBJETIVO PERDIDO';

  @override
  String get campaignTiempo => 'Tiempo';

  @override
  String get campaignSinErrores => 'Sin errores';

  @override
  String get campaignSinAyudas => 'Sin ayudas';

  @override
  String get campaignSinReinicios => 'Sin reinicios';

  @override
  String get campaignSinContinuar => 'Sin continuar';

  @override
  String get campaignReintentaParaConseguirPlatino =>
      'Reintenta para conseguir PLATINO';

  @override
  String get campaignErrores => 'Errores';

  @override
  String get campaignAyudas => 'Ayudas';

  @override
  String get campaignPlatinado => 'PLATINADO';

  @override
  String get campaignJuga => '¡JUEGA!';

  @override
  String get campaignMundoCompletado => 'MUNDO COMPLETADO';

  @override
  String get campaignJugar => 'JUGAR';

  @override
  String campaignNiveles(Object done, Object levelCount) {
    return '$done/$levelCount niveles';
  }

  @override
  String get challengeCargandoDesafioDiario => 'Cargando desafío diario…';

  @override
  String get challengeDesafioDiario => 'DESAFÍO DIARIO';

  @override
  String get challengeDesafioCompletado => '¡Desafío completado!';

  @override
  String get challengeMananaTeEsperaUn => 'Mañana te espera un tablero nuevo.';

  @override
  String get challengeVolverAlMenu => 'VOLVER AL MENÚ';

  @override
  String get challengeRachaDiaria => 'RACHA DIARIA';

  @override
  String challengeDia(Object streak) {
    return 'DÍA $streak';
  }

  @override
  String challengeDiaConsecutivo(int streak) {
    String _temp0 = intl.Intl.pluralLogic(
      streak,
      locale: localeName,
      other: '$streak días consecutivos',
      one: '$streak día consecutivo',
    );
    return '$_temp0';
  }

  @override
  String challengeMejorRacha(Object bestStreak) {
    return 'Mejor racha: $bestStreak';
  }

  @override
  String challengePara(Object currentStreak, Object label) {
    return '$currentStreak para $label';
  }

  @override
  String get challengeCadaProtectorCubre1 =>
      'Cada protector cubre 1 día sin jugar y se usa solo';

  @override
  String get challengeProtectores => 'PROTECTORES';

  @override
  String challengeSinBonusActivosLlega(Object days, Object what) {
    return 'Sin bonus activos: llega a $days días para ganar $what';
  }

  @override
  String get challengeBonusActivos => 'BONUS ACTIVOS';

  @override
  String challengeGemas(Object round) {
    return 'Gemas +$round %';
  }

  @override
  String challengeXp(Object round) {
    return 'XP +$round %';
  }

  @override
  String get challengeHitoDeLaRacha => 'HITO DE LA RACHA DIARIA';

  @override
  String challengeRachaDeDias(Object days) {
    return '¡RACHA DE $days DÍAS!';
  }

  @override
  String get challengeRecibiste => 'Recibiste';

  @override
  String get challengeGenial => '¡GENIAL!';

  @override
  String get challengeRecompensasDeLaRacha => 'RECOMPENSAS DE LA RACHA DIARIA';

  @override
  String challengeDias(Object days) {
    return '$days días';
  }

  @override
  String challengeEnD(Object daysLeft) {
    return 'En $daysLeft d';
  }

  @override
  String get challengeProximoHito => 'PRÓXIMO HITO';

  @override
  String get challengeCompletasteTodosLosHitos =>
      'Completaste todos los hitos de la racha diaria';

  @override
  String get challengeRecuperarDesafio => 'RECUPERAR DESAFÍO';

  @override
  String get challengePuedesVolverAJugar =>
      'Puedes volver a jugar este desafío diario perdido.';

  @override
  String get challengeCancelar => 'CANCELAR';

  @override
  String get challengeCerrar => 'Cerrar';

  @override
  String get cosmeticsPersonalizar => 'PERSONALIZAR';

  @override
  String get cosmeticsComunes => 'COMUNES';

  @override
  String get cosmeticsRaros => 'RAROS';

  @override
  String get cosmeticsEpicos => 'ÉPICOS';

  @override
  String get cosmeticsLegendarios => 'LEGENDARIOS';

  @override
  String get cosmeticsMiticos => 'MÍTICOS';

  @override
  String cosmeticsSeDesbloqueaEnNivel(Object unlockLevel) {
    return 'Se desbloquea en nivel $unlockLevel';
  }

  @override
  String get cosmeticsSinFondo => 'Sin fondo';

  @override
  String get cosmeticsFondosDePantalla => 'FONDOS DE PANTALLA';

  @override
  String get cosmeticsActivo => 'ACTIVO';

  @override
  String get cosmeticsTocaParaMasInfo => 'TOCA PARA MÁS INFO';

  @override
  String get cosmeticsPaletasDeColor => 'PALETAS DE COLOR';

  @override
  String get cosmeticsActiva => 'ACTIVA';

  @override
  String cosmeticsEspeciales(Object earned, Object length) {
    return 'ESPECIALES  $earned / $length';
  }

  @override
  String get economyComprar => 'COMPRAR';

  @override
  String get economyAhoraNo => 'Ahora no';

  @override
  String get economyCasiLoTienes => '¡CASI LO TIENES!';

  @override
  String get economyGanarEnLaRuleta => 'GANAR EN LA RULETA';

  @override
  String get economyPacks => 'PACKS';

  @override
  String get economyGemasYFichas => 'GEMAS Y FICHAS';

  @override
  String get economyColecciones => 'COLECCIONES';

  @override
  String get economyFondosPremium => 'FONDOS PREMIUM';

  @override
  String get economyMarcosPremium => 'MARCOS PREMIUM';

  @override
  String get economyAvatares => 'AVATARES';

  @override
  String get economyMarcosDeAvatar => 'MARCOS DE AVATAR';

  @override
  String get economyConsumibles => 'CONSUMIBLES';

  @override
  String get economyProtectoresDeRacha => 'PROTECTORES DE RACHA';

  @override
  String get economyConsumiblesPremium => 'CONSUMIBLES PREMIUM';

  @override
  String get economyDestacados => 'DESTACADOS';

  @override
  String get economySets => 'SETS';

  @override
  String get economyEstilo => 'ESTILO';

  @override
  String get economyObjetos => 'OBJETOS';

  @override
  String get economyUsar => 'USAR';

  @override
  String get economyEquipado => '¡Equipado!';

  @override
  String get economyLleno => 'LLENO';

  @override
  String get economyOfertasDelDia => 'OFERTAS DEL DÍA';

  @override
  String economyCambianEnHMin(Object inHours, Object inMinutes) {
    return 'Cambian en $inHours h $inMinutes min';
  }

  @override
  String get economyTuyo => '¡TUYO!';

  @override
  String get economyLasComprasConDinero =>
      'Las compras con dinero real todavía no están activas';

  @override
  String get economyMiMochila => 'MI MOCHILA';

  @override
  String economyAhorras(Object saved) {
    return 'AHORRAS $saved %';
  }

  @override
  String get economyPropiedad => 'PROPIEDAD';

  @override
  String get economyTienda => 'TIENDA';

  @override
  String get gameDerrota => 'DERROTA';

  @override
  String get gameLlegasteAlMaximoDe =>
      'Llegaste al máximo de errores.\n¡La próxima sale!';

  @override
  String get gameMenu => 'MENÚ';

  @override
  String get gameAutoCompletar => 'AUTO COMPLETAR';

  @override
  String gameNivel(Object level) {
    return 'NIVEL $level';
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
  String get gameResultado => 'RESULTADO';

  @override
  String get gameHeatmap => 'HEATMAP';

  @override
  String get gameDeshacer => 'DESHACER';

  @override
  String get gameBorrar => 'BORRAR';

  @override
  String get gameSinPistas => 'SIN PISTAS';

  @override
  String get gameSeleccionaUnaCasilla => 'Selecciona una casilla';

  @override
  String get gameLlegasteAlLimiteDe =>
      'Llegaste al límite de pistas de esta partida';

  @override
  String get gamePausa => 'PAUSA';

  @override
  String gameJefeNoSePueden(Object boss, Object what) {
    return 'Jefe $boss: no se pueden usar $what en este nivel';
  }

  @override
  String get gameNoTeQuedanPistas => 'No te quedan pistas disponibles.';

  @override
  String get gameSinNotasAvanzadas => 'SIN NOTAS AVANZADAS';

  @override
  String get gameNoTeQuedanNotas =>
      'No te quedan notas avanzadas.\nCompra más en la tienda.';

  @override
  String get gameSalir => 'Salir';

  @override
  String get gameRevivir => '¿REVIVIR?';

  @override
  String get gameNoGracias => 'NO, GRACIAS';

  @override
  String get gameRecompensas => 'RECOMPENSAS';

  @override
  String gamePartidaPerfectaGemasY(int round, int gamePerfectBonusTokens) {
    String _temp0 = intl.Intl.pluralLogic(
      gamePerfectBonusTokens,
      locale: localeName,
      other: '$gamePerfectBonusTokens fichas',
      one: '1 ficha',
    );
    return 'Partida perfecta: +$round% gemas y +$_temp0';
  }

  @override
  String gameNivel2(Object level) {
    return '¡NIVEL $level!';
  }

  @override
  String gameDesbloqueaste(Object name, Object label) {
    return 'Desbloqueaste: $name ($label)';
  }

  @override
  String gameMision(Object title) {
    return 'Misión: $title';
  }

  @override
  String get gameTableroCompletado => '¡Tablero completado!';

  @override
  String get learningVolver => 'Volver';

  @override
  String learningTecnicasDominadas(Object completed, Object total) {
    return '$completed / $total técnicas dominadas';
  }

  @override
  String learningXp(Object xp) {
    return '+$xp XP';
  }

  @override
  String get learningRepeticionDePracticaSin =>
      'Repetición de práctica — sin XP adicional';

  @override
  String get learningVolverALaAcademia => 'VOLVER A LA ACADEMIA';

  @override
  String get learningLeccionNoEncontrada => 'Lección no encontrada';

  @override
  String get learningVerDemostracion => 'VER DEMOSTRACIÓN';

  @override
  String learningDemostracion(int demoStep, int length) {
    return 'DEMOSTRACIÓN · $demoStep/$length';
  }

  @override
  String get learningAnterior => 'ANTERIOR';

  @override
  String get learningNoHayEjerciciosDisponibles =>
      'No hay ejercicios disponibles';

  @override
  String get learningPractica => 'PRÁCTICA';

  @override
  String get learningConfirmar => 'CONFIRMAR';

  @override
  String get learningIntentarDeNuevo => 'INTENTAR DE NUEVO';

  @override
  String get notificationsTeAvisamos => '¿TE AVISAMOS?';

  @override
  String get notificationsPocosAvisosNuncaMas =>
      'Pocos avisos, nunca más de dos al día. Puedes cambiarlo en Ajustes.';

  @override
  String get notificationsActivar => 'ACTIVAR';

  @override
  String get onboardingDesbloqueado => 'DESBLOQUEADO';

  @override
  String get onboardingVolver => 'VOLVER';

  @override
  String get onboardingNuevosDesafiosDesbloqueados =>
      'Nuevos desafíos desbloqueados';

  @override
  String get onboardingDesafioDiario => 'Desafío Diario';

  @override
  String get onboardingPersonalizacion => 'Personalización';

  @override
  String get onboardingTutorialCompletado => '¡TUTORIAL COMPLETADO!';

  @override
  String get onboardingHasGanado => 'Has ganado:';

  @override
  String get onboardingT100Gemas => '100 GEMAS';

  @override
  String get onboardingT25Fichas => '25 Fichas';

  @override
  String get onboardingFondoHorizonteCelestial => 'Fondo: Horizonte Celestial';

  @override
  String get onboardingInsigniaIniciado => 'Insignia: Iniciado';

  @override
  String get onboardingIrAlInicio => 'IR AL INICIO';

  @override
  String get onboardingBienvenido => '¡BIENVENIDO!';

  @override
  String get onboardingTocaParaSeguir => 'Toca para seguir';

  @override
  String get onboardingColocaUnNumero => 'Coloca un número';

  @override
  String get onboardingTocaUnaCeldaVacia =>
      'Toca una celda vacía,\nluego el número en el teclado.';

  @override
  String get onboardingFilasYColumnas => 'Filas y columnas';

  @override
  String get onboardingCadaNumeroApareceUna =>
      'Cada número aparece\nuna vez por fila y columna.';

  @override
  String get onboardingBloques => 'Bloques';

  @override
  String get onboardingTambienUnaVezPor =>
      'También una vez por\ncada bloque 2×2.';

  @override
  String get onboardingNotas => 'Notas';

  @override
  String get onboardingUsaNotasParaMarcar =>
      'Usa notas para marcar\nposibles candidatos.';

  @override
  String get onboardingFlujoCompleto => 'Flujo completo';

  @override
  String get onboardingCombinaTodoNotasFilas =>
      'Combina todo:\nnotas, filas, bloques.';

  @override
  String get profilePerfil => 'PERFIL';

  @override
  String profileError(Object e) {
    return 'Error: $e';
  }

  @override
  String profileNivel(Object level) {
    return 'NIVEL $level';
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
  String get profileEstadisticas => 'ESTADÍSTICAS';

  @override
  String get profileProgresion => 'PROGRESIÓN';

  @override
  String get profileVictoriasEnClasicoY =>
      'Victorias en clásico y desafío diario';

  @override
  String get progressionMisiones => 'MISIONES';

  @override
  String get progressionNoHayMisionesHoy => 'No hay misiones hoy';

  @override
  String get progressionVuelveMananaParaNuevos =>
      'Vuelve mañana para nuevos desafíos.';

  @override
  String get progressionMisionesDiarias => 'MISIONES DIARIAS';

  @override
  String get progressionCompletaDesafiosParaGanar =>
      'Completa desafíos para ganar XP, gemas y fichas';

  @override
  String progressionDeCompletadas(Object done, Object total) {
    return '$done de $total completadas';
  }

  @override
  String get progressionCompletada => '¡COMPLETADA!';

  @override
  String progressionXp(Object xp) {
    return '+$xp XP';
  }

  @override
  String rewardsMasEnTuArmario(Object length) {
    return '+$length más en tu armario';
  }

  @override
  String get settingsModoDeAsistencia => 'MODO DE ASISTENCIA';

  @override
  String get settingsElBonoUsaEl =>
      'El bono usa el modo más fácil que tuviste durante la partida. En la campaña mandan las reglas del nivel.';

  @override
  String get settingsSonidoYVibracion => 'SONIDO Y VIBRACIÓN';

  @override
  String get settingsSonido => 'Sonido';

  @override
  String get settingsEfectosAlJugar => 'Efectos al jugar';

  @override
  String get settingsMusica => 'Música';

  @override
  String get settingsMelodiasDelMenuY => 'Melodías del menú y de la partida';

  @override
  String get settingsVibrarAlError => 'Vibrar al error';

  @override
  String get settingsTableroYAyudas => 'TABLERO Y AYUDAS';

  @override
  String get settingsResaltarRegionSeleccionada =>
      'Resaltar región seleccionada';

  @override
  String get settingsIluminarFilaColumnaY =>
      'Iluminar fila, columna y bloque de la celda activa';

  @override
  String get settingsResaltarIguales => 'Resaltar iguales';

  @override
  String get settingsIluminarTodasLasCeldas =>
      'Iluminar todas las celdas con el mismo número';

  @override
  String get settingsAnimacionesTablero => 'Animaciones tablero';

  @override
  String get settingsEfectosVisualesAlCompletar =>
      'Efectos visuales al completar filas, columnas y bloques';

  @override
  String get settingsSubcuadrosIntensos => 'Subcuadros intensos';

  @override
  String get settingsMayorContrasteEnBordes =>
      'Mayor contraste en bordes de bloques para mejor legibilidad';

  @override
  String get settingsMostrarAutocompletar => 'Mostrar autocompletar';

  @override
  String get settingsBotonParaCompletarAutomaticamente =>
      'Botón para completar automáticamente las celdas restantes';

  @override
  String get settingsAutoCandidatos => 'Auto candidatos';

  @override
  String get settingsConLasNotasAvanzadas =>
      'Con las notas avanzadas activas, las mantiene al día';

  @override
  String get settingsDatos => 'DATOS';

  @override
  String get settingsResetTablerosJugados => 'Reset tableros jugados';

  @override
  String get settingsPermiteVolverAJugar =>
      'Permite volver a jugar tableros ya completados';

  @override
  String get settingsResetearHistorialDeTableros =>
      'Resetear historial de tableros';

  @override
  String get settingsSeBorraraElRegistro =>
      'Se borrará el registro de tableros jugados. Las estadísticas no se modificarán.';

  @override
  String get settingsHistorialDeTablerosReseteado =>
      'Historial de tableros reseteado';

  @override
  String get settingsResetDeEstadisticas => 'Reset de estadísticas';

  @override
  String get settingsBorraTablerosJugadosEstadisticas =>
      'Borra tableros jugados, estadísticas y caché de partidas';

  @override
  String get settingsResetearEstadisticas => 'Resetear estadísticas';

  @override
  String get settingsSeBorraranEstadisticasY =>
      'Se borrarán estadísticas y tableros jugados. Tu nivel, monedas y compras se conservan. No se puede deshacer.';

  @override
  String get settingsEstadisticasReseteadas => 'Estadísticas reseteadas';

  @override
  String get settingsAvisos => 'AVISOS';

  @override
  String get settingsRecordatorios => 'Recordatorios';

  @override
  String get settingsPocosAvisosNuncaMas =>
      'Pocos avisos, nunca más de dos al día';

  @override
  String get settingsGiroGratisDeLa => 'Giro gratis de la ruleta';

  @override
  String get settingsCuandoVuelveAEstar => 'Cuando vuelve a estar disponible';

  @override
  String get settingsDesafioDiario => 'Desafío diario';

  @override
  String get settingsSiTodaviaNoHas => 'Si todavía no has ganado hoy';

  @override
  String get settingsRachaEnRiesgo => 'Racha en riesgo';

  @override
  String get settingsAntesDeQueSe => 'Antes de que se acabe el día';

  @override
  String get settingsLegalYAyuda => 'LEGAL Y AYUDA';

  @override
  String get settingsPoliticaDePrivacidad => 'Política de privacidad';

  @override
  String get settingsQueDatosUsaEl => 'Qué datos usa el juego y tus derechos';

  @override
  String get settingsTerminosDeUso => 'Términos de uso';

  @override
  String get settingsReglasDelJuegoY => 'Reglas del juego y monedas virtuales';

  @override
  String get settingsProbabilidades => 'Probabilidades';

  @override
  String get settingsQuePuedeSalirEn =>
      'Qué puede salir en la ruleta y los cofres';

  @override
  String get settingsComprasYReembolsos => 'Compras y reembolsos';

  @override
  String get settingsPagosRetractoYReversion => 'Pagos, retracto y reversión';

  @override
  String get settingsAnuncios => 'Anuncios';

  @override
  String get settingsAnunciosConRecompensaY =>
      'Anuncios con recompensa y tu elección';

  @override
  String get settingsLicencias => 'Licencias';

  @override
  String get settingsFuentesYBibliotecasDe =>
      'Fuentes y bibliotecas de terceros';

  @override
  String settingsContacto(Object appName, Object version, Object contact) {
    return '$appName $version · Contacto: $contact';
  }

  @override
  String get settingsAjustes => 'AJUSTES';

  @override
  String get settingsCancelar => 'Cancelar';

  @override
  String get settingsContinuar => 'Continuar';

  @override
  String get settingsClasico => 'Clásico';

  @override
  String get settingsCasual => 'Casual';

  @override
  String get settingsExperto => 'Experto';

  @override
  String get settingsExtremo => 'Extremo';

  @override
  String get settingsIntensidad => 'Intensidad';

  @override
  String get statsLogros => 'LOGROS';

  @override
  String statsError(Object e) {
    return 'Error: $e';
  }

  @override
  String get statsPartidasJugadas => 'Partidas jugadas';

  @override
  String get statsPartidasIniciadas => 'Partidas iniciadas';

  @override
  String get statsVictorias => 'Victorias';

  @override
  String get statsDerrotas => 'Derrotas';

  @override
  String get statsAbandonadas => 'Abandonadas';

  @override
  String get statsVictorias2 => 'Victorias %';

  @override
  String get statsTiempoTotalJugado => 'Tiempo total jugado';

  @override
  String get statsMejorTiempoGlobal => 'Mejor tiempo global';

  @override
  String get statsRachaActual => 'Racha actual';

  @override
  String get statsRachaMaxima => 'Racha maxima';

  @override
  String get statsVictoriasConPistas => 'Victorias con pistas';

  @override
  String get statsVictoriasPerfectas => 'Victorias perfectas';

  @override
  String get statsCompletadasConAutocomplete => 'Completadas con autocomplete';

  @override
  String get statsCompletadasConPistas => 'Completadas con pistas';

  @override
  String get statsTotalPistasUsadas => 'Total pistas usadas';

  @override
  String get statsComboMaximo => 'Combo máximo';

  @override
  String get statsNotasUsadas => 'Notas usadas';

  @override
  String get statsResetEstadisticas => 'RESET ESTADÍSTICAS';

  @override
  String get statsResetearEstadisticas => 'Resetear estadisticas';

  @override
  String get statsSeBorraranTodasLas => 'Se borraran todas las estadisticas.';

  @override
  String get statsResetear => 'Resetear';

  @override
  String get statsCompletaLosRequisitosPara =>
      'Completa los requisitos para desbloquear';

  @override
  String statsVictoriasEn(Object sourceDifficulty) {
    return 'victorias en $sourceDifficulty';
  }

  @override
  String get statsMejorTiempo => 'Mejor tiempo';

  @override
  String get statsTiempoTotal => 'Tiempo total';

  @override
  String get statsTiempoPromedio => 'Tiempo promedio';

  @override
  String get statsPistasUsadas => 'Pistas usadas';

  @override
  String get statsAutocomplete => 'Autocomplete';

  @override
  String get statsConPistas => 'Con pistas';

  @override
  String get statsProgresoDesbloqueoSiguiente =>
      'Progreso desbloqueo siguiente';

  @override
  String get statsProgresoDeDesbloqueo => 'PROGRESO DE DESBLOQUEO';

  @override
  String get statsRachaDiaria => 'Racha diaria';

  @override
  String get statsMejorRachaDiaria => 'Mejor racha diaria';

  @override
  String get statsErroresTotales => 'Errores totales';

  @override
  String get statsPerfectas => 'Perfectas';

  @override
  String get statsProgreso => 'PROGRESO';

  @override
  String get statsCompletados => 'Completados';

  @override
  String get statsEstrellas => 'Estrellas';

  @override
  String get statsPlatinados => 'Platinados (★★★)';

  @override
  String get statsCompletado => '% Completado';

  @override
  String get statsBatalla => 'BATALLA';

  @override
  String get statsJefesDerrotados => 'Jefes Derrotados';

  @override
  String get statsJefesPerfectos => 'Jefes Perfectos';

  @override
  String get statsRachaActual2 => 'Racha Actual';

  @override
  String get statsMejorRacha => 'Mejor Racha';

  @override
  String get statsErroresTotales2 => 'Errores Totales';

  @override
  String get statsStatsBossGuardadas => 'Stats Boss (guardadas)';

  @override
  String get statsCampana => 'CAMPAÑA';

  @override
  String statsNivelesCompletados(Object completed, Object totalLevels) {
    return '$completed / $totalLevels niveles completados';
  }

  @override
  String get statsTokens => 'Tokens';

  @override
  String get statsGemas => 'Gemas';

  @override
  String get wheelNoTienesGirosDisponibles =>
      'No tienes giros disponibles. Vuelve mañana.';

  @override
  String get wheelRuletaDeLaSuerte => 'RULETA DE LA SUERTE';

  @override
  String get wheelX2ActivoTuProximo =>
      '✨ x2 ACTIVO: tu próximo premio se duplica';

  @override
  String get wheelRuleta => 'RULETA';

  @override
  String get wheelSinConexion => 'Sin conexión';

  @override
  String wheelLimiteGirosAlmacenadosUsa(Object wheelMaxStoredSpins) {
    return 'Límite: $wheelMaxStoredSpins giros almacenados. Usa algunos antes de comprar más.';
  }

  @override
  String get wheelX2ActivoTuProximo2 =>
      '✨ x2 ACTIVO · tu próximo premio se duplica';

  @override
  String get wheelVerAnuncio => 'Ver anuncio';

  @override
  String get wheelT1Giro => '+1 giro';

  @override
  String get wheelComprarGiros => 'Comprar giros';

  @override
  String wheelXActivo(Object shownMultiplier) {
    return '✨ x$shownMultiplier ACTIVO';
  }

  @override
  String get wheelTuProximoPremioSe => 'Tu próximo premio se duplica';

  @override
  String get wheelComprarConFichas => 'COMPRAR CON FICHAS';

  @override
  String wheelGiro(int spins) {
    String _temp0 = intl.Intl.pluralLogic(
      spins,
      locale: localeName,
      other: '+$spins giros',
      one: '+1 giro',
    );
    return '$_temp0';
  }

  @override
  String wheelAhorras(Object saving) {
    return 'Ahorras $saving%';
  }

  @override
  String get wheelSinTiradas => 'SIN TIRADAS';

  @override
  String get sharedPartidaGuardada => 'PARTIDA GUARDADA';

  @override
  String sharedTienesUnaPartidaGuardada(String mode) {
    return 'Tienes una partida guardada en $mode.';
  }

  @override
  String get sharedPartidaEncontrada => 'PARTIDA ENCONTRADA';

  @override
  String sharedTienesUnaPartidaSin(String mode) {
    return 'Tienes una partida sin terminar en $mode.';
  }

  @override
  String get sharedSalirDePartida => 'SALIR DE PARTIDA';

  @override
  String get sharedProgreso => 'Progreso';

  @override
  String get sharedPistas => 'Pistas';

  @override
  String get sharedPuedesGuardarTuProgreso =>
      'Puedes guardar tu progreso antes de salir';

  @override
  String get sharedGuardarPartida => 'GUARDAR PARTIDA';

  @override
  String get sharedContinuarJugando => 'CONTINUAR JUGANDO';

  @override
  String get sharedNuevaPartida => 'NUEVA PARTIDA';

  @override
  String get sharedReiniciar => 'REINICIAR';

  @override
  String get sharedSalir => 'SALIR';

  @override
  String get sharedPartidaGuardadaDetectada => 'PARTIDA GUARDADA DETECTADA';

  @override
  String get sharedTienesUnaPartidaGuardada2 =>
      'Tienes una partida guardada en curso';

  @override
  String get sharedEmpezarNueva => 'EMPEZAR NUEVA';

  @override
  String get campaignProximamente2 => 'Próximamente';

  @override
  String get campaignCompletaElMundoAnterior => 'Completa el mundo anterior';

  @override
  String get campaignCofreListo => '🎁 ¡Cofre listo!';

  @override
  String campaignCofres(Object opened, Object length) {
    return '🎁 $opened/$length cofres';
  }

  @override
  String get campaignCofrePequeno => 'Cofre pequeño';

  @override
  String get campaignCofreDelMundo => 'Cofre del mundo';

  @override
  String get campaignCofreDeJefe => 'Cofre de jefe';

  @override
  String get campaignCofreDeLaCorona => '¡Cofre de la corona!';

  @override
  String get campaignAJugar => '¡A JUGAR!';

  @override
  String get campaignSiguiente => 'SIGUIENTE';

  @override
  String campaignJefe2(Object bossLabel) {
    return 'JEFE · $bossLabel';
  }

  @override
  String get campaignPistasInventarioLleno => 'Pistas: inventario lleno';

  @override
  String get campaignNotasAvanzadasInventarioLleno =>
      'Notas avanzadas: inventario lleno';

  @override
  String get campaignToca3Veces => '¡Toca 3 veces!';

  @override
  String get campaignToca2VecesMas => '¡Toca 2 veces más!';

  @override
  String get campaignUnaMas => '¡Una más!';

  @override
  String get campaignTocaParaSeguir => 'Toca para seguir';

  @override
  String get campaignVolverAlMapa => 'VOLVER AL MAPA';

  @override
  String get campaignSiguienteNivel => 'SIGUIENTE NIVEL';

  @override
  String get campaignMiniSudoku => 'Mini Sudoku';

  @override
  String get campaignSudoku66 => 'Sudoku 6×6';

  @override
  String get campaignSudoku88 => 'Sudoku 8×8';

  @override
  String get campaignSudokuClasico => 'Sudoku Clásico';

  @override
  String get campaignAbriTuCofre => '¡Abre tu cofre!';

  @override
  String get campaignFalta1Nivel => '¡Falta 1 nivel!';

  @override
  String campaignFaltanNiveles(Object left) {
    return '¡Faltan $left niveles!';
  }

  @override
  String get campaignAbierto => 'ABIERTO';

  @override
  String get campaignAbrir => '¡ABRIR!';

  @override
  String get campaignFalta1 => '¡FALTA 1!';

  @override
  String campaignFaltan(Object left) {
    return '¡FALTAN $left!';
  }

  @override
  String get campaignGranCofre => 'GRAN COFRE';

  @override
  String get campaignCofre => 'COFRE';

  @override
  String challengeRachaDiariaHoyYa(Object days) {
    return 'Racha diaria: $days. Hoy ya sumaste';
  }

  @override
  String get challengeRacha => 'RACHA';

  @override
  String get challengeFalta1Dia => 'Falta 1 día';

  @override
  String challengeFaltanDias(Object daysLeft) {
    return 'Faltan $daysLeft días';
  }

  @override
  String challengeProtectorDeRachaUsado(Object remaining) {
    return '¡Protector de racha usado! Te quedan $remaining.';
  }

  @override
  String get challengePerdisteTuRachaDiaria =>
      '¡Perdiste tu racha diaria! No tenías suficientes protectores.';

  @override
  String challengeFaltanDias2(Object left) {
    return 'Faltan $left días';
  }

  @override
  String challengeDias3(Object previousDays) {
    return '$previousDays días';
  }

  @override
  String get challengeInicio => 'Inicio';

  @override
  String get challengeGratisHoy => 'GRATIS HOY';

  @override
  String challengeFichas(Object recoveryTokenCost) {
    return '$recoveryTokenCost FICHAS';
  }

  @override
  String cosmeticsSeDesbloqueaEnEl(Object name, Object level) {
    return '$name se desbloquea en el nivel $level';
  }

  @override
  String cosmeticsSeEncuentraEnLos(Object name) {
    return '$name se encuentra en los cofres';
  }

  @override
  String cosmeticsEsUnSecreto(Object label) {
    return 'Es un secreto… $label';
  }

  @override
  String get cosmeticsConseguido => '¡Conseguido!';

  @override
  String get difficultyLocked => 'Locked';

  @override
  String economyTeFaltanGemas(Object missing) {
    return 'Te faltan $missing gemas';
  }

  @override
  String economyTeQuedaranGemas(Object price) {
    return 'Te quedarán $price gemas';
  }

  @override
  String get economyComprarPronto => 'COMPRAR · PRONTO';

  @override
  String economyTienes(
    Object quantity,
    Object item,
    Object newCount,
    Object cap,
  ) {
    return '+$quantity $item · tienes $newCount/$cap';
  }

  @override
  String economyAnadidoATuInventario(Object name) {
    return '¡$name añadido a tu inventario!';
  }

  @override
  String get economyFondo => 'Fondo';

  @override
  String get economyMarco => 'Marco';

  @override
  String get gameVictoriaPerfecta => '¡VICTORIA PERFECTA!';

  @override
  String get gameVictoria => 'VICTORIA';

  @override
  String get gameSuperado => '¡SUPERADO!';

  @override
  String get gameCompletado => 'COMPLETADO';

  @override
  String get gameSinErroresSinPistas => 'Sin errores, sin pistas';

  @override
  String get gameCompletadoConPistas => 'Completado con pistas';

  @override
  String get gameLoLograsteAPesar => '¡Lo lograste a pesar de los errores!';

  @override
  String get gameCompletadoConAutoComplete => 'Completado con auto complete';

  @override
  String get gameSudokuResuelto => 'Sudoku resuelto';

  @override
  String get gameSinErroresNiPistas => 'Sin errores ni pistas';

  @override
  String get gameDentroDelTiempoObjetivo => 'Dentro del tiempo objetivo';

  @override
  String get gameVelocidad => 'Velocidad';

  @override
  String get gameCombo => 'Combo';

  @override
  String get gameAutoComplete => 'Auto Complete';

  @override
  String get gameSi => 'Sí';

  @override
  String get gameNo => 'No';

  @override
  String get gamePistaIlim => 'PISTA ILIM';

  @override
  String get gameSinNotas => 'SIN NOTAS';

  @override
  String get gameLapiz => 'LÁPIZ';

  @override
  String get gameNotas => 'NOTAS+';

  @override
  String get gameEscudoOn => 'ESCUDO ON';

  @override
  String gameEscudo(Object shieldStock) {
    return 'ESCUDO $shieldStock';
  }

  @override
  String get gameCongelado => 'CONGELADO';

  @override
  String gameCongelar(Object freezeStock) {
    return 'CONGELAR $freezeStock';
  }

  @override
  String get gameSeguiEstaPartidaDonde =>
      'Sigue esta partida donde la dejaste.';

  @override
  String gameNoTeQuedanCompra(Object gems) {
    return 'No te quedan. Compra uno y sigue la partida. Tienes $gems gemas.';
  }

  @override
  String gameRevivir2(Object stock) {
    return 'REVIVIR ($stock)';
  }

  @override
  String gameComprarYRevivir(Object price) {
    return 'COMPRAR Y REVIVIR · $price';
  }

  @override
  String gameGemasX(String multiplier) {
    return ' · gemas x$multiplier';
  }

  @override
  String get learningTecnicaDominada => '¡Técnica Dominada!';

  @override
  String get learningTecnicaPracticada => 'Técnica Practicada';

  @override
  String get learningIrALaPractica => 'IR A LA PRÁCTICA';

  @override
  String get learningCorrecto => '¡Correcto!';

  @override
  String get learningIncorrecto => 'Incorrecto';

  @override
  String get menuRuletaTienesUnGiro => 'Ruleta: tienes un giro gratis';

  @override
  String get rewardsNuevoDesbloqueo => '¡NUEVO DESBLOQUEO!';

  @override
  String rewardsDesbloqueos(Object length) {
    return '¡$length DESBLOQUEOS!';
  }

  @override
  String get rewardsEquipado => 'EQUIPADO';

  @override
  String get rewardsEquipar => 'EQUIPAR';

  @override
  String get settingsEsteDispositivoNoTiene =>
      'Este dispositivo no tiene motor de vibración';

  @override
  String get settingsErroresIlimitadosYPistas =>
      'Errores ilimitados y pistas. Con 6 o más errores, gemas y fichas a la mitad.';

  @override
  String get settingsMaximo3ErroresCon =>
      'Máximo 3 errores, con pistas y autocompletar. Recompensa normal.';

  @override
  String get settingsT3ErroresSinPistas =>
      '3 errores, sin pistas, autocompletar ni vibración. Bono: +10 % XP.';

  @override
  String get settingsT1VidaSinPausa =>
      '1 vida, sin pausa, pistas ni autocompletar. Bono: +25 % XP y +20 % gemas.';

  @override
  String get statsSigueJugandoParaDescubrir =>
      'Sigue jugando para descubrir este logro...';

  @override
  String get statsMitico => 'MÍTICO';

  @override
  String statsGanaMasEn(Object current, Object sourceDifficulty) {
    return 'Gana $current más en $sourceDifficulty';
  }

  @override
  String get wheelGiraParaGanar => '¡Gira para ganar!';

  @override
  String get wheelYaGirasteHoy => 'Ya giraste hoy';

  @override
  String get wheelGirando => 'GIRANDO...';

  @override
  String get wheelGirar => '🎡 GIRAR';

  @override
  String get wheelListo => '✅ LISTO';

  @override
  String get wheelAceptar => 'ACEPTAR';

  @override
  String get wheelRecompensa => 'RECOMPENSA';

  @override
  String get wheelBuenPremio => 'BUEN PREMIO';

  @override
  String get wheelPremioRaro => 'PREMIO RARO';

  @override
  String get wheelCasi => '¡CASI!';

  @override
  String get wheelRecoger => '¡RECOGER!';

  @override
  String get wheelGirar2 => '¡GIRAR!';

  @override
  String get campaignCadaIntentoMejoraTu => 'Cada intento mejora tu ruta';

  @override
  String get campaignLas3EstrellasSiguen =>
      'Las 3 estrellas siguen disponibles';

  @override
  String get campaignVuelvePorElPlatino => 'Vuelve por el platino';

  @override
  String get campaignLaPracticaLlevaA => 'La práctica lleva a la perfección';

  @override
  String get campaignSeguiMejorandoNivelPor =>
      'Sigue mejorando, nivel por nivel';

  @override
  String get campaignElProximoIntentoSera => 'El próximo intento será el mejor';

  @override
  String get campaignNuevoNivel => 'Nuevo nivel';

  @override
  String campaignNiveles2(Object done, Object levelCount, Object stars) {
    return '$done/$levelCount niveles · $stars ⭐';
  }

  @override
  String campaignErroresIntentos(
    Object timeStr,
    Object bestMistakes,
    Object attempts,
  ) {
    return '$timeStr · $bestMistakes errores · $attempts intentos';
  }

  @override
  String campaignSinJugarHastaXp(Object xp) {
    return 'Sin jugar · hasta +$xp XP';
  }

  @override
  String campaignIntentos(Object attempts) {
    return '$attempts intentos';
  }

  @override
  String get campaignCeldas => 'CELDAS';

  @override
  String get campaignErrores2 => 'ERRORES';

  @override
  String get campaignCombo => 'COMBO';

  @override
  String get campaignPrecision => 'PRECISIÓN';

  @override
  String campaignFichas2(Object tokens) {
    return '+$tokens fichas';
  }

  @override
  String campaignGemas2(Object gems) {
    return '+$gems gemas';
  }

  @override
  String campaignGirosDeRuleta(Object spins) {
    return '+$spins giros de ruleta';
  }

  @override
  String campaignYaTeniasGemas(Object name, Object refundGems) {
    return 'Ya tenías $name: +$refundGems gemas';
  }

  @override
  String get campaignCofreGarantizadoCosmeticoEpico =>
      'Cofre garantizado: cosmético ÉPICO';

  @override
  String get campaignIntentaloDeNuevo => 'INTÉNTALO DE NUEVO';

  @override
  String campaignNivelReintentaParaAvanzar(Object level) {
    return 'Nivel $level · Reintenta para avanzar';
  }

  @override
  String get campaignMuyBien => '¡MUY BIEN!';

  @override
  String get campaignIncreible => '¡INCREÍBLE!';

  @override
  String get challengeRachaDiariaGanaHoy =>
      'Racha diaria: gana hoy para empezar';

  @override
  String challengeRachaDiariaGanaHoy2(Object days) {
    return 'Racha diaria: $days. Gana hoy para mantenerla';
  }

  @override
  String get challengeHoyYaSumasteTu => 'Hoy ya sumaste tu día';

  @override
  String get challengeGanaHoyUnDesafio =>
      'Gana hoy un desafío diario o un nivel de campaña para seguir con tu racha';

  @override
  String get challengePerdisteTuRachaGana =>
      'Perdiste tu racha. ¡Gana hoy para empezar otra!';

  @override
  String get challengeGanaHoyUnDesafio2 =>
      'Gana hoy un desafío diario o un nivel de campaña para empezar tu racha';

  @override
  String get challengeReclamado => 'RECLAMADO';

  @override
  String challengeUsasteProtectoresDeRacha(Object consumed, Object remaining) {
    return '¡Usaste $consumed protectores de racha! Te quedan $remaining.';
  }

  @override
  String get challengeEnero => 'ENERO';

  @override
  String get challengeFebrero => 'FEBRERO';

  @override
  String get challengeMarzo => 'MARZO';

  @override
  String get challengeAbril => 'ABRIL';

  @override
  String get challengeMayo => 'MAYO';

  @override
  String get challengeJunio => 'JUNIO';

  @override
  String get challengeJulio => 'JULIO';

  @override
  String get challengeAgosto => 'AGOSTO';

  @override
  String get challengeSeptiembre => 'SEPTIEMBRE';

  @override
  String get challengeOctubre => 'OCTUBRE';

  @override
  String get challengeNoviembre => 'NOVIEMBRE';

  @override
  String get challengeDiciembre => 'DICIEMBRE';

  @override
  String get challengeCompletaPrimeroElDesafio =>
      'Completa primero el desafío de hoy para desbloquear desafíos atrasados.';

  @override
  String challengeDebesRecuperarPrimeroEl(Object oldestStr) {
    return 'Debes recuperar primero el desafío del $oldestStr.';
  }

  @override
  String challengeDificultad(Object diffLabel) {
    return 'Dificultad: $diffLabel';
  }

  @override
  String challengeRecompensaHasta(Object reward) {
    return 'Recompensa: hasta $reward 💎';
  }

  @override
  String get challengeMesAnterior => 'Mes anterior';

  @override
  String get challengeMesSiguiente => 'Mes siguiente';

  @override
  String get challengeCompletado => 'Completado';

  @override
  String get challengeHoy => 'Hoy';

  @override
  String get challengeRecuperable => 'Recuperable';

  @override
  String get cosmeticsAvatares => 'Avatares';

  @override
  String get cosmeticsMarcos => 'Marcos';

  @override
  String get cosmeticsFondos => 'Fondos';

  @override
  String get cosmeticsPantalla => 'Pantalla';

  @override
  String get cosmeticsPaletas => 'Paletas';

  @override
  String get cosmeticsTablero => 'Tablero';

  @override
  String get cosmeticsTodos => 'Todos';

  @override
  String get cosmeticsPersonajes => 'Personajes';

  @override
  String get cosmeticsPaisajes => 'Paisajes';

  @override
  String get cosmeticsComida => 'Comida';

  @override
  String get cosmeticsObjetos => 'Objetos';

  @override
  String get cosmeticsAnimados => 'Animados';

  @override
  String get cosmeticsColores => 'Colores';

  @override
  String get cosmeticsNaturaleza => 'Naturaleza';

  @override
  String get cosmeticsElementos => 'Elementos';

  @override
  String get cosmeticsFantasia => 'Fantasía';

  @override
  String get cosmeticsDiversion => 'Diversión';

  @override
  String get cosmeticsCristal => 'Cristal';

  @override
  String get cosmeticsMios => 'Míos';

  @override
  String economyTeFaltan(Object missing, Object currency) {
    return 'Te faltan $missing $currency';
  }

  @override
  String economyTeFaltanParaComprar(
    Object missing,
    Object currency,
    Object label,
  ) {
    return 'Te faltan $missing $currency para comprar $label';
  }

  @override
  String economyYaTienesElMaximo(Object pluralLabel, Object count, Object cap) {
    return 'Ya tienes el máximo de $pluralLabel ($count/$cap)';
  }

  @override
  String economyNoHayEspacioPara(
    Object quantity,
    Object item,
    Object count,
    Object cap,
  ) {
    return 'No hay espacio para $quantity $item: tienes $count/$cap';
  }

  @override
  String economyNoHayEspacioPara2(
    Object name,
    Object count,
    Object cap,
    Object pluralLabel,
  ) {
    return 'No hay espacio para $name: tienes $count/$cap $pluralLabel';
  }

  @override
  String economyTeFaltanParaComprar2(
    Object balance,
    Object currency,
    Object name,
  ) {
    return 'Te faltan $balance $currency para comprar $name';
  }

  @override
  String get economyPunadoDeGemas => 'Puñado de gemas';

  @override
  String get economyT300Gemas => '300 gemas';

  @override
  String get economyCofreDeGemas => 'Cofre de gemas';

  @override
  String get economyT1500Gemas => '1500 gemas';

  @override
  String get economyMontanaDeGemas => 'Montaña de gemas';

  @override
  String get economyT5000Gemas => '5000 gemas';

  @override
  String get economyBolsaDeFichas => 'Bolsa de fichas';

  @override
  String get economyT500Fichas => '500 fichas';

  @override
  String get economyPackInicial => 'Pack inicial';

  @override
  String get economyT500Gemas200Fichas => '500 gemas + 200 fichas';

  @override
  String get gamePartida => 'PARTIDA';

  @override
  String gameBase(String difficulty) {
    return '$difficulty — Base';
  }

  @override
  String get gameBonusDiario => 'Bonus Diario';

  @override
  String get gameT1erVictoriaDelDia => '1er Victoria del Día';

  @override
  String get gameBonusPorModo => 'Bonus por modo';

  @override
  String get gameTotalXp => 'TOTAL XP';

  @override
  String get gamePrecision => 'Precisión';

  @override
  String get gameRachaMaxima => 'Racha máxima';

  @override
  String get gameCeldasCompletadas => 'Celdas completadas';

  @override
  String get gameVelocidadPromedio => 'Velocidad promedio';

  @override
  String gameCeldasS(String speed) {
    return '$speed celdas/s';
  }

  @override
  String get gameRapido => 'Rápido';

  @override
  String get gameLento => 'Lento';

  @override
  String get gameError => 'Error';

  @override
  String get gameReplay => 'REPLAY';

  @override
  String get gameNotasAvanzadas => 'notas avanzadas';

  @override
  String gameCombinacionX(Object lines) {
    return '¡COMBINACIÓN x$lines!';
  }

  @override
  String get gameFilaCompletada => '¡Fila completada!';

  @override
  String get gameColumnaCompletada => '¡Columna completada!';

  @override
  String get gameBloqueCompletado => '¡Bloque completado!';

  @override
  String gameTodosLos(Object digit) {
    return '¡Todos los $digit!';
  }

  @override
  String gameComboX(int combo) {
    return '¡Combo x$combo!';
  }

  @override
  String get gameFacil => 'FÁCIL';

  @override
  String get gameIntermedio => 'INTERMEDIO';

  @override
  String get gameMalvado => 'MALVADO';

  @override
  String get gameDiario => 'DIARIO';

  @override
  String get gameMedio => 'MEDIO';

  @override
  String get gameDificil => 'DIFÍCIL';

  @override
  String get gameExperto => 'EXPERTO';

  @override
  String get gameExtremo => 'EXTREMO';

  @override
  String get gameMaestro => 'MAESTRO';

  @override
  String gameNoTeQuedanY(Object gems, Object price) {
    return 'No te quedan y te faltan gemas ($gems de $price).';
  }

  @override
  String gameRachaPerfectaRotaLlevabas(Object streakBefore) {
    return 'Racha perfecta rota (llevabas $streakBefore)';
  }

  @override
  String gameRachaPerfecta(Object streakAfter, Object bonus) {
    return 'Racha perfecta: $streakAfter$bonus';
  }

  @override
  String get gameFelicidades => '¡FELICIDADES!';

  @override
  String get learningAcademia => 'ACADEMIA';

  @override
  String get learningSudoku => 'SUDOKU';

  @override
  String get notificationsTuGiroGratisDe =>
      'Tu giro gratis de la ruleta ya está listo';

  @override
  String get notificationsHayUnDesafioDiario => 'Hay un desafío diario nuevo';

  @override
  String get notificationsTuRachaEstaEn => 'Tu racha está en riesgo';

  @override
  String get onboardingAprendiz => 'Aprendiz';

  @override
  String get onboardingIntermedio => 'Intermedio';

  @override
  String get onboardingAvanzado => 'Avanzado';

  @override
  String get onboardingCaos => 'Caos';

  @override
  String get onboardingLegendario => 'Legendario';

  @override
  String get onboardingPerfectoParaEmpezarResuelve =>
      'Perfecto para empezar. Resuelve tableros con celdas predefinidas, solo necesitas lógica básica.';

  @override
  String get onboardingNuevasTecnicasAparecenPares =>
      'Nuevas técnicas aparecen. Pares descubiertos y ocultos te harán pensar antes de colocar.';

  @override
  String get onboardingParesSenaladoresYReduccion =>
      'Pares señaladores y reducción de caja-línea. El tablero exige más de tu concentración.';

  @override
  String get onboardingXwingYSwordfishPatrones =>
      'XWing y Swordfish. Patrones avanzados que pocos dominan. Bienvenido al siguiente nivel.';

  @override
  String get onboardingXywingCadaMovimientoCuenta =>
      'XYWing. Cada movimiento cuenta. Un error y el tablero se vuelve contra ti.';

  @override
  String get onboardingCadenasForzadasSoloLos =>
      'Cadenas forzadas. Solo los mejores leyendarios superan este desafío.';

  @override
  String get onboardingHasCompletadoElTutorial =>
      'Has completado el tutorial.\nNuevos modos te esperan.';

  @override
  String get onboardingUnRetoNuevoCada =>
      'Un reto nuevo cada día.\nCompleta todos los días del mes.';

  @override
  String get onboardingConsigueCosmeticosYVentajas =>
      'Consigue cosméticos y ventajas\njugando.';

  @override
  String get onboardingHazElJuegoTuyo =>
      'Haz el juego tuyo.\nFondos, colores y más.';

  @override
  String get onboardingSudokuNoEsSolo => 'SUDOKU no es solo números.';

  @override
  String get onboardingEsConcentracion => 'Es concentración.';

  @override
  String get onboardingPatrones => 'Patrones.';

  @override
  String get onboardingVelocidad => 'Velocidad.';

  @override
  String get onboardingDominio => 'Dominio.';

  @override
  String get onboardingAquiComienzaTuViaje => 'Aquí comienza tu viaje.';

  @override
  String get onboardingBien => 'Bien.';

  @override
  String get onboardingLasLineasGuianEl => 'Las líneas guían el camino.';

  @override
  String get onboardingElBloqueCompletaLa => 'El bloque completa la regla.';

  @override
  String get onboardingAnotarEsPensar => 'Anotar es pensar.';

  @override
  String get onboardingAhoraEntiendesElPatron => 'Ahora entiendes el patrón.';

  @override
  String get profileWinrate => 'Winrate';

  @override
  String get profileFacil => 'Fácil';

  @override
  String get profileMedio => 'Medio';

  @override
  String get profileDificil => 'Difícil';

  @override
  String get profileMalvado => 'Malvado';

  @override
  String get progressionElite => 'ÉLITE';

  @override
  String get settingsAlErrarUnNumero =>
      'Al errar un número (en modo Experto no vibra)';

  @override
  String get statsGeneral => 'General';

  @override
  String get statsCampana2 => 'CAMPANA';

  @override
  String get statsBloqueado => 'Bloqueado';

  @override
  String statsDerrotadosPerfectos(
    Object storedBosses,
    Object storedBossPerfect,
  ) {
    return '$storedBosses derrotados / $storedBossPerfect perfectos';
  }

  @override
  String get wheelConectateParaSincronizarRecompensas =>
      'Conéctate para sincronizar recompensas';

  @override
  String get wheelSinConexion2 => 'SIN CONEXIÓN';

  @override
  String get wheelTiradaGratis => 'TIRADA GRATIS';

  @override
  String get wheelGirosDisponibles => 'GIROS DISPONIBLES';

  @override
  String wheelRestantes(Object extraSpins) {
    return '$extraSpins restantes';
  }

  @override
  String get wheelGiroPublicitario => 'GIRO PUBLICITARIO';

  @override
  String wheelDisponible(Object adSpins) {
    return '$adSpins disponible';
  }

  @override
  String get sharedRacha => 'Racha';

  @override
  String get appPrivacidad => 'PRIVACIDAD';

  @override
  String get appTerminos => 'TÉRMINOS';

  @override
  String get appCompras => 'COMPRAS';

  @override
  String get appAnuncios => 'ANUNCIOS';

  @override
  String challengeMissedDaysCovered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'días',
      one: 'día',
    );
    return 'Faltaste $count $_temp0: tus protectores los cubrirán al ganar hoy';
  }

  @override
  String campaignHintsAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'pistas',
      one: 'pista',
    );
    return '+$count $_temp0';
  }

  @override
  String campaignHintsAddedFull(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'pistas',
      one: 'pista',
    );
    return '+$count $_temp0 (inventario lleno)';
  }

  @override
  String campaignNotesAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'notas avanzadas',
      one: 'nota avanzada',
    );
    return '+$count $_temp0';
  }

  @override
  String campaignNotesAddedFull(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'notas avanzadas',
      one: 'nota avanzada',
    );
    return '+$count $_temp0 (inventario lleno)';
  }

  @override
  String sharedTienesUnaPartidaGuardadaDel(String mode, String date) {
    return 'Tienes una partida guardada en $mode del $date.';
  }

  @override
  String campaignErroresN(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count errores',
      one: '$count error',
    );
    return '$_temp0';
  }

  @override
  String campaignAyudasN(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ayudas',
      one: '$count ayuda',
    );
    return '$_temp0';
  }

  @override
  String campaignReiniciosN(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reinicios',
      one: '$count reinicio',
    );
    return '$_temp0';
  }

  @override
  String campaignContinuacionesN(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count continuaciones',
      one: '$count continuación',
    );
    return '$_temp0';
  }

  @override
  String challengeDiasN(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '$count día',
    );
    return '$_temp0';
  }

  @override
  String get commonAnd => ' y ';

  @override
  String challengeDiaDeMes(int day, String month) {
    return '$day de $month';
  }

  @override
  String gamePistaN(int count) {
    return 'PISTA $count';
  }

  @override
  String get kittyEtiqueta => 'Gomi, tu gatito de caramelo';

  @override
  String get kittyFelicitacion => '¡Lo lograste!';

  @override
  String get kittyConsuelo => '¡Casi! La próxima sale.';
}

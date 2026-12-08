// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get settingsLanguageTitle => 'IDIOMA';

  @override
  String get languageAutomatic => 'Automático';

  @override
  String get languageAutomaticHint => 'Usa o idioma do seu celular';

  @override
  String get menuMisiones => 'Missões';

  @override
  String get menuLogros => 'Conquistas';

  @override
  String get menuMundos => 'Mundos';

  @override
  String get menuAcademia => 'Academia';

  @override
  String get menuEstadisticas => 'Estatísticas';

  @override
  String get menuDatos => 'Dados';

  @override
  String get menuTienda => 'Loja';

  @override
  String get menuPersonalizar => 'Personalizar';

  @override
  String get menuEstilo => 'Estilo';

  @override
  String get menuPerfil => 'Perfil';

  @override
  String get menuComenzarAventura => 'COMEÇAR AVENTURA';

  @override
  String get menuCampanaNivel1 => 'Campanha · Nível 1';

  @override
  String get menuReanudar => 'RETOMAR';

  @override
  String get menuNivelEnProgreso => 'Nível em andamento';

  @override
  String get menuContinuar => 'CONTINUAR';

  @override
  String menuNivel(Object activeRunLevel) {
    return 'Nível $activeRunLevel';
  }

  @override
  String get menuCampanaAlDia => '🏆  CAMPANHA EM DIA';

  @override
  String get menuNuevosMundosProximamente => 'Novos mundos · Em breve';

  @override
  String menuNivelCompletados(Object nextLevel, Object count, Object total) {
    return 'Nível $nextLevel  ·  $count / $total concluídos';
  }

  @override
  String get menuAjustes => 'Configurações';

  @override
  String get menuMiPerfil => 'Meu perfil';

  @override
  String get menuSugardoku => 'SUGARDOKU';

  @override
  String get menuSudokuDulce => 'SUDOKU DOCE';

  @override
  String get menuTrofeos => 'TROFÉUS';

  @override
  String get menuGratis => 'GRÁTIS!';

  @override
  String get menuRuleta => 'Roleta';

  @override
  String get difficultyEligeTuReto => 'ESCOLHA SEU DESAFIO';

  @override
  String difficultyError(Object err) {
    return 'Erro: $err';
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
    return '$difficulty · $completionPercent% · $timeStr · $mistakes erros';
  }

  @override
  String get campaignVolverAlInicio => 'VOLTAR AO INÍCIO';

  @override
  String get campaignSalirDelNivel => 'SAIR DO NÍVEL';

  @override
  String get campaignGuardaParaSeguirDespues =>
      'Salve para continuar depois de onde parou.\nSe desistir, você perde o progresso do nível.';

  @override
  String get campaignGuardarYSalir => 'SALVAR E SAIR';

  @override
  String get campaignAbandonar => 'DESISTIR';

  @override
  String get campaignSeguirJugando => 'CONTINUAR JOGANDO';

  @override
  String campaignNivelPausado(Object level) {
    return 'NÍVEL $level PAUSADO';
  }

  @override
  String get campaignMundos => 'MUNDOS';

  @override
  String campaignNivelesCompletados(Object completedCount, Object totalCount) {
    return '$completedCount/$totalCount níveis concluídos';
  }

  @override
  String get campaignJackpot => 'JACKPOT!';

  @override
  String get campaignRecoger => 'COLETAR';

  @override
  String get campaignCofreDesbloqueado => 'BAÚ DESBLOQUEADO!';

  @override
  String get campaignAbrirAhora => 'ABRIR AGORA';

  @override
  String get campaignMasTarde => 'Mais tarde';

  @override
  String get campaignTecnicaDescubierta => 'TÉCNICA DESCOBERTA';

  @override
  String campaignTierTotalseen(int tier, int seen, int length) {
    return 'Nível $tier · $seen/$length';
  }

  @override
  String get campaignFilas => 'LINHAS';

  @override
  String campaignCadaFilaTieneLos(Object size) {
    return 'Cada linha tem os números de 1 a $size sem repetir';
  }

  @override
  String get campaignEnSudokuCadaFila =>
      'No Sudoku, cada LINHA deve conter todos os números exatamente uma vez.\n\nSe você vir um número repetido na mesma linha, é um erro.';

  @override
  String get campaignColumnas => 'COLUNAS';

  @override
  String campaignCadaColumnaTambienTiene(Object size) {
    return 'Cada coluna também tem os números de 1 a $size sem repetir';
  }

  @override
  String get campaignLoMismoAplicaPara =>
      'O mesmo vale para cada COLUNA.\n\nVocê não pode repetir o mesmo número em uma coluna.';

  @override
  String get campaignBloques => 'BLOCOS';

  @override
  String campaignLosBloquesDeX(Object subgridWidth, Object subgridHeight) {
    return 'Os blocos de ${subgridWidth}x$subgridHeight também';
  }

  @override
  String campaignCadaBloqueSubgridDebe(Object size) {
    return 'Cada BLOCO (subgrade) deve ter os números de 1 a $size sem repetir.\n\nÉ a regra mais importante do Sudoku.';
  }

  @override
  String campaignJefeNivel(Object level) {
    return 'CHEFE · NÍVEL $level';
  }

  @override
  String get campaignReglasDelCombate => 'REGRAS DA BATALHA';

  @override
  String get campaignComenzar => 'COMEÇAR';

  @override
  String campaignRecompensa(Object multiplier) {
    return 'RECOMPENSA $multiplier';
  }

  @override
  String campaignHastaXpFichasGemas(Object xp, Object tokens, Object gems) {
    return 'Até +$xp XP · +$tokens fichas · +$gems gemas';
  }

  @override
  String campaignNivel(Object level) {
    return 'NÍVEL $level';
  }

  @override
  String campaignJefe(Object label, Object level) {
    return 'CHEFE · $label $level';
  }

  @override
  String get campaignProximamente => 'EM BREVE';

  @override
  String get campaignSaltar => 'Pular';

  @override
  String get campaignReintentar => 'TENTAR DE NOVO';

  @override
  String get campaignMapa => 'MAPA';

  @override
  String get campaignAbrirSiguienteNivel => 'Abrir próximo nível';

  @override
  String get campaignPlatinar => 'PLATINAR';

  @override
  String get campaignJefeDerrotado => 'CHEFE DERROTADO';

  @override
  String get campaignPerfecto => 'PERFEITO';

  @override
  String campaignNivel2(Object level, Object stageName) {
    return 'Nível $level · $stageName';
  }

  @override
  String get campaignNivelSuperado => 'NÍVEL SUPERADO';

  @override
  String get campaignTodaviaPodesMejorarEste =>
      'Você ainda pode melhorar este nível';

  @override
  String get campaignProximo => 'PRÓXIMO';

  @override
  String campaignNivel3(Object nextLevel) {
    return 'Nível $nextLevel';
  }

  @override
  String campaignCompletado(Object stageName) {
    return '$stageName concluído';
  }

  @override
  String campaignCapituloCompletado(Object chapterNumber) {
    return 'CAPÍTULO $chapterNumber CONCLUÍDO';
  }

  @override
  String campaignMejor(Object filled, Object empty) {
    return 'Melhor: $filled$empty';
  }

  @override
  String get campaignSinRecompensaNuevaSolo =>
      'Sem nova recompensa: só as estrelas que você melhora pagam';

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
    return '$pct% · $remaining XP para o nível $level';
  }

  @override
  String get campaignObjetivoPerdido => 'OBJETIVO PERDIDO';

  @override
  String get campaignTiempo => 'Tempo';

  @override
  String get campaignSinErrores => 'Sem erros';

  @override
  String get campaignSinAyudas => 'Sem ajudas';

  @override
  String get campaignSinReinicios => 'Sem reinícios';

  @override
  String get campaignSinContinuar => 'Sem continuar';

  @override
  String get campaignReintentaParaConseguirPlatino =>
      'Tente de novo para conseguir PLATINA';

  @override
  String get campaignErrores => 'Erros';

  @override
  String get campaignAyudas => 'Ajudas';

  @override
  String get campaignPlatinado => 'PLATINADO';

  @override
  String get campaignJuga => 'JOGUE!';

  @override
  String get campaignMundoCompletado => 'MUNDO CONCLUÍDO';

  @override
  String get campaignJugar => 'JOGAR';

  @override
  String campaignNiveles(Object done, Object levelCount) {
    return '$done/$levelCount níveis';
  }

  @override
  String get challengeCargandoDesafioDiario => 'Carregando desafio diário…';

  @override
  String get challengeDesafioDiario => 'DESAFIO DIÁRIO';

  @override
  String get challengeDesafioCompletado => 'Desafio concluído!';

  @override
  String get challengeMananaTeEsperaUn =>
      'Amanhã um novo tabuleiro espera por você.';

  @override
  String get challengeVolverAlMenu => 'VOLTAR AO MENU';

  @override
  String get challengeRachaDiaria => 'SEQUÊNCIA DIÁRIA';

  @override
  String challengeDia(Object streak) {
    return 'DIA $streak';
  }

  @override
  String challengeDiaConsecutivo(int streak) {
    String _temp0 = intl.Intl.pluralLogic(
      streak,
      locale: localeName,
      other: '$streak dias seguidos',
      one: '$streak dia seguido',
    );
    return '$_temp0';
  }

  @override
  String challengeMejorRacha(Object bestStreak) {
    return 'Melhor sequência: $bestStreak';
  }

  @override
  String challengePara(Object currentStreak, Object label) {
    return '$currentStreak para $label';
  }

  @override
  String get challengeCadaProtectorCubre1 =>
      'Cada protetor cobre 1 dia sem jogar e é usado automaticamente';

  @override
  String get challengeProtectores => 'PROTETORES';

  @override
  String challengeSinBonusActivosLlega(Object days, Object what) {
    return 'Sem bônus ativos: chegue a $days dias para ganhar $what';
  }

  @override
  String get challengeBonusActivos => 'BÔNUS ATIVOS';

  @override
  String challengeGemas(Object round) {
    return 'Gemas +$round %';
  }

  @override
  String challengeXp(Object round) {
    return 'XP +$round %';
  }

  @override
  String get challengeHitoDeLaRacha => 'MARCO DA SEQUÊNCIA DIÁRIA';

  @override
  String challengeRachaDeDias(Object days) {
    return 'SEQUÊNCIA DE $days DIAS!';
  }

  @override
  String get challengeRecibiste => 'Você recebeu';

  @override
  String get challengeGenial => 'QUE LEGAL!';

  @override
  String get challengeRecompensasDeLaRacha => 'RECOMPENSAS DA SEQUÊNCIA DIÁRIA';

  @override
  String challengeDias(Object days) {
    return '$days dias';
  }

  @override
  String challengeEnD(Object daysLeft) {
    return 'Em $daysLeft d';
  }

  @override
  String get challengeProximoHito => 'PRÓXIMO MARCO';

  @override
  String get challengeCompletasteTodosLosHitos =>
      'Você concluiu todos os marcos da sequência diária';

  @override
  String get challengeRecuperarDesafio => 'RECUPERAR DESAFIO';

  @override
  String get challengePuedesVolverAJugar =>
      'Você pode jogar de novo este desafio diário perdido.';

  @override
  String get challengeCancelar => 'CANCELAR';

  @override
  String get challengeCerrar => 'Fechar';

  @override
  String get cosmeticsPersonalizar => 'PERSONALIZAR';

  @override
  String get cosmeticsComunes => 'COMUNS';

  @override
  String get cosmeticsRaros => 'RAROS';

  @override
  String get cosmeticsEpicos => 'ÉPICOS';

  @override
  String get cosmeticsLegendarios => 'LENDÁRIOS';

  @override
  String get cosmeticsMiticos => 'MÍTICOS';

  @override
  String cosmeticsSeDesbloqueaEnNivel(Object unlockLevel) {
    return 'Desbloqueia no nível $unlockLevel';
  }

  @override
  String get cosmeticsSinFondo => 'Sem fundo';

  @override
  String get cosmeticsFondosDePantalla => 'PLANOS DE FUNDO';

  @override
  String get cosmeticsActivo => 'ATIVO';

  @override
  String get cosmeticsTocaParaMasInfo => 'TOQUE PARA MAIS INFO';

  @override
  String get cosmeticsPaletasDeColor => 'PALETAS DE CORES';

  @override
  String get cosmeticsActiva => 'ATIVA';

  @override
  String cosmeticsEspeciales(Object earned, Object length) {
    return 'ESPECIAIS  $earned / $length';
  }

  @override
  String get economyComprar => 'COMPRAR';

  @override
  String get economyAhoraNo => 'Agora não';

  @override
  String get economyCasiLoTienes => 'QUASE LÁ!';

  @override
  String get economyGanarEnLaRuleta => 'GANHAR NA ROLETA';

  @override
  String get economyPacks => 'PACOTES';

  @override
  String get economyGemasYFichas => 'GEMAS E FICHAS';

  @override
  String get economyColecciones => 'COLEÇÕES';

  @override
  String get economyFondosPremium => 'FUNDOS PREMIUM';

  @override
  String get economyMarcosPremium => 'MOLDURAS PREMIUM';

  @override
  String get economyAvatares => 'AVATARES';

  @override
  String get economyMarcosDeAvatar => 'MOLDURAS DE AVATAR';

  @override
  String get economyConsumibles => 'CONSUMÍVEIS';

  @override
  String get economyProtectoresDeRacha => 'PROTETORES DE SEQUÊNCIA';

  @override
  String get economyConsumiblesPremium => 'CONSUMÍVEIS PREMIUM';

  @override
  String get economyDestacados => 'DESTAQUES';

  @override
  String get economySets => 'CONJUNTOS';

  @override
  String get economyEstilo => 'ESTILO';

  @override
  String get economyObjetos => 'ITENS';

  @override
  String get economyUsar => 'USAR';

  @override
  String get economyEquipado => 'Equipado!';

  @override
  String get economyLleno => 'CHEIO';

  @override
  String get economyOfertasDelDia => 'OFERTAS DO DIA';

  @override
  String economyCambianEnHMin(Object inHours, Object inMinutes) {
    return 'Mudam em $inHours h $inMinutes min';
  }

  @override
  String get economyTuyo => 'SEU!';

  @override
  String get economyLasComprasConDinero =>
      'As compras com dinheiro real ainda não estão ativas';

  @override
  String get economyMiMochila => 'MINHA MOCHILA';

  @override
  String economyAhorras(Object saved) {
    return 'VOCÊ ECONOMIZA $saved %';
  }

  @override
  String get economyPropiedad => 'POSSUÍDO';

  @override
  String get economyTienda => 'LOJA';

  @override
  String get gameDerrota => 'DERROTA';

  @override
  String get gameLlegasteAlMaximoDe =>
      'Você chegou ao máximo de erros.\nNa próxima vai!';

  @override
  String get gameMenu => 'MENU';

  @override
  String get gameAutoCompletar => 'AUTOCOMPLETAR';

  @override
  String gameNivel(Object level) {
    return 'NÍVEL $level';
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
  String get gameHeatmap => 'MAPA DE CALOR';

  @override
  String get gameDeshacer => 'DESFAZER';

  @override
  String get gameBorrar => 'APAGAR';

  @override
  String get gameSinPistas => 'SEM DICAS';

  @override
  String get gameSeleccionaUnaCasilla => 'Selecione uma casa';

  @override
  String get gameLlegasteAlLimiteDe =>
      'Você atingiu o limite de dicas desta partida';

  @override
  String get gamePausa => 'PAUSA';

  @override
  String gameJefeNoSePueden(Object boss, Object what) {
    return 'Chefe $boss: não é possível usar $what neste nível';
  }

  @override
  String get gameNoTeQuedanPistas => 'Você não tem mais dicas.';

  @override
  String get gameSinNotasAvanzadas => 'SEM NOTAS AVANÇADAS';

  @override
  String get gameNoTeQuedanNotas =>
      'Você não tem mais notas avançadas.\nCompre mais na loja.';

  @override
  String get gameSalir => 'Sair';

  @override
  String get gameRevivir => 'REVIVER?';

  @override
  String get gameNoGracias => 'NÃO, OBRIGADO';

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
    return 'Partida perfeita: +$round% gemas e +$_temp0';
  }

  @override
  String gameNivel2(Object level) {
    return 'NÍVEL $level!';
  }

  @override
  String gameDesbloqueaste(Object name, Object label) {
    return 'Desbloqueado: $name ($label)';
  }

  @override
  String gameMision(Object title) {
    return 'Missão: $title';
  }

  @override
  String get gameTableroCompletado => 'Tabuleiro concluído!';

  @override
  String get learningVolver => 'Voltar';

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
      'Repetição de prática — sem XP extra';

  @override
  String get learningVolverALaAcademia => 'VOLTAR À ACADEMIA';

  @override
  String get learningLeccionNoEncontrada => 'Lição não encontrada';

  @override
  String get learningVerDemostracion => 'VER DEMONSTRAÇÃO';

  @override
  String learningDemostracion(int demoStep, int length) {
    return 'DEMONSTRAÇÃO · $demoStep/$length';
  }

  @override
  String get learningAnterior => 'ANTERIOR';

  @override
  String get learningNoHayEjerciciosDisponibles =>
      'Nenhum exercício disponível';

  @override
  String get learningPractica => 'PRÁTICA';

  @override
  String get learningConfirmar => 'CONFIRMAR';

  @override
  String get learningIntentarDeNuevo => 'TENTAR DE NOVO';

  @override
  String get notificationsTeAvisamos => 'QUER QUE AVISEMOS?';

  @override
  String get notificationsPocosAvisosNuncaMas =>
      'Poucos avisos, nunca mais de dois por dia. Você pode mudar isso em Configurações.';

  @override
  String get notificationsActivar => 'ATIVAR';

  @override
  String get onboardingDesbloqueado => 'DESBLOQUEADO';

  @override
  String get onboardingVolver => 'VOLTAR';

  @override
  String get onboardingNuevosDesafiosDesbloqueados =>
      'Novos desafios desbloqueados';

  @override
  String get onboardingDesafioDiario => 'Desafio Diário';

  @override
  String get onboardingPersonalizacion => 'Personalização';

  @override
  String get onboardingTutorialCompletado => 'TUTORIAL CONCLUÍDO!';

  @override
  String get onboardingHasGanado => 'Você ganhou:';

  @override
  String get onboardingT100Gemas => '100 GEMAS';

  @override
  String get onboardingT25Fichas => '25 Fichas';

  @override
  String get onboardingFondoHorizonteCelestial => 'Fundo: Horizonte Celestial';

  @override
  String get onboardingInsigniaIniciado => 'Insígnia: Iniciado';

  @override
  String get onboardingIrAlInicio => 'IR PARA O INÍCIO';

  @override
  String get onboardingBienvenido => 'BEM-VINDO!';

  @override
  String get onboardingTocaParaSeguir => 'Toque para continuar';

  @override
  String get onboardingColocaUnNumero => 'Coloque um número';

  @override
  String get onboardingTocaUnaCeldaVacia =>
      'Toque em uma casa vazia,\ndepois no número do teclado.';

  @override
  String get onboardingFilasYColumnas => 'Linhas e colunas';

  @override
  String get onboardingCadaNumeroApareceUna =>
      'Cada número aparece\numa vez por linha e coluna.';

  @override
  String get onboardingBloques => 'Blocos';

  @override
  String get onboardingTambienUnaVezPor => 'Também uma vez por\nbloco 2×2.';

  @override
  String get onboardingNotas => 'Notas';

  @override
  String get onboardingUsaNotasParaMarcar =>
      'Use notas para marcar\npossíveis candidatos.';

  @override
  String get onboardingFlujoCompleto => 'Fluxo completo';

  @override
  String get onboardingCombinaTodoNotasFilas =>
      'Combine tudo:\nnotas, linhas, blocos.';

  @override
  String get profilePerfil => 'PERFIL';

  @override
  String profileError(Object e) {
    return 'Erro: $e';
  }

  @override
  String profileNivel(Object level) {
    return 'NÍVEL $level';
  }

  @override
  String profileXpTotal(Object totalXp) {
    return '$totalXp XP no total';
  }

  @override
  String profileXp(Object currentXp, Object xpForNext) {
    return '$currentXp / $xpForNext XP';
  }

  @override
  String get profileEstadisticas => 'ESTATÍSTICAS';

  @override
  String get profileProgresion => 'PROGRESSÃO';

  @override
  String get profileVictoriasEnClasicoY =>
      'Vitórias no clássico e no desafio diário';

  @override
  String get progressionMisiones => 'MISSÕES';

  @override
  String get progressionNoHayMisionesHoy => 'Nenhuma missão hoje';

  @override
  String get progressionVuelveMananaParaNuevos =>
      'Volte amanhã para novos desafios.';

  @override
  String get progressionMisionesDiarias => 'MISSÕES DIÁRIAS';

  @override
  String get progressionCompletaDesafiosParaGanar =>
      'Complete desafios para ganhar XP, gemas e fichas';

  @override
  String progressionDeCompletadas(Object done, Object total) {
    return '$done de $total concluídas';
  }

  @override
  String get progressionCompletada => 'CONCLUÍDA!';

  @override
  String progressionXp(Object xp) {
    return '+$xp XP';
  }

  @override
  String rewardsMasEnTuArmario(Object length) {
    return '+$length a mais no seu armário';
  }

  @override
  String get settingsModoDeAsistencia => 'MODO DE ASSISTÊNCIA';

  @override
  String get settingsElBonoUsaEl =>
      'O bônus usa o modo mais fácil que você teve durante a partida. Na campanha, valem as regras do nível.';

  @override
  String get settingsSonidoYVibracion => 'SOM E VIBRAÇÃO';

  @override
  String get settingsSonido => 'Som';

  @override
  String get settingsEfectosAlJugar => 'Efeitos ao jogar';

  @override
  String get settingsMusica => 'Música';

  @override
  String get settingsMelodiasDelMenuY => 'Melodias do menu e da partida';

  @override
  String get settingsVibrarAlError => 'Vibrar ao errar';

  @override
  String get settingsTableroYAyudas => 'TABULEIRO E AJUDAS';

  @override
  String get settingsResaltarRegionSeleccionada =>
      'Destacar região selecionada';

  @override
  String get settingsIluminarFilaColumnaY =>
      'Iluminar a linha, coluna e bloco da casa ativa';

  @override
  String get settingsResaltarIguales => 'Destacar iguais';

  @override
  String get settingsIluminarTodasLasCeldas =>
      'Iluminar todas as casas com o mesmo número';

  @override
  String get settingsAnimacionesTablero => 'Animações do tabuleiro';

  @override
  String get settingsEfectosVisualesAlCompletar =>
      'Efeitos visuais ao completar linhas, colunas e blocos';

  @override
  String get settingsSubcuadrosIntensos => 'Blocos marcados';

  @override
  String get settingsMayorContrasteEnBordes =>
      'Mais contraste nas bordas dos blocos para melhor leitura';

  @override
  String get settingsMostrarAutocompletar => 'Mostrar autocompletar';

  @override
  String get settingsBotonParaCompletarAutomaticamente =>
      'Botão para preencher automaticamente as casas restantes';

  @override
  String get settingsAutoCandidatos => 'Candidatos automáticos';

  @override
  String get settingsConLasNotasAvanzadas =>
      'Com as notas avançadas ativas, as mantém atualizadas';

  @override
  String get settingsDatos => 'DADOS';

  @override
  String get settingsResetTablerosJugados => 'Reiniciar tabuleiros jogados';

  @override
  String get settingsPermiteVolverAJugar =>
      'Permite jogar de novo tabuleiros já concluídos';

  @override
  String get settingsResetearHistorialDeTableros =>
      'Reiniciar histórico de tabuleiros';

  @override
  String get settingsSeBorraraElRegistro =>
      'O registro de tabuleiros jogados será apagado. As estatísticas não mudam.';

  @override
  String get settingsHistorialDeTablerosReseteado =>
      'Histórico de tabuleiros reiniciado';

  @override
  String get settingsResetDeEstadisticas => 'Reiniciar estatísticas';

  @override
  String get settingsBorraTablerosJugadosEstadisticas =>
      'Apaga tabuleiros jogados, estatísticas e cache de partidas';

  @override
  String get settingsResetearEstadisticas => 'Reiniciar estatísticas';

  @override
  String get settingsSeBorraranEstadisticasY =>
      'As estatísticas e os tabuleiros jogados serão apagados. Seu nível, moedas e compras são mantidos. Isso não pode ser desfeito.';

  @override
  String get settingsEstadisticasReseteadas => 'Estatísticas reiniciadas';

  @override
  String get settingsAvisos => 'AVISOS';

  @override
  String get settingsRecordatorios => 'Lembretes';

  @override
  String get settingsPocosAvisosNuncaMas =>
      'Poucos avisos, nunca mais de dois por dia';

  @override
  String get settingsGiroGratisDeLa => 'Giro grátis da roleta';

  @override
  String get settingsCuandoVuelveAEstar => 'Quando voltar a estar disponível';

  @override
  String get settingsDesafioDiario => 'Desafio diário';

  @override
  String get settingsSiTodaviaNoHas => 'Se você ainda não ganhou hoje';

  @override
  String get settingsRachaEnRiesgo => 'Sequência em risco';

  @override
  String get settingsAntesDeQueSe => 'Antes de o dia acabar';

  @override
  String get settingsLegalYAyuda => 'LEGAL E AJUDA';

  @override
  String get settingsPoliticaDePrivacidad => 'Política de privacidade';

  @override
  String get settingsQueDatosUsaEl => 'Quais dados o jogo usa e seus direitos';

  @override
  String get settingsTerminosDeUso => 'Termos de uso';

  @override
  String get settingsReglasDelJuegoY => 'Regras do jogo e moedas virtuais';

  @override
  String get settingsProbabilidades => 'Probabilidades';

  @override
  String get settingsQuePuedeSalirEn => 'O que pode sair na roleta e nos baús';

  @override
  String get settingsComprasYReembolsos => 'Compras e reembolsos';

  @override
  String get settingsPagosRetractoYReversion =>
      'Pagamentos, arrependimento e estorno';

  @override
  String get settingsAnuncios => 'Anúncios';

  @override
  String get settingsAnunciosConRecompensaY =>
      'Anúncios com recompensa e sua escolha';

  @override
  String get settingsLicencias => 'Licenças';

  @override
  String get settingsFuentesYBibliotecasDe =>
      'Fontes e bibliotecas de terceiros';

  @override
  String settingsContacto(Object appName, Object version, Object contact) {
    return '$appName $version · Contato: $contact';
  }

  @override
  String get settingsAjustes => 'CONFIGURAÇÕES';

  @override
  String get settingsCancelar => 'Cancelar';

  @override
  String get settingsContinuar => 'Continuar';

  @override
  String get settingsClasico => 'Clássico';

  @override
  String get settingsCasual => 'Casual';

  @override
  String get settingsExperto => 'Especialista';

  @override
  String get settingsExtremo => 'Extremo';

  @override
  String get settingsIntensidad => 'Intensidade';

  @override
  String get statsLogros => 'CONQUISTAS';

  @override
  String statsError(Object e) {
    return 'Erro: $e';
  }

  @override
  String get statsPartidasJugadas => 'Partidas jogadas';

  @override
  String get statsPartidasIniciadas => 'Partidas iniciadas';

  @override
  String get statsVictorias => 'Vitórias';

  @override
  String get statsDerrotas => 'Derrotas';

  @override
  String get statsAbandonadas => 'Abandonadas';

  @override
  String get statsVictorias2 => 'Vitórias %';

  @override
  String get statsTiempoTotalJugado => 'Tempo total jogado';

  @override
  String get statsMejorTiempoGlobal => 'Melhor tempo geral';

  @override
  String get statsRachaActual => 'Sequência atual';

  @override
  String get statsRachaMaxima => 'Maior sequência';

  @override
  String get statsVictoriasConPistas => 'Vitórias com dicas';

  @override
  String get statsVictoriasPerfectas => 'Vitórias perfeitas';

  @override
  String get statsCompletadasConAutocomplete => 'Concluídas com autocompletar';

  @override
  String get statsCompletadasConPistas => 'Concluídas com dicas';

  @override
  String get statsTotalPistasUsadas => 'Total de dicas usadas';

  @override
  String get statsComboMaximo => 'Combo máximo';

  @override
  String get statsNotasUsadas => 'Notas usadas';

  @override
  String get statsResetEstadisticas => 'REINICIAR ESTATÍSTICAS';

  @override
  String get statsResetearEstadisticas => 'Reiniciar estatísticas';

  @override
  String get statsSeBorraranTodasLas => 'Todas as estatísticas serão apagadas.';

  @override
  String get statsResetear => 'Reiniciar';

  @override
  String get statsCompletaLosRequisitosPara =>
      'Cumpra os requisitos para desbloquear';

  @override
  String statsVictoriasEn(Object sourceDifficulty) {
    return 'vitórias em $sourceDifficulty';
  }

  @override
  String get statsMejorTiempo => 'Melhor tempo';

  @override
  String get statsTiempoTotal => 'Tempo total';

  @override
  String get statsTiempoPromedio => 'Tempo médio';

  @override
  String get statsPistasUsadas => 'Dicas usadas';

  @override
  String get statsAutocomplete => 'Autocompletar';

  @override
  String get statsConPistas => 'Com dicas';

  @override
  String get statsProgresoDesbloqueoSiguiente =>
      'Progresso do próximo desbloqueio';

  @override
  String get statsProgresoDeDesbloqueo => 'PROGRESSO DE DESBLOQUEIO';

  @override
  String get statsRachaDiaria => 'Sequência diária';

  @override
  String get statsMejorRachaDiaria => 'Melhor sequência diária';

  @override
  String get statsErroresTotales => 'Total de erros';

  @override
  String get statsPerfectas => 'Perfeitas';

  @override
  String get statsProgreso => 'PROGRESSO';

  @override
  String get statsCompletados => 'Concluídos';

  @override
  String get statsEstrellas => 'Estrelas';

  @override
  String get statsPlatinados => 'Platinados (★★★)';

  @override
  String get statsCompletado => '% Concluído';

  @override
  String get statsBatalla => 'BATALHA';

  @override
  String get statsJefesDerrotados => 'Chefes Derrotados';

  @override
  String get statsJefesPerfectos => 'Chefes Perfeitos';

  @override
  String get statsRachaActual2 => 'Sequência Atual';

  @override
  String get statsMejorRacha => 'Melhor Sequência';

  @override
  String get statsErroresTotales2 => 'Total de Erros';

  @override
  String get statsStatsBossGuardadas => 'Estatísticas de Chefes (salvas)';

  @override
  String get statsCampana => 'CAMPANHA';

  @override
  String statsNivelesCompletados(Object completed, Object totalLevels) {
    return '$completed / $totalLevels níveis concluídos';
  }

  @override
  String get statsTokens => 'Fichas';

  @override
  String get statsGemas => 'Gemas';

  @override
  String get wheelNoTienesGirosDisponibles =>
      'Você não tem giros disponíveis. Volte amanhã.';

  @override
  String get wheelRuletaDeLaSuerte => 'ROLETA DA SORTE';

  @override
  String get wheelX2ActivoTuProximo =>
      '✨ x2 ATIVO: seu próximo prêmio é dobrado';

  @override
  String get wheelRuleta => 'ROLETA';

  @override
  String get wheelSinConexion => 'Sem conexão';

  @override
  String wheelLimiteGirosAlmacenadosUsa(Object wheelMaxStoredSpins) {
    return 'Limite: $wheelMaxStoredSpins giros guardados. Use alguns antes de comprar mais.';
  }

  @override
  String get wheelX2ActivoTuProximo2 =>
      '✨ x2 ATIVO · seu próximo prêmio é dobrado';

  @override
  String get wheelVerAnuncio => 'Ver anúncio';

  @override
  String get wheelT1Giro => '+1 giro';

  @override
  String get wheelComprarGiros => 'Comprar giros';

  @override
  String wheelXActivo(Object shownMultiplier) {
    return '✨ x$shownMultiplier ATIVO';
  }

  @override
  String get wheelTuProximoPremioSe => 'Seu próximo prêmio é dobrado';

  @override
  String get wheelComprarConFichas => 'COMPRAR COM FICHAS';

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
    return 'Você economiza $saving%';
  }

  @override
  String get wheelSinTiradas => 'SEM GIROS';

  @override
  String get sharedPartidaGuardada => 'PARTIDA SALVA';

  @override
  String sharedTienesUnaPartidaGuardada(String mode) {
    return 'Você tem uma partida salva em $mode.';
  }

  @override
  String get sharedPartidaEncontrada => 'PARTIDA ENCONTRADA';

  @override
  String sharedTienesUnaPartidaSin(String mode) {
    return 'Você tem uma partida inacabada em $mode.';
  }

  @override
  String get sharedSalirDePartida => 'SAIR DA PARTIDA';

  @override
  String get sharedProgreso => 'Progresso';

  @override
  String get sharedPistas => 'Dicas';

  @override
  String get sharedPuedesGuardarTuProgreso =>
      'Você pode salvar seu progresso antes de sair';

  @override
  String get sharedGuardarPartida => 'SALVAR PARTIDA';

  @override
  String get sharedContinuarJugando => 'CONTINUAR JOGANDO';

  @override
  String get sharedNuevaPartida => 'NOVA PARTIDA';

  @override
  String get sharedReiniciar => 'REINICIAR';

  @override
  String get sharedSalir => 'SAIR';

  @override
  String get sharedPartidaGuardadaDetectada => 'PARTIDA SALVA DETECTADA';

  @override
  String get sharedTienesUnaPartidaGuardada2 =>
      'Você tem uma partida salva em andamento';

  @override
  String get sharedEmpezarNueva => 'COMEÇAR NOVA';

  @override
  String get campaignProximamente2 => 'Em breve';

  @override
  String get campaignCompletaElMundoAnterior => 'Conclua o mundo anterior';

  @override
  String get campaignCofreListo => '🎁 Baú pronto!';

  @override
  String campaignCofres(Object opened, Object length) {
    return '🎁 $opened/$length baús';
  }

  @override
  String get campaignCofrePequeno => 'Baú pequeno';

  @override
  String get campaignCofreDelMundo => 'Baú do mundo';

  @override
  String get campaignCofreDeJefe => 'Baú do chefe';

  @override
  String get campaignCofreDeLaCorona => 'Baú da coroa!';

  @override
  String get campaignAJugar => 'VAMOS JOGAR!';

  @override
  String get campaignSiguiente => 'PRÓXIMO';

  @override
  String campaignJefe2(Object bossLabel) {
    return 'CHEFE · $bossLabel';
  }

  @override
  String get campaignPistasInventarioLleno => 'Dicas: inventário cheio';

  @override
  String get campaignNotasAvanzadasInventarioLleno =>
      'Notas avançadas: inventário cheio';

  @override
  String get campaignToca3Veces => 'Toque 3 vezes!';

  @override
  String get campaignToca2VecesMas => 'Toque mais 2 vezes!';

  @override
  String get campaignUnaMas => 'Mais uma!';

  @override
  String get campaignTocaParaSeguir => 'Toque para continuar';

  @override
  String get campaignVolverAlMapa => 'VOLTAR AO MAPA';

  @override
  String get campaignSiguienteNivel => 'PRÓXIMO NÍVEL';

  @override
  String get campaignMiniSudoku => 'Mini Sudoku';

  @override
  String get campaignSudoku66 => 'Sudoku 6×6';

  @override
  String get campaignSudoku88 => 'Sudoku 8×8';

  @override
  String get campaignSudokuClasico => 'Sudoku Clássico';

  @override
  String get campaignAbriTuCofre => 'Abra seu baú!';

  @override
  String get campaignFalta1Nivel => 'Falta 1 nível!';

  @override
  String campaignFaltanNiveles(Object left) {
    return 'Faltam $left níveis!';
  }

  @override
  String get campaignAbierto => 'ABERTO';

  @override
  String get campaignAbrir => 'ABRIR!';

  @override
  String get campaignFalta1 => 'FALTA 1!';

  @override
  String campaignFaltan(Object left) {
    return 'FALTAM $left!';
  }

  @override
  String get campaignGranCofre => 'GRANDE BAÚ';

  @override
  String get campaignCofre => 'BAÚ';

  @override
  String challengeRachaDiariaHoyYa(Object days) {
    return 'Sequência diária: $days. Hoje você já pontuou';
  }

  @override
  String get challengeRacha => 'SEQUÊNCIA';

  @override
  String get challengeFalta1Dia => 'Falta 1 dia';

  @override
  String challengeFaltanDias(Object daysLeft) {
    return 'Faltam $daysLeft dias';
  }

  @override
  String challengeProtectorDeRachaUsado(Object remaining) {
    return 'Protetor de sequência usado! Restam $remaining.';
  }

  @override
  String get challengePerdisteTuRachaDiaria =>
      'Você perdeu sua sequência diária! Não tinha protetores suficientes.';

  @override
  String challengeFaltanDias2(Object left) {
    return 'Faltam $left dias';
  }

  @override
  String challengeDias3(Object previousDays) {
    return '$previousDays dias';
  }

  @override
  String get challengeInicio => 'Início';

  @override
  String get challengeGratisHoy => 'GRÁTIS HOJE';

  @override
  String challengeFichas(Object recoveryTokenCost) {
    return '$recoveryTokenCost FICHAS';
  }

  @override
  String cosmeticsSeDesbloqueaEnEl(Object name, Object level) {
    return '$name desbloqueia no nível $level';
  }

  @override
  String cosmeticsSeEncuentraEnLos(Object name) {
    return '$name pode ser encontrado nos baús';
  }

  @override
  String cosmeticsEsUnSecreto(Object label) {
    return 'É um segredo… $label';
  }

  @override
  String get cosmeticsConseguido => 'Conseguiu!';

  @override
  String get difficultyLocked => 'Bloqueado';

  @override
  String economyTeFaltanGemas(Object missing) {
    return 'Faltam $missing gemas para você';
  }

  @override
  String economyTeQuedaranGemas(Object price) {
    return 'Você ficará com $price gemas';
  }

  @override
  String get economyComprarPronto => 'COMPRAR · EM BREVE';

  @override
  String economyTienes(
    Object quantity,
    Object item,
    Object newCount,
    Object cap,
  ) {
    return '+$quantity $item · você tem $newCount/$cap';
  }

  @override
  String economyAnadidoATuInventario(Object name) {
    return '$name adicionado ao seu inventário!';
  }

  @override
  String get economyFondo => 'Fundo';

  @override
  String get economyMarco => 'Moldura';

  @override
  String get gameVictoriaPerfecta => 'VITÓRIA PERFEITA!';

  @override
  String get gameVictoria => 'VITÓRIA';

  @override
  String get gameSuperado => 'SUPERADO!';

  @override
  String get gameCompletado => 'CONCLUÍDO';

  @override
  String get gameSinErroresSinPistas => 'Sem erros, sem dicas';

  @override
  String get gameCompletadoConPistas => 'Concluído com dicas';

  @override
  String get gameLoLograsteAPesar => 'Você conseguiu apesar dos erros!';

  @override
  String get gameCompletadoConAutoComplete => 'Concluído com autocompletar';

  @override
  String get gameSudokuResuelto => 'Sudoku resolvido';

  @override
  String get gameSinErroresNiPistas => 'Sem erros nem dicas';

  @override
  String get gameDentroDelTiempoObjetivo => 'Dentro do tempo-alvo';

  @override
  String get gameVelocidad => 'Velocidade';

  @override
  String get gameCombo => 'Combo';

  @override
  String get gameAutoComplete => 'Autocompletar';

  @override
  String get gameSi => 'Sim';

  @override
  String get gameNo => 'Não';

  @override
  String get gamePistaIlim => 'DICA ILIM.';

  @override
  String get gameSinNotas => 'SEM NOTAS';

  @override
  String get gameLapiz => 'LÁPIS';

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
      'Continue esta partida de onde parou.';

  @override
  String gameNoTeQuedanCompra(Object gems) {
    return 'Você não tem mais. Compre um e continue a partida. Você tem $gems gemas.';
  }

  @override
  String gameRevivir2(Object stock) {
    return 'REVIVER ($stock)';
  }

  @override
  String gameComprarYRevivir(Object price) {
    return 'COMPRAR E REVIVER · $price';
  }

  @override
  String gameGemasX(String multiplier) {
    return ' · gemas x$multiplier';
  }

  @override
  String get learningTecnicaDominada => 'Técnica Dominada!';

  @override
  String get learningTecnicaPracticada => 'Técnica Praticada';

  @override
  String get learningIrALaPractica => 'IR PARA A PRÁTICA';

  @override
  String get learningCorrecto => 'Correto!';

  @override
  String get learningIncorrecto => 'Incorreto';

  @override
  String get menuRuletaTienesUnGiro => 'Roleta: você tem um giro grátis';

  @override
  String get rewardsNuevoDesbloqueo => 'NOVO DESBLOQUEIO!';

  @override
  String rewardsDesbloqueos(Object length) {
    return '$length DESBLOQUEIOS!';
  }

  @override
  String get rewardsEquipado => 'EQUIPADO';

  @override
  String get rewardsEquipar => 'EQUIPAR';

  @override
  String get settingsEsteDispositivoNoTiene =>
      'Este dispositivo não tem motor de vibração';

  @override
  String get settingsErroresIlimitadosYPistas =>
      'Erros e dicas ilimitados. Com 6 ou mais erros, gemas e fichas pela metade.';

  @override
  String get settingsMaximo3ErroresCon =>
      'Máximo de 3 erros, com dicas e autocompletar. Recompensa normal.';

  @override
  String get settingsT3ErroresSinPistas =>
      '3 erros, sem dicas, autocompletar nem vibração. Bônus: +10 % XP.';

  @override
  String get settingsT1VidaSinPausa =>
      '1 vida, sem pausa, dicas nem autocompletar. Bônus: +25 % XP e +20 % gemas.';

  @override
  String get statsSigueJugandoParaDescubrir =>
      'Continue jogando para descobrir esta conquista...';

  @override
  String get statsMitico => 'MÍTICO';

  @override
  String statsGanaMasEn(Object current, Object sourceDifficulty) {
    return 'Ganhe mais $current em $sourceDifficulty';
  }

  @override
  String get wheelGiraParaGanar => 'Gire para ganhar!';

  @override
  String get wheelYaGirasteHoy => 'Você já girou hoje';

  @override
  String get wheelGirando => 'GIRANDO...';

  @override
  String get wheelGirar => '🎡 GIRAR';

  @override
  String get wheelListo => '✅ PRONTO';

  @override
  String get wheelAceptar => 'OK';

  @override
  String get wheelRecompensa => 'RECOMPENSA';

  @override
  String get wheelBuenPremio => 'BOM PRÊMIO';

  @override
  String get wheelPremioRaro => 'PRÊMIO RARO';

  @override
  String get wheelCasi => 'QUASE!';

  @override
  String get wheelRecoger => 'COLETAR!';

  @override
  String get wheelGirar2 => 'GIRAR!';

  @override
  String get campaignCadaIntentoMejoraTu => 'Cada tentativa melhora sua rota';

  @override
  String get campaignLas3EstrellasSiguen =>
      'As 3 estrelas ainda estão disponíveis';

  @override
  String get campaignVuelvePorElPlatino => 'Volte pela platina';

  @override
  String get campaignLaPracticaLlevaA => 'A prática leva à perfeição';

  @override
  String get campaignSeguiMejorandoNivelPor =>
      'Continue melhorando, nível por nível';

  @override
  String get campaignElProximoIntentoSera =>
      'Sua próxima tentativa será a melhor';

  @override
  String get campaignNuevoNivel => 'Novo nível';

  @override
  String campaignNiveles2(Object done, Object levelCount, Object stars) {
    return '$done/$levelCount níveis · $stars ⭐';
  }

  @override
  String campaignErroresIntentos(
    Object timeStr,
    Object bestMistakes,
    Object attempts,
  ) {
    return '$timeStr · $bestMistakes erros · $attempts tentativas';
  }

  @override
  String campaignSinJugarHastaXp(Object xp) {
    return 'Não jogado · até +$xp XP';
  }

  @override
  String campaignIntentos(Object attempts) {
    return '$attempts tentativas';
  }

  @override
  String get campaignCeldas => 'CASAS';

  @override
  String get campaignErrores2 => 'ERROS';

  @override
  String get campaignCombo => 'COMBO';

  @override
  String get campaignPrecision => 'PRECISÃO';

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
    return '+$spins giros de roleta';
  }

  @override
  String campaignYaTeniasGemas(Object name, Object refundGems) {
    return 'Você já tinha $name: +$refundGems gemas';
  }

  @override
  String get campaignCofreGarantizadoCosmeticoEpico =>
      'Baú garantido: cosmético ÉPICO';

  @override
  String get campaignIntentaloDeNuevo => 'TENTE DE NOVO';

  @override
  String campaignNivelReintentaParaAvanzar(Object level) {
    return 'Nível $level · Tente de novo para avançar';
  }

  @override
  String get campaignMuyBien => 'MUITO BEM!';

  @override
  String get campaignIncreible => 'INCRÍVEL!';

  @override
  String get challengeRachaDiariaGanaHoy =>
      'Sequência diária: ganhe hoje para começar';

  @override
  String challengeRachaDiariaGanaHoy2(Object days) {
    return 'Sequência diária: $days. Ganhe hoje para mantê-la';
  }

  @override
  String get challengeHoyYaSumasteTu => 'Hoje você já somou seu dia';

  @override
  String get challengeGanaHoyUnDesafio =>
      'Ganhe hoje um desafio diário ou um nível da campanha para manter sua sequência';

  @override
  String get challengePerdisteTuRachaGana =>
      'Você perdeu sua sequência. Ganhe hoje para começar outra!';

  @override
  String get challengeGanaHoyUnDesafio2 =>
      'Ganhe hoje um desafio diário ou um nível da campanha para começar sua sequência';

  @override
  String get challengeReclamado => 'RESGATADO';

  @override
  String challengeUsasteProtectoresDeRacha(Object consumed, Object remaining) {
    return 'Você usou $consumed protetores de sequência! Restam $remaining.';
  }

  @override
  String get challengeEnero => 'JANEIRO';

  @override
  String get challengeFebrero => 'FEVEREIRO';

  @override
  String get challengeMarzo => 'MARÇO';

  @override
  String get challengeAbril => 'ABRIL';

  @override
  String get challengeMayo => 'MAIO';

  @override
  String get challengeJunio => 'JUNHO';

  @override
  String get challengeJulio => 'JULHO';

  @override
  String get challengeAgosto => 'AGOSTO';

  @override
  String get challengeSeptiembre => 'SETEMBRO';

  @override
  String get challengeOctubre => 'OUTUBRO';

  @override
  String get challengeNoviembre => 'NOVEMBRO';

  @override
  String get challengeDiciembre => 'DEZEMBRO';

  @override
  String get challengeCompletaPrimeroElDesafio =>
      'Conclua primeiro o desafio de hoje para desbloquear desafios atrasados.';

  @override
  String challengeDebesRecuperarPrimeroEl(Object oldestStr) {
    return 'Você precisa recuperar primeiro o desafio de $oldestStr.';
  }

  @override
  String challengeDificultad(Object diffLabel) {
    return 'Dificuldade: $diffLabel';
  }

  @override
  String challengeRecompensaHasta(Object reward) {
    return 'Recompensa: até $reward 💎';
  }

  @override
  String get challengeMesAnterior => 'Mês anterior';

  @override
  String get challengeMesSiguiente => 'Próximo mês';

  @override
  String get challengeCompletado => 'Concluído';

  @override
  String get challengeHoy => 'Hoje';

  @override
  String get challengeRecuperable => 'Recuperável';

  @override
  String get cosmeticsAvatares => 'Avatares';

  @override
  String get cosmeticsMarcos => 'Molduras';

  @override
  String get cosmeticsFondos => 'Fundos';

  @override
  String get cosmeticsPantalla => 'Tela';

  @override
  String get cosmeticsPaletas => 'Paletas';

  @override
  String get cosmeticsTablero => 'Tabuleiro';

  @override
  String get cosmeticsTodos => 'Todos';

  @override
  String get cosmeticsPersonajes => 'Personagens';

  @override
  String get cosmeticsPaisajes => 'Paisagens';

  @override
  String get cosmeticsComida => 'Comida';

  @override
  String get cosmeticsObjetos => 'Objetos';

  @override
  String get cosmeticsAnimados => 'Animados';

  @override
  String get cosmeticsColores => 'Cores';

  @override
  String get cosmeticsNaturaleza => 'Natureza';

  @override
  String get cosmeticsElementos => 'Elementos';

  @override
  String get cosmeticsFantasia => 'Fantasia';

  @override
  String get cosmeticsDiversion => 'Diversão';

  @override
  String get cosmeticsCristal => 'Cristal';

  @override
  String get cosmeticsMios => 'Meus';

  @override
  String economyTeFaltan(Object missing, Object currency) {
    return 'Faltam $missing $currency para você';
  }

  @override
  String economyTeFaltanParaComprar(
    Object missing,
    Object currency,
    Object label,
  ) {
    return 'Faltam $missing $currency para comprar $label';
  }

  @override
  String economyYaTienesElMaximo(Object pluralLabel, Object count, Object cap) {
    return 'Você já tem o máximo de $pluralLabel ($count/$cap)';
  }

  @override
  String economyNoHayEspacioPara(
    Object quantity,
    Object item,
    Object count,
    Object cap,
  ) {
    return 'Sem espaço para $quantity $item: você tem $count/$cap';
  }

  @override
  String economyNoHayEspacioPara2(
    Object name,
    Object count,
    Object cap,
    Object pluralLabel,
  ) {
    return 'Sem espaço para $name: você tem $count/$cap $pluralLabel';
  }

  @override
  String economyTeFaltanParaComprar2(
    Object balance,
    Object currency,
    Object name,
  ) {
    return 'Faltam $balance $currency para comprar $name';
  }

  @override
  String get economyPunadoDeGemas => 'Punhado de gemas';

  @override
  String get economyT300Gemas => '300 gemas';

  @override
  String get economyCofreDeGemas => 'Baú de gemas';

  @override
  String get economyT1500Gemas => '1500 gemas';

  @override
  String get economyMontanaDeGemas => 'Montanha de gemas';

  @override
  String get economyT5000Gemas => '5000 gemas';

  @override
  String get economyBolsaDeFichas => 'Sacola de fichas';

  @override
  String get economyT500Fichas => '500 fichas';

  @override
  String get economyPackInicial => 'Pacote inicial';

  @override
  String get economyT500Gemas200Fichas => '500 gemas + 200 fichas';

  @override
  String get gamePartida => 'PARTIDA';

  @override
  String gameBase(String difficulty) {
    return '$difficulty — Base';
  }

  @override
  String get gameBonusDiario => 'Bônus Diário';

  @override
  String get gameT1erVictoriaDelDia => '1ª Vitória do Dia';

  @override
  String get gameBonusPorModo => 'Bônus por Modo';

  @override
  String get gameTotalXp => 'XP TOTAL';

  @override
  String get gamePrecision => 'Precisão';

  @override
  String get gameRachaMaxima => 'Maior sequência';

  @override
  String get gameCeldasCompletadas => 'Casas concluídas';

  @override
  String get gameVelocidadPromedio => 'Velocidade média';

  @override
  String gameCeldasS(String speed) {
    return '$speed casas/s';
  }

  @override
  String get gameRapido => 'Rápido';

  @override
  String get gameLento => 'Lento';

  @override
  String get gameError => 'Erro';

  @override
  String get gameReplay => 'REPLAY';

  @override
  String get gameNotasAvanzadas => 'notas avançadas';

  @override
  String gameCombinacionX(Object lines) {
    return 'COMBINAÇÃO x$lines!';
  }

  @override
  String get gameFilaCompletada => 'Linha concluída!';

  @override
  String get gameColumnaCompletada => 'Coluna concluída!';

  @override
  String get gameBloqueCompletado => 'Bloco concluído!';

  @override
  String gameTodosLos(Object digit) {
    return 'Todos os $digit!';
  }

  @override
  String gameComboX(int combo) {
    return 'Combo x$combo!';
  }

  @override
  String get gameFacil => 'FÁCIL';

  @override
  String get gameIntermedio => 'INTERMEDIÁRIO';

  @override
  String get gameMalvado => 'MALVADO';

  @override
  String get gameDiario => 'DIÁRIO';

  @override
  String get gameMedio => 'MÉDIO';

  @override
  String get gameDificil => 'DIFÍCIL';

  @override
  String get gameExperto => 'ESPECIALISTA';

  @override
  String get gameExtremo => 'EXTREMO';

  @override
  String get gameMaestro => 'MESTRE';

  @override
  String gameNoTeQuedanY(Object gems, Object price) {
    return 'Você não tem mais e faltam gemas ($gems de $price).';
  }

  @override
  String gameRachaPerfectaRotaLlevabas(Object streakBefore) {
    return 'Sequência perfeita quebrada (você tinha $streakBefore)';
  }

  @override
  String gameRachaPerfecta(Object streakAfter, Object bonus) {
    return 'Sequência perfeita: $streakAfter$bonus';
  }

  @override
  String get gameFelicidades => 'PARABÉNS!';

  @override
  String get learningAcademia => 'ACADEMIA';

  @override
  String get learningSudoku => 'SUDOKU';

  @override
  String get notificationsTuGiroGratisDe =>
      'Seu giro grátis da roleta está pronto';

  @override
  String get notificationsHayUnDesafioDiario => 'Há um novo desafio diário';

  @override
  String get notificationsTuRachaEstaEn => 'Sua sequência está em risco';

  @override
  String get onboardingAprendiz => 'Aprendiz';

  @override
  String get onboardingIntermedio => 'Intermediário';

  @override
  String get onboardingAvanzado => 'Avançado';

  @override
  String get onboardingCaos => 'Caos';

  @override
  String get onboardingLegendario => 'Lendário';

  @override
  String get onboardingPerfectoParaEmpezarResuelve =>
      'Perfeito para começar. Resolva tabuleiros com casas preenchidas, só precisa de lógica básica.';

  @override
  String get onboardingNuevasTecnicasAparecenPares =>
      'Novas técnicas aparecem. Pares ocultos e visíveis farão você pensar antes de colocar.';

  @override
  String get onboardingParesSenaladoresYReduccion =>
      'Pares apontadores e redução caixa-linha. O tabuleiro exige mais da sua concentração.';

  @override
  String get onboardingXwingYSwordfishPatrones =>
      'X-Wing e Swordfish. Padrões avançados que poucos dominam. Bem-vindo ao próximo nível.';

  @override
  String get onboardingXywingCadaMovimientoCuenta =>
      'XY-Wing. Cada movimento conta. Um erro e o tabuleiro se volta contra você.';

  @override
  String get onboardingCadenasForzadasSoloLos =>
      'Cadeias forçadas. Só as melhores lendas superam este desafio.';

  @override
  String get onboardingHasCompletadoElTutorial =>
      'Você concluiu o tutorial.\nNovos modos esperam por você.';

  @override
  String get onboardingUnRetoNuevoCada =>
      'Um novo desafio todo dia.\nConclua todos os dias do mês.';

  @override
  String get onboardingConsigueCosmeticosYVentajas =>
      'Ganhe cosméticos e vantagens\njogando.';

  @override
  String get onboardingHazElJuegoTuyo =>
      'Faça o jogo ser seu.\nFundos, cores e mais.';

  @override
  String get onboardingSudokuNoEsSolo => 'SUDOKU não é só números.';

  @override
  String get onboardingEsConcentracion => 'É concentração.';

  @override
  String get onboardingPatrones => 'Padrões.';

  @override
  String get onboardingVelocidad => 'Velocidade.';

  @override
  String get onboardingDominio => 'Domínio.';

  @override
  String get onboardingAquiComienzaTuViaje => 'Sua jornada começa aqui.';

  @override
  String get onboardingBien => 'Bom.';

  @override
  String get onboardingLasLineasGuianEl => 'As linhas guiam o caminho.';

  @override
  String get onboardingElBloqueCompletaLa => 'O bloco completa a regra.';

  @override
  String get onboardingAnotarEsPensar => 'Anotar é pensar.';

  @override
  String get onboardingAhoraEntiendesElPatron => 'Agora você entende o padrão.';

  @override
  String get profileWinrate => 'Taxa de vitória';

  @override
  String get profileFacil => 'Fácil';

  @override
  String get profileMedio => 'Médio';

  @override
  String get profileDificil => 'Difícil';

  @override
  String get profileMalvado => 'Malvado';

  @override
  String get progressionElite => 'ELITE';

  @override
  String get settingsAlErrarUnNumero =>
      'Ao errar um número (no modo Especialista não vibra)';

  @override
  String get statsGeneral => 'Geral';

  @override
  String get statsCampana2 => 'CAMPANHA';

  @override
  String get statsBloqueado => 'Bloqueado';

  @override
  String statsDerrotadosPerfectos(
    Object storedBosses,
    Object storedBossPerfect,
  ) {
    return '$storedBosses derrotados / $storedBossPerfect perfeitos';
  }

  @override
  String get wheelConectateParaSincronizarRecompensas =>
      'Conecte-se para sincronizar recompensas';

  @override
  String get wheelSinConexion2 => 'SEM CONEXÃO';

  @override
  String get wheelTiradaGratis => 'GIRO GRÁTIS';

  @override
  String get wheelGirosDisponibles => 'GIROS DISPONÍVEIS';

  @override
  String wheelRestantes(Object extraSpins) {
    return '$extraSpins restantes';
  }

  @override
  String get wheelGiroPublicitario => 'GIRO COM ANÚNCIO';

  @override
  String wheelDisponible(Object adSpins) {
    return '$adSpins disponível';
  }

  @override
  String get sharedRacha => 'Sequência';

  @override
  String get appPrivacidad => 'PRIVACIDADE';

  @override
  String get appTerminos => 'TERMOS';

  @override
  String get appCompras => 'COMPRAS';

  @override
  String get appAnuncios => 'ANÚNCIOS';

  @override
  String challengeMissedDaysCovered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dias',
      one: 'dia',
    );
    return 'Você faltou $count $_temp0: seus protetores os cobrirão quando você ganhar hoje';
  }

  @override
  String campaignHintsAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dicas',
      one: 'dica',
    );
    return '+$count $_temp0';
  }

  @override
  String campaignHintsAddedFull(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dicas',
      one: 'dica',
    );
    return '+$count $_temp0 (inventário cheio)';
  }

  @override
  String campaignNotesAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'notas avançadas',
      one: 'nota avançada',
    );
    return '+$count $_temp0';
  }

  @override
  String campaignNotesAddedFull(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'notas avançadas',
      one: 'nota avançada',
    );
    return '+$count $_temp0 (inventário cheio)';
  }

  @override
  String sharedTienesUnaPartidaGuardadaDel(String mode, String date) {
    return 'Você tem uma partida salva em $mode de $date.';
  }

  @override
  String campaignErroresN(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count erros',
      one: '$count erro',
    );
    return '$_temp0';
  }

  @override
  String campaignAyudasN(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dicas',
      one: '$count dica',
    );
    return '$_temp0';
  }

  @override
  String campaignReiniciosN(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reinícios',
      one: '$count reinício',
    );
    return '$_temp0';
  }

  @override
  String campaignContinuacionesN(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count continuações',
      one: '$count continuação',
    );
    return '$_temp0';
  }

  @override
  String challengeDiasN(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '$count dia',
    );
    return '$_temp0';
  }

  @override
  String get commonAnd => ' e ';

  @override
  String challengeDiaDeMes(int day, String month) {
    return '$day de $month';
  }

  @override
  String gamePistaN(int count) {
    return 'DICA $count';
  }

  @override
  String get kittyEtiqueta => 'Gomi, seu gatinho de doce';

  @override
  String get kittyFelicitacion => 'Você conseguiu!';

  @override
  String get kittyConsuelo => 'Quase! Na próxima vai.';
}

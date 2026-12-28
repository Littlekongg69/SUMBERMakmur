import 'dart:async';
import 'dart:math';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../domain/godot_battle_models.dart';
import 'godot_battle_provider.dart';

/// Arena pertarungan SQL Godot (Giyu Tomioka vs 10 Boss Iblis) untuk Mobile:
/// - Backsound BGM looping (`bgm_battle.wav`) + SFX tebasan & counter
/// - Timer hitung mundur 30 detik per soal (waktu habis = Boss menyerang!)
/// - Animasi karakter langsung menerjang ke arah lawan + efek tebasan air/iblis + arena shake
/// - SQL Quick-Keys untuk mengetik query dengan nyaman di layar HP.
class GodotBattleArenaScreen extends ConsumerStatefulWidget {
  final int levelId;

  const GodotBattleArenaScreen({super.key, required this.levelId});

  @override
  ConsumerState<GodotBattleArenaScreen> createState() =>
      _GodotBattleArenaScreenState();
}

class _GodotBattleArenaScreenState
    extends ConsumerState<GodotBattleArenaScreen>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  static const int _playerMaxHp = 10;
  static const int _critStreak = 3;
  static const int _heavyPenaltyThreshold = 3;
  static const int _turnDurationSeconds = 30;
  static const int _turnDurationMs = _turnDurationSeconds * 1000;
  static const double _bgmVolume = 0.65;
  static const double _bgmEndVolume = 0.20;
  static const double _sfxVolume = 0.90;

  /// Menyimpan ID soal pembuka terakhir tiap level agar setiap main/retry
  /// selalu langsung mendapat soal pembuka yang berbeda.
  static final Map<int, String> _lastOpeningQuestionByLevel = {};

  static Random _createFreshRandom() {
    try {
      return Random.secure();
    } catch (_) {
      return Random(DateTime.now().microsecondsSinceEpoch);
    }
  }

  static const List<String> _sqlQuickKeys = [
    'SELECT ',
    '* ',
    'FROM ',
    'WHERE ',
    'AND ',
    'OR ',
    'NOT ',
    'ORDER BY ',
    'GROUP BY ',
    'JOIN ',
    'LIKE ',
    'IN ',
    'BETWEEN ',
    'LIMIT ',
    '= ',
    "'",
    ';',
  ];

  final TextEditingController _queryController = TextEditingController();
  final FocusNode _queryFocusNode = FocusNode();
  Random _rng = _createFreshRandom();

  late final AnimationController _spriteTicker;
  late final AnimationController _attackController;
  AudioPlayer? _bgmPlayer;
  AudioPlayer? _sfxPlayer;
  Future<void>? _audioInitFuture;

  Timer? _countdownTimer;
  Timer? _animResetTimer;

  bool _soundEnabled = true;
  bool _bgmStarted = false;
  int _remainingMs = _turnDurationMs;

  bool _loading = true;
  String? _loadError;

  GodotLevelModel? _level;
  List<GodotQuestionModel> _questions = const [];
  int _qIndex = 0;

  int _playerHp = _playerMaxHp;
  int _demonHp = 6;
  int _streak = 0;
  int _bestStreak = 0;
  int _wrongCycle = 0;
  int _totalAsked = 0;
  int _totalCorrect = 0;
  int _totalWrong = 0;
  int _noHintHits = 0;

  bool _hintUsed = false;
  bool _locked = false;
  bool _submitting = false;

  String _giyuPose = 'idle'; // idle | attack | hurt
  String _demonPose = 'idle'; // idle | attack | hurt | dead
  String? _activeAttacker; // 'giyu' | 'demon' | null
  bool _activeCritSlash = false;
  _FloatingPopup? _floatingPopup;

  List<String> _arrangePool = const [];
  final List<int> _arrangePickedIndices = [];
  List<int> _choiceOrder = const [];
  int? _selectedChoiceIndex;

  _TurnFeedback? _feedback;
  bool? _battleWon;
  bool _syncingResult = false;
  GodotBattleSubmitResult? _syncedResult;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _spriteTicker = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 840),
    )..repeat();
    _attackController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 820),
    );
    _ensureAudioReady();
    _initLevel(widget.levelId);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_bgmPlayer == null) return;
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden) {
      _bgmPlayer!.pause().catchError((_) {});
    } else if (state == AppLifecycleState.resumed &&
        _soundEnabled &&
        _bgmStarted &&
        _battleWon == null) {
      _bgmPlayer!.resume().catchError((_) {});
    }
  }

  static final AudioContext _bgmAudioContext = AudioContext(
    android: const AudioContextAndroid(
      isSpeakerphoneOn: false,
      stayAwake: false,
      contentType: AndroidContentType.music,
      usageType: AndroidUsageType.media,
      audioFocus: AndroidAudioFocus.gain,
    ),
    iOS: AudioContextIOS(
      category: AVAudioSessionCategory.playback,
      options: const {AVAudioSessionOptions.mixWithOthers},
    ),
  );

  static final AudioContext _sfxAudioContext = AudioContext(
    android: const AudioContextAndroid(
      isSpeakerphoneOn: false,
      stayAwake: false,
      contentType: AndroidContentType.sonification,
      usageType: AndroidUsageType.game,
      audioFocus: AndroidAudioFocus.none,
    ),
    iOS: AudioContextIOS(
      category: AVAudioSessionCategory.playback,
      options: const {AVAudioSessionOptions.mixWithOthers},
    ),
  );

  Future<void> _ensureAudioReady() {
    return _audioInitFuture ??= _initAudioPlayers();
  }

  Future<void> _initAudioPlayers() async {
    try {
      final bgm = AudioPlayer(playerId: 'godot_battle_bgm');
      await bgm.setAudioContext(_bgmAudioContext);
      await bgm.setPlayerMode(PlayerMode.mediaPlayer);
      await bgm.setReleaseMode(ReleaseMode.loop);
      await bgm.setVolume(_bgmVolume);

      final sfx = AudioPlayer(playerId: 'godot_battle_sfx');
      await sfx.setAudioContext(_sfxAudioContext);
      await sfx.setPlayerMode(PlayerMode.mediaPlayer);
      await sfx.setReleaseMode(ReleaseMode.stop);
      await sfx.setVolume(_sfxVolume);

      if (!mounted) {
        await bgm.dispose();
        await sfx.dispose();
        return;
      }
      _bgmPlayer = bgm;
      _sfxPlayer = sfx;
      debugPrint(
        '[GodotBattleAudio] Players initialized (BGM=mediaPlayer/focusGain, SFX=mediaPlayer/focusNone)',
      );
    } on MissingPluginException {
      // Abaikan di lingkungan widget test tanpa platform channel audio
    } catch (e) {
      debugPrint('[GodotBattleAudio] Init error: $e');
    }
  }

  Future<void> _startBgm() async {
    if (!_soundEnabled) return;
    await _ensureAudioReady();
    if (!mounted || _bgmPlayer == null || !_soundEnabled) return;
    try {
      await _bgmPlayer!.setReleaseMode(ReleaseMode.loop);
      await _bgmPlayer!.setVolume(_bgmVolume);
      if (!_bgmStarted || _bgmPlayer!.state != PlayerState.playing) {
        await _bgmPlayer!.play(AssetSource('audio/bgm_battle.wav'));
        _bgmStarted = true;
        debugPrint('[GodotBattleAudio] BGM started (asset: audio/bgm_battle.wav)');
      } else {
        await _bgmPlayer!.resume();
      }
    } on MissingPluginException {
      // Widget test environment
    } catch (e) {
      debugPrint('[GodotBattleAudio] BGM start error: $e');
    }
  }

  Future<void> _playSfx(String name) async {
    if (!_soundEnabled) return;
    await _ensureAudioReady();
    if (!mounted || _sfxPlayer == null || !_soundEnabled) return;
    try {
      await _sfxPlayer!.stop();
      await _sfxPlayer!.setVolume(_sfxVolume);
      await _sfxPlayer!.play(
        AssetSource('audio/sfx_$name.wav'),
        volume: _sfxVolume,
      );
      debugPrint('[GodotBattleAudio] SFX played: $name');
      // Pastikan BGM tetap berjalan tanpa terhenti setelah SFX diputar
      if (_soundEnabled &&
          _bgmStarted &&
          _bgmPlayer != null &&
          _bgmPlayer!.state != PlayerState.playing) {
        await _bgmPlayer!.resume();
      }
    } on MissingPluginException {
      // Widget test environment
    } catch (e) {
      debugPrint('[GodotBattleAudio] SFX($name) error: $e');
    }
  }

  Future<void> _toggleSound() async {
    setState(() => _soundEnabled = !_soundEnabled);
    try {
      if (_soundEnabled) {
        await _startBgm();
      } else {
        await _bgmPlayer?.pause();
      }
    } catch (e) {
      debugPrint('[GodotBattleAudio] Toggle sound error: $e');
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _countdownTimer?.cancel();
    _animResetTimer?.cancel();
    _spriteTicker.dispose();
    _attackController.dispose();
    _bgmPlayer?.stop();
    _bgmPlayer?.dispose();
    _sfxPlayer?.stop();
    _sfxPlayer?.dispose();
    _queryController.dispose();
    _queryFocusNode.dispose();
    super.dispose();
  }

  void _startTurnCountdown() {
    _countdownTimer?.cancel();
    _remainingMs = _turnDurationMs;
    _countdownTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_loading || _locked || _submitting || _battleWon != null) {
        return;
      }
      final nextMs = _remainingMs - 100;
      if (nextMs <= 0) {
        timer.cancel();
        setState(() => _remainingMs = 0);
        _handleTurnTimeout();
      } else {
        setState(() => _remainingMs = nextMs);
      }
    });
  }

  void _stopTurnCountdown() {
    _countdownTimer?.cancel();
  }

  Future<void> _triggerAttackChoreography({
    required bool giyuAttacks,
    required bool isCritOrHeavy,
    required int nextDemonHp,
  }) async {
    _animResetTimer?.cancel();
    setState(() {
      _activeAttacker = giyuAttacks ? 'giyu' : 'demon';
      _activeCritSlash = isCritOrHeavy;
      _giyuPose = giyuAttacks ? 'attack' : 'hurt';
      _demonPose = giyuAttacks ? 'hurt' : 'attack';
    });

    _attackController.reset();
    _attackController.forward();

    _animResetTimer = Timer(const Duration(milliseconds: 850), () {
      if (!mounted) return;
      setState(() {
        _activeAttacker = null;
        _giyuPose = 'idle';
        _demonPose = nextDemonHp <= 0 ? 'dead' : 'idle';
      });
    });
  }

  Future<void> _initLevel(int targetLevelId) async {
    _stopTurnCountdown();
    _animResetTimer?.cancel();
    setState(() {
      _loading = true;
      _loadError = null;
      _battleWon = null;
      _syncedResult = null;
      _feedback = null;
      _floatingPopup = null;
      _activeAttacker = null;
      _giyuPose = 'idle';
      _demonPose = 'idle';
      _remainingMs = _turnDurationMs;
    });

    try {
      final hubNotifier = ref.read(godotBattleHubProvider.notifier);
      if (ref.read(godotBattleHubProvider).levels.isEmpty) {
        await hubNotifier.refresh();
      }
      final levels = ref.read(godotBattleHubProvider).levels;
      final level = levels.firstWhere(
        (l) => l.id == targetLevelId,
        orElse: () => GodotLevelModel(
          id: targetLevelId,
          title: 'Level $targetLevelId',
          enemyName: 'Iblis',
          available: true,
          hp: 6,
          hintAllowed: targetLevelId < 10,
          webBackground: '',
          webEnemySprite: '/godot-assets/characters/demon_spritesheet.png',
          topics: const ['SQL'],
          xpReward: 150,
          questionCount: 8,
          unlocked: true,
          completed: false,
        ),
      );

      final qs = await hubNotifier.loadQuestions(targetLevelId);
      _rng = _createFreshRandom();
      final shuffled = _shuffleQuestions(
        qs,
        avoidFirstId: _lastOpeningQuestionByLevel[targetLevelId],
      );
      if (shuffled.isNotEmpty) {
        _lastOpeningQuestionByLevel[targetLevelId] = shuffled.first.id;
      }

      if (!mounted) return;
      setState(() {
        _level = level;
        _questions = shuffled;
        _qIndex = 0;
        _playerHp = _playerMaxHp;
        _demonHp = level.hp;
        _streak = 0;
        _bestStreak = 0;
        _wrongCycle = 0;
        _totalAsked = 0;
        _totalCorrect = 0;
        _totalWrong = 0;
        _noHintHits = 0;
        _loading = false;
      });
      _prepareQuestionControls();
      _startBgm();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadError =
            'Gagal memuat soal dari Next.js Backend Docker. Pastikan koneksi server aktif.';
      });
    }
  }

  List<GodotQuestionModel> _shuffleQuestions(
    List<GodotQuestionModel> source, {
    String? avoidFirstId,
  }) {
    final list = List<GodotQuestionModel>.from(source)..shuffle(_rng);
    if (list.length > 1 && avoidFirstId != null && list.first.id == avoidFirstId) {
      final swapIdx = 1 + _rng.nextInt(list.length - 1);
      final tmp = list[0];
      list[0] = list[swapIdx];
      list[swapIdx] = tmp;
    }
    return list;
  }

  GodotQuestionModel? get _currentQuestion {
    if (_questions.isEmpty) return null;
    return _questions[_qIndex % _questions.length];
  }

  void _prepareQuestionControls() {
    final q = _currentQuestion;
    _queryController.clear();
    _arrangePickedIndices.clear();
    _selectedChoiceIndex = null;
    _hintUsed = false;
    _locked = false;
    _feedback = null;
    _floatingPopup = null;
    _remainingMs = _turnDurationMs;

    if (q != null && q.type == 'choice') {
      _choiceOrder = List<int>.generate(q.options.length, (i) => i)
        ..shuffle(_rng);
    } else {
      _choiceOrder = const [];
    }

    if (q != null && q.type == 'arrange') {
      final pool = List<String>.from(q.tokens)..shuffle(_rng);
      _arrangePool = pool;
    } else {
      _arrangePool = const [];
    }

    if (q != null && _battleWon == null) {
      _startTurnCountdown();
    }
  }

  void _insertQuickKey(String token) {
    if (_locked) return;
    final text = _queryController.text;
    final sel = _queryController.selection;
    final start = sel.isValid && sel.start >= 0 ? sel.start : text.length;
    final end = sel.isValid && sel.end >= 0 ? sel.end : text.length;
    final nextText = text.replaceRange(start, end, token);
    _queryController.value = TextEditingValue(
      text: nextText,
      selection: TextSelection.collapsed(offset: start + token.length),
    );
    _queryFocusNode.requestFocus();
    setState(() {});
  }

  Future<void> _handleTurnTimeout() async {
    final q = _currentQuestion;
    final lvl = _level;
    if (q == null || lvl == null || _locked || _battleWon != null) return;

    FocusScope.of(context).unfocus();
    final nextAsked = _totalAsked + 1;
    final nextWrong = _totalWrong + 1;
    final nextCycle = _wrongCycle + 1;
    final isHeavy = nextCycle >= _heavyPenaltyThreshold;
    final dmg = isHeavy ? 3 : 1;
    final nextPlayerHp = max(0, _playerHp - dmg);
    final correctAnswer = q.type == 'choice' &&
            q.answer != null &&
            q.answer! < q.options.length
        ? q.options[q.answer!]
        : (q.accepted.isNotEmpty ? q.accepted.first : '');

    HapticFeedback.heavyImpact();
    _playSfx(isHeavy ? 'heavy_counter' : 'demon_attack');

    setState(() {
      _locked = true;
      _totalAsked = nextAsked;
      _totalWrong = nextWrong;
      _streak = 0;
      _wrongCycle = isHeavy ? 0 : nextCycle;
      _playerHp = nextPlayerHp;
      _floatingPopup = _FloatingPopup(
        onDemon: false,
        text: isHeavy ? 'WAKTU HABIS! -$dmg HP!' : 'WAKTU HABIS! -$dmg HP',
        color: const Color(0xFFF87171),
      );
      _feedback = _TurnFeedback(
        ok: false,
        headline: isHeavy
            ? 'Waktu 30 detik habis (3x gagal)! ${lvl.enemyName} melancarkan SERANGAN BERAT (-$dmg HP)!'
            : 'Waktu 30 detik habis! ${lvl.enemyName} langsung menyerang (-$dmg HP) [Salah $nextCycle/$_heavyPenaltyThreshold]',
        explanation: q.explanation,
        correctAnswer: correctAnswer,
      );
    });

    await _triggerAttackChoreography(
      giyuAttacks: false,
      isCritOrHeavy: isHeavy,
      nextDemonHp: _demonHp,
    );

    if (nextPlayerHp <= 0) {
      await Future<void>.delayed(const Duration(milliseconds: 900));
      if (mounted) await _finishBattle(false);
    }
  }

  Future<void> _submitAnswer({int? choiceIndex, String? query}) async {
    final q = _currentQuestion;
    final lvl = _level;
    if (q == null ||
        lvl == null ||
        _locked ||
        _submitting ||
        _battleWon != null) {
      return;
    }

    _stopTurnCountdown();
    FocusScope.of(context).unfocus();
    setState(() {
      _submitting = true;
      _locked = true;
      _selectedChoiceIndex = choiceIndex;
    });

    GodotEvalResultModel eval;
    try {
      eval = await ref.read(godotBattleHubProvider.notifier).evaluateAnswer(
            questionId: q.id,
            choiceIndex: choiceIndex,
            query: query,
          );
    } catch (_) {
      final fallbackOk = q.type == 'choice'
          ? choiceIndex == q.answer
          : q.accepted.any(
              (a) =>
                  a.trim().toLowerCase().replaceAll(';', '') ==
                  (query ?? '').trim().toLowerCase().replaceAll(';', ''),
            );
      eval = GodotEvalResultModel(
        isCorrect: fallbackOk,
        correctAnswer: q.type == 'choice' &&
                q.answer != null &&
                q.answer! < q.options.length
            ? q.options[q.answer!]
            : (q.accepted.isNotEmpty ? q.accepted.first : ''),
        explanation: q.explanation,
        skill: q.skill,
      );
    }

    if (!mounted) return;

    final nextAsked = _totalAsked + 1;

    if (eval.isCorrect) {
      final nextCorrect = _totalCorrect + 1;
      final nextStreak = _streak + 1;
      final nextBest = max(_bestStreak, nextStreak);
      final noHintBonus = !_hintUsed;
      final isCrit = nextStreak > 0 && nextStreak % _critStreak == 0;
      final dmg = 1 + (noHintBonus ? 1 : 0) + (isCrit ? 1 : 0);
      final nextNoHint = _noHintHits + (noHintBonus ? 1 : 0);
      final nextDemonHp = max(0, _demonHp - dmg);

      HapticFeedback.mediumImpact();
      _playSfx(isCrit ? 'crit_slash' : 'sword_slash');

      setState(() {
        _submitting = false;
        _totalAsked = nextAsked;
        _totalCorrect = nextCorrect;
        _streak = nextStreak;
        _bestStreak = nextBest;
        _noHintHits = nextNoHint;
        _demonHp = nextDemonHp;
        _floatingPopup = _FloatingPopup(
          onDemon: true,
          text: isCrit && noHintBonus
              ? 'CRIT + BONUS -$dmg!'
              : isCrit
                  ? 'CRIT -$dmg!'
                  : noHintBonus
                      ? 'BONUS -$dmg!'
                      : '-$dmg HP',
          color: isCrit ? const Color(0xFF38BDF8) : const Color(0xFF4ADE80),
        );
        _feedback = _TurnFeedback(
          ok: true,
          headline: isCrit
              ? 'JURUS AIR CRIT (-$dmg DMG) · ${eval.skill}!'
              : noHintBonus
                  ? 'BENAR TANPA HINT (+1 BONUS = -$dmg DMG) · ${eval.skill}!'
                  : 'BENAR (-$dmg DMG) · ${eval.skill}!',
          explanation: eval.explanation,
          correctAnswer: eval.correctAnswer,
        );
      });

      await _triggerAttackChoreography(
        giyuAttacks: true,
        isCritOrHeavy: isCrit || noHintBonus,
        nextDemonHp: nextDemonHp,
      );

      if (nextDemonHp <= 0) {
        await Future<void>.delayed(const Duration(milliseconds: 900));
        if (mounted) await _finishBattle(true);
      }
    } else {
      final nextWrong = _totalWrong + 1;
      final nextCycle = _wrongCycle + 1;
      final isHeavy = nextCycle >= _heavyPenaltyThreshold;
      final dmg = isHeavy ? 3 : 1;
      final nextPlayerHp = max(0, _playerHp - dmg);

      HapticFeedback.heavyImpact();
      _playSfx(isHeavy ? 'heavy_counter' : 'demon_attack');

      setState(() {
        _submitting = false;
        _totalAsked = nextAsked;
        _totalWrong = nextWrong;
        _streak = 0;
        _wrongCycle = isHeavy ? 0 : nextCycle;
        _playerHp = nextPlayerHp;
        _floatingPopup = _FloatingPopup(
          onDemon: false,
          text: isHeavy ? '3x SALAH! -$dmg HP!' : 'COUNTER -$dmg HP',
          color: const Color(0xFFF87171),
        );
        _feedback = _TurnFeedback(
          ok: false,
          headline: isHeavy
              ? '3x SALAH! ${lvl.enemyName} SERANGAN BERAT (-$dmg HP)!'
              : 'Query salah! Counter Attack (-$dmg HP) [Salah $nextCycle/$_heavyPenaltyThreshold]',
          explanation: eval.explanation,
          correctAnswer: eval.correctAnswer,
        );
      });

      await _triggerAttackChoreography(
        giyuAttacks: false,
        isCritOrHeavy: isHeavy,
        nextDemonHp: _demonHp,
      );

      if (nextPlayerHp <= 0) {
        await Future<void>.delayed(const Duration(milliseconds: 900));
        if (mounted) await _finishBattle(false);
      }
    }
  }

  Future<void> _finishBattle(bool won) async {
    _stopTurnCountdown();
    final lvl = _level;
    if (lvl == null) return;
    try {
      await _bgmPlayer?.setVolume(_bgmEndVolume);
    } catch (_) {}
    _playSfx(won ? 'boss_defeated' : 'defeat');

    setState(() {
      _battleWon = won;
      _syncingResult = true;
    });

    try {
      final result =
          await ref.read(godotBattleHubProvider.notifier).submitBattleResult(
                levelId: lvl.id,
                won: won,
                totalAsked: _totalAsked,
                totalCorrect: _totalCorrect,
                totalWrong: _totalWrong,
                noHintHits: _noHintHits,
                bestStreak: _bestStreak,
              );
      if (!mounted) return;
      setState(() {
        _syncedResult = result;
        _syncingResult = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _syncingResult = false);
    }
  }

  void _nextQuestion() {
    setState(() {
      if (_questions.isNotEmpty && _qIndex + 1 >= _questions.length) {
        final lastId = _currentQuestion?.id;
        _rng = _createFreshRandom();
        _questions = _shuffleQuestions(_questions, avoidFirstId: lastId);
        _qIndex = 0;
      } else {
        _qIndex += 1;
      }
      _prepareQuestionControls();
    });
  }

  @override
  Widget build(BuildContext context) {
    final lvl = _level;
    final q = _currentQuestion;
    final toCrit = _critStreak - (_streak % _critStreak);

    return Theme(
      data: AppTheme.darkTheme,
      child: Scaffold(
        backgroundColor: const Color(0xFF060B16),
        appBar: AppBar(
          backgroundColor: const Color(0xFF0B1324),
          surfaceTintColor: Colors.transparent,
          foregroundColor: Colors.white,
          systemOverlayStyle: SystemUiOverlayStyle.light,
          iconTheme: const IconThemeData(color: Colors.white, size: 22),
          leading: IconButton(
            tooltip: 'Kembali',
            icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
            onPressed: () => context.pop(),
          ),
          titleSpacing: 0,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                lvl != null
                    ? 'Level ${lvl.id} · ${lvl.title}'
                    : 'Godot SQL Battle',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (lvl != null)
                Text(
                  'Boss: ${lvl.enemyName}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF94A3B8),
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
            ],
          ),
          actions: [
            IconButton(
              tooltip: _soundEnabled ? 'Matikan Backsound & SFX' : 'Nyalakan Backsound & SFX',
              icon: Icon(
                _soundEnabled
                    ? Icons.volume_up_rounded
                    : Icons.volume_off_rounded,
                color: _soundEnabled
                    ? const Color(0xFF38BDF8)
                    : const Color(0xFF64748B),
              ),
              onPressed: _toggleSound,
            ),
            if (lvl != null)
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0284C7).withValues(alpha: 0.24),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: const Color(0xFF38BDF8).withValues(alpha: 0.55),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.bolt_rounded,
                          size: 14,
                          color: Color(0xFF38BDF8),
                        ),
                        const SizedBox(width: 2),
                        Text(
                          '+${lvl.xpReward} XP',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFFE0F2FE),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Container(height: 1, color: const Color(0xFF1E293B)),
          ),
        ),
        body: SafeArea(
          top: false,
          child: _loading
              ? const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(color: Color(0xFF38BDF8)),
                      SizedBox(height: 12),
                      Text(
                        'Memuat arena & soal dari PostgreSQL...',
                        style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
                      ),
                    ],
                  ),
                )
              : _loadError != null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.cloud_off_rounded,
                              color: Color(0xFFF87171),
                              size: 48,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              _loadError!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.white70),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton.icon(
                              onPressed: () => _initLevel(widget.levelId),
                              icon: const Icon(Icons.refresh_rounded),
                              label: const Text('Coba Lagi'),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 24),
                      children: [
                        if (lvl != null) _buildBattleStage(lvl, toCrit),
                        const SizedBox(height: 14),
                        if (_battleWon != null && lvl != null)
                          _buildBattleEndCard(lvl)
                        else if (q != null && lvl != null)
                          _buildQuestionConsole(lvl, q),
                      ],
                    ),
        ),
      ),
    );
  }

  /// Calculates horizontal lunge factor (0.0 at home -> 1.0 right in front of opponent -> 0.0 home)
  double _computeLungeProgress(double t) {
    if (t < 0.24) {
      return Curves.easeOutExpo.transform(t / 0.24);
    } else if (t < 0.62) {
      return 1.0;
    } else {
      return 1.0 - Curves.easeInOutCubic.transform((t - 0.62) / 0.38);
    }
  }

  /// Calculates target hit recoil & impact flash window (0.24 -> 0.62)
  double _computeImpactProgress(double t) {
    if (t < 0.22 || t > 0.66) return 0.0;
    return ((t - 0.22) / 0.44).clamp(0.0, 1.0);
  }

  Widget _buildBattleStage(GodotLevelModel lvl, int toCrit) {
    final bgUrl = lvl.webBackground.isNotEmpty
        ? '${AppConstants.webAssetsBaseUrl}${lvl.webBackground}'
        : null;
    final giyuSpriteUrl =
        '${AppConstants.webAssetsBaseUrl}/godot-assets/characters/giyu_spritesheet.png';
    final demonSpriteUrl = lvl.webEnemySprite.isNotEmpty
        ? '${AppConstants.webAssetsBaseUrl}${lvl.webEnemySprite}'
        : '${AppConstants.webAssetsBaseUrl}/godot-assets/characters/demon_spritesheet.png';

    final remainingSec = (_remainingMs / 1000).ceil().clamp(0, _turnDurationSeconds);
    final timerPct = (_remainingMs / _turnDurationMs).clamp(0.0, 1.0);
    final timerColor = remainingSec <= 5
        ? const Color(0xFFEF4444)
        : remainingSec <= 10
            ? const Color(0xFFF59E0B)
            : const Color(0xFF38BDF8);

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0B1324),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF1E3A5F)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0284C7).withValues(alpha: 0.14),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // Cinematic Arena with Background + Direct Lunge Animated Fighters + Slash VFX
          SizedBox(
            height: 224,
            width: double.infinity,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final stageW = constraints.maxWidth;
                // Travel right up to the opponent's face (~55% of stage width minus sprite size)
                final lungeDist = max(96.0, stageW - 186.0);

                return AnimatedBuilder(
                  animation: _attackController,
                  builder: (context, _) {
                    final t = _activeAttacker != null ? _attackController.value : 0.0;
                    final lunge = _activeAttacker != null ? _computeLungeProgress(t) : 0.0;
                    final impact = _activeAttacker != null ? _computeImpactProgress(t) : 0.0;

                    // Subtle camera impact shake during hit frame
                    final shakeDx = impact > 0 && impact < 0.75
                        ? sin(impact * pi * 6) * 5.0 * (1.0 - impact)
                        : 0.0;
                    final shakeDy = impact > 0 && impact < 0.75
                        ? cos(impact * pi * 5) * 2.5 * (1.0 - impact)
                        : 0.0;

                    final giyuAttacking = _activeAttacker == 'giyu';
                    final demonAttacking = _activeAttacker == 'demon';

                    final giyuDx = giyuAttacking
                        ? lunge * lungeDist
                        : (demonAttacking && impact > 0
                            ? -sin(impact * pi) * 18.0
                            : 0.0);
                    final demonDx = demonAttacking
                        ? -lunge * lungeDist
                        : (giyuAttacking && impact > 0
                            ? sin(impact * pi) * 18.0
                            : 0.0);

                    // Fast attack frame progression during lunge/slash
                    final attackFrame = ((t * 9).floor()).clamp(0, 5);

                    return Transform.translate(
                      offset: Offset(shakeDx, shakeDy),
                      child: Stack(
                        clipBehavior: Clip.hardEdge,
                        children: [
                          if (bgUrl != null)
                            Positioned.fill(
                              child: Image.network(
                                bgUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => Container(
                                  color: const Color(0xFF0F172A),
                                ),
                              ),
                            ),
                          Positioned.fill(
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    const Color(0xFF060B16).withValues(alpha: 0.72),
                                    const Color(0xFF060B16).withValues(alpha: 0.22),
                                    const Color(0xFF060B16).withValues(alpha: 0.86),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          // Top HP Bars HUD
                          Positioned(
                            top: 10,
                            left: 10,
                            right: 10,
                            child: Row(
                              children: [
                                Expanded(
                                  child: _HpBox(
                                    name: 'Giyu Tomioka',
                                    hp: _playerHp,
                                    maxHp: _playerMaxHp,
                                    fillColor: _playerHp <= 3
                                        ? const Color(0xFFEF4444)
                                        : _playerHp <= 5
                                            ? const Color(0xFFF59E0B)
                                            : const Color(0xFF38BDF8),
                                    borderColor: const Color(0xFF38BDF8),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: _HpBox(
                                    name: lvl.enemyName,
                                    hp: _demonHp,
                                    maxHp: lvl.hp,
                                    fillColor: const Color(0xFFEF4444),
                                    borderColor: const Color(0xFFF87171),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Center VS Emblem (fades slightly during attack lunge)
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 46,
                            child: Center(
                              child: AnimatedOpacity(
                                duration: const Duration(milliseconds: 140),
                                opacity: _activeAttacker != null ? 0.2 : 1.0,
                                child: Container(
                                  width: 34,
                                  height: 34,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF060B16).withValues(alpha: 0.78),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: const Color(0xFF38BDF8).withValues(alpha: 0.55),
                                    ),
                                  ),
                                  child: const Center(
                                    child: Text(
                                      'VS',
                                      style: TextStyle(
                                        color: Color(0xFF7DD3FC),
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),

                          // Render defender behind attacker so the attacker visibly slashes across them!
                          if (giyuAttacking) ...[
                            Positioned(
                              right: 12,
                              bottom: 8,
                              child: _FighterSpriteSlot(
                                imageUrl: demonSpriteUrl,
                                ticker: _spriteTicker,
                                pose: _demonPose,
                                flipX: true,
                                translateX: demonDx,
                                scale: 1.0,
                                impactFlash: impact,
                                forcedFrame: null,
                                popup: _floatingPopup?.onDemon == true
                                    ? _floatingPopup
                                    : null,
                              ),
                            ),
                            Positioned(
                              left: 12,
                              bottom: 8,
                              child: _FighterSpriteSlot(
                                imageUrl: giyuSpriteUrl,
                                ticker: _spriteTicker,
                                pose: _giyuPose,
                                flipX: false,
                                translateX: giyuDx,
                                scale: 1.0 + lunge * 0.14,
                                impactFlash: 0.0,
                                forcedFrame: attackFrame,
                                popup: null,
                              ),
                            ),
                          ] else ...[
                            Positioned(
                              left: 12,
                              bottom: 8,
                              child: _FighterSpriteSlot(
                                imageUrl: giyuSpriteUrl,
                                ticker: _spriteTicker,
                                pose: _giyuPose,
                                flipX: false,
                                translateX: giyuDx,
                                scale: 1.0,
                                impactFlash: demonAttacking ? impact : 0.0,
                                forcedFrame: null,
                                popup: _floatingPopup?.onDemon == false
                                    ? _floatingPopup
                                    : null,
                              ),
                            ),
                            Positioned(
                              right: 12,
                              bottom: 8,
                              child: _FighterSpriteSlot(
                                imageUrl: demonSpriteUrl,
                                ticker: _spriteTicker,
                                pose: _demonPose,
                                flipX: true,
                                translateX: demonDx,
                                scale: demonAttacking ? 1.0 + lunge * 0.14 : 1.0,
                                impactFlash: 0.0,
                                forcedFrame: demonAttacking ? attackFrame : null,
                                popup: _floatingPopup?.onDemon == true
                                    ? _floatingPopup
                                    : null,
                              ),
                            ),
                          ],

                          // Glowing Anime Slash Arc VFX on Impact
                          if (_activeAttacker != null && impact > 0.02 && impact < 0.96)
                            Positioned(
                              left: giyuAttacking ? null : 10,
                              right: giyuAttacking ? 10 : null,
                              bottom: 18,
                              width: 132,
                              height: 124,
                              child: IgnorePointer(
                                child: CustomPaint(
                                  painter: _BattleSlashPainter(
                                    progress: impact,
                                    isWaterSlash: giyuAttacking,
                                    isCrit: _activeCritSlash,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),

          // 30-Second Countdown Bar + Combat Status Strip
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: const BoxDecoration(
              color: Color(0xFF0B1324),
              border: Border(top: BorderSide(color: Color(0xFF1E293B))),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 30s Timer Row
                Row(
                  children: [
                    Icon(Icons.timer_rounded, size: 15, color: timerColor),
                    const SizedBox(width: 5),
                    Text(
                      'Waktu: ${remainingSec}d',
                      style: TextStyle(
                        color: timerColor,
                        fontFamily: 'monospace',
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: timerPct,
                          minHeight: 6,
                          backgroundColor: const Color(0xFF1E293B),
                          valueColor: AlwaysStoppedAnimation<Color>(timerColor),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _StatusChip(
                      icon: Icons.local_fire_department_rounded,
                      label: _streak > 0 && _streak % _critStreak == 0
                          ? 'Combo x$_streak · CRIT!'
                          : 'Combo x$_streak ($toCrit lagi CRIT)',
                      color: const Color(0xFF38BDF8),
                    ),
                    const Spacer(),
                    _StatusChip(
                      icon: Icons.shield_outlined,
                      label: 'Salah $_wrongCycle/$_heavyPenaltyThreshold',
                      color: _wrongCycle >= 2
                          ? const Color(0xFFF87171)
                          : const Color(0xFFFDE047),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Materi: ${lvl.topics.join(' · ')}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF94A3B8),
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionConsole(GodotLevelModel lvl, GodotQuestionModel q) {
    final modeLabel = q.type == 'choice'
        ? 'PILIHAN GANDA'
        : q.type == 'arrange'
            ? 'SUSUN BLOK SQL'
            : 'KETIK QUERY SQL';

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFF0B1324),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF1E293B)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _Pill(
                      text: modeLabel,
                      bg: const Color(0xFF0284C7).withValues(alpha: 0.24),
                      fg: const Color(0xFF7DD3FC),
                    ),
                    if (q.topic.isNotEmpty)
                      _Pill(
                        text: q.topic,
                        bg: const Color(0xFF1E293B),
                        fg: const Color(0xFFE2E8F0),
                      ),
                    _Pill(
                      text: q.skill,
                      bg: const Color(0xFF16A34A).withValues(alpha: 0.22),
                      fg: const Color(0xFF86EFAC),
                    ),
                  ],
                ),
              ),
              if (lvl.hintAllowed && q.hint.isNotEmpty) ...[
                const SizedBox(width: 8),
                InkWell(
                  onTap: (_hintUsed || _locked)
                      ? null
                      : () {
                          _playSfx('hint');
                          setState(() => _hintUsed = true);
                        },
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: _hintUsed
                          ? const Color(0xFF1E293B)
                          : const Color(0xFFEAB308).withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: _hintUsed
                            ? const Color(0xFF334155)
                            : const Color(0xFFFACC15).withValues(alpha: 0.65),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.lightbulb_outline_rounded,
                          size: 14,
                          color: _hintUsed
                              ? const Color(0xFF64748B)
                              : const Color(0xFFFDE047),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _hintUsed ? 'Dipakai' : 'Hint',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: _hintUsed
                                ? const Color(0xFF64748B)
                                : const Color(0xFFFDE047),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (q.schema.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: const Color(0xFF060B16),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFF1E3A5F)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.table_chart_outlined,
                    size: 15,
                    color: Color(0xFF38BDF8),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      q.schema,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                        height: 1.4,
                        color: Color(0xFF93C5FD),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 13),
          Text(
            q.prompt,
            style: const TextStyle(
              color: Color(0xFFF8FAFC),
              fontSize: 15,
              height: 1.5,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (_hintUsed && q.hint.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: const Color(0xFFEAB308).withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: const Color(0xFFFACC15).withValues(alpha: 0.45),
                ),
              ),
              child: Text(
                'Petunjuk (bonus tanpa hint nonaktif): ${q.hint}',
                style: const TextStyle(
                  color: Color(0xFFFEF08A),
                  fontSize: 12.5,
                  height: 1.4,
                ),
              ),
            ),
          ],
          const SizedBox(height: 14),
          if (q.type == 'choice') _buildChoiceMode(q),
          if (q.type == 'arrange') _buildArrangeMode(),
          if (q.type == 'query') _buildQueryMode(),
          if (_feedback != null) ...[
            const SizedBox(height: 14),
            _buildFeedbackBox(_feedback!),
          ],
        ],
      ),
    );
  }

  Widget _buildChoiceMode(GodotQuestionModel q) {
    final order = _choiceOrder.length == q.options.length
        ? _choiceOrder
        : List<int>.generate(q.options.length, (i) => i);

    return Column(
      children: [
        for (int displayIdx = 0; displayIdx < order.length; displayIdx++)
          Builder(
            builder: (context) {
              final originalIdx = order[displayIdx];
              final isSelected = _selectedChoiceIndex == originalIdx;
              return Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: InkWell(
                  onTap: _locked
                      ? null
                      : () => _submitAnswer(choiceIndex: originalIdx),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: double.infinity,
                    constraints: const BoxConstraints(minHeight: 50),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFF17253E)
                          : const Color(0xFF0F172A),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? const Color(0xFF38BDF8)
                            : const Color(0xFF334155),
                        width: isSelected ? 1.6 : 1,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          width: 26,
                          height: 26,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: const Color(0xFF38BDF8)
                                .withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(7),
                          ),
                          child: Text(
                            String.fromCharCode(65 + displayIdx),
                            style: const TextStyle(
                              color: Color(0xFF38BDF8),
                              fontWeight: FontWeight.w800,
                              fontSize: 12.5,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            q.options[originalIdx],
                            style: const TextStyle(
                              color: Colors.white,
                              fontFamily: 'monospace',
                              fontSize: 13,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }

  Widget _buildArrangeMode() {
    final builtSql =
        _arrangePickedIndices.map((idx) => _arrangePool[idx]).join(' ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 54),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF060B16),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: builtSql.isEmpty
                  ? const Color(0xFF334155)
                  : const Color(0xFF38BDF8),
            ),
          ),
          child: Text(
            builtSql.isEmpty
                ? 'Tap blok SQL di bawah sesuai urutan...'
                : builtSql,
            style: TextStyle(
              fontFamily: builtSql.isEmpty ? null : 'monospace',
              color: builtSql.isEmpty
                  ? const Color(0xFF64748B)
                  : const Color(0xFFE0F2FE),
              fontSize: 13.5,
              height: 1.4,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (int i = 0; i < _arrangePool.length; i++)
              InkWell(
                onTap: (_locked || _arrangePickedIndices.contains(i))
                    ? null
                    : () => setState(() => _arrangePickedIndices.add(i)),
                borderRadius: BorderRadius.circular(9),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: _arrangePickedIndices.contains(i)
                        ? const Color(0xFF0F172A).withValues(alpha: 0.45)
                        : const Color(0xFF0F172A),
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(
                      color: _arrangePickedIndices.contains(i)
                          ? const Color(0xFF1E293B)
                          : const Color(0xFF38BDF8),
                    ),
                  ),
                  child: Text(
                    _arrangePool[i],
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: _arrangePickedIndices.contains(i)
                          ? const Color(0xFF475569)
                          : const Color(0xFFE0F2FE),
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            OutlinedButton.icon(
              onPressed: (_locked || _arrangePickedIndices.isEmpty)
                  ? null
                  : () => setState(() => _arrangePickedIndices.removeLast()),
              icon: const Icon(Icons.undo_rounded, size: 16),
              label: const Text('Undo'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white70,
                minimumSize: const Size(0, 44),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                side: const BorderSide(color: Color(0xFF334155)),
              ),
            ),
            const SizedBox(width: 8),
            OutlinedButton.icon(
              onPressed: (_locked || _arrangePickedIndices.isEmpty)
                  ? null
                  : () => setState(() => _arrangePickedIndices.clear()),
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: const Text('Reset'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white70,
                minimumSize: const Size(0, 44),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                side: const BorderSide(color: Color(0xFF334155)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: (_locked || _arrangePickedIndices.isEmpty)
                    ? null
                    : () => _submitAnswer(query: builtSql),
                icon: const Icon(Icons.bolt_rounded, size: 18),
                label: const Text('Serang!'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0284C7),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(0, 44),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQueryMode() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 36,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _sqlQuickKeys.length,
            separatorBuilder: (_, _) => const SizedBox(width: 6),
            itemBuilder: (context, index) {
              final token = _sqlQuickKeys[index];
              return InkWell(
                onTap: _locked ? null : () => _insertQuickKey(token),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFF13203A),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: const Color(0xFF38BDF8).withValues(alpha: 0.35),
                    ),
                  ),
                  child: Text(
                    token.trim(),
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF7DD3FC),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _queryController,
          focusNode: _queryFocusNode,
          enabled: !_locked,
          minLines: 2,
          maxLines: 4,
          textInputAction: TextInputAction.done,
          autocorrect: false,
          enableSuggestions: false,
          style: const TextStyle(
            color: Colors.white,
            fontFamily: 'monospace',
            fontSize: 13.5,
            height: 1.45,
          ),
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'SELECT * FROM oni WHERE ...;',
            hintStyle: const TextStyle(
              color: Color(0xFF64748B),
              fontFamily: 'monospace',
              fontSize: 13,
            ),
            filled: true,
            fillColor: const Color(0xFF060B16),
            contentPadding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
            suffixIcon: _queryController.text.isNotEmpty && !_locked
                ? IconButton(
                    tooltip: 'Hapus query',
                    icon: const Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: Color(0xFF94A3B8),
                    ),
                    onPressed: () {
                      _queryController.clear();
                      setState(() {});
                    },
                  )
                : null,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF334155)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF334155)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Color(0xFF38BDF8),
                width: 1.8,
              ),
            ),
          ),
          onSubmitted: (val) {
            if (val.trim().isNotEmpty) _submitAnswer(query: val);
          },
        ),
        const SizedBox(height: 10),
        ElevatedButton.icon(
          onPressed: (_locked || _queryController.text.trim().isEmpty)
              ? null
              : () => _submitAnswer(query: _queryController.text.trim()),
          icon: _submitting
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Icon(Icons.play_arrow_rounded, size: 20),
          label: Text(_submitting ? 'Memeriksa SQL...' : 'Jalankan Query SQL'),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF0284C7),
            foregroundColor: Colors.white,
            disabledBackgroundColor: const Color(0xFF1E293B),
            disabledForegroundColor: const Color(0xFF64748B),
            minimumSize: const Size(double.infinity, 48),
          ),
        ),
      ],
    );
  }

  Widget _buildFeedbackBox(_TurnFeedback fb) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: (fb.ok ? const Color(0xFF16A34A) : const Color(0xFFDC2626))
            .withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: fb.ok ? const Color(0xFF4ADE80) : const Color(0xFFF87171),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                fb.ok ? Icons.check_circle_rounded : Icons.cancel_rounded,
                size: 18,
                color: fb.ok ? const Color(0xFF4ADE80) : const Color(0xFFF87171),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  fb.headline,
                  style: TextStyle(
                    color: fb.ok
                        ? const Color(0xFF86EFAC)
                        : const Color(0xFFFCA5A5),
                    fontWeight: FontWeight.w800,
                    fontSize: 13.5,
                  ),
                ),
              ),
            ],
          ),
          if (!fb.ok && fb.correctAnswer.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Jawaban benar:\n${fb.correctAnswer}',
                style: const TextStyle(
                  color: Colors.white,
                  fontFamily: 'monospace',
                  fontSize: 12.5,
                  height: 1.4,
                ),
              ),
            ),
          ],
          if (fb.explanation.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              fb.explanation,
              style: const TextStyle(
                color: Color(0xFFE2E8F0),
                fontSize: 12.5,
                height: 1.45,
              ),
            ),
          ],
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: _nextQuestion,
            icon: const Icon(Icons.arrow_forward_rounded, size: 17),
            label: const Text('Soal Berikutnya'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0284C7),
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 44),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBattleEndCard(GodotLevelModel lvl) {
    final won = _battleWon == true;
    final acc = _totalAsked > 0
        ? ((_totalCorrect / _totalAsked) * 100).round()
        : 0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF0B1324),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: won ? const Color(0xFF22C55E) : const Color(0xFFEF4444),
          width: 2,
        ),
      ),
      child: Column(
        children: [
          Icon(
            won ? Icons.emoji_events_rounded : Icons.heart_broken_rounded,
            size: 50,
            color: won ? const Color(0xFF4ADE80) : const Color(0xFFF87171),
          ),
          const SizedBox(height: 10),
          Text(
            won
                ? 'MENANG! ${lvl.enemyName} Dikalahkan!'
                : 'KALAH... Giyu kehabisan HP.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 19,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Benar $_totalCorrect/$_totalAsked ($acc%) · Tanpa Hint: $_noHintHits · Combo: x$_bestStreak',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 13),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: const Color(0xFF0284C7).withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: const Color(0xFF38BDF8).withValues(alpha: 0.4),
              ),
            ),
            child: Text(
              _syncingResult
                  ? 'Menyimpan hasil battle & XP ke PostgreSQL Docker...'
                  : _syncedResult != null
                      ? 'Tersimpan di PostgreSQL! +${_syncedResult!.xpEarned} XP'
                          '${_syncedResult!.newlyUnlocked && _syncedResult!.nextLevelId > 0 ? ' · Level ${_syncedResult!.nextLevelId} TERBUKA!' : ''}'
                      : 'Sesi selesai.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF7DD3FC),
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (won &&
              _syncedResult != null &&
              _syncedResult!.nextLevelId > 0) ...[
            ElevatedButton.icon(
              onPressed: () => _initLevel(_syncedResult!.nextLevelId),
              icon: const Icon(Icons.arrow_forward_rounded, size: 18),
              label: Text('Lanjut Level ${_syncedResult!.nextLevelId}'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF16A34A),
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 46),
              ),
            ),
            const SizedBox(height: 10),
          ],
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _initLevel(lvl.id),
                  icon: const Icon(Icons.replay_rounded, size: 16),
                  label: Text(won ? 'Ulangi' : 'Coba Lagi'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    minimumSize: const Size(0, 44),
                    side: const BorderSide(color: Color(0xFF334155)),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => context.pop(),
                  icon: const Icon(Icons.list_rounded, size: 16),
                  label: const Text('Daftar Level'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white70,
                    minimumSize: const Size(0, 44),
                    side: const BorderSide(color: Color(0xFF334155)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Menampilkan sprite teranimasi 6 kolom x 3 baris milik Godot
/// (baris 0 = idle, baris 2 = attack) dengan posisi lunge langsung ke lawan.
class _FighterSpriteSlot extends StatelessWidget {
  final String imageUrl;
  final AnimationController ticker;
  final String pose;
  final bool flipX;
  final double translateX;
  final double scale;
  final double impactFlash;
  final int? forcedFrame;
  final _FloatingPopup? popup;

  const _FighterSpriteSlot({
    required this.imageUrl,
    required this.ticker,
    required this.pose,
    required this.flipX,
    required this.translateX,
    required this.scale,
    required this.impactFlash,
    required this.forcedFrame,
    this.popup,
  });

  @override
  Widget build(BuildContext context) {
    final isAttacking = pose == 'attack';
    final isDead = pose == 'dead';
    final row = isAttacking ? 2 : 0;
    final flashAlpha = impactFlash > 0 ? sin(impactFlash * pi) * 0.45 : 0.0;

    return SizedBox(
      width: 122,
      height: 132,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.bottomCenter,
        children: [
          // Ground shadow moves with character during lunge
          Positioned(
            bottom: 4,
            child: Transform.translate(
              offset: Offset(translateX, 0),
              child: Container(
                width: 78,
                height: 12,
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.58),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
          ),

          // Animated Sprite with direct translation lunge & brief impact highlight
          AnimatedOpacity(
            duration: const Duration(milliseconds: 450),
            opacity: isDead ? 0.0 : 1.0,
            child: Transform.translate(
              offset: Offset(translateX, isAttacking ? -4.0 : 0.0),
              child: Transform.scale(
                scale: scale,
                alignment: Alignment.bottomCenter,
                child: ColorFiltered(
                  colorFilter: flashAlpha > 0.05
                      ? ColorFilter.mode(
                          Colors.white.withValues(alpha: flashAlpha),
                          BlendMode.srcATop,
                        )
                      : const ColorFilter.mode(
                          Colors.transparent,
                          BlendMode.dst,
                        ),
                  child: Transform.flip(
                    flipX: flipX,
                    child: AnimatedBuilder(
                      animation: ticker,
                      builder: (context, _) {
                        const frameW = 118.0;
                        const frameH = 112.0;
                        final col = forcedFrame ??
                            (ticker.value * 6).floor().clamp(0, 5);
                        return SizedBox(
                          width: frameW,
                          height: frameH,
                          child: ClipRect(
                            child: Stack(
                              clipBehavior: Clip.hardEdge,
                              children: [
                                Positioned(
                                  left: -col * frameW,
                                  top: -row * frameH,
                                  width: frameW * 6,
                                  height: frameH * 3,
                                  child: Image.network(
                                    imageUrl,
                                    fit: BoxFit.fill,
                                    filterQuality: FilterQuality.none,
                                    errorBuilder: (_, _, _) => Center(
                                      child: Icon(
                                        flipX
                                            ? Icons.whatshot_rounded
                                            : Icons.shield_rounded,
                                        size: 48,
                                        color: flipX
                                            ? const Color(0xFFF87171)
                                            : const Color(0xFF38BDF8),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Floating Damage Popup
          if (popup != null)
            Positioned(
              top: -6,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.82),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: popup!.color),
                ),
                child: Text(
                  popup!.text,
                  style: TextStyle(
                    color: popup!.color,
                    fontFamily: 'monospace',
                    fontSize: 11.5,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// CustomPainter untuk efek tebasan pedang Air (Giyu) & cakaran Iblis saat serangan mengenai lawan.
class _BattleSlashPainter extends CustomPainter {
  final double progress;
  final bool isWaterSlash;
  final bool isCrit;

  _BattleSlashPainter({
    required this.progress,
    required this.isWaterSlash,
    required this.isCrit,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final fade = sin(progress * pi).clamp(0.0, 1.0);
    final primary = isWaterSlash
        ? (isCrit ? const Color(0xFF38BDF8) : const Color(0xFF0EA5E9))
        : (isCrit ? const Color(0xFFDC2626) : const Color(0xFFF97316));
    final core = isWaterSlash ? const Color(0xFFE0F2FE) : const Color(0xFFFECACA);

    final glowPaint = Paint()
      ..color = primary.withValues(alpha: fade * 0.78)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = isCrit ? 16 : 11
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

    final corePaint = Paint()
      ..color = core.withValues(alpha: fade * 0.95)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = isCrit ? 5.5 : 3.5;

    final sweep = (progress * 1.45).clamp(0.0, 1.0);

    // Primary diagonal slash arc
    final path1 = Path();
    if (isWaterSlash) {
      path1.moveTo(size.width * 0.10, size.height * 0.84);
      path1.quadraticBezierTo(
        size.width * 0.42,
        size.height * 0.16,
        size.width * (0.10 + 0.82 * sweep),
        size.height * (0.84 - 0.70 * sweep),
      );
    } else {
      path1.moveTo(size.width * 0.90, size.height * 0.16);
      path1.quadraticBezierTo(
        size.width * 0.56,
        size.height * 0.48,
        size.width * (0.90 - 0.82 * sweep),
        size.height * (0.16 + 0.70 * sweep),
      );
    }
    canvas.drawPath(path1, glowPaint);
    canvas.drawPath(path1, corePaint);

    // Secondary cross-slash arc on crit / heavy strike
    if (isCrit) {
      final path2 = Path()
        ..moveTo(size.width * 0.16, size.height * 0.22)
        ..quadraticBezierTo(
          size.width * 0.52,
          size.height * 0.46,
          size.width * (0.16 + 0.72 * sweep),
          size.height * (0.22 + 0.62 * sweep),
        );
      canvas.drawPath(path2, glowPaint);
      canvas.drawPath(path2, corePaint);
    }

    // Impact ring burst at center
    final burstPaint = Paint()
      ..color = core.withValues(alpha: fade * 0.65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2;
    canvas.drawCircle(
      Offset(size.width * 0.52, size.height * 0.50),
      12 + progress * (isCrit ? 40 : 28),
      burstPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _BattleSlashPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.isWaterSlash != isWaterSlash ||
        oldDelegate.isCrit != isCrit;
  }
}

class _HpBox extends StatelessWidget {
  final String name;
  final int hp;
  final int maxHp;
  final Color fillColor;
  final Color borderColor;

  const _HpBox({
    required this.name,
    required this.hp,
    required this.maxHp,
    required this.fillColor,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final pct = maxHp > 0 ? (hp / maxHp).clamp(0.0, 1.0) : 0.0;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF060B16).withValues(alpha: 0.84),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: borderColor.withValues(alpha: 0.55)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ),
              Text(
                '$hp/$maxHp',
                style: const TextStyle(
                  color: Color(0xFFE2E8F0),
                  fontFamily: 'monospace',
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: TweenAnimationBuilder<double>(
              duration: const Duration(milliseconds: 300),
              tween: Tween<double>(end: pct),
              builder: (_, val, _) => LinearProgressIndicator(
                value: val,
                minHeight: 7,
                backgroundColor: const Color(0xFF1E293B),
                valueColor: AlwaysStoppedAnimation<Color>(fillColor),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _StatusChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final String text;
  final Color bg;
  final Color fg;

  const _Pill({required this.text, required this.bg, required this.fg});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _FloatingPopup {
  final bool onDemon;
  final String text;
  final Color color;

  const _FloatingPopup({
    required this.onDemon,
    required this.text,
    required this.color,
  });
}

class _TurnFeedback {
  final bool ok;
  final String headline;
  final String explanation;
  final String correctAnswer;

  const _TurnFeedback({
    required this.ok,
    required this.headline,
    required this.explanation,
    required this.correctAnswer,
  });
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../audio/audio_service.dart';
import '../data/lessons.dart';
import '../data/models/content_pack.dart';
import '../data/models/sentence.dart';
import '../services/pack_service.dart';
import '../services/progress_service.dart';
import '../services/tts_service.dart';
import 'game_screen.dart';
import '../widgets/language_picker.dart';
import '../ui/app_font.dart';
import '../ui/l10n.dart';
import '../ui/emoji_art.dart';
import '../pet/gift.dart';

class SentenceBuilderScreen extends StatefulWidget {
  final Language language;
  final ValueChanged<Language> onLanguageChanged;

  const SentenceBuilderScreen({
    super.key,
    required this.language,
    required this.onLanguageChanged,
  });

  @override
  State<SentenceBuilderScreen> createState() => _SentenceBuilderScreenState();
}

class _SentenceBuilderScreenState extends State<SentenceBuilderScreen> {
  SentencePart? _subject;
  SentencePart? _verb;
  SentencePart? _object;
  ContentPack? _pack;
  bool _saved = false; // aktuální věta už je v Mé knížce

  /// Data builderu + zvířátka Zvěřince jako podměty (odemkne je nálepka).
  /// Spočítá se jednou na pack — výběr dlaždic se porovnává identitou.
  SentenceCategories _data = SentenceCategories.empty;

  static SentenceCategories _withPets(ContentPack pack) {
    final s = pack.sentence;
    return SentenceCategories(
      subjects: [...s.subjects, ...PetSentence.stickerSubjects(pack)],
      verbs: s.verbs,
      objects: s.objects,
      joiner: s.joiner,
      order: s.order,
    );
  }

  @override
  void initState() {
    super.initState();
    _loadPack();
  }

  @override
  void didUpdateWidget(covariant SentenceBuilderScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.language != widget.language) {
      setState(() {
        _subject = null;
        _verb = null;
        _object = null;
        _pack = null;
        _data = SentenceCategories.empty;
      });
      _loadPack();
    }
  }

  Future<void> _loadPack() async {
    final pack = await PackService.instance.load(widget.language);
    if (mounted && pack.language == widget.language) {
      setState(() {
        _pack = pack;
        _data = _withPets(pack);
      });
    }
  }

  /// Dlaždice je k dispozici: základní, nebo už je slovo v batohu.
  bool _isUnlocked(SentencePart p) {
    final pack = _pack;
    return switch (p.unlockedBy) {
      TileUnlock.always => true,
      // Slovo z batohu; podmět-zvířátko odemkne i jeho nálepka ze
      // Zvěřince (jedna dlaždice pro obojí, ne dvě stejné).
      TileUnlock.vocab => pack != null &&
          (ProgressService.instance.hasWord(pack.id, p.id) ||
              (p.kind != null &&
                  ProgressService.instance
                      .collectibles(pack.id)
                      .contains(p.emoji))),
      TileUnlock.sticker => pack != null &&
          ProgressService.instance.collectibles(pack.id).contains(p.emoji),
    };
  }

  bool _isNew(SentencePart p) =>
      p.unlockedBy == TileUnlock.vocab &&
      _pack != null &&
      ProgressService.instance.isNewWord(_pack!.id, p.id);

  /// Hodí se dlaždice k tomu, co už je vybrané? (`SentenceRules`: kdo co
  /// může dělat s čím + výslovný tvar.) Slovesa se neomezují předmětem —
  /// nové sloveso nepasující předmět samo uvolní.
  bool _fitsSubject(SentencePart p) =>
      _verb == null || SentenceRules.subjectFits(p, _verb!);
  bool _fitsVerb(SentencePart p) =>
      _subject == null || SentenceRules.subjectFits(_subject!, p);
  bool _fitsObject(SentencePart p) =>
      _verb == null || SentenceRules.objectFits(_verb!, p);

  void _pick(SentencePart p, void Function() select,
      {bool fits = true}) {
    if (!_isUnlocked(p) || !fits) {
      // Siluetka (slovo se teprve naučí), nebo dlaždice, která se ke
      // zbytku věty nehodí: jen cvaknutí, žádná hláška.
      HapticFeedback.selectionClick();
      return;
    }
    AudioService.instance.play(Sfx.tap);
    setState(() {
      select();
      // Po změně slovesa uvolnit předmět, který k němu nepatří.
      if (_object != null && _verb != null &&
          !SentenceRules.objectFits(_verb!, _object!)) {
        _object = null;
      }
      _saved = false;
    });
  }

  void _saveToBook() {
    final pack = _pack;
    if (pack == null || !_sentence.isComplete) return;
    ProgressService.instance
        .addToBook(pack.id, _sentence.text, _sentence.emojis);
    AudioService.instance.play(Sfx.sticker);
    setState(() => _saved = true);
  }

  /// Lekce, která slovo učí — pro „vzít slovo do hry".
  Lesson? _lessonFor(SentencePart p) {
    if (p.unlockedBy != TileUnlock.vocab || !_isUnlocked(p)) return null;
    for (final l in _pack?.allLessons ?? const <Lesson>[]) {
      if (l.vocab == p.id) return l;
    }
    return null;
  }

  /// Slovo z builderu zpátky do hry: jedno swype kolo (procvičování).
  Future<void> _playWord(Lesson lesson) async {
    AudioService.instance.play(Sfx.tap);
    await Navigator.of(context).push(MaterialPageRoute(
      settings: const RouteSettings(name: 'game'),
      builder: (_) => GameScreen(
        pack: _pack!,
        unitIndex: 0,
        practice: Unit(
          id: 'word-${lesson.vocab}',
          title: lesson.display,
          icon: '🎹',
          reward: const CollectibleReward(emoji: '🎹'),
          lessons: [lesson],
        ),
      ),
    ));
    if (mounted) setState(() {});
  }

  ComposedSentence get _sentence => ComposedSentence(
        subject: _subject,
        verb: _verb,
        object: _object,
        joiner: _data.joiner,
        verbLast: _data.order == 'sov',
      );

  bool get _hasAny => !_sentence.isEmpty;

  Future<void> _speak() async {
    final s = _sentence.text;
    if (s.isEmpty) return;
    HapticFeedback.mediumImpact();
    await TtsService.speak(s, widget.language);
  }

  void _clear() {
    setState(() {
      _saved = false;
      _subject = null;
      _verb = null;
      _object = null;
    });
  }

  @override
  Widget build(BuildContext context) => Directionality(
        // The text being read and the keys are always left to right, also
        // in an RTL interface (ar, he, ur): QWERTY must not mirror.
        textDirection: TextDirection.ltr,
        child: Builder(builder: _buildContent),
      );

  Widget _buildContent(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF1A1A2E),
            Color(0xFF16213E),
            Color(0xFF0F3460),
          ],
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            // ── Top bar ──────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: 8, vertical: 4),
              child: Row(
                children: [
                  Builder(
                    builder: (ctx) => IconButton(
                      icon: const Icon(Icons.menu,
                          color: Color(0xFFA0C4FF), size: 22),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      onPressed: () => Scaffold.of(ctx).openDrawer(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _badge('🗣️ ${context.l.builderBadge}'),
                  const Spacer(),
                  LanguagePicker(
                    value: widget.language,
                    onChanged: widget.onLanguageChanged,
                  ),
                ],
              ),
            ),

            // ── Sentence preview + trumpet ───────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withOpacity(0.13)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          _previewSlot(_subject, '👤'),
                          _previewSlot(_verb, '🎯',
                              resolvedText: _sentence.verbText),
                          _previewSlot(_object, '🎁',
                              resolvedText: _sentence.objectText),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (_hasAny)
                      IconButton(
                        icon: const Icon(Icons.backspace_outlined,
                            color: Color(0xFFA0C4FF), size: 20),
                        onPressed: _clear,
                        tooltip: context.l.clear,
                      ),
                    if (_sentence.isComplete)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: GestureDetector(
                          key: const ValueKey('save-book'),
                          onTap: _saved ? null : _saveToBook,
                          child: Text(_saved ? '✅' : '📖',
                              style: const TextStyle(fontSize: 30)),
                        ),
                      ),
                    _TrumpetButton(
                      enabled: _hasAny,
                      onTap: _speak,
                    ),
                  ],
                ),
              ),
            ),

            // ── Tři sloupce kategorií ────────────────────────────────
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _CategoryColumn(
                      label: context.l.who,
                      items: _data.subjects,
                      selected: _subject,
                      accent: const Color(0xFFFFD200),
                      isUnlocked: _isUnlocked,
                      fits: _fitsSubject,
                      isNew: _isNew,
                      onPick: (p) =>
                          _pick(p, () => _subject = p, fits: _fitsSubject(p)),
                      onPlay: (p) {
                        final lesson = _lessonFor(p);
                        return lesson == null ? null : () => _playWord(lesson);
                      },
                    )),
                    const SizedBox(width: 8),
                    Expanded(child: _CategoryColumn(
                      label: context.l.whatDoes,
                      items: _data.verbs,
                      selected: _verb,
                      accent: const Color(0xFF7BFFB2),
                      contextKey: _subject?.person,
                      isUnlocked: _isUnlocked,
                      fits: _fitsVerb,
                      isNew: _isNew,
                      onPick: (p) =>
                          _pick(p, () => _verb = p, fits: _fitsVerb(p)),
                      onPlay: (p) {
                        final lesson = _lessonFor(p);
                        return lesson == null ? null : () => _playWord(lesson);
                      },
                    )),
                    const SizedBox(width: 8),
                    Expanded(child: _CategoryColumn(
                      label: context.l.whatWhere,
                      items: _data.objects,
                      selected: _object,
                      accent: const Color(0xFFA0C4FF),
                      contextKey: _verb?.frame,
                      isUnlocked: _isUnlocked,
                      fits: _fitsObject,
                      isNew: _isNew,
                      onPick: (p) =>
                          _pick(p, () => _object = p, fits: _fitsObject(p)),
                      onPlay: (p) {
                        final lesson = _lessonFor(p);
                        return lesson == null ? null : () => _playWord(lesson);
                      },
                    )),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _previewSlot(SentencePart? part, String placeholder,
      {String? resolvedText}) {
    if (part == null) {
      return Opacity(
        opacity: 0.35,
        child: Text(placeholder, style: const TextStyle(fontSize: 28)),
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        EmojiArt(part.emoji, size: 26),
        const SizedBox(width: 4),
        Text(
          resolvedText ?? part.text,
          style: TextStyle(
            fontFamily: kDisplayFont,
            fontFamilyFallback: kFontFallback,
            fontSize: 20,
            fontWeight: FontWeight.w900,
            color: Color(0xFFFFD200),
          ),
        ),
      ],
    );
  }

  Widget _badge(String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.08),
          borderRadius: BorderRadius.circular(99),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontFamily: kFont,
            fontFamilyFallback: kFontFallback,
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: Color(0xFFA0C4FF),
            letterSpacing: 0.5,
          ),
        ),
      );
}

class _CategoryColumn extends StatelessWidget {
  final String label;
  final List<SentencePart> items;
  final SentencePart? selected;
  final Color accent;
  final String? contextKey;
  final bool Function(SentencePart) isUnlocked;

  /// Hodí se dlaždice k už vybraným částem věty? Jinak zešedne.
  final bool Function(SentencePart) fits;
  final bool Function(SentencePart) isNew;
  final ValueChanged<SentencePart> onPick;
  final VoidCallback? Function(SentencePart) onPlay;

  const _CategoryColumn({
    required this.label,
    required this.items,
    required this.selected,
    required this.accent,
    required this.isUnlocked,
    required this.fits,
    required this.isNew,
    required this.onPick,
    required this.onPlay,
    this.contextKey,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: kFont,
              fontFamilyFallback: kFontFallback,
              fontSize: 11,
              fontWeight: FontWeight.w900,
              color: accent,
              letterSpacing: 1.2,
            ),
          ),
        ),
        Expanded(
          child: ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (_, i) {
              final p = items[i];
              final ok = fits(p) || !isUnlocked(p);
              return AnimatedOpacity(
                key: ValueKey('tile-${p.id}${ok ? '' : '-off'}'),
                duration: const Duration(milliseconds: 200),
                opacity: ok ? 1 : 0.3,
                child: _PartTile(
                part: p,
                isSelected: identical(p, selected),
                locked: !isUnlocked(p),
                isNew: isNew(p),
                onPlay: onPlay(p),
                accent: accent,
                // Nehodící se dlaždice ukazuje svůj základní nápis.
                contextKey: ok ? contextKey : null,
                onTap: () => onPick(p),
              ));
            },
          ),
        ),
      ],
    );
  }
}

class _PartTile extends StatelessWidget {
  final SentencePart part;
  final bool isSelected;
  final bool locked; // slovo ještě není v batohu → siluetka „?"
  final bool isNew; // slovo přibylo do batohu za posledních 24 h
  final Color accent;
  final String? contextKey;
  final VoidCallback onTap;

  /// Slovo ze hry: 🎹 v rohu spustí swype kolo s tímto slovem.
  final VoidCallback? onPlay;

  const _PartTile({
    required this.part,
    required this.isSelected,
    required this.accent,
    required this.onTap,
    this.locked = false,
    this.isNew = false,
    this.onPlay,
    this.contextKey,
  });

  @override
  Widget build(BuildContext context) {
    if (locked) return _buildLocked();
    final tile = _buildTile();
    if (!isNew && onPlay == null) return tile;
    return Stack(
      clipBehavior: Clip.none,
      // Dlaždice drží plnou šířku sloupce i se značkou „nové" / 🎹
      // (jinak se smrskne na šířku obsahu).
      fit: StackFit.passthrough,
      children: [
        tile,
        if (isNew) const Positioned(top: -6, right: -4, child: _NewBadge()),
        if (onPlay != null)
          Positioned(
            top: 2,
            left: 4,
            child: GestureDetector(
              key: ValueKey('play-${part.id}'),
              onTap: onPlay,
              child: const Text('🎹', style: TextStyle(fontSize: 16)),
            ),
          ),
      ],
    );
  }

  Widget _buildLocked() {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.03),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.08)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Tmavá siluetka emoji — dítě tuší, co ho ve hře čeká.
            ColorFiltered(
              colorFilter: ColorFilter.mode(
                  Colors.black.withOpacity(0.55), BlendMode.srcIn),
              child: EmojiArt(part.emoji, size: 28, animate: false),
            ),
            const SizedBox(height: 2),
            Text(
              '?',
              style: TextStyle(
                fontFamily: kFont,
                fontFamilyFallback: kFontFallback,
                fontSize: 12,
                fontWeight: FontWeight.w900,
                color: Colors.white.withOpacity(0.35),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTile() {
    final displayText =
        contextKey != null ? part.formFor(contextKey!) : part.text;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? accent.withOpacity(0.22)
              : Colors.white.withOpacity(0.06),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? accent : Colors.white.withOpacity(0.1),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: accent.withOpacity(0.4),
                    blurRadius: 12,
                    spreadRadius: 1,
                  ),
                ]
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            EmojiArt(part.emoji, size: 28),
            const SizedBox(height: 2),
            Text(
              displayText,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: kFont,
                fontFamilyFallback: kFontFallback,
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: isSelected ? accent : Colors.white.withOpacity(0.85),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Štítek „NOVÉ" s jemným poskakováním (slovo čerstvě z batohu).
class _NewBadge extends StatefulWidget {
  const _NewBadge();

  @override
  State<_NewBadge> createState() => _NewBadgeState();
}

class _NewBadgeState extends State<_NewBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _ctrl.stop();
    } else if (!_ctrl.isAnimating) {
      _ctrl.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, child) => Transform.translate(
        offset: Offset(0, -3 * Curves.easeInOut.transform(_ctrl.value)),
        child: child,
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: const Color(0xFF1DD1A1),
          borderRadius: BorderRadius.circular(99),
        ),
        child: Text(
          context.l.newLabel,
          style: TextStyle(
            fontFamily: kFont,
            fontFamilyFallback: kFontFallback,
            fontSize: 9,
            fontWeight: FontWeight.w900,
            color: Colors.white,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }
}

class _TrumpetButton extends StatelessWidget {
  final bool enabled;
  final VoidCallback onTap;
  const _TrumpetButton({required this.enabled, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: enabled
              ? const LinearGradient(
                  colors: [Color(0xFFFFD200), Color(0xFFFF8A00)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: enabled ? null : Colors.white.withOpacity(0.05),
          boxShadow: enabled
              ? [
                  BoxShadow(
                    color: const Color(0xFFFFD200).withOpacity(0.6),
                    blurRadius: 18,
                    spreadRadius: 1,
                  ),
                ]
              : null,
        ),
        child: Center(
          child: Text(
            '🎺',
            style: TextStyle(
              fontSize: 28,
              color: enabled ? null : Colors.white.withOpacity(0.3),
            ),
          ),
        ),
      ),
    );
  }
}

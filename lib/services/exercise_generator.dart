import 'dart:math';

import '../l10n/strings.dart';
import '../models/course.dart';
import '../models/exercise.dart';
import 'text_utils.dart';

/// Builds a Duolingo-style exercise sequence from lesson content.
///
/// Content authors only write words and sentences; the generator turns them
/// into multiple-choice, word-bank, listening and matching exercises, with
/// distractors drawn from the rest of the course.
class ExerciseGenerator {
  ExerciseGenerator(this.course, {this.lang = 'en', Random? random})
      : _rng = random ?? Random(),
        _s = Strings.of(lang);

  final Course course;

  /// The learner's language: translations and prompts are in it.
  final String lang;
  final Random _rng;
  final Strings _s;

  /// Exercises for one lesson, in a sensible teaching order: new words are
  /// introduced with easy picks first, then sentences, then recall.
  List<Exercise> forLesson(Lesson lesson, {bool includeListening = true}) {
    final unit = course.unitOfLesson(lesson.id);
    final poolWords = unit?.words ?? course.allWords;
    final out = <Exercise>[];

    // 1. Introduce each new word: Estonian -> English picks.
    for (final w in lesson.words) {
      out.add(_choice(w, poolWords, etToEn: true));
    }

    // 2. Match pairs once the words have been seen.
    if (lesson.words.length >= 3) {
      out.add(_matchPairs(lesson.words));
    }

    // 3. Sentences: build in Estonian, build in English, listen & type.
    final sentences = [...lesson.sentences]..shuffle(_rng);
    for (var i = 0; i < sentences.length; i++) {
      final s = sentences[i];
      final knownWords = _wordsIn(s, lesson, unit);
      switch (i % 3) {
        case 0:
          out.add(_buildSentence(s, knownWords, enToEt: true));
        case 1:
          out.add(_buildSentence(s, knownWords, enToEt: false));
        default:
          if (includeListening) {
            out.add(ListenTypeExercise(
              prompt: _s.typeWhatYouHear,
              wordKeys: knownWords,
              speakText: s.et,
              translation: s.meaning(lang),
            ));
          } else {
            out.add(_buildSentence(s, knownWords, enToEt: true));
          }
      }
    }

    // 4. Recall: English -> Estonian picks for a few words.
    final recall = [...lesson.words]..shuffle(_rng);
    for (final w in recall.take(min(4, recall.length))) {
      out.add(_choice(w, poolWords, etToEn: false));
    }
    return out;
  }

  /// A review session for words that are due, mixing both directions and a
  /// matching exercise.
  List<Exercise> forReview(List<String> wordKeys, {int maxItems = 12}) {
    final words = <Word>[];
    for (final k in wordKeys) {
      final w = course.wordByEt(k);
      if (w != null) words.add(w);
      if (words.length >= maxItems) break;
    }
    if (words.isEmpty) return const [];

    final out = <Exercise>[];
    final pool = course.allWords;
    for (var i = 0; i < words.length; i++) {
      out.add(_choice(words[i], pool, etToEn: i.isEven));
    }
    if (words.length >= 3) {
      final shuffled = [...words]..shuffle(_rng);
      out.add(_matchPairs(shuffled.take(5).toList()));
    }
    // Add a sentence that uses one of the reviewed words, if any exists.
    for (final lesson in course.lessons) {
      for (final s in lesson.sentences) {
        final tokens = tokenize(s.et).map((t) => t.toLowerCase()).toSet();
        if (words.any((w) => tokens.contains(w.et.toLowerCase()))) {
          final known = _wordsIn(s, lesson, course.unitOfLesson(lesson.id));
          out.add(_buildSentence(s, known, enToEt: _rng.nextBool()));
          if (out.length >= maxItems + 3) return out..shuffle(_rng);
        }
      }
    }
    return out..shuffle(_rng);
  }

  /// True when two words share any accepted translation, e.g. "sa" and
  /// "sina" both mean "you": such a pair must never be answer and distractor.
  bool _synonyms(Word a, Word b) {
    final aSet = a.accepted(lang).map(normalizeAnswer).toSet();
    return b.accepted(lang).map(normalizeAnswer).any(aSet.contains);
  }

  /// A level exam: two vocabulary questions per unit (one in each direction)
  /// plus [sentenceCount] sentence translations spread over the units.
  /// No listening or matching, so the result does not depend on the voice.
  List<Exercise> forExam({int wordsPerUnit = 2, int sentenceCount = 10}) {
    final out = <Exercise>[];
    for (final unit in course.units) {
      final words = [...unit.words]..shuffle(_rng);
      for (var i = 0; i < wordsPerUnit && i < words.length; i++) {
        out.add(_choice(words[i], course.allWords, etToEn: i.isEven));
      }
    }
    final units = [...course.units]..shuffle(_rng);
    var i = 0;
    for (final unit in units) {
      if (i >= sentenceCount) break;
      final lessons = [...unit.lessons]..shuffle(_rng);
      for (final lesson in lessons) {
        if (lesson.sentences.isEmpty) continue;
        final s = lesson.sentences[_rng.nextInt(lesson.sentences.length)];
        out.add(_buildSentence(s, _wordsIn(s, lesson, unit), enToEt: i.isEven));
        i++;
        break;
      }
    }
    return out..shuffle(_rng);
  }

  ChoiceExercise _choice(Word word, List<Word> pool, {required bool etToEn}) {
    final answer = etToEn ? word.meaning(lang) : word.et;
    final distractors = <String>{};
    void collect(List<Word> candidates) {
      for (final o in candidates) {
        if (distractors.length == 3) return;
        if (o.et == word.et || _synonyms(o, word)) continue;
        final text = etToEn ? o.meaning(lang) : o.et;
        if (text != answer) distractors.add(text);
      }
    }

    collect([...pool]..shuffle(_rng));
    // Small units: top up from the whole course.
    if (distractors.length < 3) collect([...course.allWords]..shuffle(_rng));
    final options = [...distractors, answer]..shuffle(_rng);
    final correct = options.indexOf(answer);
    return ChoiceExercise(
      prompt: etToEn ? _s.whatDoesThisMean : _s.whichEstonianWord,
      wordKeys: [word.et],
      question: etToEn ? word.et : word.meaning(lang),
      options: options,
      correctIndex: correct,
      speakText: etToEn ? word.et : null,
    );
  }

  MatchPairsExercise _matchPairs(List<Word> words) {
    final shuffled = [...words]..shuffle(_rng);
    // Keep only words whose meanings cannot be confused with each other.
    final picked = <Word>[];
    for (final w in shuffled) {
      if (picked.length == 5) break;
      if (picked.any((p) => _synonyms(p, w) || p.meaning(lang) == w.meaning(lang))) continue;
      picked.add(w);
    }
    final pairs = [for (final w in picked) (w.et, w.meaning(lang))];
    return MatchPairsExercise(
      prompt: _s.tapMatchingPairs,
      wordKeys: [for (final p in pairs) p.$1],
      pairs: pairs,
    );
  }

  BuildSentenceExercise _buildSentence(Sentence s, List<String> wordKeys,
      {required bool enToEt}) {
    final answer = tokenize(enToEt ? s.et : s.meaning(lang));
    final distractorPool = <String>{};
    final pool = [...course.allWords]..shuffle(_rng);
    final answerLower = answer.map((t) => t.toLowerCase()).toSet();
    for (final w in pool) {
      final text = enToEt ? w.et : w.meaning(lang);
      // Only single words make good bank distractors.
      if (text.contains(' ') || text.contains('(')) continue;
      if (answerLower.contains(text.toLowerCase())) continue;
      distractorPool.add(text);
      if (distractorPool.length == 3) break;
    }
    final bank = [...answer, ...distractorPool]..shuffle(_rng);
    return BuildSentenceExercise(
      prompt: enToEt ? _s.translateIntoEstonian : _s.translateIntoYourLanguage,
      wordKeys: wordKeys,
      source: enToEt ? s.meaning(lang) : s.et,
      answerTokens: answer,
      bank: bank,
      acceptedAnswers: enToEt ? [s.et] : s.accepted(lang),
      speakText: enToEt ? null : s.et,
    );
  }

  /// Vocabulary keys from the lesson or unit that appear in a sentence.
  List<String> _wordsIn(Sentence s, Lesson lesson, Unit? unit) {
    final lower = ' ${normalizeAnswer(s.et)} ';
    final candidates = [...lesson.words, ...?unit?.words];
    final keys = <String>{};
    for (final w in candidates) {
      if (lower.contains(' ${normalizeAnswer(w.et)} ')) keys.add(w.et);
    }
    return keys.toList();
  }
}

/// Interface text in each learner language. Kept as plain Dart so adding a
/// language is one more map entry, with no code generation step.
class Strings {
  const Strings._(this.lang, this._t);

  final String lang;
  final Map<String, String> _t;

  static const supported = ['en', 'fr', 'es'];

  static const languageNames = {
    'en': 'English',
    'fr': 'Français',
    'es': 'Español',
  };

  static Strings of(String lang) => Strings._(lang, _tables[lang] ?? _tables['en']!);

  String operator [](String key) => _t[key] ?? _tables['en']![key] ?? key;

  String get appTitle => this['appTitle'];
  String get appSubtitle => this['appSubtitle'];
  String get chooseLanguage => this['chooseLanguage'];
  String get chooseLanguageBody => this['chooseLanguageBody'];
  String get review => this['review'];
  String levelProgress(String level, int done, int total) => this['levelProgress']
      .replaceAll('{level}', level)
      .replaceAll('{done}', '$done')
      .replaceAll('{total}', '$total');
  String levelTestLocked(String level) => this['levelTestLocked'].replaceAll('{level}', level);
  String levelDone(String level) => this['levelDone'].replaceAll('{level}', level);
  String levelAchieved(String level, String date, int score) => this['levelAchieved']
      .replaceAll('{level}', level)
      .replaceAll('{date}', date)
      .replaceAll('{score}', '$score');
  String examTitle(String level) => this['examTitle'].replaceAll('{level}', level);
  String get practiceExam => this['practiceExam'];
  String get practiceNote => this['practiceNote'];
  String examIntro(int questions, int minutes, int passMark) => this['examIntro']
      .replaceAll('{q}', '$questions')
      .replaceAll('{m}', '$minutes')
      .replaceAll('{p}', '$passMark');
  String get examRules => this['examRules'];
  String get startExam => this['startExam'];
  String questionOf(int i, int n) => this['questionOf'].replaceAll('{i}', '$i').replaceAll('{n}', '$n');
  String get next => this['next'];
  String get finish => this['finish'];
  String get timeUp => this['timeUp'];
  String get quitExamTitle => this['quitExamTitle'];
  String get quitExamBody => this['quitExamBody'];
  String get passed => this['passed'];
  String get notPassed => this['notPassed'];
  String get yourScore => this['yourScore'];
  String passMarkIs(int p) => this['passMarkIs'].replaceAll('{p}', '$p');
  String correctOf(int c, int n) => this['correctOf'].replaceAll('{c}', '$c').replaceAll('{n}', '$n');
  String get mistakes => this['mistakes'];
  String get noMistakes => this['noMistakes'];
  String get yourAnswer => this['yourAnswer'];
  String get expectedAnswer => this['expectedAnswer'];
  String get noAnswer => this['noAnswer'];
  String get viewCertificate => this['viewCertificate'];
  String get certificate => this['certificate'];
  String get certifies => this['certifies'];
  String certificateBody(String level) => this['certificateBody'].replaceAll('{level}', level);
  String get learnerOf => this['learnerOf'];
  String get date => this['date'];
  String get score => this['score'];
  String get backHome => this['backHome'];
  String get updateAvailable => this['updateAvailable'];
  String get updateBody => this['updateBody'];
  String get download => this['download'];
  String get checkForUpdates => this['checkForUpdates'];
  String get upToDate => this['upToDate'];
  String get checking => this['checking'];
  String get updateCheckFailed => this['updateCheckFailed'];
  String build(String id) => this['build'].replaceAll('{id}', id);
  String wordsDue(int n) => (n == 1 ? this['wordDue'] : this['wordsDue']).replaceAll('{n}', '$n');
  String get tips => this['tips'];
  String lessonMeta(int words, int sentences) => this['lessonMeta']
      .replaceAll('{w}', '$words')
      .replaceAll('{s}', '$sentences');
  String get whatDoesThisMean => this['whatDoesThisMean'];
  String get whichEstonianWord => this['whichEstonianWord'];
  String get translateIntoEstonian => this['translateIntoEstonian'];
  String get translateIntoYourLanguage => this['translateIntoYourLanguage'];
  String get typeWhatYouHear => this['typeWhatYouHear'];
  String get tapMatchingPairs => this['tapMatchingPairs'];
  String get typeInEstonian => this['typeInEstonian'];
  String get tapToListen => this['tapToListen'];
  String get cantListenNow => this['cantListenNow'];
  String get check => this['check'];
  String get continueLabel => this['continue'];
  String get correct => this['correct'];
  String get notQuite => this['notQuite'];
  String get correctAnswer => this['correctAnswer'];
  String get meaning => this['meaning'];
  String get quitTitle => this['quitTitle'];
  String get quitBody => this['quitBody'];
  String get keepGoing => this['keepGoing'];
  String get quit => this['quit'];
  String get wellDone => this['wellDone'];
  String get xp => this['xp'];
  String get accuracy => this['accuracy'];
  String get streak => this['streak'];
  String get reviewComplete => this['reviewComplete'];
  String get settings => this['settings'];
  String get language => this['language'];
  String get estonianVoice => this['estonianVoice'];
  String get voiceInstalled => this['voiceInstalled'];
  String get voiceMissing => this['voiceMissing'];
  String get test => this['test'];
  String get retry => this['retry'];
  String get resetProgress => this['resetProgress'];
  String get resetProgressBody => this['resetProgressBody'];
  String get resetConfirm => this['resetConfirm'];
  String get cannotUndo => this['cannotUndo'];
  String get cancel => this['cancel'];
  String get reset => this['reset'];
  String get about => this['about'];
  String get aboutBody => this['aboutBody'];

  static const _tables = <String, Map<String, String>>{
    'en': {
      'appTitle': 'Õpi eesti',
      'appSubtitle': 'Learn Estonian',
      'chooseLanguage': 'I speak…',
      'chooseLanguageBody': 'Pick the language you want to learn Estonian from. You can change it later in Settings.',
      'review': 'Review',
      'levelProgress': '{level} · {done} of {total} lessons',
      'levelTestLocked': 'The {level} test unlocks when every lesson is done.',
      'levelDone': 'All {level} lessons done. Tap to take the {level} exam.',
      'levelAchieved': '{level} achieved on {date} · best score {score}%. Tap for your certificate.',
      'examTitle': '{level} exam',
      'practiceExam': 'Practice exam',
      'practiceNote': 'Practice run: the result is not recorded.',
      'examIntro': '{q} questions · {m} minutes · pass mark {p}%',
      'examRules': 'Questions come from every unit: pick the right translation and build sentences. '
          'One attempt per question, no feedback until the end. Unanswered questions count as wrong.',
      'startExam': 'Start',
      'questionOf': 'Question {i} of {n}',
      'next': 'Next',
      'finish': 'Finish',
      'timeUp': 'Time is up!',
      'quitExamTitle': 'Leave the exam?',
      'quitExamBody': 'Unanswered questions will count as wrong and the exam will be scored now.',
      'passed': 'Passed!',
      'notPassed': 'Not passed yet',
      'yourScore': 'Your score',
      'passMarkIs': 'Pass mark: {p}%',
      'correctOf': '{c} of {n} correct',
      'mistakes': 'Mistakes to review',
      'noMistakes': 'No mistakes. Suurepärane!',
      'yourAnswer': 'Your answer',
      'expectedAnswer': 'Expected',
      'noAnswer': '(no answer)',
      'viewCertificate': 'View certificate',
      'certificate': 'Certificate',
      'certifies': 'This certifies that the learner has completed',
      'certificateBody': 'the {level} Estonian course in Õpi eesti and passed the {level} exam.',
      'learnerOf': 'Learning from',
      'date': 'Date',
      'score': 'Score',
      'backHome': 'Back to lessons',
      'updateAvailable': 'Update available',
      'updateBody': 'A newer version of the app is ready. Download it and install over this one; your progress is kept.',
      'download': 'Download',
      'checkForUpdates': 'Check for updates',
      'upToDate': 'You have the latest version.',
      'checking': 'Checking…',
      'updateCheckFailed': 'Could not check. You are probably offline; lessons still work.',
      'build': 'Build {id}',
      'wordDue': '{n} word is due for practice',
      'wordsDue': '{n} words are due for practice',
      'tips': 'Tips',
      'lessonMeta': '{w} words · {s} sentences',
      'whatDoesThisMean': 'What does this mean?',
      'whichEstonianWord': 'Which is the Estonian word?',
      'translateIntoEstonian': 'Translate into Estonian',
      'translateIntoYourLanguage': 'Translate into English',
      'typeWhatYouHear': 'Type what you hear',
      'tapMatchingPairs': 'Tap the matching pairs',
      'typeInEstonian': 'Type in Estonian',
      'tapToListen': 'Tap to listen · hold for slow',
      'cantListenNow': "Can't listen now",
      'check': 'Check',
      'continue': 'Continue',
      'correct': 'Correct!',
      'notQuite': 'Not quite',
      'correctAnswer': 'Correct answer:',
      'meaning': 'Meaning:',
      'quitTitle': 'Quit this lesson?',
      'quitBody': 'Progress in this lesson will be lost.',
      'keepGoing': 'Keep going',
      'quit': 'Quit',
      'wellDone': 'Tubli! (Well done!)',
      'xp': 'XP',
      'accuracy': 'Accuracy',
      'streak': 'Streak',
      'reviewComplete': 'Review complete',
      'settings': 'Settings',
      'language': 'I learn from',
      'estonianVoice': 'Estonian voice',
      'voiceInstalled': 'Installed. Listening exercises work offline.',
      'voiceMissing': 'Not installed. On the phone go to Settings › System › Languages › '
          'Text-to-speech, open Google Speech Services and install the Estonian voice '
          'while online. Until then listening exercises are skipped.',
      'test': 'Test',
      'retry': 'Retry',
      'resetProgress': 'Reset progress',
      'resetProgressBody': 'Clears lessons, XP, streak and word strengths.',
      'resetConfirm': 'Reset progress?',
      'cannotUndo': 'This cannot be undone.',
      'cancel': 'Cancel',
      'reset': 'Reset',
      'about': 'About',
      'aboutBody': 'Õpi eesti keelt. All lessons are stored on the phone; no internet connection is needed.',
    },
    'fr': {
      'appTitle': 'Õpi eesti',
      'appSubtitle': "Apprendre l'estonien",
      'chooseLanguage': 'Je parle…',
      'chooseLanguageBody': "Choisissez la langue à partir de laquelle vous apprenez l'estonien. Vous pourrez la changer dans les réglages.",
      'review': 'Révision',
      'levelProgress': '{level} · {done} leçons sur {total}',
      'levelTestLocked': "Le test {level} se débloque quand toutes les leçons sont terminées.",
      'levelDone': 'Toutes les leçons {level} sont terminées. Touchez pour passer l\'examen {level}.',
      'levelAchieved': '{level} obtenu le {date} · meilleur score {score} %. Touchez pour voir le certificat.',
      'examTitle': 'Examen {level}',
      'practiceExam': 'Examen blanc',
      'practiceNote': 'Examen blanc : le résultat n\'est pas enregistré.',
      'examIntro': '{q} questions · {m} minutes · seuil de réussite {p} %',
      'examRules': 'Les questions viennent de toutes les unités : choisir la bonne traduction et construire des phrases. '
          'Une seule tentative par question, pas de correction avant la fin. Les questions sans réponse comptent faux.',
      'startExam': 'Commencer',
      'questionOf': 'Question {i} sur {n}',
      'next': 'Suivant',
      'finish': 'Terminer',
      'timeUp': 'Le temps est écoulé !',
      'quitExamTitle': 'Quitter l\'examen ?',
      'quitExamBody': 'Les questions sans réponse compteront faux et l\'examen sera noté maintenant.',
      'passed': 'Réussi !',
      'notPassed': 'Pas encore réussi',
      'yourScore': 'Votre score',
      'passMarkIs': 'Seuil de réussite : {p} %',
      'correctOf': '{c} bonnes réponses sur {n}',
      'mistakes': 'Erreurs à revoir',
      'noMistakes': 'Aucune erreur. Suurepärane !',
      'yourAnswer': 'Votre réponse',
      'expectedAnswer': 'Attendu',
      'noAnswer': '(pas de réponse)',
      'viewCertificate': 'Voir le certificat',
      'certificate': 'Certificat',
      'certifies': 'Ce certificat atteste que l\'apprenant a terminé',
      'certificateBody': 'le cours d\'estonien {level} de Õpi eesti et réussi l\'examen {level}.',
      'learnerOf': 'Langue d\'apprentissage',
      'date': 'Date',
      'score': 'Score',
      'backHome': 'Retour aux leçons',
      'updateAvailable': 'Mise à jour disponible',
      'updateBody': 'Une nouvelle version de l\'application est prête. Téléchargez-la et installez-la par-dessus celle-ci ; votre progression est conservée.',
      'download': 'Télécharger',
      'checkForUpdates': 'Rechercher une mise à jour',
      'upToDate': 'Vous avez la dernière version.',
      'checking': 'Vérification…',
      'updateCheckFailed': 'Vérification impossible. Vous êtes sans doute hors ligne ; les leçons fonctionnent quand même.',
      'build': 'Version {id}',
      'wordDue': '{n} mot à réviser',
      'wordsDue': '{n} mots à réviser',
      'tips': 'Conseils',
      'lessonMeta': '{w} mots · {s} phrases',
      'whatDoesThisMean': 'Que veut dire ce mot ?',
      'whichEstonianWord': 'Quel est le mot estonien ?',
      'translateIntoEstonian': 'Traduisez en estonien',
      'translateIntoYourLanguage': 'Traduisez en français',
      'typeWhatYouHear': 'Écrivez ce que vous entendez',
      'tapMatchingPairs': 'Associez les paires',
      'typeInEstonian': 'Écrivez en estonien',
      'tapToListen': 'Appuyez pour écouter · maintenez pour ralentir',
      'cantListenNow': 'Je ne peux pas écouter',
      'check': 'Vérifier',
      'continue': 'Continuer',
      'correct': 'Correct !',
      'notQuite': 'Pas tout à fait',
      'correctAnswer': 'Bonne réponse :',
      'meaning': 'Signification :',
      'quitTitle': 'Quitter la leçon ?',
      'quitBody': 'La progression de cette leçon sera perdue.',
      'keepGoing': 'Continuer',
      'quit': 'Quitter',
      'wellDone': 'Tubli ! (Bravo !)',
      'xp': 'XP',
      'accuracy': 'Précision',
      'streak': 'Série',
      'reviewComplete': 'Révision terminée',
      'settings': 'Réglages',
      'language': "J'apprends depuis",
      'estonianVoice': 'Voix estonienne',
      'voiceInstalled': 'Installée. Les exercices d\'écoute fonctionnent hors ligne.',
      'voiceMissing': 'Non installée. Sur le téléphone, allez dans Paramètres › Système › Langues › '
          'Synthèse vocale, ouvrez Services de reconnaissance vocale Google et installez la voix '
          'estonienne (connexion nécessaire). En attendant, les exercices d\'écoute sont ignorés.',
      'test': 'Tester',
      'retry': 'Réessayer',
      'resetProgress': 'Réinitialiser la progression',
      'resetProgressBody': 'Efface les leçons, les XP, la série et la force des mots.',
      'resetConfirm': 'Réinitialiser la progression ?',
      'cannotUndo': 'Cette action est irréversible.',
      'cancel': 'Annuler',
      'reset': 'Réinitialiser',
      'about': 'À propos',
      'aboutBody': "Õpi eesti keelt. Toutes les leçons sont stockées sur le téléphone ; aucune connexion n'est nécessaire.",
    },
    'es': {
      'appTitle': 'Õpi eesti',
      'appSubtitle': 'Aprende estonio',
      'chooseLanguage': 'Yo hablo…',
      'chooseLanguageBody': 'Elige el idioma desde el que quieres aprender estonio. Puedes cambiarlo después en Ajustes.',
      'review': 'Repaso',
      'levelProgress': '{level} · {done} de {total} lecciones',
      'levelTestLocked': 'El examen {level} se desbloquea al terminar todas las lecciones.',
      'levelDone': 'Todas las lecciones {level} terminadas. Toca para hacer el examen {level}.',
      'levelAchieved': '{level} conseguido el {date} · mejor nota {score}%. Toca para ver el certificado.',
      'examTitle': 'Examen {level}',
      'practiceExam': 'Examen de práctica',
      'practiceNote': 'Práctica: el resultado no se guarda.',
      'examIntro': '{q} preguntas · {m} minutos · nota mínima {p}%',
      'examRules': 'Las preguntas vienen de todas las unidades: elegir la traducción correcta y construir frases. '
          'Un solo intento por pregunta, sin corrección hasta el final. Las preguntas sin responder cuentan como error.',
      'startExam': 'Empezar',
      'questionOf': 'Pregunta {i} de {n}',
      'next': 'Siguiente',
      'finish': 'Terminar',
      'timeUp': '¡Se acabó el tiempo!',
      'quitExamTitle': '¿Salir del examen?',
      'quitExamBody': 'Las preguntas sin responder contarán como error y el examen se calificará ahora.',
      'passed': '¡Aprobado!',
      'notPassed': 'Todavía no aprobado',
      'yourScore': 'Tu nota',
      'passMarkIs': 'Nota mínima: {p}%',
      'correctOf': '{c} de {n} correctas',
      'mistakes': 'Errores para repasar',
      'noMistakes': 'Sin errores. Suurepärane!',
      'yourAnswer': 'Tu respuesta',
      'expectedAnswer': 'Esperado',
      'noAnswer': '(sin respuesta)',
      'viewCertificate': 'Ver certificado',
      'certificate': 'Certificado',
      'certifies': 'Este certificado acredita que el estudiante ha completado',
      'certificateBody': 'el curso de estonio {level} de Õpi eesti y ha aprobado el examen {level}.',
      'learnerOf': 'Idioma de aprendizaje',
      'date': 'Fecha',
      'score': 'Nota',
      'backHome': 'Volver a las lecciones',
      'updateAvailable': 'Actualización disponible',
      'updateBody': 'Hay una versión nueva de la aplicación. Descárgala e instálala sobre esta; tu progreso se conserva.',
      'download': 'Descargar',
      'checkForUpdates': 'Buscar actualizaciones',
      'upToDate': 'Tienes la última versión.',
      'checking': 'Comprobando…',
      'updateCheckFailed': 'No se pudo comprobar. Probablemente estás sin conexión; las lecciones funcionan igual.',
      'build': 'Versión {id}',
      'wordDue': '{n} palabra pendiente de repaso',
      'wordsDue': '{n} palabras pendientes de repaso',
      'tips': 'Consejos',
      'lessonMeta': '{w} palabras · {s} frases',
      'whatDoesThisMean': '¿Qué significa esto?',
      'whichEstonianWord': '¿Cuál es la palabra en estonio?',
      'translateIntoEstonian': 'Traduce al estonio',
      'translateIntoYourLanguage': 'Traduce al español',
      'typeWhatYouHear': 'Escribe lo que oyes',
      'tapMatchingPairs': 'Une las parejas',
      'typeInEstonian': 'Escribe en estonio',
      'tapToListen': 'Toca para escuchar · mantén para lento',
      'cantListenNow': 'No puedo escuchar ahora',
      'check': 'Comprobar',
      'continue': 'Continuar',
      'correct': '¡Correcto!',
      'notQuite': 'No exactamente',
      'correctAnswer': 'Respuesta correcta:',
      'meaning': 'Significado:',
      'quitTitle': '¿Salir de la lección?',
      'quitBody': 'Se perderá el progreso de esta lección.',
      'keepGoing': 'Seguir',
      'quit': 'Salir',
      'wellDone': 'Tubli! (¡Muy bien!)',
      'xp': 'XP',
      'accuracy': 'Precisión',
      'streak': 'Racha',
      'reviewComplete': 'Repaso terminado',
      'settings': 'Ajustes',
      'language': 'Aprendo desde',
      'estonianVoice': 'Voz en estonio',
      'voiceInstalled': 'Instalada. Los ejercicios de escucha funcionan sin conexión.',
      'voiceMissing': 'No instalada. En el teléfono ve a Ajustes › Sistema › Idiomas › '
          'Síntesis de voz, abre Servicios de voz de Google e instala la voz en estonio '
          '(necesita conexión). Mientras tanto se omiten los ejercicios de escucha.',
      'test': 'Probar',
      'retry': 'Reintentar',
      'resetProgress': 'Reiniciar progreso',
      'resetProgressBody': 'Borra lecciones, XP, racha y fuerza de las palabras.',
      'resetConfirm': '¿Reiniciar el progreso?',
      'cannotUndo': 'Esto no se puede deshacer.',
      'cancel': 'Cancelar',
      'reset': 'Reiniciar',
      'about': 'Acerca de',
      'aboutBody': 'Õpi eesti keelt. Todas las lecciones están en el teléfono; no hace falta conexión a internet.',
    },
  };
}

/// One question a day for the two of you. The same day gives the same question
/// on both phones, with no server involved.
const dailyQuestions = <String>[
  'What is a small thing I do that always makes you smile?',
  'What was the best part of your day so far?',
  'Which memory of us would you replay if you could?',
  'What song reminds you of us?',
  'What is one thing you want us to try together this year?',
  'What is your favourite way to spend a lazy day with me?',
  'What did you first notice about me?',
  'If we could travel anywhere tomorrow, where would we go?',
  'What is a meal that feels like home to you?',
  'What is something you are proud of this week?',
  'What is one thing I could do to make your week easier?',
  'Which of our inside jokes is the funniest?',
  'What is a dream you have not told many people?',
  'What makes you feel most loved?',
  'What is the nicest thing someone did for you recently?',
  'What would our perfect Sunday look like?',
  'What is a habit of mine you secretly love?',
  'What is one thing you are looking forward to?',
  'Which film could you watch with me on repeat?',
  'What is something new you want to learn?',
  'What is the cosiest place you can think of?',
  'What is a smell that makes you think of us?',
  'What is the best gift you have ever received?',
  'What is something you wish we did more often?',
  'What is your favourite photo of us, and why?',
  'What small moment from our time together do you still think about?',
  'What is one thing that is stressing you out right now?',
  'What would you cook for me if you had unlimited time?',
  'What is a place that feels like ours?',
  'What word would you use to describe us?',
  'What is something I taught you without meaning to?',
  'What is your favourite thing about mornings with me?',
  'What is a tradition you would like us to start?',
  'What is the funniest thing that happened to you lately?',
  'What is something you are grateful for today?',
  'How do you like to be comforted on a bad day?',
  'What is a risk you are glad we took?',
  'What would you do with a free day just for us?',
  'What is your favourite thing we have built together?',
  'What is something you admire about the way I handle things?',
  'Which season do you like best with me, and why?',
  'What is a question you have always wanted to ask me?',
  'What is the best advice you ever got?',
  'What is a scent, sound or taste that makes you happy?',
  'What do you want us to be doing in five years?',
  'What is your favourite thing to do when we are far apart?',
  'What is one thing you would change about our routine?',
  'What would you put in a time capsule for us?',
  'Which of my habits would you copy?',
  'What was the first thing you told your friends about me?',
  'What is the bravest thing you did this year?',
  'What small treat would make your day right now?',
  'What is something that always cheers you up?',
  'What is your happiest memory from childhood?',
  'What is a movie, book or show you want us to share?',
  'What is something you would like to hear more often?',
  'What is the best date we ever had?',
  'What are you most curious about right now?',
  'What is one wish you have for me?',
  'What is a silly thing you want us to do before we are old?',
  'What does home mean to you?',
  'What makes you laugh the hardest when we are together?',
  'What is one thing you would like to say to me but have not?',
];

/// The UTC day as `yyyy-MM-dd`, so both phones agree whatever the time zone.
String dailyDayKey(DateTime now) {
  final u = now.toUtc();
  return '${u.year.toString().padLeft(4, '0')}-'
      '${u.month.toString().padLeft(2, '0')}-'
      '${u.day.toString().padLeft(2, '0')}';
}

/// The question for a day key. Steps by a number coprime with the list length
/// so neighbouring days are never neighbours in the list.
String dailyQuestionFor(String dayKey) {
  final p = dayKey.split('-');
  final day =
      DateTime.utc(
        int.tryParse(p.elementAtOrNull(0) ?? '') ?? 1970,
        int.tryParse(p.elementAtOrNull(1) ?? '') ?? 1,
        int.tryParse(p.elementAtOrNull(2) ?? '') ?? 1,
      ).millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay;
  return dailyQuestions[(day * 37) % dailyQuestions.length];
}

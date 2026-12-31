/// Word dictionary for the ☰ menu + word notifications.
/// Each entry: English word, Tamil meaning, synonyms, antonyms,
/// a one-line brief and a real-life example.
class DictWord {
  const DictWord({
    required this.word,
    required this.tamil,
    required this.synonyms,
    required this.antonyms,
    required this.brief,
    required this.example,
  });

  final String word;
  final String tamil;
  final List<String> synonyms;
  final List<String> antonyms;
  final String brief;
  final String example;
}

DictWord _w(String word, String tamil, List<String> syn, List<String> ant,
        String brief, String example) =>
    DictWord(
        word: word,
        tamil: tamil,
        synonyms: syn,
        antonyms: ant,
        brief: brief,
        example: example);

final List<DictWord> dictionaryWords = [
  _w('must', 'கண்டிப்பாக / வேண்டும்', ['have to', 'need to', 'ought to'], ['may', 'can'], 'Something necessary — no choice.', 'I must study today.'),
  _w('able', 'முடியும் (திறமை உள்ள)', ['can', 'capable'], ['unable', 'incapable'], 'Can do something well.', 'She is able to swim.'),
  _w('advice', 'ஆலோசனை', ['suggestion', 'tip', 'guidance'], ['warning'], 'A helpful idea for someone.', 'You should take my advice.'),
  _w('practice', 'பயிற்சி செய்', ['exercise', 'train', 'rehearse'], ['neglect'], 'Repeat something to get better.', 'Practice English every day.'),
  _w('careful', 'கவனமா', ['cautious', 'alert'], ['careless', 'reckless'], 'Paying attention, not making mistakes.', 'Be careful with your words.'),
  _w('win', 'வெல்', ['triumph', 'defeat', 'earn'], ['lose', 'fail'], 'Come first in a game or contest.', 'We can win this match.'),
  _w('lose', 'தோற்றுவிடு / இழந்துவிடு', ['miss', 'drop'], ['win', 'keep', 'find'], 'Not win, or no longer have something.', 'Do not lose your ticket.'),
  _w('early', 'சீக்கிரம் / ஆரம்பத்தில்', ['soon', 'promptly'], ['late'], 'Before the expected time.', 'Wake up early tomorrow.'),
  _w('daily', 'தினமும்', ['every day', 'day-to-day'], ['occasionally', 'rarely'], 'Every single day.', 'I study daily.'),
  _w('weather', 'வானிலை', ['climate', 'conditions'], [], 'Sun, rain, wind outside.', 'The weather is sunny today.'),
  _w('sunny', 'வெயில் உள்ள', ['bright', 'clear'], ['cloudy', 'rainy'], 'Full of sunshine.', 'It is sunny and warm.'),
  _w('rainy', 'மழை உள்ள', ['wet', 'stormy'], ['sunny', 'dry'], 'Lots of rain falling.', 'It is a rainy day.'),
  _w('cloudy', 'மேகமூட்டமான', ['overcast', 'grey'], ['clear', 'sunny'], 'Covered with clouds.', 'It is cloudy today.'),
  _w('windy', 'காத்துள்ள', ['breezy', 'stormy'], ['calm'], 'Strong wind blowing.', 'It is windy today.'),
  _w('presentation', 'விளக்கக்காட்சி / பேச்சு', ['speech', 'talk', 'report'], [], 'Speaking to a group with slides or ideas.', 'She gave a nice presentation.'),
  _w('appreciate', 'மதி / நன்றியுடன் ஏற்றுக்கொள்', ['value', 'thank', 'recognise'], ['ignore', 'undervalue'], 'Be thankful and value something.', 'I really appreciate your help.'),
  _w('support', 'ஆதரவு', ['help', 'backing'], ['opposition', 'neglect'], 'Help given to someone.', 'Thank you for your support.'),
  _w('gift', 'பரிசு', ['present'], [], 'Something given with love, no price.', 'Thanks for the gift.'),
  _w('hurry', 'அவசரப்படு', ['rush', 'speed up'], ['delay', 'dawdle'], 'Go fast quickly.', 'Hurry, we are late!'),
  _w('miss', 'தவறவிடு / நினைவில் வை', ['lose', 'skip'], ['catch', 'attend'], 'Not reach or catch something.', 'Do not miss the bus.'),
  _w('borrow', 'கடனா வாங்கு', ['lend-in'], ['lend', 'own'], 'Take something to return later.', 'Can I borrow your pen?'),
  _w('lend', 'கடனா கொடு', ['give', 'loan'], ['borrow', 'keep'], 'Give temporarily to return.', 'Lend me your book, please.'),
  _w('buy', 'வாங்கு', ['purchase', 'get'], ['sell'], 'Pay money and take something.', 'I would buy a car.'),
  _w('sell', 'விற்க', ['dispose of'], ['buy', 'keep'], 'Give something for money.', 'He sells tea daily.'),
  _w('finish', 'முடி', ['complete', 'end'], ['start', 'begin'], 'Come to the end of something.', 'Finish your homework.'),
  _w('start', 'தொடங்கு', ['begin', 'open'], ['finish', 'end', 'stop'], 'Begin doing something.', 'We start at seven.'),
  _w('arrive', 'வந்தடை', ['reach', 'come'], ['leave', 'depart'], 'Reach a place.', 'She arrived at noon.'),
  _w('leave', 'கிளம்பு / விட்டுப்போ', ['go', 'exit', 'depart'], ['arrive', 'stay'], 'Go away from a place.', 'We leave now.'),
  _w('wait', 'காத்திரு', ['stay', 'pause'], ['go', 'rush'], 'Stay until something happens.', 'Wait till the rain stops.'),
  _w('remember', 'ஞாபகம் வை', ['recall', 'recollect'], ['forget'], 'Keep in mind.', 'Remember this rule.'),
  _w('forget', 'மறந்துவிடு', ['overlook'], ['remember', 'recall'], 'Not keep in mind.', 'Do not forget your ID.'),
  _w('learn', 'கற்றுக்கொள்', ['study', 'master'], ['forget', 'ignore'], 'Gain knowledge or skill.', 'We are learning English.'),
  _w('teach', 'சொல்லிக்கொடு', ['train', 'educate'], ['learn'], 'Help someone gain skill.', 'She teaches Tamil.'),
  _w('speak', 'பேசு', ['talk', 'say'], ['listen', 'stay silent'], 'Use words to talk.', 'You speak Tamil well.'),
  _w('listen', 'கேள்', ['hear', 'pay attention'], ['ignore', 'speak'], 'Pay attention to sound.', 'Listen carefully.'),
  _w('read', 'படி', ['study', 'peruse'], ['write'], 'Look at words and understand.', 'I am reading a book now.'),
  _w('write', 'எழுது', ['note down', 'pen'], ['read', 'erase'], 'Put words on paper/screen.', 'Write your name here.'),
  _w('help', 'உதவி செய்', ['assist', 'support'], ['hinder', 'refuse'], 'Make things easier for someone.', 'Would you help me please?'),
  _w('call', 'கூப்பிடு / தொலைபேசு', ['phone', 'ring'], ['hang up'], 'Contact by phone or shout.', 'She called me yesterday.'),
  _w('meet', 'சந்தி', ['encounter', 'gather'], ['avoid', 'part'], 'Come together face to face.', 'We meet on Monday.'),
  _w('today', 'இன்று', ['nowadays', 'this day'], ['yesterday', 'tomorrow'], 'This present day.', 'Today is Monday.'),
  _w('tomorrow', 'நாளை', ['next day'], ['yesterday', 'today'], 'The day after today.', 'I may go tomorrow.'),
  _w('yesterday', 'நேற்று', ['past day'], ['today', 'tomorrow'], 'The day just passed.', 'I could catch the bus yesterday.'),
  _w('always', 'எப்பவும்', ['every time', 'forever'], ['never', 'rarely'], 'At all times.', 'She always helps us.'),
  _w('never', 'ஒருபோதும் இல்லை', ['not ever'], ['always', 'ever'], 'Not at any time.', 'I have never seen snow.'),
  _w('already', 'ஏற்கனவே', ['previously', 'soon'], ['not yet', 'later'], 'Before now, finished.', 'We have already finished.'),
  _w('just', 'இப்பதான்', ['only', 'recently'], [], 'Very recently or only.', 'I have just eaten.'),
  _w('since', '—ல இருந்து', ['from'], ['until', 'to'], 'From a point in time.', 'Friends since childhood.'),
  _w('until', '—வரைக்கும்', ['till', 'up to'], ['since', 'from'], 'Up to a time.', 'Stay until Sunday.'),
  _w('still', 'இன்னும்', ['yet', 'even now'], ['already gone'], 'Even now, continuing.', 'I still remember that day.'),
  _w('confidence', 'நம்பிக்கை (தன்னம்பிக்கை)', ['belief', 'courage'], ['fear', 'doubt'], 'Trust in yourself.', 'Speak with confidence.'),
  _w('afraid', 'பயந்த', ['scared', 'fearful'], ['brave', 'bold'], 'Feeling fear.', 'Do not be afraid.'),
  _w('brave', 'தைரியமான', ['bold', 'strong'], ['afraid', 'cowardly'], 'Not afraid, strong heart.', 'Be brave and speak.'),
  _w('difficult', 'கஷ்டமான', ['hard'], ['easy', 'simple'], 'Not easy to do.', 'English is not difficult.'),
  _w('easy', 'சுலபமான', ['simple', 'effortless'], ['difficult', 'hard'], 'Simple to do.', 'This is easy, paaru!'),
  _w('awesome', 'சூப்பரான (slang)', ['amazing', 'great', 'super'], ['terrible', 'awful'], 'Very good — slang excitement.', 'That is awesome!'),
  _w('wonderful', 'அற்புதமான', ['amazing', 'lovely'], ['awful', 'bad'], 'Full of wonder, very good.', 'What a wonderful day!'),
  _w('terrible', 'மோசமான', ['awful', 'bad'], ['great', 'wonderful'], 'Very bad.', 'The weather was terrible.'),
  _w('holiday', 'விடுமுறை (British)', ['vacation', 'leave'], ['workday'], 'British word for vacation/leisure time.', 'We go on holiday in December.'),
  _w('biscuit', 'பிஸ்கட் (British)', ['cookie'], [], 'British word for cookie.', 'Tea and biscuits, please.'),
  _w('lift', 'லிஃப்ட் (British)', ['elevator'], ['stairs'], 'British word for elevator.', 'Take the lift to floor 3.'),
  _w('queue', 'வരிசை (British)', ['line'], [], 'British word for a waiting line.', 'Join the queue, please.'),
  _w('flat', 'அபார்ட்மென்ட் (British)', ['apartment'], ['house'], 'British word for apartment.', 'She lives in a flat.'),
  _w('chocolate', 'சாக்லேட்', ['cocoa sweet'], [], 'Sweet made from cocoa.', 'I love chocolate.'),
  _w('journey', 'பயணம்', ['trip', 'travel'], [], 'A long travelling experience.', 'I appreciate this journey.'),
  _w('hard work', 'கடின உழைப்பு', ['effort', 'labour'], ['laziness'], 'Working hard with full effort.', 'Success needs hard work.'),
  _w('celebrate', 'கொண்டாடு', ['enjoy', 'mark'], ['mourn'], 'Enjoy a special day joyfully.', 'They celebrated the win.'),
  _w('suddenly', 'திடீரென்று', ['quickly', 'unexpectedly'], ['gradually'], 'Without warning.', 'It suddenly started raining.'),
  _w('finally', 'கடைசியா', ['at last', 'eventually'], ['initially'], 'At the end after waiting.', 'We finally won!'),
];

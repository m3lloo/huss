import '../../../domain/models/avatar_config.dart';
import 'places.dart';

// What people say. A story is a list of beats: a camera move, a line, or both.
// `{me}` and `{you}` in a line become the two names.

/// Where the camera is: looking at [x], [y], [z] from [yaw] and [pitch], [dist]
/// away.
class Shot {
  const Shot(this.x, this.z, this.yaw, this.pitch, this.dist, {this.y = 1.3});
  final double x, y, z, yaw, pitch, dist;
}

/// Something the reader can answer.
class Answer {
  const Answer(this.text, this.then, {this.id = ''});
  final String text;
  final List<Beat> then;

  /// Reported when chosen, for answers that do something.
  final String id;
}

class Beat {
  const Beat({
    this.who = '',
    this.text = '',
    this.from,
    this.to,
    this.seconds = 3.5,
    this.answers = const [],
    this.title = '',
  });

  /// A spoken line.
  const Beat.say(this.who, this.text, {this.answers = const []})
    : from = null,
      to = null,
      seconds = 0,
      title = '';

  /// Empty for the storyteller.
  final String who, text;

  /// Big letters across the picture, for arriving somewhere.
  final String title;
  final Shot? from, to;

  /// How long the camera takes, and how long a beat without a line lasts.
  final double seconds;
  final List<Answer> answers;
}

class Townsperson {
  const Townsperson(this.name, this.look, this.chapters, this.small);
  final String name;
  final AvatarConfig look;

  /// One a day, in order.
  final List<List<Beat>> chapters;

  /// Said once today's chapter has been heard.
  final List<String> small;
}

const cast = <String, Townsperson>{
  'chef': Townsperson(
    'Chef Hiromitsu',
    chef,
    [
      [
        Beat.say(
          'Chef Hiromitsu',
          'Irasshaimase! Two of you? Good. I only make things for two.',
        ),
        Beat.say(
          'Chef Hiromitsu',
          'Tell me one thing first. What does {you} order when nobody is watching?',
          answers: [
            Answer('Something sweet', [
              Beat.say(
                'Chef Hiromitsu',
                'Ha! The mochi is hidden behind the tea. I will say nothing.',
              ),
            ]),
            Answer('Whatever I am having', [
              Beat.say(
                'Chef Hiromitsu',
                'Then order something large. This is an old problem.',
              ),
            ]),
            Answer('Extra noodles', [
              Beat.say(
                'Chef Hiromitsu',
                'A person of substance. Bring {you} on ramen day. Every day is ramen day.',
              ),
            ]),
          ],
        ),
      ],
      [
        Beat.say(
          'Chef Hiromitsu',
          'You came back. People come once for the fish and twice for the broth.',
        ),
        Beat.say(
          'Chef Hiromitsu',
          'The broth is my grandmother\'s. She cooked it for a sailor every Friday for a year before he spoke to her.',
        ),
        Beat.say(
          'Chef Hiromitsu',
          'What did he say? He said: "More, please." They were married in spring.',
        ),
      ],
      [
        Beat.say(
          'Chef Hiromitsu',
          'I burned the rice today. Forty years, and I burned the rice.',
        ),
        Beat.say(
          'Chef Hiromitsu',
          'My helper Yuki ate it anyway and said it was smoky on purpose. What would you have said?',
          answers: [
            Answer('The truth, kindly', [
              Beat.say(
                'Chef Hiromitsu',
                'Hm. Then I would trust you with the rice.',
              ),
            ]),
            Answer('Smoky on purpose!', [
              Beat.say(
                'Chef Hiromitsu',
                'You two and Yuki. I am surrounded by kind liars.',
              ),
            ]),
          ],
        ),
      ],
      [
        Beat.say(
          'Chef Hiromitsu',
          'I have been thinking about what to put on the last page of the menu.',
        ),
        Beat.say(
          'Chef Hiromitsu',
          'It will say: "For {me} and {you}, the table by the lantern. Always free."',
        ),
        Beat.say(
          'Chef Hiromitsu',
          'Do not make a face. Take this, and go and sit down. It is getting cold.',
        ),
      ],
    ],
    [
      'The broth needs another hour. So do you, by the look of you.',
      'Knife, rice, patience. In that order.',
      'Sit anywhere. The lantern table is yours.',
    ],
  ),
  'yuki': Townsperson(
    'Yuki',
    sushiHelper,
    [
      [
        Beat.say(
          'Yuki',
          'Hi! Do not tell the chef, but the paper lanterns are my idea.',
        ),
        Beat.say(
          'Yuki',
          'He wanted one lamp. One! For a whole restaurant. I bought nine and said they came in a box of nine.',
        ),
      ],
      [
        Beat.say(
          'Yuki',
          'I fold a paper crane for everyone who finishes the big bowl. I am at six hundred and twelve.',
        ),
        Beat.say(
          'Yuki',
          'At a thousand I get a wish. What should I wish for?',
          answers: [
            Answer('Your own restaurant', [
              Beat.say(
                'Yuki',
                'Shh! ...Next door. So I could still steal the broth.',
              ),
            ]),
            Answer('A holiday', [
              Beat.say(
                'Yuki',
                'At the beach here! I have lived in this town for three years and never got sand in my shoes.',
              ),
            ]),
          ],
        ),
      ],
      [
        Beat.say(
          'Yuki',
          'The chef found out about the lanterns. He counted them.',
        ),
        Beat.say(
          'Yuki',
          'Then he went out and came back with a tenth one. It is over the table by the window. That one is you two\'s.',
        ),
      ],
    ],
    [
      'The koi are called Soy, Miso and Gary.',
      'Shoes off on the tatami, please! I just did the mats.',
    ],
  ),
  'barista': Townsperson(
    'Miko',
    barista,
    [
      [
        Beat.say(
          'Miko',
          'Welcome to Sunny Cafe! It rained every day the week I opened. I kept the name out of spite.',
        ),
        Beat.say(
          'Miko',
          'What can I get the two of you? You look like a heart in the foam sort of pair.',
        ),
      ],
      [
        Beat.say(
          'Miko',
          'I name the drinks after people who sit at the same table every day.',
        ),
        Beat.say(
          'Miko',
          'What would yours be called?',
          answers: [
            Answer('The Loud One', [
              Beat.say(
                'Miko',
                'A triple shot with a little umbrella. HUSS! That is how you order it.',
              ),
            ]),
            Answer('The Slow Sunday', [
              Beat.say(
                'Miko',
                'Cocoa, one cinnamon stick, two spoons. I am writing that down.',
              ),
            ]),
          ],
        ),
      ],
      [
        Beat.say(
          'Miko',
          'It is on the board now, bottom corner. The {me} and {you}. I sold four this morning!',
        ),
        Beat.say(
          'Miko',
          'You get a share of the profits. It is not a lot of profit.',
        ),
      ],
    ],
    [
      'Croissants come out in five minutes. They always come out in five minutes.',
      'The corner booth has the best light for photos.',
    ],
  ),
  'grocer': Townsperson(
    'Gus',
    grocer,
    [
      [
        Beat.say(
          'Gus',
          'Fresh in this morning. Go on, squeeze a tomato. Not that one, that one is for show.',
        ),
        Beat.say(
          'Gus',
          'You two cook at home? Start with an omelette. Eggs, milk, and somebody to say it looks great.',
        ),
      ],
      [
        Beat.say(
          'Gus',
          'My other half and I have shared one shopping list for thirty years.',
        ),
        Beat.say(
          'Gus',
          'I write "bread". Underneath, in the other hand, it says "and something nice". Every week. Bread, and something nice.',
        ),
      ],
      [
        Beat.say(
          'Gus',
          'I found the first list we ever wrote, at the bottom of a drawer.',
        ),
        Beat.say('Gus', 'It only says "something nice". We forgot the bread.'),
        Beat.say('Gus', 'Here, on the house. Get yourselves something nice.'),
      ],
    ],
    [
      'Strawberries are good today. Strawberries are good every day.',
      'Need a bag? You always need a bag.',
    ],
  ),
  'tailor': Townsperson(
    'Odette',
    tailor,
    [
      [
        Beat.say(
          'Odette',
          'Darling! Stand still. Hm. Yes. You are one half of an outfit.',
        ),
        Beat.say(
          'Odette',
          'The other half is on {you}. That is the whole idea of this shop. Shall we?',
        ),
      ],
      [
        Beat.say(
          'Odette',
          'I made two coats once, from one bolt of cloth, for two people who were not speaking.',
        ),
        Beat.say(
          'Odette',
          'They walked in from opposite ends of the street on the same cold morning. You have never seen two people so annoyed. Or so warm.',
        ),
      ],
      [
        Beat.say(
          'Odette',
          'A serious question. Matching, or complementary?',
          answers: [
            Answer('Matching, head to toe', [
              Beat.say(
                'Odette',
                'Brave. The bear suits, then. Do not argue, you have already decided.',
              ),
            ]),
            Answer('Complementary', [
              Beat.say(
                'Odette',
                'Subtle. Navy and burgundy. People will notice and not know why.',
              ),
            ]),
          ],
        ),
        Beat.say(
          'Odette',
          'You are my favourite customers. I say that to everyone, but to you I say it twice.',
        ),
      ],
    ],
    [
      'Bring {you} next time, I need the other pair of shoulders.',
      'The kimonos are cut from Hiromitsu\'s old curtains. Do not tell him. He knows.',
    ],
  ),
  'tickets': Townsperson(
    'Rosa',
    ticketLady,
    [
      [
        Beat.say(
          'Rosa',
          'Two for the film? One ticket covers you both, we do not split up pairs here.',
        ),
        Beat.say(
          'Rosa',
          'You did not hear it from me, but the leads look a lot like you.',
        ),
      ],
      [
        Beat.say(
          'Rosa',
          'I have seen the one about the star eleven times. I cry at the bathtub.',
        ),
        Beat.say('Rosa', 'You will understand when you get to the bathtub.'),
      ],
      [
        Beat.say(
          'Rosa',
          'Somebody left a note on seat five. It said "This is where I nearly held your hand."',
        ),
        Beat.say(
          'Rosa',
          'I put it back. Was it yours?',
          answers: [
            Answer('...Maybe', [
              Beat.say('Rosa', 'Row two, seat five. Go and finish the job.'),
            ]),
            Answer('Not mine', [
              Beat.say('Rosa', 'Then somebody else out there needs a sequel.'),
            ]),
          ],
        ),
      ],
    ],
    [
      'No shoes on the seats. Heads on shoulders are fine.',
      'Popcorn first. Always popcorn first.',
    ],
  ),
  'showman': Townsperson(
    'Max',
    showman,
    [
      [
        Beat.say(
          'Max',
          'Step up, step up! Three balloons, one dart, no refunds and a great deal of fuss!',
        ),
        Beat.say(
          'Max',
          'Between us, the trick is to throw a moment before you want to.',
        ),
      ],
      [
        Beat.say(
          'Max',
          'I used to travel, you know. A new town every week. Then the wheel broke down here.',
        ),
        Beat.say(
          'Max',
          'We fixed it in a day. That was six years ago. Funny thing about this town.',
        ),
      ],
      [
        Beat.say(
          'Max',
          'Go up on the wheel after dark. When you get to the top, look at the roofs and not at your phone.',
        ),
        Beat.say(
          'Max',
          'I told the last pair that. They stayed up there for four laps. I let them. Here, have a go on me.',
        ),
      ],
    ],
    [
      'The big bear is not for sale. He is management.',
      'You throw like someone who apologises to doors.',
    ],
  ),
  'sofas': Townsperson(
    'Bram',
    vendor,
    [
      [
        Beat.say(
          'Bram',
          'Sit on anything you like. The green armchair will try to keep you.',
        ),
        Beat.say(
          'Bram',
          'You have a whole house to fill now. My advice? One silly thing in every room.',
        ),
      ],
      [
        Beat.say(
          'Bram',
          'People buy the big sofa for guests. Then they only ever use one end of it. The same end. Both of them.',
        ),
      ],
    ],
    ['If it squeaks, it has character.'],
  ),
  'ice': Townsperson(
    'Tala',
    vendor,
    [
      [
        Beat.say(
          'Tala',
          'Two scoops each, that is the law. Well, it is my law.',
        ),
        Beat.say(
          'Tala',
          'Quick, no thinking: strawberry or chocolate?',
          answers: [
            Answer('Strawberry', [
              Beat.say(
                'Tala',
                'Then {you} is chocolate. It always works out like that.',
              ),
            ]),
            Answer('Chocolate', [
              Beat.say(
                'Tala',
                'Then {you} is strawberry. It always works out like that.',
              ),
            ]),
          ],
        ),
      ],
      [
        Beat.say(
          'Tala',
          'I push this cart from the park to the beach to the fair, and I see you two everywhere.',
        ),
        Beat.say('Tala', 'It is nice. Like a lamp somebody left on.'),
      ],
    ],
    ['It melts faster if you argue.'],
  ),
  'snacks': Townsperson(
    'Pip',
    barista,
    [
      [
        Beat.say(
          'Pip',
          'Hot dogs, popcorn, soda with two straws! The two straws are free. That is my whole business plan.',
        ),
      ],
      [
        Beat.say(
          'Pip',
          'Someone once bought one soda and asked for one straw. I still think about them.',
        ),
      ],
    ],
    ['Mustard? Of course mustard.'],
  ),
  'slide': Townsperson(
    'Luna',
    slideGirl,
    [
      [
        Beat.say(
          'Luna',
          'Two on a raft, legs straight, and hold on to each other. That last one is not a rule. It is advice.',
        ),
        Beat.say(
          'Luna',
          'Do you want to know how long it is?',
          answers: [
            Answer('How long?', [
              Beat.say(
                'Luna',
                'Long enough to stop screaming and start laughing.',
              ),
            ]),
            Answer('Surprise me', [
              Beat.say(
                'Luna',
                'Six colours, five bends. Now you know nothing.',
              ),
            ]),
          ],
        ),
      ],
      [
        Beat.say(
          'Luna',
          'I paint one colour every spring. By the time I get to purple, the red needs me again.',
        ),
      ],
    ],
    [
      'The belt takes you up. The rest you do yourselves.',
      'Everybody says once. Nobody goes once.',
    ],
  ),
  'comet': Townsperson(
    'Dario',
    cometGuard,
    [
      [
        Beat.say(
          'Dario',
          'Welcome to the Comet! One loop, two hills, and no refunds on dignity.',
        ),
        Beat.say(
          'Dario',
          'Front row or back row?',
          answers: [
            Answer('Front row', [
              Beat.say(
                'Dario',
                'Brave. You will see everything, and you will wish you had not.',
              ),
            ]),
            Answer('Back row', [
              Beat.say(
                'Dario',
                'Wise. It is faster at the back. Everybody thinks it is the front.',
              ),
            ]),
          ],
        ),
      ],
      [
        Beat.say(
          'Dario',
          'I have ridden it four thousand times. I still hold my breath at the top.',
        ),
        Beat.say(
          'Dario',
          'Not because I am scared. You can see the sea from there, and I do not want to miss it.',
        ),
      ],
      [
        Beat.say(
          'Dario',
          'Two people held hands through the whole loop yesterday. Knuckles white as chalk.',
        ),
        Beat.say(
          'Dario',
          'I asked which of them was frightened. They both pointed at the other one.',
        ),
      ],
    ],
    [
      'Hats off, please. We have a box of eleven already.',
      'Keep your arms wherever you like. Just keep them.',
    ],
  ),
  'striker': Townsperson(
    'Big Otto',
    strikerMan,
    [
      [
        Beat.say(
          'Big Otto',
          'Step up, swing the hammer, ring the bell! It is not about being strong.',
        ),
        Beat.say(
          'Big Otto',
          'It is about the moment. Strong people miss the moment all day long.',
        ),
      ],
      [
        Beat.say(
          'Big Otto',
          'My mother rang that bell when she was seventy one. She had just heard a joke about my father.',
        ),
        Beat.say(
          'Big Otto',
          'So, who is the strong one of you two?',
          answers: [
            Answer('Me, clearly', [
              Beat.say(
                'Big Otto',
                'Mm hm. That is what {you} will say as well.',
              ),
            ]),
            Answer('{you}, no question', [
              Beat.say('Big Otto', 'Good answer. That is a strong answer.'),
            ]),
          ],
        ),
      ],
    ],
    [
      'The hammer is heavier than it looks. So is everything.',
      'Aim for the bell, not for my foot.',
    ],
  ),
  'ducks': Townsperson(
    'Marisol',
    duckLady,
    [
      [
        Beat.say(
          'Marisol',
          'Every duck has a number under it. Not one of them will tell you what it is.',
        ),
        Beat.say('Marisol', 'Wait until one looks at you. That is your duck.'),
      ],
      [
        Beat.say(
          'Marisol',
          'There were thirty ducks in spring. Now there are thirty one.',
        ),
        Beat.say(
          'Marisol',
          'I did not buy another duck. I have decided not to think about it.',
        ),
      ],
    ],
    [
      'Gently. They have had a long day of going in circles.',
      'The yellow one is the yellow one. You will know.',
    ],
  ),
  'guide': Townsperson(
    'Remy',
    fairGuide,
    [
      [
        Beat.say(
          'Remy',
          'First time at the big fair? Start with the carousel, finish with the wheel.',
        ),
        Beat.say('Remy', 'The other way round your stomach writes me letters.'),
      ],
      [
        Beat.say(
          'Remy',
          'Stand at the board and you can go straight to any ride. I painted it myself.',
        ),
        Beat.say(
          'Remy',
          'What did you like best so far?',
          answers: [
            Answer('The loud ones', [
              Beat.say(
                'Remy',
                'The Comet, then the drop tower. Eat afterwards. Please, afterwards.',
              ),
            ]),
            Answer('The slow ones', [
              Beat.say(
                'Remy',
                'The wheel at sunset. Do not say much. It does the talking.',
              ),
            ]),
            Answer('The food', [
              Beat.say(
                'Remy',
                'Then you have understood the fair better than most.',
              ),
            ]),
          ],
        ),
      ],
      [
        Beat.say(
          'Remy',
          'When we close I walk round once and switch off the lamps, one by one.',
        ),
        Beat.say(
          'Remy',
          'The wheel is always last. I like to leave something up there for whoever is still awake.',
        ),
      ],
    ],
    [
      'Lost? The wheel is north. The churros are where everybody is.',
      'Nine rides. I counted them again this morning.',
    ],
  ),
  'churros': Townsperson(
    'Mateo',
    churroMan,
    [
      [
        Beat.say(
          'Mateo',
          'Churros, hot churros! They come in twos because I cut them in twos.',
        ),
        Beat.say(
          'Mateo',
          'My father sold them one by one. He was a lonely man until he bought better scissors.',
        ),
      ],
      [
        Beat.say(
          'Mateo',
          'Chocolate on the inside, sugar on the outside, and a little on your nose.',
        ),
        Beat.say(
          'Mateo',
          '{you} will not tell you about the nose. That is how you find out what somebody is made of.',
        ),
      ],
    ],
    [
      'Blow first. BLOW first.',
      'No, that is not too much sugar. That is the right word for it: sugar.',
    ],
  ),
  'drinks': Townsperson(
    'Suki',
    juiceLady,
    [
      [
        Beat.say(
          'Suki',
          'Lemonade, boba, melon soda, iced tea. All cold, all today.',
        ),
        Beat.say(
          'Suki',
          'Pearls or no pearls?',
          answers: [
            Answer('Pearls', [
              Beat.say(
                'Suki',
                'Chew them. I had someone swallow them whole once and rattle all the way home.',
              ),
            ]),
            Answer('No pearls', [
              Beat.say('Suki', 'More for the next one. I respect that.'),
            ]),
          ],
        ),
      ],
      [
        Beat.say(
          'Suki',
          'A drink is only half empty when somebody else has a straw in it.',
        ),
        Beat.say('Suki', 'Then it is all gone, usually. But nobody minds.'),
      ],
    ],
    [
      'The pink one is not on the menu. It is simply pink.',
      'Shake it before the pearls fall asleep.',
    ],
  ),
  'griller': Townsperson(
    'Hugo',
    grillMan,
    [
      [
        Beat.say(
          'Hugo',
          'Sausages, skewers, corn. The smoke is free, and so is the advice.',
        ),
        Beat.say(
          'Hugo',
          'The advice is: never argue hungry. Come here first, then argue.',
        ),
      ],
      [
        Beat.say(
          'Hugo',
          'You have to turn everything at the right moment. Not too early, not too late.',
        ),
        Beat.say(
          'Hugo',
          'People ask me how I know. I listen. It sounds happy when it is ready.',
        ),
      ],
    ],
    [
      'Mind the sauce. It minds nobody.',
      'That one has your name on it. Well. It has a stripe on it.',
    ],
  ),
  'popcorn': Townsperson(
    'Nena',
    popcornLady,
    [
      [
        Beat.say(
          'Nena',
          'Sweet on the left, salty on the right. Mixed is for people who trust each other.',
        ),
        Beat.say(
          'Nena',
          'Take the big bucket. Two hands always meet at the bottom of a big bucket.',
        ),
      ],
      [
        Beat.say(
          'Nena',
          'I count the ones that do not pop. Forty tonight. I give them a second chance.',
        ),
        Beat.say(
          'Nena',
          'Most of them take it, you know. They only needed longer.',
        ),
      ],
    ],
    [
      'Listen. That is the best sound at the whole fair.',
      'If you drop some, the ducks will hear about it.',
    ],
  ),
  'candy': Townsperson(
    'Lulu',
    ticketLady,
    [
      [
        Beat.say('Lulu', 'Candy floss is just sugar that believed in itself.'),
        Beat.say(
          'Lulu',
          'Share one. It is impossible to look cool, so nobody has to try.',
        ),
      ],
      [
        Beat.say(
          'Lulu',
          'Pink tastes better than blue. They are the same. Pink tastes better.',
        ),
      ],
    ],
    ['Careful, it sticks to noses.'],
  ),
};

const welcome = <Beat>[
  Beat(
    title: 'Our little world',
    text: 'It used to be one small room. It has grown a bit.',
    from: Shot(0, 0, .5, 1.0, 34),
    to: Shot(0, 0, .15, .8, 26),
    seconds: 5,
  ),
  Beat(
    text: 'A kitchen that is stocked by whatever you two buy at the grocery.',
    from: Shot(-11, -7, .5, .5, 13),
    to: Shot(-13.5, -7, .1, .4, 9),
    seconds: 4,
  ),
  Beat(
    text: 'A bedroom. If {you} is offline, this is where to look. Walk softly.',
    from: Shot(-10, 7, -.2, .55, 13),
    to: Shot(-14.5, 7, .35, .45, 8.5),
    seconds: 4,
  ),
  Beat(
    text: 'Stairs, and a second floor you have not seen yet. Library, studio, gym, roof terrace.',
    from: Shot(8, .4, .3, .5, 12),
    to: Shot(14, .2, .2, .4, 9),
    seconds: 4,
  ),
  Beat(
    text: 'And a front door. There is a whole town outside: a mall with a cinema, Hiromitsu, a beach, a fair.',
    from: Shot(3.5, 5, 0, .5, 12),
    to: Shot(3.5, 9, 0, .35, 8),
    seconds: 4,
  ),
  Beat.say(
    '',
    'Walk with the stick or tap where you want to go. Tap things and people to use them. Have fun, you two.',
  ),
];

/// Coming home around New Year, once a year.
List<Beat> newYearScene(int year, {required bool here}) => [
  Beat(
    title: 'Happy New Year! $year',
    text: here
        ? 'A whole new year, and nobody has walked in it yet.'
        : 'The last days of a year. The street is full of lights already.',
    from: const Shot(3.2, -.4, .3, .5, 15),
    to: const Shot(7.6, .2, 0, .26, 7),
    seconds: 5,
  ),
  Beat.say(
    '',
    here ? 'Happy New Year, {me} and {you}. May it be a good one.' : 'Look up when it gets dark, {you} and {me}. There are fireworks now and then.',
  ),
];

/// What everybody in town says these days.
const newYearTalk = [
  'Happy New Year, you two!',
  'Have you made a wish for the new year yet? Do not tell me. Tell {you}.',
  'My plan for next year? The same as this one, but with better shoes.',
];

/// Coming to a place for the first time.
const arrivals = <String, List<Beat>>{
  'home2': [
    Beat(
      title: 'Upstairs',
      text: 'Room for books, songs, paint and a very hot tub.',
      from: Shot(-10, -5, .5, .7, 20),
      to: Shot(10, -1, .1, .55, 14),
      seconds: 5,
    ),
  ],
  'town': [
    Beat(
      title: 'Main Street',
      text:
          'Everything you two need is on one side of the road. Mind the cars.',
      from: Shot(-30, -7, -.5, .3, 20, y: 3),
      to: Shot(8, -6, .3, .35, 22, y: 3),
      seconds: 6,
    ),
  ],
  'mall': [
    Beat(
      title: 'HUSS Mall',
      text: 'Groceries, matching clothes, games, a photobooth. The cinema is up the escalator.',
      from: Shot(-14, 0, -.3, .6, 22),
      to: Shot(12, 1, .3, .5, 16),
      seconds: 6,
    ),
  ],
  'mall2': [
    Beat(
      title: 'The cinema floor',
      text: 'Tickets at the red booth, then through the door behind the rope.',
      from: Shot(8, 0, .4, .6, 20),
      to: Shot(-13, -9, -.1, .4, 12),
      seconds: 5,
    ),
  ],
  'cinema': [
    Beat(
      title: 'Lights down',
      text: 'Pick any seat. Watch alone, or start when you are both ready.',
      from: Shot(0, 5, .25, .5, 14),
      to: Shot(0, -4, 0, .2, 12, y: 3),
      seconds: 5,
    ),
  ],
  'hiromitsu': [
    Beat(
      title: 'Hiromitsu',
      text: 'Sushi, ramen and nine paper lanterns. Ten, if you count the one the chef bought.',
      from: Shot(-7, 3, -.5, .45, 16),
      to: Shot(-3, -4, .15, .3, 10),
      seconds: 6,
    ),
    Beat.say(
      'Chef Hiromitsu',
      'Irasshaimase! Come in, come in. Shoes off on the mats.',
    ),
  ],
  'cafe': [
    Beat(
      title: 'Sunny Cafe',
      text: 'It smells of coffee, and of somebody being very proud of their croissants.',
      from: Shot(5, 3, .5, .5, 14),
      to: Shot(-1.5, -3, .05, .35, 9),
      seconds: 5,
    ),
  ],
  'beach': [
    Beat(
      title: 'Sunset Beach',
      text: 'Fires, fishing rods and a pier long enough to run out of things to say on.',
      from: Shot(-20, -6, -.6, .3, 20),
      to: Shot(12, -4, .4, .3, 18),
      seconds: 6,
    ),
  ],
  'fair': [
    Beat(
      title: 'Starlight Fair',
      text: 'It was only meant to stay a week. Then the wheel broke, and nobody minded.',
      from: Shot(-3, -14, .5, .1, 34, y: 9),
      to: Shot(0, -10, -.1, .16, 28, y: 6),
      seconds: 6,
    ),
    Beat(
      text: 'So it grew instead. The Comet has a loop now.',
      from: Shot(-30, -16, .5, .16, 34, y: 7),
      to: Shot(-34, -17, .1, .1, 30, y: 7),
      seconds: 5,
    ),
  ],
};

/// What whoever brings the food says, and the thanks they get. `{n}` is the dish.
const servedTalk = <String, List<List<Beat>>>{
  'chef': [
    [
      Beat.say('Chef Hiromitsu', '{n}. Made with both hands.'),
      Beat.say('me', 'Thank you, chef! It looks amazing.'),
      Beat.say('Chef Hiromitsu', 'It looks better empty. Eat, eat!'),
    ],
    [
      Beat.say('Chef Hiromitsu', '{n}, for my favourite table.'),
      Beat.say('me', 'You came all the way over here yourself. Thank you!'),
      Beat.say('Chef Hiromitsu', 'A dish should meet the people it is for.'),
    ],
    [
      Beat.say('Chef Hiromitsu', 'Careful. {n}. I was still humming to it.'),
      Beat.say('me', 'Thank you so much, chef.'),
      Beat.say('Chef Hiromitsu', 'Itadakimasu. Now you say it.'),
    ],
    [
      Beat.say('Chef Hiromitsu', '{n}! Yuki wanted to carry it. I won.'),
      Beat.say('me', 'Thank you, chef. And thank Yuki!'),
      Beat.say('Chef Hiromitsu', 'I will tell her. Tomorrow, maybe.'),
    ],
  ],
  'barista': [
    [
      Beat.say('Miko', '{n}! Sit, sit, I have got it.'),
      Beat.say('me', 'Thank you, Miko!'),
      Beat.say('Miko', 'The nicest corner of it is on your side.'),
    ],
    [
      Beat.say('Miko', 'One plate, {n}, and enough cutlery to be fair.'),
      Beat.say('me', 'You are the best. Thank you!'),
      Beat.say('Miko', 'I know. I put it on the board.'),
    ],
  ],
  // Our own kitchen.
  '': [
    [
      Beat.say('', '{n} is on the table. The whole house smells of it.'),
      Beat.say('me', 'I made this. With my own hands!'),
    ],
    [Beat.say('', 'You put {n} down in the middle and light the candle.')],
  ],
};

/// The same in our own kitchen, for the one who did not cook.
const treatedTalk = <List<Beat>>[
  [
    Beat.say('', '{n} is on the table. The whole house smells of it.'),
    Beat.say('you', 'I made this. With my own hands!'),
  ],
  [Beat.say('', '{you} puts {n} down in the middle and lights the candle.')],
];

/// Whoever is cooked for says thank you too.
const cookedTalk = <List<Beat>>[
  [
    Beat.say('you', 'You made this? For us?'),
    Beat.say('me', 'Taste it before you thank me.'),
  ],
  [
    Beat.say('you', 'Thank you. It smells like home in here.'),
    Beat.say('me', 'That is because it is.'),
  ],
];

/// What the two of you say over a meal. The first word is who: `me` or `you`.
const mealTalk = <List<Beat>>[
  [
    Beat.say('me', 'You are doing the happy food dance.'),
    Beat.say('you', 'I am sitting perfectly still.'),
    Beat.say('me', 'Your shoulders are not.'),
  ],
  [
    Beat.say('you', 'Last piece. You have it.'),
    Beat.say('me', 'No, you have it.'),
    Beat.say('you', 'We could both reach for it dramatically.'),
  ],
  [
    Beat.say('me', 'Is this better than mine at home?'),
    Beat.say('you', 'Yours has more love in it.'),
    Beat.say('me', 'That is a yes.'),
  ],
  [
    Beat.say('you', 'If we lived here, this would be our table.'),
    Beat.say('me', 'I am fairly sure we do live here.'),
  ],
  [
    Beat.say('me', 'You have a little something on your cheek.'),
    Beat.say('you', 'I am saving it for later.'),
  ],
  [
    Beat.say('you', 'I am so full I could roll home.'),
    Beat.say('me', 'It is downhill. I checked.'),
    Beat.say('you', 'Dessert first, though.'),
  ],
  [
    Beat.say('me', 'Same time next week?'),
    Beat.say('you', 'Same time tomorrow.'),
  ],
  [
    Beat.say('you', 'You always give me the best piece.'),
    Beat.say('me', 'You always notice.'),
  ],
  [
    Beat.say('me', 'I would come here only for the way you say "mmm".'),
    Beat.say('you', 'I do not say that.'),
    Beat.say('me', 'You said it four times.'),
  ],
];

/// When one of you eats and the other is not there.
const aloneTalk = <List<Beat>>[
  [Beat.say('me', 'Half of this is going home in a box for {you}.')],
  [Beat.say('me', '{you} would have ordered two of these.')],
  [
    Beat.say(
      'me',
      'Delicious. It would be better with {you} across the table.',
    ),
  ],
  [Beat.say('me', 'I am telling {you} about this the second I get home.')],
];

/// On the slow rides while they turn, after the wild ones when they are over.
const rideTalk = <String, List<List<Beat>>>{
  'wheelbase': [
    [
      Beat.say('', 'Up over the stalls. The music gets smaller.'),
      Beat.say('me', 'I can see our house from here.'),
      Beat.say('', 'The wheel stops at the top, the way it always does.'),
    ],
    [
      Beat.say('', 'The town lights come on one street at a time.'),
      Beat.say('me', 'One more lap.'),
    ],
    [
      Beat.say('me', 'Everything is so small from up here.'),
      Beat.say('', 'Except whoever is sitting next to you.'),
    ],
  ],
  'carousel': [
    [
      Beat.say('me', 'Mine is winning.'),
      Beat.say('', 'They are all bolted to the same floor. Yours is winning.'),
    ],
    [
      Beat.say(
        '',
        'Up and down, up and down. The painted horse seems pleased.',
      ),
      Beat.say('me', 'I am naming this one.'),
    ],
  ],
  'teacups': [
    [
      Beat.say('me', 'Do not turn the wheel. Do NOT turn the wheel.'),
      Beat.say('', 'Somebody turned the wheel.'),
    ],
    [
      Beat.say('', 'The whole fair goes round. One face stays still.'),
      Beat.say('me', 'If I look at you I do not get dizzy.'),
    ],
  ],
  'bumpercars': [
    [
      Beat.say('me', 'That was an accident.'),
      Beat.say('', 'It was the fourth accident in a row.'),
    ],
    [
      Beat.say('', 'Sparks on the ceiling, rubber on rubber.'),
      Beat.say('me', 'Remind me never to let anyone here park our car.'),
    ],
  ],
  'coaster': [
    [
      Beat.say('me', 'My legs are jelly. Again?'),
      Beat.say('', 'Your hair has an opinion about that.'),
    ],
    [
      Beat.say('me', 'I was not screaming. I was singing.'),
      Beat.say('', 'It was one very long note.'),
    ],
    [
      Beat.say('', 'Upside down, for a moment, the whole town was the sky.'),
      Beat.say('me', 'I kept my eyes open. Mostly.'),
    ],
  ],
  'bigslide': [
    [
      Beat.say('me', 'Again. Right now. Before I can feel my face.'),
      Beat.say('', 'Luna already holds the next raft.'),
    ],
    [
      Beat.say(
        '',
        'Red, orange, yellow, green, blue, purple. And one long laugh.',
      ),
      Beat.say('me', 'I lost my voice somewhere around green.'),
    ],
    [
      Beat.say('me', 'Every bend I slid right into you.'),
      Beat.say('', 'Nobody complained.'),
    ],
  ],
  'fireworks': [
    [
      Beat.say('', 'The smoke drifts off, and the stars come back.'),
      Beat.say('me', 'Can we stay a little longer?'),
    ],
    [
      Beat.say('', 'One spark took its time coming down.'),
      Beat.say('me', 'I made a wish on that one. I am not telling.'),
    ],
    [
      Beat.say('me', 'I think I watched you more than the sky.'),
      Beat.say('', 'The sky did not mind.'),
    ],
  ],
  'pirateship': [
    [
      Beat.say('me', 'My stomach is still up there.'),
      Beat.say('', 'It will come down with the next swing.'),
    ],
    [
      Beat.say('', 'No treasure. Only wind, and somebody laughing too loudly.'),
      Beat.say('me', 'That was me. Arr.'),
    ],
  ],
  'droptower': [
    [
      Beat.say('', 'Up there it was so quiet you could hear the whole town.'),
      Beat.say('me', 'And then the whole town could hear me.'),
    ],
    [
      Beat.say('me', 'Who thought of this? Who sat down and thought of this?'),
      Beat.say('', 'And yet you are looking at the queue.'),
    ],
  ],
  'flyingchairs': [
    [
      Beat.say('me', 'I could reach the trees with my feet.'),
      Beat.say('', 'One shoe very nearly stayed up there.'),
    ],
    [
      Beat.say('', 'Flying is mostly wind, and holding on to something.'),
      Beat.say('me', 'Or to somebody.'),
    ],
  ],
};

const wishTalk = <String>[
  'Plop. The water keeps your wish and gives you back {n} coins from an old one.',
  'You close your eyes. When you open them there are {n} coins by your foot.',
  'It skips twice and sinks. {n} coins float up. That is not how coins work.',
];

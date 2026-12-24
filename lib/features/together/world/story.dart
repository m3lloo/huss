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

/// Who is at a counter, by the thing they stand behind.
const keeperOf = <String, String>{
  'sushibar': 'chef',
  'cafebar': 'barista',
  'checkout': 'grocer',
  'shopdesk': 'tailor',
  'ticketbooth': 'tickets',
  'catalog': 'sofas',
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
      text: 'Pick any two seats. With tickets, the film starts when you sit.',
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
      from: Shot(-8, -8, .6, .15, 24, y: 6),
      to: Shot(-3, -3, -.1, .3, 20, y: 3.5),
      seconds: 6,
    ),
  ],
};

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
];

/// When one of you eats and the other is not there.
const aloneTalk = <List<Beat>>[
  [Beat.say('me', 'Half of this is going home in a box for {you}.')],
  [Beat.say('me', '{you} would have ordered two of these.')],
];

const wheelTalk = <List<Beat>>[
  [
    Beat.say('', 'Up over the stalls. The music gets smaller.'),
    Beat.say('me', 'I can see our house from here.'),
    Beat.say('', 'The wheel stops at the top, the way it always does.'),
  ],
  [
    Beat.say('', 'The town lights come on one street at a time.'),
    Beat.say('me', 'One more lap.'),
  ],
];

const wishTalk = <String>[
  'Plop. The water keeps your wish and gives you back {n} coins from an old one.',
  'You close your eyes. When you open them there are {n} coins by your foot.',
  'It skips twice and sinks. {n} coins float up. That is not how coins work.',
];

// Everything there is to eat and drink in Our little world: what the grocery
// sells, what can be cooked from it, and every menu in town.

/// Something from the grocery.
class Grocery {
  const Grocery(this.id, this.name, this.price, this.color, this.group);
  final String id, name;
  final int price, color;

  /// The shelf it is on.
  final String group;
}

const _basics = 'Basics', _greens = 'Vegetables', _fruit = 'Fruit';
const _meats = 'Meat and fish', _dairy = 'Milk and eggs', _sweets = 'Sweet';

const groceries = [
  Grocery('rice', 'Rice', 1, 0xFFF3EFE2, _basics),
  Grocery('flour', 'Flour', 1, 0xFFEADBC0, _basics),
  Grocery('bread', 'Bread', 1, 0xFFD9A05B, _basics),
  Grocery('noodles', 'Noodles', 2, 0xFFF2D27A, _basics),
  Grocery('spaghetti', 'Spaghetti', 2, 0xFFF0C95A, _basics),
  Grocery('tortilla', 'Tortillas', 1, 0xFFF1DDB0, _basics),
  Grocery('nori', 'Nori', 1, 0xFF22382B, _basics),
  Grocery('soy', 'Soy sauce', 1, 0xFF4A2A1A, _basics),
  Grocery('curryroux', 'Curry', 2, 0xFFA8642A, _basics),
  Grocery('carrot', 'Carrots', 1, 0xFFF28C38, _greens),
  Grocery('tomato', 'Tomatoes', 1, 0xFFE5484D, _greens),
  Grocery('greens', 'Greens', 1, 0xFF4FA36B, _greens),
  Grocery('potato', 'Potatoes', 1, 0xFFD8B06A, _greens),
  Grocery('onion', 'Onions', 1, 0xFFE8D3B8, _greens),
  Grocery('corn', 'Corn', 1, 0xFFFFD24D, _greens),
  Grocery('mushroom', 'Mushrooms', 1, 0xFFC9A88A, _greens),
  Grocery('cucumber', 'Cucumber', 1, 0xFF7DBF6B, _greens),
  Grocery('avocado', 'Avocado', 2, 0xFF9CC05A, _greens),
  Grocery('broccoli', 'Broccoli', 1, 0xFF3F8F4F, _greens),
  Grocery('berries', 'Strawberries', 2, 0xFFFF5C84, _fruit),
  Grocery('banana', 'Bananas', 1, 0xFFFFE066, _fruit),
  Grocery('apple', 'Apples', 1, 0xFFD94545, _fruit),
  Grocery('mango', 'Mangoes', 2, 0xFFFFB02E, _fruit),
  Grocery('orange', 'Oranges', 1, 0xFFFF9A3C, _fruit),
  Grocery('lemon', 'Lemons', 1, 0xFFFFE45C, _fruit),
  Grocery('blueberry', 'Blueberries', 2, 0xFF5B6BC0, _fruit),
  Grocery('coconut', 'Coconut', 2, 0xFFF4EEE4, _fruit),
  Grocery('chicken', 'Chicken', 2, 0xFFE8B48A, _meats),
  Grocery('beef', 'Beef', 3, 0xFFB5452F, _meats),
  Grocery('pork', 'Pork', 2, 0xFFF0A9A0, _meats),
  Grocery('fish', 'Fish', 2, 0xFF8FB9D8, _meats),
  Grocery('salmon', 'Salmon', 3, 0xFFFF8F5A, _meats),
  Grocery('tuna', 'Tuna', 3, 0xFFC8374A, _meats),
  Grocery('prawn', 'Prawns', 3, 0xFFFFA98A, _meats),
  Grocery('tofu', 'Tofu', 1, 0xFFFBF6EA, _meats),
  Grocery('egg', 'Eggs', 1, 0xFFFFE9C9, _dairy),
  Grocery('milk', 'Milk', 1, 0xFFDDEBFA, _dairy),
  Grocery('butter', 'Butter', 1, 0xFFFFE58A, _dairy),
  Grocery('cheese', 'Cheese', 2, 0xFFFFC94D, _dairy),
  Grocery('cream', 'Cream', 2, 0xFFFFF7EC, _dairy),
  Grocery('choco', 'Chocolate', 2, 0xFF7A4B30, _sweets),
  Grocery('sugar', 'Sugar', 1, 0xFFFFFFFF, _sweets),
  Grocery('honey', 'Honey', 2, 0xFFF2A93B, _sweets),
  Grocery('vanilla', 'Vanilla ice cream', 2, 0xFFFFF3DC, _sweets),
];

Grocery groceryById(String id) => groceries.firstWhere((g) => g.id == id);

/// Something to cook at home, out of the pantry.
class Recipe {
  const Recipe(this.id, this.name, this.needs, this.dish);
  final String id, name;
  final List<String> needs;

  /// The food model that lands on the table.
  final String dish;
}

const recipes = [
  Recipe('omelette', 'Heart omelette', ['egg', 'milk'], 'omelette'),
  Recipe('onigiri', 'Onigiri for two', ['rice', 'fish'], 'onigiri'),
  Recipe('pancakes', 'Pancake tower', ['flour', 'egg', 'milk'], 'pancakes'),
  Recipe('salad', 'Garden salad', ['greens', 'tomato', 'carrot'], 'salad'),
  Recipe('pasta', 'Tomato noodles', ['noodles', 'tomato', 'cheese'], 'pasta'),
  Recipe('curry', 'Cosy curry', ['rice', 'chicken', 'carrot'], 'curry'),
  Recipe('soup', 'Chicken noodle soup', [
    'noodles',
    'chicken',
    'greens',
  ], 'ramen'),
  Recipe('cake', 'Strawberry cake', [
    'flour',
    'egg',
    'milk',
    'berries',
  ], 'cake'),
  Recipe('brownies', 'Brownies', ['flour', 'egg', 'choco'], 'brownies'),
  Recipe('friedrice', 'Fried rice', ['rice', 'egg', 'carrot'], 'friedrice'),
  Recipe('omurice', 'Omurice with a smile', [
    'rice',
    'egg',
    'tomato',
    'chicken',
  ], 'omurice'),
  Recipe('burgers', 'Burgers', ['bread', 'beef', 'cheese'], 'burgers'),
  Recipe('pizza', 'Homemade pizza', ['flour', 'tomato', 'cheese'], 'pizza'),
  Recipe('spaghetti', 'Spaghetti and meatballs', [
    'spaghetti',
    'beef',
    'tomato',
  ], 'spaghetti'),
  Recipe('carbonara', 'Carbonara', [
    'spaghetti',
    'egg',
    'pork',
    'cheese',
  ], 'carbonara'),
  Recipe('tacotable', 'Taco night', [
    'tortilla',
    'beef',
    'greens',
    'tomato',
  ], 'tacotable'),
  Recipe('sandwich', 'Club sandwiches', [
    'bread',
    'chicken',
    'tomato',
    'greens',
  ], 'sandwich'),
  Recipe('grilledcheese', 'Grilled cheese', [
    'bread',
    'cheese',
    'butter',
  ], 'grilledcheese'),
  Recipe('steak', 'Steak and potatoes', ['beef', 'potato', 'butter'], 'steak'),
  Recipe('roast', 'Roast chicken', ['chicken', 'potato', 'carrot'], 'roast'),
  Recipe('salmonplate', 'Salmon with lemon', [
    'salmon',
    'lemon',
    'broccoli',
  ], 'salmonplate'),
  Recipe('adobo', 'Adobo and rice', ['chicken', 'soy', 'rice'], 'adobo'),
  Recipe('stirfry', 'Tofu stir-fry', [
    'tofu',
    'broccoli',
    'soy',
    'carrot',
  ], 'stirfry'),
  Recipe('homeroll', 'Sushi rolls at home', [
    'rice',
    'nori',
    'tuna',
    'cucumber',
  ], 'cucumberroll'),
  Recipe('prawncurry', 'Prawn coconut curry', [
    'prawn',
    'coconut',
    'curryroux',
    'rice',
  ], 'prawncurry'),
  Recipe('cornsoup', 'Corn soup', ['corn', 'milk', 'butter'], 'cornsoup'),
  Recipe('mushroomsoup', 'Mushroom soup', [
    'mushroom',
    'cream',
    'onion',
  ], 'mushroomsoup'),
  Recipe('mash', 'Creamy mash', ['potato', 'butter', 'milk'], 'mash'),
  Recipe('avotoast', 'Avocado toast', ['bread', 'avocado', 'egg'], 'avotoast'),
  Recipe('frenchtoast', 'French toast', [
    'bread',
    'egg',
    'milk',
    'honey',
  ], 'frenchtoast'),
  Recipe('applepie', 'Apple pie', [
    'flour',
    'apple',
    'butter',
    'sugar',
  ], 'applepie'),
  Recipe('cookieplate', 'Chocolate chip cookies', [
    'flour',
    'butter',
    'choco',
    'sugar',
  ], 'cookieplate'),
  Recipe('cupcakes', 'Blueberry cupcakes', [
    'flour',
    'egg',
    'blueberry',
    'sugar',
  ], 'cupcakes'),
  Recipe('split', 'Banana split', ['banana', 'vanilla', 'choco'], 'split'),
  Recipe('fruitsalad', 'Fruit salad', [
    'apple',
    'orange',
    'berries',
    'banana',
  ], 'fruitsalad'),
  Recipe('smoothies', 'Mango smoothies', [
    'mango',
    'milk',
    'honey',
  ], 'smoothies'),
  Recipe('lemonades', 'Pink lemonade', [
    'lemon',
    'sugar',
    'berries',
  ], 'lemonades'),
  Recipe('homecocoa', 'Cocoa by the window', [
    'milk',
    'choco',
    'cream',
  ], 'homecocoa'),
];

/// Something on a menu. A [seated] dish is brought to a table and is always for
/// two. Anything else is held in the hand, for one or for two.
class Dish {
  const Dish(
    this.id,
    this.name,
    this.about,
    this.price, {
    this.group = '',
    this.seated = false,
    this.drink = false,
  });
  final String id, name, about;

  /// For one, or for the whole plate of a [seated] dish.
  final int price;
  final String group;
  final bool seated, drink;

  /// Two of them are one coin less than twice one.
  int priceFor({required bool two}) => seated || !two ? price : price * 2 - 1;
}

const _nigiri = 'Nigiri', _rolls = 'Rolls', _noodles = 'Noodles';
const _hot = 'Hot dishes', _dessert = 'Sweet', _tea = 'Drinks';

Dish _table(String id, String name, String about, int price, String group) =>
    Dish(
      id,
      name,
      about,
      price,
      group: group,
      seated: true,
      drink: group == _tea,
    );

final hiromitsuMenu = <Dish>[
  _table(
    'sushi',
    'Sushi for two',
    'Twelve pieces, made in front of you',
    14,
    _nigiri,
  ),
  _table('nsalmon', 'Salmon nigiri', 'Soft as a secret', 8, _nigiri),
  _table('ntuna', 'Tuna nigiri', 'Deep red, cut thick', 9, _nigiri),
  _table('nprawn', 'Prawn nigiri', 'Sweet, with the tail on', 8, _nigiri),
  _table('neel', 'Eel nigiri', 'Grilled and glazed', 10, _nigiri),
  _table('ntamago', 'Tamago nigiri', 'Sweet egg with a nori belt', 6, _nigiri),
  _table('nscallop', 'Scallop nigiri', 'A little lemon on top', 10, _nigiri),
  _table('noctopus', 'Octopus nigiri', 'With some bite to it', 8, _nigiri),
  _table('gsalmon', 'Salmon roe gunkan', 'Tiny orange lanterns', 11, _nigiri),
  _table('gurchin', 'Sea urchin gunkan', 'Tastes like the sea', 13, _nigiri),
  _table('california', 'California roll', 'Crab, avocado, sesame', 8, _rolls),
  _table('salmonroll', 'Salmon avocado roll', 'The safe choice', 8, _rolls),
  _table('spicytuna', 'Spicy tuna roll', 'It bites back', 9, _rolls),
  _table('cucumberroll', 'Cucumber roll', 'Cool and crisp', 5, _rolls),
  _table('rainbow', 'Rainbow roll', 'A different fish on each', 12, _rolls),
  _table('dragon', 'Dragon roll', 'Avocado scales, eel inside', 12, _rolls),
  _table(
    'prawnroll',
    'Crunchy prawn roll',
    'Tempura in the middle',
    10,
    _rolls,
  ),
  _table('futomaki', 'Futomaki', 'Very big. Two hands', 9, _rolls),
  _table('temaki', 'Temaki hand rolls', 'Sushi, but a cone', 9, _rolls),
  _table(
    'ramen',
    'Hiromitsu ramen',
    'Two bowls, one secret broth',
    12,
    _noodles,
  ),
  _table('misoramen', 'Miso ramen', 'With corn and butter', 12, _noodles),
  _table('spicyramen', 'Fire ramen', 'The chef will watch you', 12, _noodles),
  _table('udon', 'Udon', 'Fat noodles, clear soup', 10, _noodles),
  _table('soba', 'Cold soba', 'On a bamboo tray, with dip', 9, _noodles),
  _table('yakisoba', 'Yakisoba', 'Fried, with ginger on top', 9, _noodles),
  _table('tempura', 'Tempura set', 'Crisp prawns and vegetables', 11, _hot),
  _table('gyoza', 'Gyoza', 'Eight, and nobody shares fairly', 7, _hot),
  _table('takoyaki', 'Takoyaki', 'Lava inside. Wait a moment', 7, _hot),
  _table('okonomiyaki', 'Okonomiyaki', 'A pancake with opinions', 10, _hot),
  _table('katsu', 'Katsu curry', 'Crunch, rice and gravy', 12, _hot),
  _table('gyudon', 'Gyudon', 'Beef over rice, twice', 11, _hot),
  _table('yakitori', 'Yakitori', 'Chicken from the coals', 8, _hot),
  _table('karaage', 'Karaage', 'Fried chicken, very serious', 8, _hot),
  _table('teriyaki', 'Teriyaki salmon', 'Shiny and sticky', 12, _hot),
  _table('bento', 'Bento for two', 'Nine little rooms of food', 13, _hot),
  _table('hotpot', 'Sukiyaki hot pot', 'Cooks while you talk', 15, _hot),
  _table('miso', 'Miso soup', 'Two small bowls of calm', 4, _hot),
  _table('edamame', 'Edamame', 'Impossible to stop', 3, _hot),
  _table('mochi', 'Mochi trio', 'Matcha, sesame and strawberry', 5, _dessert),
  _table('dango', 'Dango', 'Pink, white and green', 5, _dessert),
  _table('taiyaki', 'Taiyaki', 'Fish outside, custard inside', 5, _dessert),
  _table('dorayaki', 'Dorayaki', 'Two pancakes hugging', 5, _dessert),
  _table(
    'matchacake',
    'Matcha roll cake',
    'Green, and proud of it',
    6,
    _dessert,
  ),
  _table('mochiice', 'Mochi ice cream', 'Cold and chewy', 6, _dessert),
  _table('matcha', 'Matcha for two', 'Whisked by the chef', 4, _tea),
  _table('greentea', 'Green tea', 'The pot stays on the table', 3, _tea),
  _table('ramune', 'Ramune', 'With the marble in the neck', 4, _tea),
  _table('yuzu', 'Yuzu soda', 'Sour, then sweet', 4, _tea),
];

const _coffee = 'Hot drinks', _cold = 'Cold drinks', _oven = 'From the oven';
const _plate = 'At the table';

const cafeMenu = <Dish>[
  Dish(
    'latte',
    'Heart latte',
    'Miko draws the heart',
    2,
    group: _coffee,
    drink: true,
  ),
  Dish(
    'cappuccino',
    'Cappuccino',
    'Mostly foam, and happy',
    2,
    group: _coffee,
    drink: true,
  ),
  Dish(
    'mocha',
    'Mocha',
    'Coffee that wants to be cake',
    3,
    group: _coffee,
    drink: true,
  ),
  Dish(
    'cocoa',
    'Hot cocoa',
    'With far too many marshmallows',
    2,
    group: _coffee,
    drink: true,
  ),
  Dish(
    'matchalatte',
    'Matcha latte',
    'Green and creamy',
    3,
    group: _coffee,
    drink: true,
  ),
  Dish('chai', 'Chai', 'Smells like a blanket', 2, group: _coffee, drink: true),
  Dish(
    'icedcoffee',
    'Iced coffee',
    'Clinks when you walk',
    2,
    group: _cold,
    drink: true,
  ),
  Dish(
    'berrymilk',
    'Strawberry milk',
    'Pink all the way down',
    3,
    group: _cold,
    drink: true,
  ),
  Dish(
    'peachtea',
    'Peach iced tea',
    'Tastes like June',
    2,
    group: _cold,
    drink: true,
  ),
  Dish(
    'milkshake',
    'Vanilla milkshake',
    'Needs a strong straw',
    3,
    group: _cold,
    drink: true,
  ),
  Dish('croissant', 'Croissant', 'Straight from the oven', 3, group: _oven),
  Dish(
    'cinnamon',
    'Cinnamon roll',
    'The middle is the best bit',
    3,
    group: _oven,
  ),
  Dish('muffin', 'Blueberry muffin', 'Mostly the top', 3, group: _oven),
  Dish('donut', 'Pink donut', 'With sprinkles', 2, group: _oven),
  Dish('cookie', 'Giant cookie', 'As big as a face', 2, group: _oven),
  Dish('bagel', 'Bagel', 'Cream cheese, no hurry', 3, group: _oven),
  Dish('toastie', 'Cheese toastie', 'Pull it apart slowly', 3, group: _oven),
  Dish(
    'waffle',
    'Waffle to share',
    'One plate, two forks',
    7,
    group: _plate,
    seated: true,
  ),
  Dish(
    'parfait',
    'Berry parfait',
    'Tall, pink and wobbly',
    6,
    group: _plate,
    seated: true,
  ),
  Dish(
    'stack',
    'Souffle pancakes',
    'They wobble when you laugh',
    8,
    group: _plate,
    seated: true,
  ),
  Dish(
    'cheesecake',
    'Cheesecake',
    'One slice, no fighting',
    6,
    group: _plate,
    seated: true,
  ),
  Dish(
    'tiramisu',
    'Tiramisu',
    'It means pick me up',
    7,
    group: _plate,
    seated: true,
  ),
  Dish(
    'shortcake',
    'Strawberry shortcake',
    'Who gets the berry?',
    7,
    group: _plate,
    seated: true,
  ),
  Dish(
    'brunch',
    'Sunny brunch',
    'Eggs, toast and everything',
    9,
    group: _plate,
    seated: true,
  ),
];

const _bitesG = 'Bites', _sips = 'Drinks';

/// The food stall in the mall.
const snackMenu = <Dish>[
  Dish('burger', 'Cheeseburger', 'Squish it first', 4, group: _bitesG),
  Dish('fries', 'French fries', 'Share, or say you will', 2, group: _bitesG),
  Dish('hotdog', 'Hot dog', 'Mustard on yours', 3, group: _bitesG),
  Dish('pizzaslice', 'Pizza slice', 'Fold it like a local', 3, group: _bitesG),
  Dish('taco', 'Taco', 'Lean forward', 3, group: _bitesG),
  Dish(
    'nuggets',
    'Chicken nuggets',
    'Nine. It is always nine',
    3,
    group: _bitesG,
  ),
  Dish('nachos', 'Nachos', 'With the good cheese', 3, group: _bitesG),
  Dish('wrap', 'Chicken wrap', 'A blanket for salad', 3, group: _bitesG),
  Dish('onionrings', 'Onion rings', 'One could be a ring', 2, group: _bitesG),
  Dish('soda', 'Soda', 'The big cup', 2, group: _sips, drink: true),
  Dish(
    'cola',
    'Cola float',
    'With ice cream on top',
    3,
    group: _sips,
    drink: true,
  ),
  Dish(
    'orangejuice',
    'Orange juice',
    'Three oranges, one cup',
    2,
    group: _sips,
    drink: true,
  ),
];

const _cones = 'Cones', _cups = 'Cups and sticks';

/// The ice cream cart.
const iceMenu = <Dish>[
  Dish('icecream', 'Double scoop', 'Strawberry on vanilla', 3, group: _cones),
  Dish('icevanilla', 'Vanilla cone', 'Never wrong', 2, group: _cones),
  Dish('iceberry', 'Strawberry cone', 'With real bits', 2, group: _cones),
  Dish('icechoco', 'Chocolate cone', 'Dark and serious', 2, group: _cones),
  Dish('icemint', 'Mint chip cone', 'Fresh, with crunch', 2, group: _cones),
  Dish('icematcha', 'Matcha cone', 'For grown-ups', 2, group: _cones),
  Dish('icemango', 'Mango cone', 'Summer in a cone', 2, group: _cones),
  Dish('iceube', 'Ube cone', 'Very, very purple', 2, group: _cones),
  Dish(
    'icerainbow',
    'Rainbow tower',
    'Four scoops. Good luck',
    4,
    group: _cones,
  ),
  Dish('softserve', 'Soft serve', 'A perfect swirl', 2, group: _cones),
  Dish('sundae', 'Sundae', 'Fudge, cream, one cherry', 4, group: _cups),
  Dish('halohalo', 'Halo-halo', 'Everything, over ice', 4, group: _cups),
  Dish('popsicle', 'Rainbow popsicle', 'It will drip', 2, group: _cups),
  Dish('melonpop', 'Melon bar', 'Looks like a melon slice', 2, group: _cups),
  Dish('icesandwich', 'Ice cream sandwich', 'Eat it fast', 3, group: _cups),
];

const _floss = 'Candy floss', _sweet = 'Sweets';

/// The candy stall.
const candyMenu = <Dish>[
  Dish('candy', 'Pink candy floss', 'Bigger than your head', 2, group: _floss),
  Dish(
    'candyblue',
    'Blue candy floss',
    'Turns your tongue blue',
    2,
    group: _floss,
  ),
  Dish(
    'candyrainbow',
    'Rainbow candy floss',
    'All of them at once',
    3,
    group: _floss,
  ),
  Dish('lollipop', 'Giant lollipop', 'Lasts until Thursday', 2, group: _sweet),
  Dish('candyapple', 'Candy apple', 'Healthy, in a way', 3, group: _sweet),
  Dish('chocobanana', 'Chocolate banana', 'With sprinkles', 3, group: _sweet),
  Dish(
    'marshmallows',
    'Marshmallow stick',
    'Lightly toasted',
    2,
    group: _sweet,
  ),
  Dish(
    'gummies',
    'Bag of gummy bears',
    'The red ones go first',
    2,
    group: _sweet,
  ),
  Dish(
    'strawstick',
    'Sugared strawberries',
    'They crack when you bite',
    3,
    group: _sweet,
  ),
];

const _corn = 'Popcorn';

/// The popcorn stand at the cinema.
const popcornMenu = <Dish>[
  Dish('popcorn', 'Butter popcorn', 'The big bucket', 3, group: _corn),
  Dish('popcaramel', 'Caramel popcorn', 'Sticky fingers', 3, group: _corn),
  Dish('popcheese', 'Cheese popcorn', 'Bright orange', 3, group: _corn),
  Dish('poprainbow', 'Rainbow popcorn', 'Tastes like colours', 3, group: _corn),
  Dish(
    'bignachos',
    'Cinema nachos',
    'Crunch in the quiet parts',
    3,
    group: _bitesG,
  ),
  Dish('pretzelbites', 'Pretzel bites', 'With cheese dip', 3, group: _bitesG),
  Dish(
    'lemonsoda',
    'Lemon soda',
    'Too big for the holder',
    2,
    group: _sips,
    drink: true,
  ),
  Dish('slush', 'Blue slush', 'Mind your head', 2, group: _sips, drink: true),
];

/// Fried and sugared, at the fair and in town.
const churroMenu = <Dish>[
  Dish('churro', 'Churro', 'Rolled in cinnamon sugar', 2),
  Dish('chocochurro', 'Chocolate churro', 'Dipped, twice', 3),
  Dish('pretzel', 'Soft pretzel', 'A knot with salt', 2),
  Dish('corndog', 'Corn dog', 'Lunch on a stick', 3),
  Dish('funnel', 'Funnel cake', 'A cloud of sugar', 3),
  Dish('wafflestick', 'Waffle stick', 'With chocolate on it', 3),
  Dish('crepe', 'Strawberry crepe', 'A paper cone of cream', 3),
];

/// Cold things with straws.
const drinkMenu = <Dish>[
  Dish('bubbletea', 'Milk bubble tea', 'Mind the pearls', 3, drink: true),
  Dish('tarotea', 'Taro bubble tea', 'Purple and proud', 3, drink: true),
  Dish('mangoshake', 'Mango shake', 'Thick enough to stand in', 3, drink: true),
  Dish('lemonade', 'Lemonade', 'Squeezed while you wait', 2, drink: true),
  Dish('melonsoda', 'Melon soda', 'Green, with a scoop', 3, drink: true),
  Dish('strawshake', 'Strawberry shake', 'With whipped cream', 3, drink: true),
  Dish('cococup', 'Fresh coconut', 'With a tiny umbrella', 3, drink: true),
];

/// Off the coals.
const grillMenu = <Dish>[
  Dish('skewer', 'Beef skewer', 'Straight off the fire', 3),
  Dish('chickenstick', 'Chicken skewer', 'Sweet and smoky', 3),
  Dish('corncob', 'Grilled corn', 'Butter down your chin', 2),
  Dish('squid', 'Grilled squid', 'A stick with arms', 3),
  Dish('sausage', 'Spiral sausage', 'Longer than it looks', 3),
  Dish('fishstick', 'Grilled fish', 'Caught this morning', 3),
  Dish('sweetpotato', 'Baked sweet potato', 'Warms both hands', 2),
];

/// Every menu in town.
final menus = <List<Dish>>[
  hiromitsuMenu,
  cafeMenu,
  snackMenu,
  iceMenu,
  candyMenu,
  popcornMenu,
  churroMenu,
  drinkMenu,
  grillMenu,
];

final _byId = {
  for (final m in menus)
    for (final d in m) d.id: d,
};

Dish? dishById(String id) => _byId[id];

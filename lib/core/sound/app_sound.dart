/// Every sound of the app: what it says and where it is heard (DESIGN.md, "Движение, вибро и звук").
/// What a sound is made of and how loud it is: `SCORE` in `tool/build_sounds.py`, which writes the
/// files; `tool/check_sounds.py` fails when the two lists differ.
///
/// The language of the set: up is good, on, came; down is gone, off, removed; two equal hits say
/// "look here". The more often a sound is heard, the shorter and quieter it is.
enum AppSound {
  // Touches: heard only when all sounds are on.

  /// An option is chosen: a segment, a folder tab, a chip, a day, a list item, a section.
  tap('tap', variants: 3),

  /// A sheet, a menu, a popover or the confirmation window opens.
  open('open'),

  /// The same is dismissed without a choice (the "×", a swipe, a tap outside, "back", "Cancel").
  close('close'),

  /// One step up: "+", the next month or period.
  up('up', variants: 3),

  /// One step down: "−", the previous month or period.
  down('down', variants: 3),

  /// A switch or a day of the week is turned on; the mark "present".
  on('on', variants: 3),

  /// A switch or a day of the week is turned off; the mark "excused".
  off('off', variants: 3),

  /// The mark "late".
  late('late', variants: 3),

  /// The mark "absent".
  absent('absent', variants: 3),

  // Results and moments: also heard at "only important".

  /// Saved, created, sent, approved.
  success('success', important: true),

  /// Deleted, cancelled, taken out, given back; signed out.
  removed('removed', important: true),

  /// It did not work: the server or the phone refused.
  error('error', important: true),

  /// Look here: an empty field, a center that is read-only, marks that wait for the network.
  warning('warning', important: true),

  /// The lesson is done: everybody is marked, or lessons are marked as held.
  lesson('lesson', important: true),

  /// A payment or an income is in.
  moneyIn('money_in', important: true),

  /// Money went out: a refund, an expense, a salary.
  moneyOut('money_out', important: true),

  /// Signed in.
  welcome('welcome', important: true),

  /// The network is gone.
  offline('offline', important: true),

  /// The network is back.
  online('online', important: true);

  const AppSound(this._name, {this.variants = 1, this.important = false});

  final String _name;

  /// Near twins of one sound: twenty equal ones in a row rattle.
  final int variants;

  /// A result, not a touch: kept at `SoundLevel.important` and never cut by a touch.
  final bool important;

  /// The asset of every variant.
  List<String> get assets => variants == 1
      ? ['assets/sounds/$_name.wav']
      : [for (var k = 1; k <= variants; k++) 'assets/sounds/${_name}_$k.wav'];
}

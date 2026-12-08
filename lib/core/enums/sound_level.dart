/// How much the app sounds (profile, "Sounds"; DESIGN.md, "Движение, вибро и звук").
enum SoundLevel {
  /// Every sound: results, windows, choices, attendance, steps.
  all,

  /// Only what matters without looking: the result of an action, the network, signing in and out.
  /// For a mentor in class.
  important,

  /// Silent.
  off,
}

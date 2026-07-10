/// Built-in ways for user input to drive Lottie progress.
///
/// When an interaction is provided, the animation progress is controlled by the
/// selected input and no external animation controller is needed.
enum Interaction {
  /// Maps pointer position across the widget to animation progress.
  drag,

  /// Maps the nearest ancestor scrollable's position to animation progress.
  scroll,

  /// Maps horizontal swipe position to animation progress and settles on end.
  swipe,

  /// Maps pinch scale changes to animation progress.
  pinch,
}

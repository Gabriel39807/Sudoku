/// Why a game was lost.
enum DefeatReason {
  /// Too many mistakes (or the first one on a perfect boss).
  mistakes,

  /// The countdown of a time attack boss ran out.
  timeUp,
}

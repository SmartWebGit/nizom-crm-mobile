/// Kind of a line in a student's wallet history, read from its stable `typeKey`
/// (`nizom-docs/api/wallet.md` §4). The localized `type` of the server is only a caption.
enum WalletOperation {
  /// Money paid in at the cash desk (`TopUp`).
  topUp,

  /// Money given back to the client (`Withdraw`).
  withdraw,

  /// A month of study paid from the wallet (`MonthlyCharge`, `ClusterMonthlyCharge`).
  monthlyCharge,

  /// A discount set or taken back on a paid month (`Discount`, `ClusterDiscount`).
  discount,

  /// A correction by hand (`Adjustment`).
  adjustment,

  /// Service line that keeps the wallet balance at zero when a revoked discount exceeds it
  /// (`BalanceClamp`). Cannot be cancelled on its own.
  balanceClamp,

  /// The cash desk cancelled another operation (`AntiGravity…`).
  reversal,

  /// A key this app does not know yet: the server's own caption is shown.
  other;

  /// Whether the cash desk may cancel this line (`nizom-docs/api/wallet.md` §3): discount lines,
  /// balance clamps and cancellations themselves are never offered for cancellation.
  bool get canBeReversed =>
      this != discount && this != balanceClamp && this != reversal;

  static WalletOperation fromKey(String? key) {
    if (key == null) return other;
    if (key.startsWith('AntiGravity')) return reversal;
    return switch (key) {
      'TopUp' => topUp,
      'Withdraw' => withdraw,
      'MonthlyCharge' || 'ClusterMonthlyCharge' => monthlyCharge,
      'Discount' || 'ClusterDiscount' => discount,
      'Adjustment' => adjustment,
      'BalanceClamp' => balanceClamp,
      _ => other,
    };
  }
}

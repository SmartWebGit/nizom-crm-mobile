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

  /// A correction by hand (`Adjustment`) or the service line that keeps the balance at zero
  /// (`BalanceClamp`).
  adjustment,

  /// The cash desk cancelled another operation (`AntiGravity…`).
  reversal,

  /// A key this app does not know yet: the server's own caption is shown.
  other;

  static WalletOperation fromKey(String? key) {
    if (key == null) return other;
    if (key.startsWith('AntiGravity')) return reversal;
    return switch (key) {
      'TopUp' => topUp,
      'Withdraw' => withdraw,
      'MonthlyCharge' || 'ClusterMonthlyCharge' => monthlyCharge,
      'Discount' || 'ClusterDiscount' => discount,
      'Adjustment' || 'BalanceClamp' => adjustment,
      _ => other,
    };
  }
}

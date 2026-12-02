/// What a picker sheet closes with: the picked value, which may be "nothing" (`null`). The wrapper
/// tells that apart from closing the sheet without a choice, which returns `null` itself.
class SheetChoice<T> {
  const SheetChoice(this.value);

  final T? value;
}

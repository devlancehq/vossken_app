/// What to keep of an item and its conflict copy.
enum ConflictChoice {
  /// The item as it is. The copy is deleted.
  current,

  /// The copy, in place of the item.
  other,

  /// Both, as separate items.
  both,
}

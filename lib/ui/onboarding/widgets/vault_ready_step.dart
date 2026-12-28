/// Something that was done while the vault was made.
class VaultReadyStep {
  const VaultReadyStep(this.text, {this.isComplete = true});

  final String text;

  /// False if the user should look at it again.
  final bool isComplete;
}

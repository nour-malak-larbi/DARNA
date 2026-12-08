/// The household services Darna tracks bills for.
///
/// Lives in core/constants (not in a widget file) so data models can use it
/// without depending on the UI.
enum DarnaServiceType {
  electricity,
  water,
  gas,
  rent,
  housingInstallments,
}

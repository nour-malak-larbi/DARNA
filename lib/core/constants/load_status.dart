/// Where a Cubit is in loading its data.
enum LoadStatus {
  /// Nothing requested yet.
  initial,

  /// First load in progress.
  loading,

  /// Data is ready.
  loaded,

  /// The last load or save failed; see the state's `error`.
  failure;

  bool get isLoaded => this == LoadStatus.loaded;
}

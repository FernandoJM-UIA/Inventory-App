class ProductState {
  final bool isLoading;
  final String? errorMessage;

  const ProductState({
    this.isLoading = false,
    this.errorMessage,
  });

  ProductState copyWith({
    bool? isLoading,
    String? errorMessage,
  }) {
    return ProductState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}

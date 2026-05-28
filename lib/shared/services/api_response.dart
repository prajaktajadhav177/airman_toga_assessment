class ApiResponse<T> {
  final T? data;
  final String? error;
  final bool isLoading;
  final bool isSuccess;

  const ApiResponse._({
    this.data,
    this.error,
    required this.isLoading,
    required this.isSuccess,
  });

  factory ApiResponse.loading() => const ApiResponse._(
        isLoading: true,
        isSuccess: false,
      );

  factory ApiResponse.success(T data) => ApiResponse._(
        data: data,
        isLoading: false,
        isSuccess: true,
      );

  factory ApiResponse.error(String message) => ApiResponse._(
        error: message,
        isLoading: false,
        isSuccess: false,
      );

  bool get hasError => error != null;
  bool get hasData => data != null;
}
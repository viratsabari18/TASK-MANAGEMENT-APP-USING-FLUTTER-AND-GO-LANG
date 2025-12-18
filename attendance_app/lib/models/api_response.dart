class ApiResponse<T> {
  final bool success;
  final String message;
  final T? data;

  ApiResponse({
    required this.success,
    required this.message,
    this.data,
  });

  factory ApiResponse.fromJson(
    Map<String, dynamic> json, 
    T Function(dynamic)? fromJson,
  ) {
    return ApiResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? json['error'] ?? 'Unknown error',
      data: fromJson != null && json['data'] != null 
          ? fromJson(json['data']) 
          : null,
    );
  }

  @override
  String toString() {
    return 'ApiResponse{success: $success, message: $message, data: $data}';
  }
}
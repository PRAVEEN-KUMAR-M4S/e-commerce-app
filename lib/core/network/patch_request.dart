import 'package:dio/dio.dart';
import 'package:grocery_app/core/network/dio_client.dart';
import 'package:grocery_app/core/network/request_handler.dart';

/// Sends a PATCH request and returns the decoded JSON.
///
/// Throws [ServerException] or [NetworkException].
Future<dynamic> patchRequest({
  required String url,
  Map<String, dynamic>? body,
  Map<String, dynamic>? queryParameters,
}) async {
  try {
    final response = await appDio.patch(
      url,
      data: body ?? const {},
      queryParameters: queryParameters,
    );
    return decodeBody(response.data);
  } on DioException catch (error) {
    handleDioException(error);
  }
}

// lib/data/remote/service/post_service.dart
import 'package:dio/dio.dart';
import '../dto/post_dto.dart';

// Errores de dominio tipados
sealed class AppError implements Exception {
  const AppError();
}

class NetworkError extends AppError {
  const NetworkError();
}

class UnauthorizedError extends AppError {
  const UnauthorizedError();
}

class NotFoundError extends AppError {
  final String resource;
  const NotFoundError(this.resource);
}

class ServerError extends AppError {
  final int code;
  const ServerError(this.code);
}

class UnknownError extends AppError {
  final String message;
  const UnknownError(this.message);
}

// Mapper de DioException a AppError
AppError mapDioError(DioException e) {
  switch (e.type) {
    case DioExceptionType.connectionError:
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.sendTimeout:
      return const NetworkError();
    case DioExceptionType.badResponse:
      return switch (e.response?.statusCode) {
        401 || 403 => const UnauthorizedError(),
        404 => const NotFoundError("Post"),
        final int c when c >= 500 => ServerError(c),
        _ => UnknownError(e.message ?? "Error desconocido"),
      };
    default:
      return UnknownError(e.message ?? "Error desconocido");
  }
}

// Servicio de posts
class PostService {
  final Dio _dio;
  PostService(this._dio);

  Future<List<PostDto>> fetchPosts({int page = 1, int limit = 15}) async {
    final response = await _dio.get(
      '/posts',
      queryParameters: {'_page': page, '_limit': limit},
    );
    final List data = response.data as List;
    return data
        .map((e) => PostDto.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}

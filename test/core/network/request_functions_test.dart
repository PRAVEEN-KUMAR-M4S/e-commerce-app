import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_app/core/error/exceptions.dart';
import 'package:grocery_app/core/network/delete_request.dart';
import 'package:grocery_app/core/network/dio_client.dart';
import 'package:grocery_app/core/network/get_request.dart';
import 'package:grocery_app/core/network/patch_request.dart';
import 'package:grocery_app/core/network/post_request.dart';
import 'package:grocery_app/core/network/put_request.dart';

/// A fake network adapter. It answers every request with [onFetch].
class FakeAdapter implements HttpClientAdapter {
  Future<ResponseBody> Function(RequestOptions options) onFetch =
      (options) async => jsonBody({'ok': true});

  RequestOptions? lastRequest;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    lastRequest = options;
    return onFetch(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody jsonBody(dynamic body, [int statusCode = 200]) {
  return ResponseBody.fromString(
    jsonEncode(body),
    statusCode,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

void main() {
  const base = 'http://localhost:8000/api/v1';
  late FakeAdapter adapter;
  String? token;

  setUp(() {
    token = null;
    tokenReader = () => token;
    adapter = FakeAdapter();
    appDio.httpClientAdapter = adapter;
  });

  test('getRequest sends GET with query parameters and returns the JSON',
      () async {
    adapter.onFetch = (options) async => jsonBody({'products': []});

    final result = await getRequest(
      url: '$base/products',
      queryParameters: {'search': 'rice'},
    );

    expect(adapter.lastRequest!.method, 'GET');
    expect(adapter.lastRequest!.uri.queryParameters['search'], 'rice');
    expect(result, {'products': []});
  });

  test('postRequest sends the JSON body and returns the JSON', () async {
    adapter.onFetch = (options) async => jsonBody({'access_token': 'abc'});

    final result = await postRequest(
      url: '$base/auth/login',
      body: {'email': 'a@b.com', 'password': 'secret123'},
    );

    expect(adapter.lastRequest!.method, 'POST');
    expect(adapter.lastRequest!.data, {
      'email': 'a@b.com',
      'password': 'secret123',
    });
    expect(result, {'access_token': 'abc'});
  });

  test('putRequest sends PUT with the body', () async {
    adapter.onFetch = (options) async => jsonBody({'ok': true});

    final result = await putRequest(
      url: '$base/products/1',
      body: {'price_paise': 5000},
    );

    expect(adapter.lastRequest!.method, 'PUT');
    expect(adapter.lastRequest!.data, {'price_paise': 5000});
    expect(result, {'ok': true});
  });

  test('patchRequest sends PATCH with the body', () async {
    adapter.onFetch = (options) async => jsonBody({'ok': true});

    final result = await patchRequest(
      url: '$base/cart/items/1',
      body: {'quantity': 2},
    );

    expect(adapter.lastRequest!.method, 'PATCH');
    expect(adapter.lastRequest!.data, {'quantity': 2});
    expect(result, {'ok': true});
  });

  test('deleteRequest sends DELETE and gives an empty map for 204', () async {
    adapter.onFetch = (options) async => ResponseBody.fromString('', 204);

    final result = await deleteRequest(url: '$base/cart/items/1');

    expect(adapter.lastRequest!.method, 'DELETE');
    expect(result, <String, dynamic>{});
  });

  test('adds the saved token as a Bearer header', () async {
    token = 'token123';

    await getRequest(url: '$base/auth/me');

    expect(adapter.lastRequest!.headers['Authorization'], 'Bearer token123');
  });

  test('sends no Authorization header when no token is saved', () async {
    await getRequest(url: '$base/products');

    expect(adapter.lastRequest!.headers['Authorization'], isNull);
  });

  test('401 gives ServerException with the server detail', () async {
    adapter.onFetch = (options) async =>
        jsonBody({'detail': 'Invalid email or password'}, 401);

    await expectLater(
      postRequest(url: '$base/auth/login', body: const {}),
      throwsA(
        isA<ServerException>()
            .having((error) => error.message, 'message',
                'Invalid email or password')
            .having((error) => error.statusCode, 'statusCode', 401),
      ),
    );
  });

  test('422 gives ServerException with the joined field errors', () async {
    adapter.onFetch = (options) async => jsonBody({
          'detail': [
            {'loc': ['body', 'password'], 'msg': 'Too short'},
            {'loc': ['body', 'email'], 'msg': 'Not an email'},
          ],
        }, 422);

    await expectLater(
      postRequest(url: '$base/auth/login', body: const {}),
      throwsA(
        isA<ServerException>()
            .having((error) => error.message, 'message', 'Too short, Not an email')
            .having((error) => error.statusCode, 'statusCode', 422),
      ),
    );
  });

  test('no connection gives NetworkException', () async {
    adapter.onFetch = (options) async => throw DioException.connectionError(
          requestOptions: options,
          reason: 'No internet',
        );

    await expectLater(
      getRequest(url: '$base/products'),
      throwsA(isA<NetworkException>()),
    );
  });

  test('timeout gives NetworkException', () async {
    adapter.onFetch = (options) async => throw DioException(
          requestOptions: options,
          type: DioExceptionType.receiveTimeout,
        );

    await expectLater(
      getRequest(url: '$base/products'),
      throwsA(isA<NetworkException>()),
    );
  });
}

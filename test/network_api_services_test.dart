import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:skilllink_worker/data/app_exceptions.dart';
import 'package:skilllink_worker/data/network/network_api_services.dart';
import 'package:skilllink_worker/res/app_url/app_url.dart';
import 'package:skilllink_worker/view_models/services/auth_service.dart';
import 'package:skilllink_worker/view_models/services/job_details_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const pathProvider = MethodChannel('plugins.flutter.io/path_provider');
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
        pathProvider,
        (call) async => Directory.systemTemp.path,
      );

  test('OTP send uses the public backend auth endpoint', () async {
    var called = false;
    final client = MockClient((request) async {
      called = true;
      expect(request.method, 'POST');
      expect(request.url.toString(), AppUrl.sendOtp);
      expect(request.headers.containsKey('Authorization'), isFalse);
      expect(jsonDecode(request.body), {'phone_number': '+919999999999'});
      return http.Response(jsonEncode({'message': 'OTP sent'}), 200);
    });
    final service = AuthService(
      apiServices: NetworkApiServices(client: client),
    );

    final response = await service.sendOtpApi({
      'phone_number': '+919999999999',
    });

    expect(called, isTrue);
    expect(response['message'], 'OTP sent');
    client.close();
  });

  test(
    'debug API logs show OTP response and redact phone and tokens',
    () async {
      final output = <String>[];
      final previousDebugPrint = debugPrint;
      debugPrint = (message, {wrapWidth}) => output.add(message ?? '');
      final client = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'message': 'OTP sent',
            'phone_number': '+919999999999',
            'otp': '654321',
            'access': 'access-secret',
            'refresh': 'refresh-secret',
          }),
          200,
        );
      });
      final service = AuthService(
        apiServices: NetworkApiServices(client: client),
      );

      try {
        await service.sendOtpApi({'phone_number': '+919999999999'});
      } finally {
        debugPrint = previousDebugPrint;
        client.close();
      }

      final logs = output.join('\n');
      expect(logs, contains('POST ${AppUrl.sendOtp}'));
      expect(logs, contains('"otp":"654321"'));
      expect(logs, contains('[REDACTED]'));
      expect(logs, isNot(contains('+919999999999')));
      expect(logs, isNot(contains('access-secret')));
      expect(logs, isNot(contains('refresh-secret')));
    },
  );

  test(
    'job contact and lifecycle services call dedicated worker endpoints',
    () async {
      final paths = <String>[];
      final client = MockClient((request) async {
        paths.add('${request.method} ${request.url.path}');
        return http.Response(jsonEncode({'id': 25, 'status': 'assigned'}), 200);
      });
      final service = JobDetailsService(
        apiServices: NetworkApiServices(client: client),
      );

      await service.contactCustomerApi(25);
      await service.onTheWayApi(25);
      await service.arrivedApi(25);
      await service.verifyStartOtpApi(25, '123456');
      await service.completeWorkApi(25, 'Repaired and tested');

      expect(paths, [
        'POST /api/services/requests/25/contacted/',
        'POST /api/services/requests/25/on-the-way/',
        'POST /api/services/requests/25/arrived/',
        'POST /api/services/requests/25/start/',
        'POST /api/services/requests/25/complete-work/',
      ]);
      client.close();
    },
  );

  test('API validation and lifecycle conflicts remain visible to the UI', () {
    expect(
      () => returnResponse(
        http.Response('{"error":"Incorrect start code."}', 400),
      ),
      throwsA(
        isA<FetchDataException>().having(
          (error) => error.toString(),
          'message',
          contains('Incorrect start code'),
        ),
      ),
    );
    expect(
      () =>
          returnResponse(http.Response('{"error":"Start code expired."}', 409)),
      throwsA(
        isA<FetchDataException>().having(
          (error) => error.toString(),
          'message',
          contains('Start code expired'),
        ),
      ),
    );
  });
}

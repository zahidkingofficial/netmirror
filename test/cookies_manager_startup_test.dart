import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:netmirror/data/cookies_manager.dart';

void main() {
  test(
    'notifies startup failure when the initial session request fails',
    () async {
      var failureNotified = false;

      await http.runWithClient(
        () => CookiesManager.validate(
          onFailure: () {
            failureNotified = true;
          },
        ),
        () =>
            MockClient((_) async => http.Response('service unavailable', 503)),
      );

      expect(failureNotified, isTrue);
    },
  );
}

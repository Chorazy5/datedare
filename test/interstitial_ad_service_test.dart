import 'package:datedare/services/interstitial_ad_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'showThenNavigate wykonuje onDone od razu, gdy reklama niezaładowana',
    () {
      final service = InterstitialAdService();
      var done = false;

      // Bez loadAd() reklama nie jest gotowa — fallback musi od razu nawigować.
      expect(service.isReady, isFalse);
      service.showThenNavigate(() => done = true);

      expect(done, isTrue);
    },
  );
}

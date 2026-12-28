import 'package:bakko_mobile/core/lifecycle/foreground_poller.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('s\'arrête en arrière-plan, repart au retour, ne se chevauche pas', (tester) async {
    void go(AppLifecycleState s) => tester.binding.handleAppLifecycleStateChanged(s);
    go(AppLifecycleState.resumed);
    var ticks = 0;
    var running = 0;
    final poller = ForegroundPoller(() async {
      expectSync(++running, 1);
      ticks++;
      await Future<void>.delayed(const Duration(seconds: 1));
      running--;
      return const Duration(seconds: 10);
    });
    poller.start();
    expect(ticks, 1);
    poller.kick(); // pendant un passage : reporté, pas en parallèle
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(ticks, 2);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 10));
    expect(ticks, 3);

    go(AppLifecycleState.inactive);
    go(AppLifecycleState.hidden);
    go(AppLifecycleState.paused);
    await tester.pump(const Duration(minutes: 10));
    expect(ticks, 3);

    go(AppLifecycleState.hidden);
    go(AppLifecycleState.inactive);
    go(AppLifecycleState.resumed);
    expect(ticks, 4);

    poller.stop();
    await tester.pump(const Duration(minutes: 10));
    expect(ticks, 4);
  });
}

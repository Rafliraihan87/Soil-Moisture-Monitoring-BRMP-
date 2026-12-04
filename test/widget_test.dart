import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:citrisoil_app/main.dart';
import 'package:citrisoil_app/services/device_service.dart';

void main() {
  testWidgets('CitriSoilApp smoke test', (WidgetTester tester) async {
    final deviceService = DeviceService();

    await tester.pumpWidget(
      ChangeNotifierProvider<DeviceService>.value(
        value: deviceService,
        child: const CitriSoilApp(),
      ),
    );

    await tester.pump();

    expect(find.text('CitriSoil'), findsOneWidget);
    expect(find.text('Soil overview'), findsOneWidget);

    deviceService.dispose();
  });
}
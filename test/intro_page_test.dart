import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medical_app/pages/intro_page.dart';

void main() {
  testWidgets('intro screen shows the TimelyDose logo on the brand colour',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: IntroPage()));

    expect(find.byType(SvgPicture), findsOneWidget);

    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(scaffold.backgroundColor, const Color(0xFF53161D));
  });
}

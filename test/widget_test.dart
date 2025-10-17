import 'package:flutter/src/widgets/framework.dart';
import 'package:flutter_test/flutter_test.dart';
// เรียก main.dart ของแอป

void main() {
  testWidgets('ตรวจสอบว่าแอปแสดงข้อความ CET QUIZ 103', (WidgetTester tester) async {
    // สร้าง widget หลักของแอปขึ้นมาในสภาพแวดล้อมการทดสอบ
    await tester.pumpWidget(const CET103QuizApp() as Widget);

    // ตรวจสอบว่ามีข้อความ "CET QUIZ 103" แสดงอยู่ในจอ
    expect(find.text('CET QUIZ 103'), findsOneWidget);
  });
}

class CET103QuizApp {
  const CET103QuizApp();
}

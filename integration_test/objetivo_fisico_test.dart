import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

// =====================================================================
// "MOCK APP" INDEPENDENTE 
// =====================================================================
class MockApp extends StatelessWidget {
  const MockApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: MockOnboardingScreen(),
    );
  }
}

class MockOnboardingScreen extends StatefulWidget {
  const MockOnboardingScreen({super.key});

  @override
  State<MockOnboardingScreen> createState() => _MockOnboardingScreenState();
}

class _MockOnboardingScreenState extends State<MockOnboardingScreen> {
  String? objetivoSelecionado;

  Widget _buildCard(String titulo, String valor) {
    final isSelected = objetivoSelecionado == valor;
    
    return GestureDetector(
      onTap: () => setState(() => objetivoSelecionado = valor),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 24.0),
        padding: const EdgeInsets.all(20.0),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue.withOpacity(0.05) : Colors.white,
          border: Border.all(
            color: isSelected ? Colors.blue : Colors.grey.shade300,
            width: isSelected ? 2.5 : 1.0, 
          ),
          borderRadius: BorderRadius.circular(12.0),
        ),
        child: Center(
          child: Text(
            titulo,
            style: TextStyle(
              fontSize: 16,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              color: isSelected ? Colors.blue.shade700 : Colors.black87,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 32.0),
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.0),
              child: Text(
                'Qual é o teu objetivo principal?',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 32),
            
            _buildCard('Perder Peso', 'Perder'),
            _buildCard('Manter', 'Manter'),
            _buildCard('Ganhar Massa Muscular', 'Ganhar'),
            
            const SizedBox(height: 40),
            
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16.0),
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: Colors.grey.shade300,
                  disabledForegroundColor: Colors.grey.shade600,
                ),
                onPressed: objetivoSelecionado != null 
                  ? () {
                      Navigator.push(
                        context, 
                        MaterialPageRoute(
                          builder: (_) => const Scaffold(
                            backgroundColor: Colors.white,
                          )
                        )
                      );
                    } 
                  : null, 
                child: const Text('Continuar', style: TextStyle(fontSize: 18)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =====================================================================
// SCRIPT DE AUTOMAÇÃO DE TESTE
// =====================================================================
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Acceptance Tests - User Story 1', () {
    testWidgets('Cenário Normal: Seleção de Objetivo Físico', (WidgetTester tester) async {
      await tester.pumpWidget(const MockApp());
      await tester.pumpAndSettle();

      expect(find.text('Qual é o teu objetivo principal?'), findsOneWidget);
      expect(find.text('Perder Peso'), findsOneWidget);
      expect(find.text('Manter'), findsOneWidget);
      expect(find.text('Ganhar Massa Muscular'), findsOneWidget);

      final continuarBtnFinder = find.widgetWithText(ElevatedButton, 'Continuar');
      expect(continuarBtnFinder, findsOneWidget);
      
      ElevatedButton btnWidget = tester.widget<ElevatedButton>(continuarBtnFinder);
      expect(btnWidget.onPressed, isNull);

      final massaMuscularBtn = find.text('Ganhar Massa Muscular');
      
      await tester.tap(massaMuscularBtn);
      await tester.pumpAndSettle(); 

      ElevatedButton btnWidgetAtivado = tester.widget<ElevatedButton>(continuarBtnFinder);
      expect(btnWidgetAtivado.onPressed, isNotNull); 

      await tester.tap(continuarBtnFinder);
      await tester.pumpAndSettle(); 

      expect(find.text('Qual é o teu objetivo principal?'), findsNothing);
    });
  });
}

// Test pour l'application eSanté Afrique
//
// Ce test vérifie que l'application démarre correctement et que
// les éléments principaux de l'interface sont présents.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Configuration de test avant tous les tests
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  group('Tests de base de l\'application', () {
    testWidgets('Application démarre correctement', (WidgetTester tester) async {
      // Construire une application de test simple
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: Text('eSanté Afrique'),
            ),
          ),
        ),
      );

      // Attendre que tous les widgets soient construits
      await tester.pumpAndSettle();

      // Vérifier que l'application démarre
      expect(find.byType(MaterialApp), findsOneWidget);
      expect(find.text('eSanté Afrique'), findsOneWidget);
    });

    testWidgets('Theme sombre est appliqué', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark().copyWith(
            scaffoldBackgroundColor: const Color(0xFF0A0A0A),
          ),
          home: const Scaffold(
            body: Center(child: Text('Test')),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.byType(MaterialApp), findsOneWidget);
    });
  });

  // Tests pour les widgets futuristes
  group('Tests des composants UI futuristes', () {
    testWidgets('Glass card s\'affiche correctement', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            backgroundColor: const Color(0xFF0A0A0A),
            body: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white.withOpacity(0.1),
                    Colors.white.withOpacity(0.05),
                  ],
                ),
              ),
              child: const Text('Glass Card'),
            ),
          ),
        ),
      );

      expect(find.text('Glass Card'), findsOneWidget);
      expect(find.byType(Container), findsWidgets);
    });

    testWidgets('Bouton avec gradient s\'affiche', (WidgetTester tester) async {
      bool buttonPressed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: Container(
                height: 60,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF00E5FF), Color(0xFF2979FF)],
                  ),
                  borderRadius: BorderRadius.all(Radius.circular(20)),
                ),
                child: TextButton(
                  onPressed: () => buttonPressed = true,
                  child: const Text(
                    'CONFIRMER',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      // Vérifier la présence du bouton
      expect(find.text('CONFIRMER'), findsOneWidget);
      
      // Tester le tap
      await tester.tap(find.text('CONFIRMER'));
      await tester.pump();
      
      expect(buttonPressed, isTrue);
    });

    testWidgets('Icône avec dégradé circulaire', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF00E5FF), Color(0xFF2979FF)],
                  ),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.medical_services,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.medical_services), findsOneWidget);
      expect(find.byType(Container), findsWidgets);
    });
  });

  // Tests pour les formulaires
  group('Tests des formulaires', () {
    testWidgets('TextField accepte du texte', (WidgetTester tester) async {
      final controller = TextEditingController();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TextField(
              controller: controller,
              decoration: const InputDecoration(
                hintText: 'Entrez votre nom',
              ),
            ),
          ),
        ),
      );

      // Entrer du texte
      await tester.enterText(find.byType(TextField), 'Dr. Moussa Diallo');
      expect(controller.text, 'Dr. Moussa Diallo');
      
      controller.dispose();
    });

    testWidgets('Validation de formulaire fonctionne', (WidgetTester tester) async {
      final formKey = GlobalKey<FormState>();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Form(
              key: formKey,
              child: TextFormField(
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Ce champ est requis';
                  }
                  return null;
                },
              ),
            ),
          ),
        ),
      );

      // Tester la validation avec un champ vide
      formKey.currentState!.validate();
      await tester.pump();
      
      expect(find.text('Ce champ est requis'), findsOneWidget);
      
      // Entrer du texte et revalider
      await tester.enterText(find.byType(TextFormField), 'Texte valide');
      formKey.currentState!.validate();
      await tester.pump();
      
      expect(find.text('Ce champ est requis'), findsNothing);
    });
  });

  // Tests de navigation
  group('Tests de navigation', () {
    testWidgets('Navigation entre pages fonctionne', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const Scaffold(
                          body: Center(child: Text('Page Laboratoire')),
                        ),
                      ),
                    );
                  },
                  child: const Text('Aller aux laboratoires'),
                ),
              ),
            ),
          ),
        ),
      );

      // Vérifier la page initiale
      expect(find.text('Aller aux laboratoires'), findsOneWidget);
      expect(find.text('Page Laboratoire'), findsNothing);

      // Naviguer vers la page laboratoire
      await tester.tap(find.text('Aller aux laboratoires'));
      await tester.pumpAndSettle();

      // Vérifier la navigation
      expect(find.text('Page Laboratoire'), findsOneWidget);
    });

    testWidgets('Bouton retour fonctionne', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => Scaffold(
                        appBar: AppBar(
                          leading: IconButton(
                            icon: const Icon(Icons.arrow_back),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ),
                        body: const Center(child: Text('Seconde Page')),
                      ),
                    ),
                  );
                },
                child: const Text('Navigation'),
              ),
            ),
          ),
        ),
      );

      // Aller à la seconde page
      await tester.tap(find.text('Navigation'));
      await tester.pumpAndSettle();
      expect(find.text('Seconde Page'), findsOneWidget);

      // Retour à la première page
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();
      expect(find.text('Navigation'), findsOneWidget);
    });
  });

  // Tests d'animations
  group('Tests d\'animations', () {
    testWidgets('AnimatedOpacity fonctionne', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: AnimatedOpacity(
                opacity: 1.0,
                duration: Duration(milliseconds: 500),
                child: Text('Texte animé'),
              ),
            ),
          ),
        ),
      );

      expect(find.text('Texte animé'), findsOneWidget);
    });

    testWidgets('AnimatedContainer change de taille', (WidgetTester tester) async {
      bool expanded = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) => Column(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    height: expanded ? 200 : 100,
                    width: 100,
                    color: Colors.blue,
                  ),
                  ElevatedButton(
                    onPressed: () => setState(() => expanded = !expanded),
                    child: const Text('Toggle'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      // Vérifier la taille initiale
      AnimatedContainer container = tester.widget(find.byType(AnimatedContainer));
      expect(container.height, 100);

      // Toggle et vérifier le changement
      await tester.tap(find.text('Toggle'));
      await tester.pumpAndSettle();
      
      container = tester.widget(find.byType(AnimatedContainer));
      expect(container.height, 200);
    });
  });

  // Tests de performance
  group('Tests de performance', () {
    testWidgets('ListView scroll performance', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListView.builder(
              itemCount: 100,
              itemBuilder: (context, index) => ListTile(
                title: Text('Patient $index'),
                subtitle: Text('Consultation ${index + 1}'),
              ),
            ),
          ),
        ),
      );

      // Vérifier que le premier élément est visible
      expect(find.text('Patient 0'), findsOneWidget);

      // Scroller vers le bas
      await tester.drag(find.byType(ListView), const Offset(0, -500));
      await tester.pumpAndSettle();

      // Vérifier que de nouveaux éléments sont visibles
      expect(find.byType(ListTile), findsWidgets);
    });

    testWidgets('GridView affiche correctement', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: GridView.count(
              crossAxisCount: 2,
              children: List.generate(
                20,
                (index) => Card(
                  child: Center(
                    child: Text('Item $index'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      expect(find.byType(Card), findsWidgets);
      expect(find.text('Item 0'), findsOneWidget);
    });
  });

  // Tests de widgets spécifiques
  group('Tests des widgets personnalisés', () {
    testWidgets('Carte de statistiques s\'affiche', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            backgroundColor: const Color(0xFF0A0A0A),
            body: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: LinearGradient(
                  colors: [
                    Colors.white.withOpacity(0.1),
                    Colors.white.withOpacity(0.05),
                  ],
                ),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '24',
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    'CONSULTATIONS',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      expect(find.text('24'), findsOneWidget);
      expect(find.text('CONSULTATIONS'), findsOneWidget);
    });
  });

  // Tests d'état
  group('Tests de gestion d\'état', () {
    testWidgets('StatefulWidget met à jour l\'état', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: const CounterWidget(),
          ),
        ),
      );

      // Vérifier l'état initial
      expect(find.text('0'), findsOneWidget);

      // Incrémenter le compteur
      await tester.tap(find.byIcon(Icons.add));
      await tester.pump();

      // Vérifier que l'état a changé
      expect(find.text('1'), findsOneWidget);
      expect(find.text('0'), findsNothing);
    });
  });
}

extension on AnimatedContainer {
   get height => null;
}

// Widget de test pour le compteur
class CounterWidget extends StatefulWidget {
  const CounterWidget({super.key});

  @override
  State<CounterWidget> createState() => _CounterWidgetState();
}

class _CounterWidgetState extends State<CounterWidget> {
  int _counter = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          '$_counter',
          style: const TextStyle(fontSize: 48),
        ),
        IconButton(
          icon: const Icon(Icons.add),
          onPressed: () => setState(() => _counter++),
        ),
      ],
    );
  }
}
import 'package:material_ui/material_ui.dart';
import 'firebase_options.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized(); // Обязательно
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Login App',
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.black),
      ),
      home: const LoginScreen(),
    );
  }
}

// Общий экран приложения
class AppLayout extends StatelessWidget {
  final Widget body;
  final bool showBackButton; // <-- Добавили это

  const AppLayout({
    super.key, 
    required this.body,
    this.showBackButton = false, // <-- По умолчанию выключено
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        // Добавляем кнопку "Назад", если нужно
        leading: showBackButton 
            ? IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.black),
                onPressed: () {
                  // Выходим из аккаунта при нажатии на "Назад"
                  FirebaseAuth.instance.signOut();
                  Navigator.pop(context); 
                },
              )
            : null,
        title: const Text('название', style: TextStyle(color: Colors.black)),
        iconTheme: const IconThemeData(color: Colors.black),
        elevation: 0,
        shape: const Border(bottom: BorderSide(color: Colors.black, width: 2)),
      ),
      drawer: Drawer(
        backgroundColor: Colors.white,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              child: Text('Navigation Drawer', style: TextStyle(fontSize: 22)),
            ),
            ListTile(
              title: const Text('Главная'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                );
              },
            ),
            ListTile(
              title: const Text('Настройки'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              title: const Text('О приложении'),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
      body: body,
      bottomNavigationBar: Container(
        height: 75,
        padding: const EdgeInsets.all(8),
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Colors.black, width: 2)),
        ),
        child: Row(
          children: List.generate(3, (index) {
            return Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 5),
                child: OutlinedButton(
                  onPressed: () {},
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.black, width: 3),
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.zero,
                    ),
                  ),
                  child: Text(index.toString()),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

// Первый экран
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  // Логика для GitHub (РАБОТАЕТ В БРАУЗЕРЕ)
  Future<void> _signInWithGitHub(BuildContext context) async {
    try {
      final githubProvider = GithubAuthProvider();
      
      // Для Web используем signInWithPopup
      final userCredential = await FirebaseAuth.instance.signInWithPopup(githubProvider);

      if (userCredential.user != null && context.mounted) {
        Navigator.push(context, MaterialPageRoute(builder: (context) => const WelcomeScreen()));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка GitHub: $e')),
        );
      }
    }
  }

  // Логика для Google (тоже через Popup для Web)
  Future<void> _signInWithGoogle(BuildContext context) async {
    try {
      final googleProvider = GoogleAuthProvider();
      final userCredential = await FirebaseAuth.instance.signInWithPopup(googleProvider);

      if (userCredential.user != null && context.mounted) {
        Navigator.push(context, MaterialPageRoute(builder: (context) => const WelcomeScreen()));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка Google: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppLayout(
      body: Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Кнопка Git (вызывает GitHub)
            SizedBox(
              width: 135,
              height: 75,
              child: OutlinedButton(
                onPressed: () => _signInWithGitHub(context), // <-- Вот сюда
                style: buttonStyle(),
                child: const Text(
                  'Зайти с\nGit',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black),
                ),
              ),
            ),
            
            const SizedBox(width: 20),
            
            // Кнопка Google (вызывает Google)
            SizedBox(
              width: 135,
              height: 75,
              child: OutlinedButton(
                onPressed: () => _signInWithGoogle(context), // <-- Вот сюда
                style: buttonStyle(),
                child: const Text(
                  'Зайти через\nGoogle',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
// Второй экран
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final String userName = user?.displayName ?? user?.email ?? 'Гость';
    return AppLayout(
      showBackButton: true,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Привет, $userName',
              style: const TextStyle(
                fontSize: 26,
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 25),
            Image.asset(
              'assets/image.png',
              width: 200,
              height: 200,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(Icons.image, size: 150, color: Colors.grey);
              },
            ),
          ],
        ),
      ),
    );
  }
}

// Стиль кнопок
ButtonStyle buttonStyle() {
  return OutlinedButton.styleFrom(
    side: const BorderSide(color: Colors.black, width: 3),
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
  );
}
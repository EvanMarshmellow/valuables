import 'package:flutter/material.dart';
import 'package:valuables2/widgets/bottom_nav_bar.dart';
// import 'screens/add_item/add_item_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'screens/login/login_screen.dart';
import 'services/supabase_service.dart';

// this function establishes the connection with Supabase
// it takes in the Supabase project URL and anonKey
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load();

  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL']!,
    anonKey: dotenv.env['SUPABASE_ANON_KEY']!,
  );
  runApp(const MyApp());
}

// This is the main widget of the app; it initilaizes it
//
// The "home" displays the navbar
// Each page of the app can be accessed
// by clicking the icons in the navabr
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final supabaseService = SupabaseService();

    return MaterialApp(
      title: 'Valuables App',
      theme: ThemeData(
        colorScheme: .fromSeed(seedColor: Colors.deepPurple),
      ),
      // home: const MyHomePage(title: 'Lost & Found Items Display'),
      //home: const BottomNav(),
      home: StreamBuilder<AuthState>(
        stream: supabaseService.authStateChanges,
        builder: (context, snapshot) {
          // Show loading while checking auth state
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          
          // Check if user is logged in
          final session = snapshot.hasData ? snapshot.data!.session : null;
          
          if (session != null) {
            // User logged in - show main app with bottom nav
            return const BottomNav();
          } else {
            // User not logged in - show login
            return const LoginScreen();
          }
        },
      ),
      routes: {
        '/login': (context) => const LoginScreen(),
        '/home': (context) => const BottomNav(),
      },
    );
  }
}

// class MyHomePage extends StatefulWidget {
//   const MyHomePage({super.key, required this.title});
//   // This widget is the home page of your application. It is stateful, meaning
//   // that it has a State object (defined below) that contains fields that affect
//   // how it looks.

//   // This class is the configuration for the state. It holds the values (in this
//   // case the title) provided by the parent (in this case the App widget) and
//   // used by the build method of the State. Fields in a Widget subclass are
//   // always marked "final".
//   final String title;

//   @override
//   State<MyHomePage> createState() => _MyHomePageState();
// }

// class _MyHomePageState extends State<MyHomePage> {
//   final supabase = Supabase.instance.client;
//   Future<List<dynamic>> fetchItems() async {
//     final response = await supabase
//       .from('found_item_pin')
//       .select()
//       .catchError((e) { print("SUPABASE ERROR: $e");
//     });
//     print("SUPABASE RESPONSE: $response");
//     return response;
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         backgroundColor: Theme.of(context).colorScheme.inversePrimary,
//         title: const Text("Lost & Found Items Display"),
//       ),
//       body: const Center(child: Text("No items found")),
//     );
//   }
// }


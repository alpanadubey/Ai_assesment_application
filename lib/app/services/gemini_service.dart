import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class AiQuestion {
  final String text;
  final List<String> options;
  final Set<int> correctAnswers;

  AiQuestion({
    required this.text,
    required this.options,
    required this.correctAnswers,
  });
}

// Lightweight chat session — keeps history for multi-turn conversation.
// Primes history with a user+model pair to simulate system instructions
// (gemini-2.5-flash v1 does not support the system_instruction field).
class GeminiChatSession {
  final String _apiKey;
  final List<Map<String, dynamic>> _history = [];

  GeminiChatSession({
    required String apiKey,
    required String systemInstruction,
  }) : _apiKey = apiKey {
    _history.addAll([
      {
        'role': 'user',
        'parts': [{'text': 'Instructions for this session: $systemInstruction'}],
      },
      {
        'role': 'model',
        'parts': [{'text': 'Understood. I will follow these instructions throughout our conversation.'}],
      },
    ]);
  }

  Future<String> sendMessage(String text) async {
    _history.add({
      'role': 'user',
      'parts': [{'text': text}],
    });

    final response = await http.post(
      Uri.parse(
          'https://generativelanguage.googleapis.com/v1/models/gemini-2.5-flash:generateContent?key=$_apiKey'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'contents': _history}),
    );

    if (response.statusCode != 200) {
      throw Exception('Gemini API error ${response.statusCode}: ${response.body}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final replyText =
        data['candidates'][0]['content']['parts'][0]['text'] as String;

    _history.add({
      'role': 'model',
      'parts': [{'text': replyText}],
    });

    return replyText;
  }
}

class GeminiService extends GetxService {
  static const _apiKey = 'AIzaSyDN2QcSpwUVRk6XBad5lYetYM0pjfHP9G4';
  static const _baseUrl =
      'https://generativelanguage.googleapis.com/v1/models/gemini-2.5-flash:generateContent?key=$_apiKey';

  Future<List<AiQuestion>> generateQuestions(
      String topic, String difficulty) async {
    final prompt =
        'Generate 10 multiple choice questions about "$topic" at $difficulty difficulty level.\n'
        'Return ONLY a valid JSON array, no markdown, no extra text:\n'
        '[{"question":"text","options":["A","B","C","D"],"correct":[0]}]\n'
        'Rules: "correct" is array of 0-based correct option indices. Exactly 4 options per question.';

    try {
      final text = await _generate(prompt);
      final jsonStr = _extractJson(text);
      final List<dynamic> data = jsonDecode(jsonStr);
      return data
          .map((item) => AiQuestion(
                text: item['question'] as String,
                options: List<String>.from(item['options'] as List),
                correctAnswers:
                    Set<int>.from((item['correct'] as List).cast<int>()),
              ))
          .toList();
    } catch (e) {
      print('Gemini generateQuestions error: $e');
      return _fallback(topic);
    }
  }

  Future<String> explainWrongAnswer({
    required String question,
    required String correctAnswer,
    required String userAnswer,
    required String topic,
  }) async {
    try {
      return await _generate(
        'Quiz topic: $topic\n'
        'Question: "$question"\n'
        'Correct answer: "$correctAnswer"\n'
        'User selected: "$userAnswer"\n'
        'In 2 clear sentences, explain why "$correctAnswer" is correct.',
      );
    } catch (_) {
      return 'Unable to load explanation. Please check your connection.';
    }
  }

  Future<String> getPerformanceInsight({
    required String topic,
    required int percent,
    required int correct,
    required int incorrect,
    required int skipped,
  }) async {
    try {
      final total = correct + incorrect + skipped;
      return await _generate(
        'A student scored $percent% on a $topic quiz '
        '($correct/$total correct, $incorrect wrong, $skipped skipped). '
        'In 2 encouraging sentences: assess their performance and suggest one specific area to study next.',
      );
    } catch (_) {
      return '';
    }
  }

  // Returns difficulty level based on recent score history
  String getDifficulty(List<int> recentScores) {
    if (recentScores.isEmpty) return 'medium';
    final avg = recentScores.reduce((a, b) => a + b) / recentScores.length;
    if (avg < 40) return 'easy';
    if (avg > 80) return 'hard';
    return 'medium';
  }

  GeminiChatSession startChatSession(String topic) {
    return GeminiChatSession(
      apiKey: _apiKey,
      systemInstruction:
          'You are a helpful study assistant for a technical quiz app. '
          'The user is studying $topic. Answer questions concisely and clearly. '
          'Use examples when helpful. Keep responses under 150 words.',
    );
  }

  // Core HTTP call to Gemini v1 REST API
  Future<String> _generate(String prompt) async {
    final body = jsonEncode({
      'contents': [
        {
          'parts': [
            {'text': prompt}
          ]
        }
      ],
    });

    final response = await http.post(
      Uri.parse(_baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: body,
    );

    if (response.statusCode != 200) {
      throw Exception(
          'Gemini API ${response.statusCode}: ${response.body}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return data['candidates'][0]['content']['parts'][0]['text'] as String;
  }

  String _extractJson(String text) {
    final codeBlock = RegExp(r'```(?:json)?\s*([\s\S]*?)\s*```');
    final match = codeBlock.firstMatch(text);
    if (match != null) return match.group(1)!;
    final start = text.indexOf('[');
    final end = text.lastIndexOf(']');
    if (start != -1 && end != -1) return text.substring(start, end + 1);
    return text;
  }

  List<AiQuestion> _fallback(String topic) {
    final t = topic.toLowerCase();
    if (t.contains('flutter')) return _flutterQuestions();
    if (t.contains('python')) return _pythonQuestions();
    if (t.contains('javascript') || t.contains('js') && !t.contains('node') && !t.contains('react') && !t.contains('angular')) return _jsQuestions();
    if (t.contains('java') && !t.contains('javascript')) return _javaQuestions();
    if (t.contains('react')) return _reactQuestions();
    if (t.contains('node')) return _nodeQuestions();
    if (t.contains('angular')) return _angularQuestions();
    if (t.contains('php')) return _phpQuestions();
    if (t.contains('laravel')) return _laravelQuestions();
    return _genericQuestions(topic);
  }

  List<AiQuestion> _flutterQuestions() => [
    AiQuestion(text: 'What language is Flutter primarily written in?', options: ['Dart', 'Kotlin', 'Swift', 'Java'], correctAnswers: {0}),
    AiQuestion(text: 'Which widget is used to create a scrollable list?', options: ['ListView', 'Column', 'Row', 'Stack'], correctAnswers: {0}),
    AiQuestion(text: 'What is the purpose of setState() in Flutter?', options: ['Rebuilds the widget with new state', 'Navigates to a new screen', 'Fetches data from API', 'Disposes the widget'], correctAnswers: {0}),
    AiQuestion(text: 'Which widget makes its child fill available space?', options: ['Expanded', 'Padding', 'Center', 'Align'], correctAnswers: {0}),
    AiQuestion(text: 'What is pubspec.yaml used for?', options: ['Managing dependencies and assets', 'Defining routes', 'Writing UI layout', 'Configuring animations'], correctAnswers: {0}),
    AiQuestion(text: 'Which class do you extend for a stateless widget?', options: ['StatelessWidget', 'StatefulWidget', 'InheritedWidget', 'RenderObject'], correctAnswers: {0}),
    AiQuestion(text: 'What does the hot reload feature do?', options: ['Injects code changes without full restart', 'Restarts the entire app', 'Clears app data', 'Rebuilds the APK'], correctAnswers: {0}),
    AiQuestion(text: 'Which widget adds spacing between widgets?', options: ['SizedBox', 'Container', 'Divider', 'Spacer'], correctAnswers: {0}),
    AiQuestion(text: 'What is a BuildContext in Flutter?', options: ['A handle to widget location in the tree', 'A state manager', 'A navigation controller', 'A build configuration'], correctAnswers: {0}),
    AiQuestion(text: 'Which method is called only once when a State is created?', options: ['initState()', 'build()', 'dispose()', 'setState()'], correctAnswers: {0}),
  ];

  List<AiQuestion> _pythonQuestions() => [
    AiQuestion(text: 'What keyword is used to define a function in Python?', options: ['def', 'func', 'function', 'define'], correctAnswers: {0}),
    AiQuestion(text: 'Which data type is immutable in Python?', options: ['Tuple', 'List', 'Dictionary', 'Set'], correctAnswers: {0}),
    AiQuestion(text: 'What does the len() function return?', options: ['Length of an object', 'Last element', 'List of elements', 'Type of object'], correctAnswers: {0}),
    AiQuestion(text: 'Which operator is used for floor division?', options: ['//', '/', '%', '**'], correctAnswers: {0}),
    AiQuestion(text: 'What is a lambda in Python?', options: ['An anonymous function', 'A loop construct', 'A class decorator', 'A module'], correctAnswers: {0}),
    AiQuestion(text: 'Which keyword handles exceptions in Python?', options: ['except', 'catch', 'error', 'handle'], correctAnswers: {0}),
    AiQuestion(text: 'What does __init__ do in a Python class?', options: ['Initializes the object', 'Destroys the object', 'Inherits a class', 'Imports a module'], correctAnswers: {0}),
    AiQuestion(text: 'Which built-in function converts a string to an integer?', options: ['int()', 'str()', 'float()', 'num()'], correctAnswers: {0}),
    AiQuestion(text: 'What is a list comprehension?', options: ['A concise way to create lists', 'A type of loop', 'A sorting method', 'A class method'], correctAnswers: {0}),
    AiQuestion(text: 'Which module is used for regular expressions in Python?', options: ['re', 'regex', 'regexp', 'match'], correctAnswers: {0}),
  ];

  List<AiQuestion> _jsQuestions() => [
    AiQuestion(text: 'Which keyword declares a block-scoped variable in JS?', options: ['let', 'var', 'set', 'def'], correctAnswers: {0}),
    AiQuestion(text: 'What does === check in JavaScript?', options: ['Value and type equality', 'Only value equality', 'Reference equality', 'Null equality'], correctAnswers: {0}),
    AiQuestion(text: 'What is a Promise in JavaScript?', options: ['An object representing async completion', 'A synchronous function', 'A loop construct', 'A data type'], correctAnswers: {0}),
    AiQuestion(text: 'Which method adds an element to the end of an array?', options: ['push()', 'pop()', 'shift()', 'splice()'], correctAnswers: {0}),
    AiQuestion(text: 'What is the purpose of the async keyword?', options: ['Declares an asynchronous function', 'Pauses execution', 'Creates a thread', 'Imports a module'], correctAnswers: {0}),
    AiQuestion(text: 'Which built-in method converts JSON string to object?', options: ['JSON.parse()', 'JSON.stringify()', 'JSON.convert()', 'JSON.decode()'], correctAnswers: {0}),
    AiQuestion(text: 'What does typeof null return?', options: ['"object"', '"null"', '"undefined"', '"string"'], correctAnswers: {0}),
    AiQuestion(text: 'Which event fires when the DOM is fully loaded?', options: ['DOMContentLoaded', 'onload', 'ready', 'init'], correctAnswers: {0}),
    AiQuestion(text: 'What is closure in JavaScript?', options: ['A function with access to its outer scope', 'A way to close a program', 'A type of loop', 'A module pattern'], correctAnswers: {0}),
    AiQuestion(text: 'Which method removes the last element of an array?', options: ['pop()', 'push()', 'shift()', 'slice()'], correctAnswers: {0}),
  ];

  List<AiQuestion> _javaQuestions() => [
    AiQuestion(text: 'Which keyword is used to inherit a class in Java?', options: ['extends', 'implements', 'inherits', 'super'], correctAnswers: {0}),
    AiQuestion(text: 'What is the default value of an int in Java?', options: ['0', 'null', '-1', '1'], correctAnswers: {0}),
    AiQuestion(text: 'Which access modifier makes a member accessible only within its class?', options: ['private', 'protected', 'public', 'default'], correctAnswers: {0}),
    AiQuestion(text: 'What does JVM stand for?', options: ['Java Virtual Machine', 'Java Variable Method', 'Java Visual Manager', 'Just Virtual Memory'], correctAnswers: {0}),
    AiQuestion(text: 'Which collection maintains insertion order in Java?', options: ['LinkedList', 'HashSet', 'HashMap', 'TreeSet'], correctAnswers: {0}),
    AiQuestion(text: 'What is the purpose of the final keyword?', options: ['Prevents modification', 'Creates an interface', 'Handles exceptions', 'Imports packages'], correctAnswers: {0}),
    AiQuestion(text: 'Which method is the entry point of a Java program?', options: ['main()', 'start()', 'run()', 'init()'], correctAnswers: {0}),
    AiQuestion(text: 'What is autoboxing in Java?', options: ['Automatic conversion between primitives and wrappers', 'Memory management', 'Object cloning', 'Interface implementation'], correctAnswers: {0}),
    AiQuestion(text: 'Which keyword is used to handle exceptions?', options: ['try-catch', 'handle-error', 'except', 'rescue'], correctAnswers: {0}),
    AiQuestion(text: 'What is an interface in Java?', options: ['A contract with abstract methods', 'A class with no methods', 'A static class', 'A data type'], correctAnswers: {0}),
  ];

  List<AiQuestion> _reactQuestions() => [
    AiQuestion(text: 'What is JSX in React?', options: ['JavaScript syntax extension for UI', 'A CSS framework', 'A database query language', 'A build tool'], correctAnswers: {0}),
    AiQuestion(text: 'Which hook manages state in a functional component?', options: ['useState', 'useEffect', 'useContext', 'useRef'], correctAnswers: {0}),
    AiQuestion(text: 'What does useEffect do?', options: ['Handles side effects after render', 'Creates state', 'Provides context', 'Memoizes values'], correctAnswers: {0}),
    AiQuestion(text: 'What is the virtual DOM in React?', options: ['A lightweight copy of the real DOM', 'A server-side DOM', 'A CSS engine', 'A router'], correctAnswers: {0}),
    AiQuestion(text: 'Which method updates state in a class component?', options: ['setState()', 'updateState()', 'changeState()', 'refreshState()'], correctAnswers: {0}),
    AiQuestion(text: 'What are props in React?', options: ['Read-only inputs passed to components', 'Internal component state', 'CSS class names', 'Event listeners'], correctAnswers: {0}),
    AiQuestion(text: 'What is the purpose of keys in React lists?', options: ['Help React identify changed items', 'Style list items', 'Sort items', 'Filter items'], correctAnswers: {0}),
    AiQuestion(text: 'Which hook runs only once after mount?', options: ['useEffect with []', 'useState', 'useMemo', 'useCallback'], correctAnswers: {0}),
    AiQuestion(text: 'What is a React fragment?', options: ['A wrapper that adds no extra DOM node', 'A component type', 'A state container', 'A routing wrapper'], correctAnswers: {0}),
    AiQuestion(text: 'What does React.memo do?', options: ['Prevents re-render if props unchanged', 'Memoizes state', 'Creates a ref', 'Handles context'], correctAnswers: {0}),
  ];

  List<AiQuestion> _nodeQuestions() => [
    AiQuestion(text: 'What is Node.js?', options: ['JS runtime built on Chrome V8', 'A frontend framework', 'A database', 'A CSS preprocessor'], correctAnswers: {0}),
    AiQuestion(text: 'Which module handles file operations in Node.js?', options: ['fs', 'http', 'path', 'os'], correctAnswers: {0}),
    AiQuestion(text: 'What is npm?', options: ['Node Package Manager', 'Node Process Manager', 'Network Protocol Module', 'New Project Manager'], correctAnswers: {0}),
    AiQuestion(text: 'What does require() do in Node.js?', options: ['Imports a module', 'Creates a server', 'Handles requests', 'Reads a file'], correctAnswers: {0}),
    AiQuestion(text: 'What is the event loop in Node.js?', options: ['Mechanism handling async operations', 'A for loop variant', 'An HTTP handler', 'A database connector'], correctAnswers: {0}),
    AiQuestion(text: 'Which framework is commonly used with Node.js for web apps?', options: ['Express', 'Angular', 'Vue', 'Django'], correctAnswers: {0}),
    AiQuestion(text: 'What is middleware in Express.js?', options: ['Function that processes requests', 'A database layer', 'A view engine', 'A router config'], correctAnswers: {0}),
    AiQuestion(text: 'What does res.json() do in Express?', options: ['Sends a JSON response', 'Parses JSON input', 'Connects to database', 'Validates data'], correctAnswers: {0}),
    AiQuestion(text: 'Which command initializes a Node.js project?', options: ['npm init', 'node start', 'npm create', 'node init'], correctAnswers: {0}),
    AiQuestion(text: 'What is a callback in Node.js?', options: ['A function passed to another function', 'An HTTP response', 'A module export', 'A database query'], correctAnswers: {0}),
  ];

  List<AiQuestion> _angularQuestions() => [
    AiQuestion(text: 'What language is Angular primarily written in?', options: ['TypeScript', 'JavaScript', 'Dart', 'CoffeeScript'], correctAnswers: {0}),
    AiQuestion(text: 'What is a component in Angular?', options: ['A building block of UI with template and logic', 'A CSS file', 'A database model', 'A routing rule'], correctAnswers: {0}),
    AiQuestion(text: 'Which decorator marks a class as an Angular component?', options: ['@Component', '@NgModule', '@Injectable', '@Directive'], correctAnswers: {0}),
    AiQuestion(text: 'What is data binding in Angular?', options: ['Syncing data between template and component', 'Connecting to a database', 'Importing modules', 'Handling HTTP requests'], correctAnswers: {0}),
    AiQuestion(text: 'What is an Angular service?', options: ['A class for shared business logic', 'A UI template', 'A route guard', 'A CSS directive'], correctAnswers: {0}),
    AiQuestion(text: 'Which module provides HTTP capabilities in Angular?', options: ['HttpClientModule', 'FormsModule', 'RouterModule', 'BrowserModule'], correctAnswers: {0}),
    AiQuestion(text: 'What is the purpose of ngIf?', options: ['Conditionally renders elements', 'Loops through a list', 'Binds event handlers', 'Styles elements'], correctAnswers: {0}),
    AiQuestion(text: 'What is dependency injection in Angular?', options: ['Providing dependencies to classes automatically', 'Importing CSS files', 'Loading modules lazily', 'Handling form inputs'], correctAnswers: {0}),
    AiQuestion(text: 'What does the Angular CLI command "ng generate component" do?', options: ['Creates a new component with files', 'Runs the application', 'Builds for production', 'Installs packages'], correctAnswers: {0}),
    AiQuestion(text: 'What is a pipe in Angular?', options: ['Transforms displayed values in templates', 'Connects to a server', 'Handles routing', 'Manages state'], correctAnswers: {0}),
  ];

  List<AiQuestion> _phpQuestions() => [
    AiQuestion(text: 'What does PHP stand for?', options: ['PHP: Hypertext Preprocessor', 'Personal Home Page', 'Public HTML Processor', 'Private HTTP Protocol'], correctAnswers: {0}),
    AiQuestion(text: 'How do you declare a variable in PHP?', options: ['\$variable', '#variable', '@variable', '&variable'], correctAnswers: {0}),
    AiQuestion(text: 'Which function outputs text in PHP?', options: ['echo', 'print_line', 'console.log', 'output'], correctAnswers: {0}),
    AiQuestion(text: 'What is the correct way to start a PHP block?', options: ['<?php', '<php>', '<%php', '<?'], correctAnswers: {0}),
    AiQuestion(text: 'Which superglobal handles form POST data?', options: ['\$_POST', '\$_GET', '\$_REQUEST', '\$_FORM'], correctAnswers: {0}),
    AiQuestion(text: 'What does mysqli_connect() do?', options: ['Connects to a MySQL database', 'Sends an HTTP request', 'Creates a file', 'Starts a session'], correctAnswers: {0}),
    AiQuestion(text: 'Which keyword is used for inheritance in PHP?', options: ['extends', 'implements', 'inherits', 'uses'], correctAnswers: {0}),
    AiQuestion(text: 'What is a PHP session?', options: ['A way to store data across requests', 'A database connection', 'A file upload', 'A cookie'], correctAnswers: {0}),
    AiQuestion(text: 'Which function returns the length of a string in PHP?', options: ['strlen()', 'strcount()', 'length()', 'count()'], correctAnswers: {0}),
    AiQuestion(text: 'What does the array_push() function do?', options: ['Adds elements to the end of an array', 'Removes elements', 'Sorts an array', 'Merges arrays'], correctAnswers: {0}),
  ];

  List<AiQuestion> _laravelQuestions() => [
    AiQuestion(text: 'What is Laravel?', options: ['A PHP web framework', 'A JavaScript framework', 'A Python library', 'A database'], correctAnswers: {0}),
    AiQuestion(text: 'What is Eloquent in Laravel?', options: ['An ORM for database interaction', 'A templating engine', 'A routing system', 'A CLI tool'], correctAnswers: {0}),
    AiQuestion(text: 'Which templating engine does Laravel use?', options: ['Blade', 'Twig', 'Smarty', 'Mustache'], correctAnswers: {0}),
    AiQuestion(text: 'What command creates a new Laravel project?', options: ['composer create-project laravel/laravel', 'laravel new app', 'php artisan new', 'npm create laravel'], correctAnswers: {0}),
    AiQuestion(text: 'What is a migration in Laravel?', options: ['A version-controlled database schema change', 'Moving files between servers', 'Importing data', 'Updating PHP version'], correctAnswers: {0}),
    AiQuestion(text: 'Which artisan command runs database migrations?', options: ['php artisan migrate', 'php artisan db:run', 'php artisan schema:up', 'php artisan table:create'], correctAnswers: {0}),
    AiQuestion(text: 'What is middleware in Laravel?', options: ['A filter that runs during HTTP requests', 'A database layer', 'A view component', 'A caching system'], correctAnswers: {0}),
    AiQuestion(text: 'What does the Route::get() method do?', options: ['Defines a GET route', 'Fetches data from database', 'Creates a controller', 'Generates a URL'], correctAnswers: {0}),
    AiQuestion(text: 'What is the .env file in Laravel?', options: ['Environment configuration file', 'Error log file', 'View template', 'Database dump'], correctAnswers: {0}),
    AiQuestion(text: 'Which Laravel feature provides authentication scaffolding?', options: ['Laravel Breeze / Jetstream', 'Laravel Forge', 'Laravel Vapor', 'Laravel Echo'], correctAnswers: {0}),
  ];

  List<AiQuestion> _genericQuestions(String topic) => [
    AiQuestion(text: 'What is $topic primarily used for?', options: ['Application development', 'Database management', 'Network configuration', 'Hardware setup'], correctAnswers: {0}),
    AiQuestion(text: 'Which of the following is a core concept of $topic?', options: ['Modularity', 'Manual memory management', 'Direct hardware access', 'Binary coding'], correctAnswers: {0}),
    AiQuestion(text: 'What type of language/tool is $topic?', options: ['High-level programming tool', 'Low-level assembly', 'Hardware driver', 'Operating system'], correctAnswers: {0}),
    AiQuestion(text: 'Which environment is commonly used to develop with $topic?', options: ['IDE / Code Editor', 'Spreadsheet software', 'Image editor', 'Video editor'], correctAnswers: {0}),
    AiQuestion(text: 'What is a package/library in the context of $topic?', options: ['Reusable code module', 'A hardware component', 'A network protocol', 'A file format'], correctAnswers: {0}),
    AiQuestion(text: 'How do developers typically debug issues in $topic?', options: ['Using a debugger and logs', 'Rewriting the entire code', 'Ignoring errors', 'Rebooting the system'], correctAnswers: {0}),
    AiQuestion(text: 'What is version control commonly used for in $topic projects?', options: ['Tracking code changes', 'Styling the UI', 'Managing databases', 'Configuring networks'], correctAnswers: {0}),
    AiQuestion(text: 'Which of the following best describes a function in $topic?', options: ['A reusable block of code', 'A data storage unit', 'A network request', 'A UI element'], correctAnswers: {0}),
    AiQuestion(text: 'What does an API do in a $topic application?', options: ['Allows communication between services', 'Styles the interface', 'Compiles the code', 'Manages user sessions'], correctAnswers: {0}),
    AiQuestion(text: 'What is testing important for in $topic development?', options: ['Ensuring code correctness', 'Making the app look good', 'Increasing file size', 'Slowing down deployment'], correctAnswers: {0}),
  ];
}

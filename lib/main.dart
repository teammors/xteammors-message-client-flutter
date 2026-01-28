import 'package:flutter/material.dart';
import 'websocket_manager.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Message Client',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final List<String> _logs = [];
  final ScrollController _scrollController = ScrollController();
  final WebSocketManager _wsManager = WebSocketManager();

  String groupId = "GROUP_TEST_002";
  String serverUrl = "ws://127.0.0.1:9922";
  String token = "DUHFc36HzbZwaRtOB8RDfSUnnYbCLRfI";
  String myUid = "3000_2101";
  String deviceId = DateTime.now().millisecondsSinceEpoch.toString();

  @override
  void initState() {
    super.initState();

    _wsManager.init(serverUrl, myUid, token,deviceId);

    _wsManager.logStream.listen((log) {
      if (mounted) {
        setState(() {
          _logs.add(log);
          // Auto scroll to bottom
          Future.delayed(const Duration(milliseconds: 100), () {
            if (_scrollController.hasClients) {
              _scrollController.jumpTo(
                _scrollController.position.maxScrollExtent,
              );
            }
          });
        });
      }
    });

    // Auto connect on start
    _wsManager.connect();
  }

  @override
  void dispose() {
    _wsManager.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Message Client Test'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {
                _logs.clear();
              });
              _wsManager.connect();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            flex: 4,
            child: Container(
              color: Colors.black87,
              width: double.infinity,
              child: ListView.builder(
                controller: _scrollController,
                itemCount: _logs.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8.0,
                      vertical: 2.0,
                    ),
                    child: Text(
                      _logs[index],
                      style: const TextStyle(
                        color: Colors.greenAccent,
                        fontSize: 12,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            flex: 3,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(8.0),
              child: Wrap(
                spacing: 8.0,
                runSpacing: 8.0,
                children: [
                  _buildButton('Connect / Login', () => _wsManager.connect()),
                  _buildButton(
                    '1. Send Private Msg (2102)',
                    () => _wsManager.sendPrivateMessage(
                      "3000_2102",
                      "Hello Private Msg",
                    ),
                  ),
                  _buildButton('3. Create Group', () {
                    _wsManager.createGroup(groupId,[
                      {"userId": "3000_2101", "isAdmin": "1"},
                      {"userId": "3000_2102", "isAdmin": "0"},
                      {"userId": "3000_2103", "isAdmin": "0"},
                    ]);
                  }),
                  _buildButton('4. Join Group (2104)', () {
                    _wsManager.joinGroup(groupId,[
                      {"userId": "3000_2104", "isAdmin": "0"},
                    ]);
                  }),
                  _buildButton('5. Leave Group (2102)', () {
                    _wsManager.leaveGroup(groupId,[
                      {"userId": "3000_2102", "isAdmin": "0"},
                    ]);
                  }),
                  _buildButton('6. Send Group Msg', () {
                    _wsManager.sendGroupMessage(groupId, "Hello Group");
                  }),
                  _buildButton('7. Dissolve Group', () {
                    _wsManager.dissolveGroup(groupId);
                  }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildButton(String text, VoidCallback onPressed) {
    return SizedBox(
      height: 50,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          minimumSize: const Size(0, 50),
        ),
        onPressed: onPressed,
        child: Text(text),
      ),
    );
  }
}

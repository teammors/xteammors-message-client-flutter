import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import 'json_validator.dart';
import 'message.dart';
import 'security_util.dart';

class WebSocketManager {

  // Singleton instance
  static final WebSocketManager _instance = WebSocketManager._internal();
  factory WebSocketManager() => _instance;
  WebSocketManager._internal();

  // Configuration
  String _serverUrl = "";
  String _token = "";
  String _myUid = "";
  String _deviceId = "";

  // State
  WebSocketChannel? _channel;
  Timer? _pingTimer;
  Timer? _reconnectTimer;
  bool _isConnected = false;
  bool _isLoggedIn = false;
  String _aesKey = "";

  // Stream for broadcasting received messages
  final StreamController<Message> _messageStreamController = StreamController<Message>.broadcast();
  Stream<Message> get messageStream => _messageStreamController.stream;

  // Stream for connection status and logs (for UI)
  final StreamController<String> _logStreamController = StreamController<String>.broadcast();
  Stream<String> get logStream => _logStreamController.stream;

  void init(String serverUrl,String myUid,String token,String deviceId){

    _serverUrl = serverUrl;
    _myUid = myUid;
    _token = token;
    _deviceId = deviceId;
    _aesKey = SecurityUtil.createKey(_myUid);

    log("Init Ok");

  }

  void log(String msg) {
    if (kDebugMode) {
      print("[WS] $msg");
    }
    _logStreamController.add(msg);
  }

  void connect() {
    if (_isConnected) return;

    log("Connecting to $_serverUrl...");
    try {
      _channel = WebSocketChannel.connect(Uri.parse(_serverUrl));
      _isConnected = true;
      _reconnectTimer?.cancel();

      _channel!.stream.listen(
        (data) {
          _handleMessage(data);
        },
        onError: (error) {
          log("Connection error: $error");
          _handleDisconnect();
        },
        onDone: () {
          log("Connection closed");
          _handleDisconnect();
        },
      );

      // Auto login on connect
      login();
    } catch (e) {
      log("Connect exception: $e");
      _handleDisconnect();
    }
  }

  void _handleDisconnect() {
    _isConnected = false;
    _isLoggedIn = false;
    _stopPing();
    _channel = null;

    // Reconnect logic
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(const Duration(seconds: 3), () {
      log("Attempting reconnect...");
      connect();
    });
  }

  void _handleMessage(dynamic data) {
    String content = data.toString();
    // log("Received raw: $content");

    String jsonStr;

    // 1. Check if it's valid JSON
    if (JsonValidator.isValidJson(content)) {
      jsonStr = content;
    } else {
      // 2. If not, try to decrypt
      try {
        jsonStr = SecurityUtil.aesDecrypted(content, _aesKey);
        // log("Decrypted: $jsonStr");
      } catch (e) {
        log("Decryption failed: $e");
        return;
      }
    }

    // 3. Parse Message
    try {
      Map<String, dynamic> map = json.decode(jsonStr);
      Message msg = Message.fromMap(map);

      // Handle internal logic based on eventId
      _processEvent(msg);

      // Broadcast to UI/Subscribers
      _messageStreamController.add(msg);
    } catch (e) {
      log("Parse error: $e");
    }
  }

  void _processEvent(Message msg) {

    String jsonStr = msg.toJSONString();
    log("Event: ${msg.eventId} Message = $jsonStr");

    switch (msg.eventId) {
      case "1000000": // Login Response
        if (msg.dataBody == "Success") {
          log("Login Successful!");
          _isLoggedIn = true;
          _startPing();
        } else {
          log("Login Failed: ${msg.dataBody}");
        }
        break;

      case "1000001": // Private Message Received
        // Reply with ACK 1000002
        _sendAck(msg.sTimest);
        break;

      case "9000000": // Pong
        log("Pong received");
        break;

      default:
        // Other messages
        break;
    }
  }

  void sendMessage(Message msg) {
    if (!_isConnected && msg.eventId != "1000000") {
      log("Not connected. Cannot send ${msg.eventId}");
      return;
    }
    // Fill common fields
    msg.cTimest = DateTime.now().millisecondsSinceEpoch.toString();

    String jsonStr = msg.toJSONString();

    if (msg.eventId == "1000000") {
      // Login is plaintext
      log("Sending Login (Plain): $jsonStr");
      _channel?.sink.add(jsonStr);
    } else {
      // Others are encrypted
      try {
        log("Sending ${msg.eventId}  $jsonStr ");
        String encrypted = SecurityUtil.aesEncoded(jsonStr, _aesKey);
        _channel?.sink.add(encrypted);
      } catch (e) {
        log("Encryption failed: $e");
      }
    }
  }

  // --- Specific Actions ---

  void login() {
    Message msg = Message();
    msg.eventId = "1000000";
    msg.deviceId = _deviceId;
    msg.fromUid = _myUid;
    msg.token = _token;
    sendMessage(msg);
  }

  void _startPing() {
    _stopPing();
    _pingTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (_isConnected && _isLoggedIn) {
        Message msg = Message();
        msg.eventId = "9000000";
        msg.deviceId = _deviceId;
        msg.fromUid = _myUid;
        sendMessage(msg);
      }
    });
  }

  void _stopPing() {
    _pingTimer?.cancel();
    _pingTimer = null;
  }

  void _sendAck(String? sTimest) {
    if (sTimest == null) return;

    Message msg = Message();
    msg.eventId = "1000002";
    // DataBody should be list of sTimest: ["123", "456"]
    msg.dataBody = json.encode([sTimest]);
    msg.deviceId = _deviceId;
    msg.fromUid = _myUid;
    sendMessage(msg);
    log("Sent ACK for $sTimest");
  }

  // 1. Send Private Message
  void sendPrivateMessage(String targetUid, String content) {
    Message msg = Message();
    msg.eventId = "1000001";
    msg.toUid = targetUid;
    msg.dataBody = content; // Assuming content is plain text or JSON string? User didn't specify format of content, just "send private msg".
    msg.deviceId = _deviceId;
    msg.fromUid = _myUid;
    sendMessage(msg);
  }

  // 3. Create Group
  void createGroup(String groupId,List<Map<String, String>> members) {
    Message msg = Message();
    msg.eventId = "5000001";
    msg.deviceId = _deviceId;
    msg.fromUid = _myUid;
    msg.dataBody = json.encode(members);
    msg.groupId = groupId;
    msg.isGroup = "1";
    sendMessage(msg);
  }

  // 4. Join Group
  void joinGroup(String groupId,List<Map<String, String>> members) {
    Message msg = Message();
    msg.eventId = "5000002";
    msg.deviceId = _deviceId;
    msg.fromUid = _myUid;
    msg.dataBody = json.encode(members);
    msg.groupId = groupId;
    msg.isGroup = "1";

    sendMessage(msg);
  }

  // 5. Leave Group
  void leaveGroup(String groupId,List<Map<String, String>> members) {
    Message msg = Message();
    msg.eventId = "5000005"; // Prompt said 5000005 is leave
    msg.deviceId = _deviceId;
    msg.fromUid = _myUid;
    msg.dataBody = json.encode(members);
    msg.groupId = groupId;
    msg.isGroup = "1";

    sendMessage(msg);
  }

  // 7. Dissolve Group
  void dissolveGroup(String groupId) {
    Message msg = Message();
    msg.eventId = "5000003";
    msg.deviceId = _deviceId;
    msg.fromUid = _myUid;
    msg.groupId = groupId;
    msg.groupId = groupId;
    msg.isGroup = "1";

    sendMessage(msg);
  }

  // 6. Send Group Message
  void sendGroupMessage(String groupId, String content) {
    Message msg = Message();
    msg.eventId = "5000004";
    msg.deviceId = _deviceId;
    msg.fromUid = _myUid;
    msg.groupId = groupId;
    msg.isGroup = "1";
    msg.dataBody = content;
    sendMessage(msg);
  }

  void dispose() {
    _stopPing();
    _reconnectTimer?.cancel();
    _channel?.sink.close();
    _messageStreamController.close();
    _logStreamController.close();
  }
}

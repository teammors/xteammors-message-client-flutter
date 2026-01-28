import 'dart:convert';

class Message {
  String? eventId; // Event ID
  String? fromUid; // Sender ID
  String? toUid; // Receiver ID
  String? token; // Sender token
  String deviceId = ""; // Sender token unique device ID

  String? type; // Message type
  String? cTimest; // Client send timestamp
  String? sTimest; // Server receive timestamp
  String? dataBody; // Message body, JSON string format {}

  String isGroup = "0"; // 1-Group, 0-Individual
  String groupId = ""; // Group ID

  String isCache = "1"; // 1-Need offline cache, 0-No need

  Message();

  // Getters and Setters
  String? getEventId() => eventId;
  void setEventId(String? eventId) => this.eventId = eventId;

  String? getFromUid() => fromUid;
  void setFromUid(String? fromUid) => this.fromUid = fromUid;

  String? getToUid() => toUid;
  void setToUid(String? toUid) => this.toUid = toUid;

  String? getToken() => token;
  void setToken(String? token) => this.token = token;

  String getDeviceId() => deviceId;
  void setDeviceId(String deviceId) => this.deviceId = deviceId;

  String? getType() => type;
  void setType(String? type) => this.type = type;

  String? getCTimest() => cTimest;
  void setCTimest(String? cTimest) => this.cTimest = cTimest;

  String? getSTimest() => sTimest;
  void setSTimest(String? sTimest) => this.sTimest = sTimest;

  String? getDataBody() => dataBody;
  void setDataBody(String? dataBody) => this.dataBody = dataBody;

  String getIsGroup() => isGroup;
  void setIsGroup(String isGroup) => this.isGroup = isGroup;

  String getGroupId() => groupId;
  void setGroupId(String groupId) => this.groupId = groupId;

  String getIsCache() => isCache;
  void setIsCache(String isCache) => this.isCache = isCache;

  @override
  String toString() {
    return 'Message{'
        'eventId: $eventId, '
        'fromUid: $fromUid, '
        'toUid: $toUid, '
        'dataBody: $dataBody'
        '}';
  }

  // 转换为 Map 的方法
  Map<String, dynamic> toMap() {
    return {
      'eventId': eventId,
      'fromUid': fromUid,
      'toUid': toUid,
      'token': token,
      'deviceId': deviceId,
      'type': type,
      'cTimest': cTimest,
      'sTimest': sTimest,
      'dataBody': dataBody,
      'isGroup': isGroup,
      'groupId': groupId,
      'isCache': isCache,
    };
  }

  // 从 Map 创建对象的方法
  factory Message.fromMap(Map<String, dynamic> map) {
    Message message = Message();
    message.eventId = map['eventId'];
    message.fromUid = map['fromUid'];
    message.toUid = map['toUid'];
    message.token = map['token'];
    message.deviceId = map['deviceId'] ?? "";
    message.type = map['type'];
    message.cTimest = map['cTimest'];
    message.sTimest = map['sTimest'];
    message.dataBody = map['dataBody'];
    message.isGroup = map['isGroup'] ?? "0";
    message.groupId = map['groupId'] ?? "";
    message.isCache = map['isCache'] ?? "1";
    return message;
  }

  // 新增：toJSONString 方法，空字段用 "" 代替
  String toJSONString() {
    // 处理每个字段，将 null 转换为空字符串
    Map<String, dynamic> jsonMap = {
      'eventId': eventId ?? "",
      'fromUid': fromUid ?? "",
      'toUid': toUid ?? "",
      'token': token ?? "",
      'deviceId': deviceId,
      'type': type ?? "",
      'cTimest': cTimest ?? "",
      'sTimest': sTimest ?? "",
      'dataBody': dataBody ?? "",
      'isGroup': isGroup,
      'groupId': groupId,
      'isCache': isCache,
    };

    // 使用 json.encode 自动处理转义
    return json.encode(jsonMap);
  }

  // 可选：使用 dart:convert 的 JSON 编码（需要导入 import 'dart:convert';）
  // 注意：这种方法会将字符串中的特殊字符进行转义
  String toJSONStringWithJsonEncode() {
    Map<String, dynamic> jsonMap = {
      'eventId': eventId ?? "",
      'fromUid': fromUid ?? "",
      'toUid': toUid ?? "",
      'token': token ?? "",
      'deviceId': deviceId,
      'type': type ?? "",
      'cTimest': cTimest ?? "",
      'sTimest': sTimest ?? "",
      'dataBody': dataBody ?? "",
      'isGroup': isGroup,
      'groupId': groupId,
      'isCache': isCache,
    };

    return json.encode(jsonMap);
  }
}

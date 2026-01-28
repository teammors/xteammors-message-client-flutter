import 'dart:convert';

class JsonValidator {
  /// 验证字符串是否为有效的JSON
  static bool isValidJson(String? jsonString) {
    if (jsonString == null || jsonString.trim().isEmpty) {
      return false;
    }

    final trimmed = jsonString.trim();

    try {
      // 尝试解析JSON
      jsonDecode(trimmed);
      return true;
    } catch (e) {
      return false;
    }
  }

  /// 验证并获取解析后的JSON对象（如果有效）
  static dynamic validateAndParse(String? jsonString) {
    if (jsonString == null || jsonString.trim().isEmpty) {
      return null;
    }

    final trimmed = jsonString.trim();

    try {
      return jsonDecode(trimmed);
    } catch (e) {
      return null;
    }
  }

  /// 检查JSON类型（对象或数组）
  static JsonType getJsonType(String? jsonString) {
    if (jsonString == null || jsonString.trim().isEmpty) {
      return JsonType.invalid;
    }

    final trimmed = jsonString.trim();

    if (!isValidJson(trimmed)) {
      return JsonType.invalid;
    }

    final decoded = jsonDecode(trimmed);

    if (decoded is Map<String, dynamic>) {
      return JsonType.object;
    } else if (decoded is List) {
      return JsonType.array;
    } else {
      return JsonType.other;
    }
  }

  /// 格式化JSON字符串
  static String? formatJson(String? jsonString, {int indent = 2}) {
    try {
      if (jsonString == null) return null;

      final decoded = jsonDecode(jsonString);
      final encoder = JsonEncoder.withIndent(' ' * indent);
      return encoder.convert(decoded);
    } catch (e) {
      return null;
    }
  }
}

enum JsonType {
  object,
  array,
  other,
  invalid
}
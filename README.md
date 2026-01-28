# xMessageClientFlutter

[English](#english) | [中文](#chinese)

---

## Screenshots / 截图

<div style="display: flex; justify-content: space-between;">
  <img src="screenshot1.png" width="45%" alt="Screenshot 1" />
  <img src="screenshot2.png" width="45%" alt="Screenshot 2" />
</div>

<a name="english"></a>
## English

**xMessageClientFlutter** is a cross-platform Instant Messaging (IM) client demo built with Flutter. It implements a custom WebSocket protocol with AES encryption, heartbeat mechanism, and automatic reconnection, designed to work seamlessly across all major platforms.

### 🚀 Supported Platforms

This project supports all 6 major platforms:
- **Android** ✅
- **iOS** ✅
- **macOS** ✅
- **Windows** ✅
- **Linux** ✅
- **Web** ✅

### ✨ Key Features

*   **WebSocket Communication**: Built on `web_socket_channel`, supporting stable long-lived connections.
*   **Cross-Platform**: Single codebase running on Mobile, Desktop, and Web.
*   **Security**: Integrated AES encryption for all message payloads (except initial login).
*   **Reliability**:
    *   Automatic reconnection logic (3s interval).
    *   Heartbeat mechanism (Ping/Pong every 5s).
    *   ACK confirmation system for message delivery.
*   **Event Handling**:
    *   Login (`1000000`)
    *   Private Messaging (`1000001`)
    *   Group Operations: Create (`5000001`), Join (`5000002`), Leave (`5000005`), Dismiss (`5000003`)
    *   Group Messaging (`5000004`)
*   **Test UI**: Built-in control panel to simulate all protocol events and view real-time logs.

### 🛠️ Getting Started

1.  **Prerequisites**:
    *   Flutter SDK (3.0+)
    *   Dart SDK

2.  **Installation**:
    ```bash
    flutter pub get
    ```

3.  **Run**:
    *   **macOS**: `flutter run -d macos`
    *   **Android**: `flutter run -d android`
    *   **iOS**: `flutter run -d ios`
    *   **Windows**: `flutter run -d windows`
    *   **Web**: `flutter run -d chrome`

### 📂 Project Structure

*   `lib/websocket_manager.dart`: Core WebSocket logic, including connection, encryption, and event dispatching.
*   `lib/message.dart`: Message data model and JSON serialization.
*   `lib/security_util.dart`: AES encryption and MD5 utilities.
*   `lib/json_validator.dart`: JSON validation helper.
*   `lib/main.dart`: UI entry point and testing console.

---

<a name="chinese"></a>
## 中文 (Chinese)

**xMessageClientFlutter** 是一个基于 Flutter 构建的跨平台即时通讯（IM）客户端演示项目。它实现了一套自定义的 WebSocket 协议，包含 AES 加密、心跳保活和自动重连机制，旨在所有主流平台上提供一致的体验。

### 🚀 支持平台

本项目完美支持所有 6 大主流平台：
- **Android** ✅
- **iOS** ✅
- **macOS** ✅
- **Windows** ✅
- **Linux** ✅
- **Web** ✅

### ✨ 核心功能

*   **WebSocket 通信**: 基于 `web_socket_channel` 构建，支持稳定的长连接。
*   **全平台支持**: 一套代码同时运行在移动端、桌面端和 Web 端。
*   **安全加密**: 集成 AES 加密算法，除登录外的所有消息体均经过加密传输。
*   **高可靠性**:
    *   支持断线自动重连（3秒间隔）。
    *   心跳保活机制（每5秒 Ping 一次）。
    *   消息 ACK 确认机制，确保消息送达。
*   **丰富的事件处理**:
    *   登录鉴权 (`1000000`)
    *   私聊消息 (`1000001`)
    *   群组操作：创建 (`5000001`)、加入 (`5000002`)、离开 (`5000005`)、解散 (`5000003`)
    *   群组消息 (`5000004`)
*   **测试界面**: 内置调试控制台，可模拟所有协议事件并查看实时通信日志。

### 🛠️ 快速开始

1.  **环境要求**:
    *   Flutter SDK (3.0+)
    *   Dart SDK

2.  **安装依赖**:
    ```bash
    flutter pub get
    ```

3.  **运行项目**:
    *   **macOS**: `flutter run -d macos`
    *   **Android**: `flutter run -d android`
    *   **iOS**: `flutter run -d ios`
    *   **Windows**: `flutter run -d windows`
    *   **Web**: `flutter run -d chrome`

### 📂 项目结构

*   `lib/websocket_manager.dart`: WebSocket 核心逻辑，包含连接管理、加解密和事件分发。
*   `lib/message.dart`: 消息数据模型及 JSON 序列化处理。
*   `lib/security_util.dart`: AES 加解密及 MD5 工具类。
*   `lib/json_validator.dart`: JSON 格式验证工具。
*   `lib/main.dart`: UI 入口及功能测试面板。

/*
import 'package:get/get.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import '../utils/logger.dart';
import 'init_service.dart';

final SocketConnection connectSocket = SocketConnection();

class SocketConnection {
  IO.Socket? _socket;
  RxBool isConnected = false.obs;
  RxMap<String, dynamic> socketData = RxMap<String, dynamic>({});
  bool _isInitializing = false;

  IO.Socket? get socket => _socket;

  bool get hasSocket => _socket != null;

  void connectSocket() {
    if (_isInitializing) return;

    _isInitializing = true;

    try {
      final userModel = app.userModel.value;

      if (userModel?.userAuth?.apikey == null ||
          userModel?.userAuth?.token == null) {
        logger.e("Cannot connect socket: Missing authentication credentials");
        _isInitializing = false;
        return;
      }

      final String apiKey = userModel!.userAuth!.apikey;
      final String token = userModel.userAuth!.token;

      Map<String, String> headers = {
        'apikey': apiKey,
        'token': token,
      };

      _socket = IO.io(
        "https://api.kinoriapp.com/socket",
        IO.OptionBuilder()
            .setTransports(['websocket'])
            .disableAutoConnect()
            .setExtraHeaders(headers)
            .enableReconnection()
            .setReconnectionDelay(1000)
            .setReconnectionAttempts(5)
            .build(),
      );

      setupListeners();
      _socket?.connect();
    } catch (e) {
      logger.e("Error initializing socket: $e");
      _socket = null;
    } finally {
      _isInitializing = false;
    }
  }

  void setupListeners() {
    if (_socket == null) return;

    try {
      _socket!.onConnectError((data) {
        try {
          logger.e("Socket Connection Error: ${data.toString()}");
          isConnected.value = false;
        } catch (e) {
          logger.e("Error handling connect error: $e");
        }
      });

      _socket!.onConnect((_) {
        try {
          logger.i("Socket connected successfully");
          logger.i("Socket ID: ${_socket?.id}");
          isConnected.value = true;
          _onConnectionEstablished();
        } catch (e) {
          logger.e("Error handling connect: $e");
        }
      });

      _socket!.onDisconnect((reason) {
        try {
          logger.i("Socket disconnected. Reason: $reason");
          isConnected.value = false;
        } catch (e) {
          logger.e("Error handling disconnect: $e");
        }
      });

      _socket!.onError((error) {
        try {
          logger.e("Socket Error: $error");
        } catch (e) {
          logger.e("Error handling socket error: $e");
        }
      });

      _socket!.on("global", (data) {
        try {
          logger.i("Global SocketData: $data");
          socketData.value = data;
        } catch (e) {
          logger.e("Error handling global event: $e");
        }
      });

      _socket!.on("new_message", (data) {
        try {
          logger.i("New message received: $data");
          socketData['new_message'] = data;
          socketData.refresh();
        } catch (e) {
          logger.e("Error handling new_message event: $e");
        }
      });

      _socket!.on("room_read_update", (data) {
        try {
          logger.i("Room read update: $data");
          socketData['room_read_update'] = data;
          socketData.refresh();
        } catch (e) {
          logger.e("Error handling room_read_update event: $e");
        }
      });

      _socket!.on("room_created", (data) {
        try {
          logger.i("Room created: $data");
          socketData['room_created'] = data;
          socketData.refresh();
        } catch (e) {
          logger.e("Error handling room_created event: $e");
        }
      });

      _socket!.on("message_deleted", (data) {
        try {
          logger.i("Message deleted event received: $data");
          socketData['message_deleted'] = data;
          socketData.refresh();
        } catch (e) {
          logger.e("Error handling message_deleted event: $e");
        }
      });

      _socket!.on("message_edited", (data) {
        try {
          logger.i("Message edited event received: $data");
          socketData['message_edited'] = data;
          socketData.refresh();
        } catch (e) {
          logger.e("Error handling message_edited event: $e");
        }
      });

      _socket!.on("chat_cleared", (data) {
        try {
          logger.i("Chat cleared event received: $data");
          socketData['chat_cleared'] = data;
          socketData.refresh();
        } catch (e) {
          logger.e("Error handling chat_cleared event: $e");
        }
      });

      _socket!.on("user_online", (data) {
        try {
          logger.i("User online: $data");
          socketData['user_online'] = data;
          socketData.refresh();
        } catch (e) {
          logger.e("Error handling user_online event: $e");
        }
      });

      _socket!.on("user_offline", (data) {
        try {
          logger.i("User offline: $data");
          socketData['user_offline'] = data;
          socketData.refresh();
        } catch (e) {
          logger.e("Error handling user_offline event: $e");
        }
      });
    } catch (e) {
      logger.e("Error setting up socket listeners: $e");
    }
  }

  void _onConnectionEstablished() {
    logger.i("Socket connection established, ready to emit");
  }

  void initialize() {
    try {
      final userModel = app.userModel.value;
      if (userModel != null && userModel.id != 0) {
        connectSocket();
      }
    } catch (e) {
      logger.e("Error during socket initialization: $e");
    }
  }

  void joinRoom(int roomId) {
    if (!hasSocket) {
      logger.w("Socket not initialized, attempting to connect...");
      initialize();
      Future.delayed(const Duration(seconds: 2), () {
        if (hasSocket && _socket!.connected) {
          _socket!.emit("join_room", {"roomId": roomId});
          logger.i("Joined room after reconnection: $roomId");
        } else {
          logger.e("Failed to join room after reconnection attempt");
        }
      });
      return;
    }

    if (_socket!.connected) {
      logger.i("Joining room: $roomId");
      _socket!.emit("join_room", {"roomId": roomId});
    } else {
      logger.e("Cannot join room - socket not connected");
    }
  }

  void leaveRoom(int roomId) {
    if (!hasSocket || !_socket!.connected) {
      logger.w("Cannot leave room - socket not available or not connected");
      return;
    }

    try {
      logger.i("Leaving room: $roomId");
      _socket!.emit("leave_room", {"roomId": roomId});
    } catch (e) {
      logger.e("Error leaving room: $e");
    }
  }

  void emitEvent(String event, dynamic data) {
    if (!hasSocket) {
      logger.e("Cannot emit $event - socket not initialized");
      return;
    }

    if (_socket!.connected) {
      logger.i("Emitting $event with data: $data");
      _socket!.emit(event, data);
    } else {
      logger.e("Cannot emit $event - socket not connected");
    }
  }

  void disconnect() {
    try {
      if (hasSocket) {
        if (_socket!.connected) {
          _socket!.disconnect();
        }
        _socket!.dispose();
      }
      isConnected.value = false;
      _socket = null;
    } catch (e) {
      logger.e("Error disconnecting socket: $e");
      _socket = null;
      isConnected.value = false;
    }
  }
}*/



import 'package:get/get.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import '../utils/logger.dart';
import 'init_service.dart';

final SocketConnection connectSocket = SocketConnection();

class SocketConnection {
  IO.Socket? _socket;
  RxBool isConnected = false.obs;
  RxMap<String, dynamic> socketData = RxMap<String, dynamic>({});
  bool _isInitializing = false;

  IO.Socket? get socket => _socket;

  bool get hasSocket => _socket != null;

  void connectSocket() {
    if (_isInitializing) return;

    _isInitializing = true;

    try {
      final userModel = app.userModel.value;

      if (userModel?.userAuth?.apikey == null ||
          userModel?.userAuth?.token == null) {
        logger.e("Socket: Missing authentication credentials");
        _isInitializing = false;
        return;
      }

      final String apiKey = userModel!.userAuth!.apikey;
      final String token = userModel.userAuth!.token;

      Map<String, String> headers = {
        'apikey': apiKey,
        'token': token,
      };

      _socket = IO.io(
        "https://api.kinoriapp.com/socket",
        IO.OptionBuilder()
            .setTransports(['websocket'])
            .disableAutoConnect()
            .setExtraHeaders(headers)
            .enableReconnection()
            .setReconnectionDelay(1000)
            .setReconnectionAttempts(5)
            .build(),
      );

      setupListeners();
      _socket?.connect();
    } catch (e) {
      logger.e("Socket initialization failed: $e");
      _socket = null;
    } finally {
      _isInitializing = false;
    }
  }

  void setupListeners() {
    if (_socket == null) return;

    try {
      _socket!.onConnectError((data) {
        logger.e("Socket connect error: ${data.toString()}");
        isConnected.value = false;
      });

      _socket!.onConnect((_) {
        logger.i("Socket connected | ID: ${_socket?.id}");
        isConnected.value = true;
        _onConnectionEstablished();
      });

      _socket!.onDisconnect((reason) {
        logger.w("Socket disconnected: $reason");
        isConnected.value = false;
      });

      _socket!.onError((error) {
        logger.e("Socket error: $error");
      });

      _socket!.on("global", (data) {
        socketData.value = data;
      });

      _socket!.on("new_message", (data) {
        socketData['new_message'] = data;
        socketData.refresh();
      });

      _socket!.on("room_read_update", (data) {
        logger.i("📖 RAW READ UPDATE EVENT: $data");
        socketData['room_read_update'] = data;
        socketData.refresh();
      });

      _socket!.on("room_created", (data) {
        socketData['room_created'] = data;
        socketData.refresh();
      });

      _socket!.on("message_deleted", (data) {
        socketData['message_deleted'] = data;
        socketData.refresh();
      });

      _socket!.on("message_edited", (data) {
        socketData['message_edited'] = data;
        socketData.refresh();
      });

      _socket!.on("chat_cleared", (data) {
        socketData['chat_cleared'] = data;
        socketData.refresh();
      });

      _socket!.on("user_online", (data) {
        socketData['user_online'] = data;
        socketData.refresh();
      });

      _socket!.on("user_offline", (data) {
        socketData['user_offline'] = data;
        socketData.refresh();
      });
    } catch (e) {
      logger.e("Socket listener setup failed: $e");
    }
  }

  void _onConnectionEstablished() {
    logger.i("Socket ready for events");
  }

  void initialize() {
    try {
      final userModel = app.userModel.value;
      if (userModel != null && userModel.id != 0) {
        connectSocket();
      }
    } catch (e) {
      logger.e("Socket initialization error: $e");
    }
  }

  void joinRoom(int roomId) {
    if (!hasSocket) {
      logger.w("Socket not ready, attempting connection...");
      initialize();
      Future.delayed(const Duration(seconds: 2), () {
        if (hasSocket && _socket!.connected) {
          _socket!.emit("join_room", {"roomId": roomId});
          logger.i("🚪 Joined room: $roomId");
        }
      });
      return;
    }

    if (_socket!.connected) {
      _socket!.emit("join_room", {"roomId": roomId});
      logger.i("🚪 Joined room: $roomId");
    } else {
      logger.e("Cannot join room $roomId - not connected");
    }
  }

  void leaveRoom(int roomId) {
    if (!hasSocket || !_socket!.connected) {
      return;
    }

    try {
      _socket!.emit("leave_room", {"roomId": roomId});
      logger.i("🚪 Left room: $roomId");
    } catch (e) {
      logger.e("Error leaving room: $e");
    }
  }

  void emitEvent(String event, dynamic data) {
    if (!hasSocket) {
      logger.e("Cannot emit $event - socket not initialized");
      return;
    }

    if (_socket!.connected) {
      _socket!.emit(event, data);
    } else {
      logger.e("Cannot emit $event - not connected");
    }
  }

  void disconnect() {
    try {
      if (hasSocket) {
        if (_socket!.connected) {
          _socket!.disconnect();
        }
        _socket!.dispose();
      }
      isConnected.value = false;
      _socket = null;
      logger.i("Socket disconnected");
    } catch (e) {
      logger.e("Socket disconnect error: $e");
      _socket = null;
      isConnected.value = false;
    }
  }
}
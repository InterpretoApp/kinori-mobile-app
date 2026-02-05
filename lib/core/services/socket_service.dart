import 'package:get/get.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import '../utils/logger.dart';
import 'init_service.dart';

final SocketConnection connectSocket = SocketConnection();

class SocketConnection {
  late IO.Socket socket;
  RxBool isConnected = false.obs;
  RxMap<String, dynamic> socketData = RxMap<String, dynamic>({});

  void connectSocket() {
    final String apiKey = app.userModel.value.userAuth!.apikey;
    final String token = app.userModel.value.userAuth!.token;

    Map<String, String> headers = {
      'apikey': apiKey,
      'token': token,
    };

    socket = IO.io(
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
    socket.connect();
  }

  void setupListeners() {
    socket.onConnectError((data) {
      logger.e("Socket Connection Error: ${data.toString()}");
      isConnected.value = false;
    });

    socket.onConnect((_) {
      logger.i("Socket connected successfully");
      logger.i("Socket ID: ${socket.id}");
      isConnected.value = true;
      _onConnectionEstablished();
    });

    socket.onDisconnect((reason) {
      logger.i("Socket disconnected. Reason: $reason");
      isConnected.value = false;
    });

    socket.onError((error) {
      logger.e("Socket Error: $error");
    });

    socket.on("global", (data) {
      logger.i("Global SocketData: $data");
      socketData.value = data;
    });

    socket.on("new_message", (data) {
      logger.i("New message received: $data");
      socketData['new_message'] = data;
      socketData.refresh();
    });

    socket.on("room_read_update", (data) {
      logger.i("Room read update: $data");
      socketData['room_read_update'] = data;
      socketData.refresh();
    });

    socket.on("room_created", (data) {
      logger.i("Room created: $data");
      socketData['room_created'] = data;
      socketData.refresh();
    });

    socket.on("message_deleted", (data) {
      logger.i("Message deleted event received: $data");
      socketData['message_deleted'] = data;
      socketData.refresh();
    });

    socket.on("message_edited", (data) {
      logger.i("Message edited event received: $data");
      socketData['message_edited'] = data;
      socketData.refresh();
    });

    socket.on("user_online", (data) {
      logger.i("User online: $data");
      socketData['user_online'] = data;
      socketData.refresh();
    });

    socket.on("user_offline", (data) {
      logger.i("User offline: $data");
      socketData['user_offline'] = data;
      socketData.refresh();
    });
  }

  void _onConnectionEstablished() {
    logger.i("Socket connection established, ready to emit");
  }

  void initialize() {
    if (app.userModel.value!.id != 0) {
      connectSocket();
    }
  }

  void joinRoom(int roomId) {
    if (socket.connected) {
      logger.i("Joining room: $roomId");
      socket.emit("join_room", {"roomId": roomId});
    } else {
      logger.e("Cannot join room - socket not connected");
    }
  }

  void leaveRoom(int roomId) {
    if (socket.connected) {
      logger.i("Leaving room: $roomId");
      socket.emit("leave_room", {"roomId": roomId});
    } else {
      logger.e("Cannot leave room - socket not connected");
    }
  }

  void emitEvent(String event, dynamic data) {
    if (socket.connected) {
      logger.i("Emitting $event with data: $data");
      socket.emit(event, data);
    } else {
      logger.e("Cannot emit $event - socket not connected");
    }
  }

  void disconnect() {
    if (socket.connected) {
      socket.disconnect();
      isConnected.value = false;
    }
  }
}
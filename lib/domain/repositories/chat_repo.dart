import 'dart:io';

import 'package:flutter_kinori/core/constants/api_response_constants.dart';

abstract class ChatRepo {
  Future<ApiResponse> getChatLists({
    required Map<String, dynamic> queryParams,
  });

  Future<ApiResponse> getChatMessages({
    required Map<String, dynamic> queryParams,
  });

  Future<ApiResponse> sendMessage({
    required Map<String, dynamic> data,
    File? file,
  });

  Future<ApiResponse> markRoomAsRead({
    required int roomId,
    required int lastMessageId,
  });
}
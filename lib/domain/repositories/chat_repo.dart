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

  Future<ApiResponse> deleteMessage({
    required int messageId,
    required int deleteFor,
    int isRequest = 0,
  });

  Future<ApiResponse> clearChatHistory({
    required int roomId,
    required int fromMessageId,
  });

  Future<ApiResponse> editMessage({
    required int messageId,
    required String newContent,
    int isRequest = 0,
  });

  Future<ApiResponse> submitVerification({
    required int userId,
    required int action,
    int? addressId,
  });

  Future<ApiResponse> respondToRequest({
    required int requestId,
    required int status,
  });

  Future<ApiResponse> deleteDirectChat({
    int? roomId,
    int? requestId,
  });

  Future<ApiResponse> blockUnblockUser({
    required int userId,
    required int action,
  });

  Future<ApiResponse> getAllReportReasons();

  Future<ApiResponse> reportUser({
    required int reportedUserId,
    required int reasonId,
    String? details,
  });

  Future<ApiResponse> reportMessage({
    required int messageId,
    required int reasonId,
    String? details,
  });
}
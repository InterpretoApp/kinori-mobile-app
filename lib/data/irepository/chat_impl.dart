import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_kinori/core/constants/api_response_constants.dart';
import 'package:flutter_kinori/core/constants/url_const.dart';
import 'package:flutter_kinori/domain/repositories/chat_repo.dart';
import 'package:flutter_kinori/core/network/api_client.dart';
import 'package:flutter_kinori/core/utils/logger.dart';

class ChatImpl extends ChatRepo {
  @override
  Future<ApiResponse> getChatLists({
    required Map<String, dynamic> queryParams,
  }) async {
    try {
      final res = await apiService.get(
        url: UrlConst.getChatList,
        queryParameters: queryParams,
      );

      final ApiResponse apiResponse = ApiResponse.fromJson(res.data);
      if (apiResponse.isSuccess) {
        logger.i("Chat lists success: ${apiResponse.data}");
        return apiResponse;
      }
      return apiResponse;
    } catch (e) {
      logger.e("Chat lists Error: $e");
      rethrow;
    }
  }

  @override
  Future<ApiResponse> getChatMessages({
    required Map<String, dynamic> queryParams,
  }) async {
    try {
      final res = await apiService.get(
        url: UrlConst.getChatMessages,
        queryParameters: queryParams,
      );

      final ApiResponse apiResponse = ApiResponse.fromJson(res.data);
      if (apiResponse.isSuccess) {
        logger.i("Chat messages success: ${apiResponse.data}");
        return apiResponse;
      }
      return apiResponse;
    } catch (e) {
      logger.e("Chat messages Error: $e");
      rethrow;
    }
  }

  @override
  Future<ApiResponse> sendMessage({
    required Map<String, dynamic> data,
    File? file,
  }) async {
    try {
      Response res;

      if (file != null) {
        final fileName = file.path.split('/').last;

        res = await apiService.uploadFile(
          url: UrlConst.sendMessage,
          file: file,
          fileName: fileName,
          additionalData: data,
        );
      } else {
        res = await apiService.post(
          url: UrlConst.sendMessage,
          body: data,
        );
      }

      final ApiResponse apiResponse = ApiResponse.fromJson(res.data);
      if (apiResponse.isSuccess) {
        logger.i("Message sent successfully: ${apiResponse.message}");
        return apiResponse;
      }
      return apiResponse;
    } catch (e) {
      logger.e("Send message Error: $e");
      rethrow;
    }
  }

  @override
  Future<ApiResponse> markRoomAsRead({
    required int roomId,
    required int lastMessageId,
  }) async {
    try {
      final res = await apiService.put(
        url: UrlConst.markRoomAsRead,
        body: {
          'room_id': roomId,
          'last_message_id': lastMessageId,
        },
      );

      final ApiResponse apiResponse = ApiResponse.fromJson(res.data);
      if (apiResponse.isSuccess) {
        logger.i("Room marked as read successfully");
        return apiResponse;
      }
      return apiResponse;
    } catch (e) {
      logger.e("Mark room as read Error: $e");
      rethrow;
    }
  }

  @override
  Future<ApiResponse> deleteMessage({
    required int messageId,
    required int deleteFor,
    int isRequest = 0,
  }) async {
    try {
      final Map<String, dynamic> queryParameters = {
        'message_id': messageId,
        'delete_for': deleteFor,
      };

      if (isRequest == 1) {
        queryParameters['is_request'] = 1;
      }

      final res = await apiService.delete(
        url: UrlConst.deleteMessage,
        queryParameters: queryParameters,
      );

      final ApiResponse apiResponse = ApiResponse.fromJson(res.data);
      if (apiResponse.isSuccess) {
        logger.i("Message deleted successfully");
        return apiResponse;
      }
      return apiResponse;
    } catch (e) {
      logger.e("Delete message Error: $e");
      rethrow;
    }
  }

  @override
  Future<ApiResponse> clearChatHistory({
    required int roomId,
    required int fromMessageId,
  }) async {
    try {
      final res = await apiService.delete(
        url: UrlConst.clearChatHistory,
        queryParameters: {
          'room_id': roomId,
          'from_message_id': fromMessageId,
        },
      );

      final ApiResponse apiResponse = ApiResponse.fromJson(res.data);
      if (apiResponse.isSuccess) {
        logger.i("Chat history cleared successfully");
        return apiResponse;
      }
      return apiResponse;
    } catch (e) {
      logger.e("Clear chat history Error: $e");
      rethrow;
    }
  }

  @override
  Future<ApiResponse> editMessage({
    required int messageId,
    required String newContent,
    int isRequest = 0,
  }) async {
    try {
      final Map<String, dynamic> body = {
        'message_id': messageId,
        'new_content': newContent,
      };

      if (isRequest == 1) {
        body['is_request'] = 1;
      }

      final res = await apiService.put(
        url: UrlConst.editMessage,
        body: body,
      );

      final ApiResponse apiResponse = ApiResponse.fromJson(res.data);
      if (apiResponse.isSuccess) {
        logger.i("Message edited successfully");
        return apiResponse;
      }
      return apiResponse;
    } catch (e) {
      logger.e("Edit message Error: $e");
      rethrow;
    }
  }

  @override
  Future<ApiResponse> submitVerification({
    required int userId,
    required int action,
    int? addressId,
  }) async {
    try {
      final body = {
        'user_id': userId,
        'action': action,
      };

      if (addressId != null) {
        body['address_id'] = addressId;
      }

      final res = await apiService.post(
        url: UrlConst.submitVerification,
        body: body,
      );

      final ApiResponse apiResponse = ApiResponse.fromJson(res.data);
      if (apiResponse.isSuccess) {
        logger.i("Verification submitted successfully");
        return apiResponse;
      }
      return apiResponse;
    } catch (e) {
      logger.e("Submit verification Error: $e");
      rethrow;
    }
  }

  @override
  Future<ApiResponse> respondToRequest({
    required int requestId,
    required int status,
  }) async {
    try {
      final res = await apiService.post(
        url: UrlConst.respondToChatRequest,
        body: {
          'requested_id': requestId,
          'status': status,
        },
      );

      final ApiResponse apiResponse = ApiResponse.fromJson(res.data);
      if (apiResponse.isSuccess) {
        logger.i("Request responded successfully: ${status == 1 ? 'Accepted' : 'Rejected'}");
        return apiResponse;
      }
      return apiResponse;
    } catch (e) {
      logger.e("Respond to request Error: $e");
      rethrow;
    }
  }

  @override
  Future<ApiResponse> deleteDirectChat({
    int? roomId,
    int? requestId,
  }) async {
    try {
      final Map<String, dynamic> queryParams = {};

      if (roomId != null) {
        queryParams['room_id'] = roomId;
      } else if (requestId != null) {
        queryParams['request_id'] = requestId;
      } else {
        throw Exception('roomId or requestId must be provided');
      }

      final res = await apiService.delete(
        url: UrlConst.deleteDirectChat,
        queryParameters: queryParams,
      );

      final ApiResponse apiResponse = ApiResponse.fromJson(res.data);
      return apiResponse;
    } catch (e) {
      logger.e("Delete direct chat Error: $e");
      rethrow;
    }
  }

  @override
  Future<ApiResponse> blockUnblockUser({
    required int userId,
    required int action,
  }) async {
    try {
      final res = await apiService.post(
        url: UrlConst.blockUnblockUser,
        body: {
          'target_user_id': userId,
          'action': action,
        },
      );

      final ApiResponse apiResponse = ApiResponse.fromJson(res.data);
      if (apiResponse.isSuccess) {
        logger.i("User ${action == 1 ? 'blocked' : 'unblocked'} successfully");
        return apiResponse;
      }
      return apiResponse;
    } catch (e) {
      logger.e("Block/unblock user Error: $e");
      rethrow;
    }
  }

  @override
  Future<ApiResponse> getAllReportReasons() async {
    try {
      final res = await apiService.get(
        url: UrlConst.getAllReportReasons,
      );

      final ApiResponse apiResponse = ApiResponse.fromJson(res.data);
      if (apiResponse.isSuccess) {
        logger.i("Report reasons fetched successfully");
        return apiResponse;
      }
      return apiResponse;
    } catch (e) {
      logger.e("Get report reasons Error: $e");
      rethrow;
    }
  }

  @override
  Future<ApiResponse> reportUser({
    required int reportedUserId,
    required int reasonId,
    String? details,
  }) async {
    try {
      final Map<String, dynamic> body = {
        'reported_user_id': reportedUserId,
        'reason_id': reasonId,
      };

      if (details != null && details.isNotEmpty) {
        body['details'] = details;
      }

      final res = await apiService.post(
        url: UrlConst.reportUser,
        body: body,
      );

      final ApiResponse apiResponse = ApiResponse.fromJson(res.data);
      if (apiResponse.isSuccess) {
        logger.i("User reported successfully");
        return apiResponse;
      }
      return apiResponse;
    } catch (e) {
      logger.e("Report user Error: $e");
      rethrow;
    }
  }

  @override
  Future<ApiResponse> reportMessage({
    required int messageId,
    required int reasonId,
    String? details,
  }) async {
    try {
      final Map<String, dynamic> body = {
        'message_id': messageId,
        'reason_id': reasonId,
      };

      if (details != null && details.isNotEmpty) {
        body['details'] = details;
      }

      final res = await apiService.post(
        url: UrlConst.reportMessage,
        body: body,
      );

      final ApiResponse apiResponse = ApiResponse.fromJson(res.data);

      if (apiResponse.isSuccess) {
        logger.i("Message reported successfully");
        return apiResponse;
      }

      return apiResponse;
    } catch (e) {
      logger.e("Report message Error: $e");
      rethrow;
    }
  }
}
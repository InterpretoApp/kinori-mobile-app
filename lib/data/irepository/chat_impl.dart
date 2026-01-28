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
}
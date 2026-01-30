import 'package:flutter_kinori/core/constants/api_response_constants.dart';
import 'package:flutter_kinori/core/constants/url_const.dart';
import 'package:flutter_kinori/domain/repositories/community_repo.dart';
import 'package:flutter_kinori/core/network/api_client.dart';
import 'package:flutter_kinori/core/utils/logger.dart';

class CommunityImpl extends CommunityRepo {
  @override
  Future<ApiResponse> getRecommendedCommunities({
    required Map<String, dynamic> queryParams,
  }) async {
    try {
      final res = await apiService.get(
        url: UrlConst.getRecommendedCommunities,
        queryParameters: queryParams,
      );

      final ApiResponse apiResponse = ApiResponse.fromJson(res.data);
      if (apiResponse.isSuccess) {
        logger.i("Recommended communities success: ${apiResponse.data}");
        return apiResponse;
      }
      return apiResponse;
    } catch (e) {
      logger.e("Get recommended communities Error: $e");
      rethrow;
    }
  }

  @override
  Future<ApiResponse> joinCommunity({
    required int communityId,
  }) async {
    try {
      final res = await apiService.post(
        url: UrlConst.joinCommunity,
        body: {'group_id': communityId},
      );

      final ApiResponse apiResponse = ApiResponse.fromJson(res.data);
      if (apiResponse.isSuccess) {
        logger.i("Join community success: ${apiResponse.data}");
        return apiResponse;
      }
      return apiResponse;
    } catch (e) {
      logger.e("Join community Error: $e");
      rethrow;
    }
  }

  @override
  Future<ApiResponse> getCommunityMembers({
    required int communityId,
  }) async {
    try {
      final res = await apiService.get(
        url: UrlConst.getChatRoomMembers,
        queryParameters: {'room_id': communityId},
      );

      final ApiResponse apiResponse = ApiResponse.fromJson(res.data);
      if (apiResponse.isSuccess) {
        logger.i("Get community members success: ${apiResponse.data}");
        return apiResponse;
      }
      return apiResponse;
    } catch (e) {
      logger.e("Get community members Error: $e");
      rethrow;
    }
  }


  @override
  Future<ApiResponse> leaveCommunity({
    required int communityId,
  }) async {
    try {
      final res = await apiService.post(
        url: UrlConst.leaveCommunity,
        body: {'group_id': communityId},
      );

      final ApiResponse apiResponse = ApiResponse.fromJson(res.data);
      if (apiResponse.isSuccess) {
        logger.i("Leave community success: ${apiResponse.data}");
        return apiResponse;
      }
      return apiResponse;
    } catch (e) {
      logger.e("Leave community Error: $e");
      rethrow;
    }
  }

}
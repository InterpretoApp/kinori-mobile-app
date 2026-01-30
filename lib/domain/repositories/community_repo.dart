import 'package:flutter_kinori/core/constants/api_response_constants.dart';

abstract class CommunityRepo {
  Future<ApiResponse> getRecommendedCommunities({
    required Map<String, dynamic> queryParams,
  });

  Future<ApiResponse> joinCommunity({
    required int communityId,
  });

  Future<ApiResponse> getCommunityMembers({
    required int communityId,
  });

  Future<ApiResponse> leaveCommunity({
    required int communityId,
  });

  Future<ApiResponse> getAvailableFriends({
    required Map<String, dynamic> queryParams,
  });

  Future<ApiResponse> createGroup({
    required Map<String, dynamic> data,
    dynamic file,
  });
}
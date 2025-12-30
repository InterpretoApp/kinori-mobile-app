import 'package:flutter_kinori/core/constants/api_response_constants.dart';
import 'package:flutter_kinori/core/constants/url_const.dart';
import 'package:flutter_kinori/domain/repositories/country_state_city_repo.dart';

import '../../core/network/api_client.dart';
import '../../core/utils/logger.dart';

class CountryStateCityImpl extends CountryStateCityRepo {

  // ---------------- COUNTRY ----------------
  @override
  Future<ApiResponse> getCountryList() async {
    try {
      final res = await apiService.get(
        url: UrlConst.getCountries,
      );

      ApiResponse response = ApiResponse.fromJson(res.data);

      if (response.isSuccess) {
        return response;
      }
      return ApiResponse(message: response.message);
    } catch (e) {
      logger.e('Error get country list: ${e.toString()}');
      rethrow;
    }
  }

  // ---------------- STATE ----------------
  @override
  Future<ApiResponse> getStateList({
    required int countryId,
  }) async {
    try {
      final res = await apiService.get(
        url: UrlConst.getStates,
        queryParameters: {
          'country_id': countryId,
        },
      );

      ApiResponse response = ApiResponse.fromJson(res.data);

      if (response.isSuccess) {
        return response;
      }
      return ApiResponse(message: response.message);
    } catch (e) {
      logger.e('Error get state list: ${e.toString()}');
      rethrow;
    }
  }

  // ---------------- CITY ----------------
  @override
  Future<ApiResponse> getCityList({
    required int stateId,
  }) async {
    try {
      final res = await apiService.get(
        url: UrlConst.getCities,
        queryParameters: {
          'state_id': stateId,
        },
      );

      ApiResponse response = ApiResponse.fromJson(res.data);

      if (response.isSuccess) {
        return response;
      }
      return ApiResponse(message: response.message);
    } catch (e) {
      logger.e('Error get city list: ${e.toString()}');
      rethrow;
    }
  }
}

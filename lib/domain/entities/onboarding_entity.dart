import 'package:flutter/material.dart';

class OnBoardingEntity {
  final String image;
  final List<InlineSpan> titleSpans;
  final String description;

  OnBoardingEntity({
    required this.image,
    required this.titleSpans,
    required this.description,
  });
}

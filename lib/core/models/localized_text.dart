import 'package:freezed_annotation/freezed_annotation.dart';

part 'localized_text.freezed.dart';
part 'localized_text.g.dart';

/// Ikki tilda matn — uz (asosiy) va ru.
/// Ingliz tili qo'llab-quvvatlanmaydi.
@freezed
abstract class LocalizedText with _$LocalizedText {
  const factory LocalizedText({required String uz, required String ru}) =
      _LocalizedText;

  factory LocalizedText.fromJson(Map<String, dynamic> json) =>
      _$LocalizedTextFromJson(json);
}

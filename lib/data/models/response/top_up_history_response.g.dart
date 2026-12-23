// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'top_up_history_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TopUpHistoryResponse _$TopUpHistoryResponseFromJson(Map<String, dynamic> json) => TopUpHistoryResponse(
  items: (json['items'] as List<dynamic>)
      .map((e) => TopUpTransactionResponse.fromJson(e as Map<String, dynamic>))
      .toList(),
  page: (json['page'] as num).toInt(),
  pageSize: (json['pageSize'] as num).toInt(),
  totalItems: (json['totalItems'] as num).toInt(),
  hasMore: json['hasMore'] as bool,
);

Map<String, dynamic> _$TopUpHistoryResponseToJson(TopUpHistoryResponse instance) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
  'page': instance.page,
  'pageSize': instance.pageSize,
  'totalItems': instance.totalItems,
  'hasMore': instance.hasMore,
};

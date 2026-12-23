import 'package:equatable/equatable.dart';
import 'package:financehouse/data/models/response/top_up_transaction_response.dart';
import 'package:json_annotation/json_annotation.dart';

part 'top_up_history_response.g.dart';

@JsonSerializable(explicitToJson: true)
class TopUpHistoryResponse extends Equatable {
  final List<TopUpTransactionResponse> items;
  final int page;
  final int pageSize;
  final int totalItems;
  final bool hasMore;

  const TopUpHistoryResponse({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.totalItems,
    required this.hasMore,
  });

  factory TopUpHistoryResponse.fromJson(Map<String, dynamic> json) => _$TopUpHistoryResponseFromJson(json);

  Map<String, dynamic> toJson() => _$TopUpHistoryResponseToJson(this);

  @override
  List<Object?> get props => [items, page, pageSize, totalItems, hasMore];
}

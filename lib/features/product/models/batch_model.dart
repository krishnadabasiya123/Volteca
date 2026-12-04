import 'package:equatable/equatable.dart';

/// Batch entity model with batchId, name, and qty.
class BatchModel extends Equatable {
  const BatchModel({
    required this.batchId,
    required this.name,
    required this.qty,
  });

  final String batchId;
  final String name;
  final num qty;

  BatchModel copyWith({
    String? batchId,
    String? name,
    num? qty,
  }) {
    return BatchModel(
      batchId: batchId ?? this.batchId,
      name: name ?? this.name,
      qty: qty ?? this.qty,
    );
  }

  /// Dummy batches for initial UI display.
  static const List<BatchModel> dummyBatches = [
    BatchModel(batchId: '1', name: 'B-2026-A1', qty: 6),
    BatchModel(batchId: '2', name: 'B-2026-A2', qty: 4),
    BatchModel(batchId: '3', name: 'B-2026-A3', qty: 2),
  ];

  @override
  List<Object?> get props => [batchId, name, qty];
}

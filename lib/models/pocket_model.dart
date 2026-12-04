class PocketModel {
  final String id;
  final String name;
  final String iconKey;
  final bool isMain;
  final double transferDelta;

  const PocketModel({
    required this.id,
    required this.name,
    this.iconKey = 'wallet',
    this.isMain = false,
    this.transferDelta = 0,
  });

  PocketModel copyWith({
    String? id,
    String? name,
    String? iconKey,
    bool? isMain,
    double? transferDelta,
  }) {
    return PocketModel(
      id: id ?? this.id,
      name: name ?? this.name,
      iconKey: iconKey ?? this.iconKey,
      isMain: isMain ?? this.isMain,
      transferDelta: transferDelta ?? this.transferDelta,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'iconKey': iconKey,
      'isMain': isMain,
      'transferDelta': transferDelta,
    };
  }

  factory PocketModel.fromJson(Map<String, dynamic> json) {
    return PocketModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Kantong',
      iconKey: json['iconKey']?.toString() ?? 'wallet',
      isMain: json['isMain'] == true,
      transferDelta: (json['transferDelta'] as num?)?.toDouble() ?? 0,
    );
  }
}

class PocketTransferRecord {
  final String id;
  final String fromPocketId;
  final String toPocketId;
  final String fromPocketName;
  final String toPocketName;
  final double amount;
  final String note;
  final DateTime date;

  const PocketTransferRecord({
    required this.id,
    required this.fromPocketId,
    required this.toPocketId,
    required this.fromPocketName,
    required this.toPocketName,
    required this.amount,
    this.note = '',
    required this.date,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fromPocketId': fromPocketId,
      'toPocketId': toPocketId,
      'fromPocketName': fromPocketName,
      'toPocketName': toPocketName,
      'amount': amount,
      'note': note,
      'date': date.toIso8601String(),
    };
  }

  factory PocketTransferRecord.fromJson(Map<String, dynamic> json) {
    return PocketTransferRecord(
      id: json['id']?.toString() ?? '',
      fromPocketId: json['fromPocketId']?.toString() ?? '',
      toPocketId: json['toPocketId']?.toString() ?? '',
      fromPocketName: json['fromPocketName']?.toString() ?? '',
      toPocketName: json['toPocketName']?.toString() ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      note: json['note']?.toString() ?? '',
      date: DateTime.tryParse(json['date']?.toString() ?? '') ?? DateTime.now(),
    );
  }
}

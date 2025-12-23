import 'package:equatable/equatable.dart';

/// Model for trading position (intraday or overnight)
class Position extends Equatable {
  final String tradingsymbol;
  final String exchange;
  final String product;
  final int quantity;
  final int overnightQuantity;
  final double averagePrice;
  final double lastPrice;
  final double pnl;
  final double realizedPnl;
  final double unrealizedPnl;
  final double value;
  final int? buyQuantity;
  final int? sellQuantity;
  final double? buyPrice;
  final double? sellPrice;
  final double? buyValue;
  final double? sellValue;
  
  const Position({
    required this.tradingsymbol,
    required this.exchange,
    required this.product,
    required this.quantity,
    required this.overnightQuantity,
    required this.averagePrice,
    required this.lastPrice,
    required this.pnl,
    required this.realizedPnl,
    required this.unrealizedPnl,
    required this.value,
    this.buyQuantity,
    this.sellQuantity,
    this.buyPrice,
    this.sellPrice,
    this.buyValue,
    this.sellValue,
  });
  
  factory Position.fromJson(Map<String, dynamic> json) {
    return Position(
      tradingsymbol: json['tradingsymbol'] ?? '',
      exchange: json['exchange'] ?? '',
      product: json['product'] ?? '',
      quantity: json['quantity'] ?? 0,
      overnightQuantity: json['overnight_quantity'] ?? 0,
      averagePrice: (json['average_price'] ?? 0).toDouble(),
      lastPrice: (json['last_price'] ?? 0).toDouble(),
      pnl: (json['pnl'] ?? 0).toDouble(),
      realizedPnl: (json['realised'] ?? 0).toDouble(),
      unrealizedPnl: (json['unrealised'] ?? 0).toDouble(),
      value: (json['value'] ?? 0).toDouble(),
      buyQuantity: json['buy_quantity'],
      sellQuantity: json['sell_quantity'],
      buyPrice: json['buy_price']?.toDouble(),
      sellPrice: json['sell_price']?.toDouble(),
      buyValue: json['buy_value']?.toDouble(),
      sellValue: json['sell_value']?.toDouble(),
    );
  }
  
  bool get isProfit => pnl >= 0;
  bool get isLong => quantity > 0;
  bool get isShort => quantity < 0;
  bool get isSquaredOff => quantity == 0;
  bool get isIntraday => product == 'MIS';
  bool get isOvernight => product == 'NRML' || product == 'CNC';
  
  double get pnlPercent {
    if (averagePrice == 0) return 0;
    return (pnl / (averagePrice * quantity.abs())) * 100;
  }
  
  @override
  List<Object?> get props => [
    tradingsymbol,
    exchange,
    product,
    quantity,
    overnightQuantity,
    averagePrice,
    lastPrice,
    pnl,
    realizedPnl,
    unrealizedPnl,
    value,
    buyQuantity,
    sellQuantity,
    buyPrice,
    sellPrice,
    buyValue,
    sellValue,
  ];
}

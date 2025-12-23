import 'package:equatable/equatable.dart';

/// Model for trading order
class Order extends Equatable {
  final String orderId;
  final String tradingsymbol;
  final String exchange;
  final String transactionType; // BUY or SELL
  final String orderType; // MARKET, LIMIT, SL, SL-M
  final String product; // CNC, MIS, NRML
  final int quantity;
  final double? price;
  final double? triggerPrice;
  final String status;
  final String? statusMessage;
  final DateTime? orderTimestamp;
  final DateTime? exchangeTimestamp;
  final int? filledQuantity;
  final int? pendingQuantity;
  final double? averagePrice;
  
  const Order({
    required this.orderId,
    required this.tradingsymbol,
    required this.exchange,
    required this.transactionType,
    required this.orderType,
    required this.product,
    required this.quantity,
    this.price,
    this.triggerPrice,
    required this.status,
    this.statusMessage,
    this.orderTimestamp,
    this.exchangeTimestamp,
    this.filledQuantity,
    this.pendingQuantity,
    this.averagePrice,
  });
  
  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      orderId: json['order_id']?.toString() ?? '',
      tradingsymbol: json['tradingsymbol'] ?? '',
      exchange: json['exchange'] ?? '',
      transactionType: json['transaction_type'] ?? '',
      orderType: json['order_type'] ?? '',
      product: json['product'] ?? '',
      quantity: json['quantity'] ?? 0,
      price: json['price']?.toDouble(),
      triggerPrice: json['trigger_price']?.toDouble(),
      status: json['status'] ?? '',
      statusMessage: json['status_message'],
      orderTimestamp: json['order_timestamp'] != null
          ? DateTime.parse(json['order_timestamp'])
          : null,
      exchangeTimestamp: json['exchange_timestamp'] != null
          ? DateTime.parse(json['exchange_timestamp'])
          : null,
      filledQuantity: json['filled_quantity'],
      pendingQuantity: json['pending_quantity'],
      averagePrice: json['average_price']?.toDouble(),
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'order_id': orderId,
      'tradingsymbol': tradingsymbol,
      'exchange': exchange,
      'transaction_type': transactionType,
      'order_type': orderType,
      'product': product,
      'quantity': quantity,
      'price': price,
      'trigger_price': triggerPrice,
      'status': status,
      'status_message': statusMessage,
      'order_timestamp': orderTimestamp?.toIso8601String(),
      'exchange_timestamp': exchangeTimestamp?.toIso8601String(),
      'filled_quantity': filledQuantity,
      'pending_quantity': pendingQuantity,
      'average_price': averagePrice,
    };
  }
  
  bool get isBuy => transactionType.toUpperCase() == 'BUY';
  bool get isSell => transactionType.toUpperCase() == 'SELL';
  bool get isComplete => status.toUpperCase() == 'COMPLETE';
  bool get isPending => status.toUpperCase() == 'OPEN' || status.toUpperCase() == 'TRIGGER PENDING';
  bool get isRejected => status.toUpperCase() == 'REJECTED';
  bool get isCancelled => status.toUpperCase() == 'CANCELLED';
  
  @override
  List<Object?> get props => [
    orderId,
    tradingsymbol,
    exchange,
    transactionType,
    orderType,
    product,
    quantity,
    price,
    triggerPrice,
    status,
    statusMessage,
    orderTimestamp,
    exchangeTimestamp,
    filledQuantity,
    pendingQuantity,
    averagePrice,
  ];
}

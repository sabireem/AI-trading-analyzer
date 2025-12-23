import 'package:equatable/equatable.dart';

/// Model for stock quote data
class StockQuote extends Equatable {
  final String symbol;
  final String exchange;
  final double lastPrice;
  final double change;
  final double changePercent;
  final double volume;
  final double dayHigh;
  final double dayLow;
  final double open;
  final double close;
  final int? instrumentToken;
  final DateTime? timestamp;
  
  const StockQuote({
    required this.symbol,
    required this.exchange,
    required this.lastPrice,
    required this.change,
    required this.changePercent,
    required this.volume,
    required this.dayHigh,
    required this.dayLow,
    required this.open,
    required this.close,
    this.instrumentToken,
    this.timestamp,
  });
  
  factory StockQuote.fromJson(Map<String, dynamic> json) {
    final ohlc = json['ohlc'] ?? {};
    
    return StockQuote(
      symbol: json['instrument_token'].toString(),
      exchange: json['exchange'] ?? '',
      lastPrice: (json['last_price'] ?? 0).toDouble(),
      change: (json['change'] ?? 0).toDouble(),
      changePercent: ((json['last_price'] - json['ohlc']?['close']) / json['ohlc']?['close'] * 100 ?? 0).toDouble(),
      volume: (json['volume'] ?? 0).toDouble(),
      dayHigh: (ohlc['high'] ?? 0).toDouble(),
      dayLow: (ohlc['low'] ?? 0).toDouble(),
      open: (ohlc['open'] ?? 0).toDouble(),
      close: (ohlc['close'] ?? 0).toDouble(),
      instrumentToken: json['instrument_token'],
      timestamp: json['timestamp'] != null 
          ? DateTime.parse(json['timestamp']) 
          : null,
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'symbol': symbol,
      'exchange': exchange,
      'last_price': lastPrice,
      'change': change,
      'change_percent': changePercent,
      'volume': volume,
      'day_high': dayHigh,
      'day_low': dayLow,
      'open': open,
      'close': close,
      'instrument_token': instrumentToken,
      'timestamp': timestamp?.toIso8601String(),
    };
  }
  
  bool get isPositive => change >= 0;
  
  @override
  List<Object?> get props => [
    symbol,
    exchange,
    lastPrice,
    change,
    changePercent,
    volume,
    dayHigh,
    dayLow,
    open,
    close,
    instrumentToken,
    timestamp,
  ];
}

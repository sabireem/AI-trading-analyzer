import 'package:equatable/equatable.dart';

/// Model for portfolio holding
class Holding extends Equatable {
  final String tradingsymbol;
  final String exchange;
  final int quantity;
  final double averagePrice;
  final double lastPrice;
  final double pnl;
  final double pnlPercent;
  final String product;
  final double? dayChange;
  final double? dayChangePercent;
  
  const Holding({
    required this.tradingsymbol,
    required this.exchange,
    required this.quantity,
    required this.averagePrice,
    required this.lastPrice,
    required this.pnl,
    required this.pnlPercent,
    required this.product,
    this.dayChange,
    this.dayChangePercent,
  });
  
  factory Holding.fromJson(Map<String, dynamic> json) {
    final qty = json['quantity'] ?? 0;
    final avgPrice = (json['average_price'] ?? 0).toDouble();
    final ltp = (json['last_price'] ?? 0).toDouble();
    final pnl = (ltp - avgPrice) * qty;
    final pnlPercent = ((ltp - avgPrice) / avgPrice * 100);
    
    return Holding(
      tradingsymbol: json['tradingsymbol'] ?? '',
      exchange: json['exchange'] ?? '',
      quantity: qty,
      averagePrice: avgPrice,
      lastPrice: ltp,
      pnl: pnl,
      pnlPercent: pnlPercent,
      product: json['product'] ?? 'CNC',
      dayChange: json['day_change']?.toDouble(),
      dayChangePercent: json['day_change_percentage']?.toDouble(),
    );
  }
  
  double get currentValue => lastPrice * quantity;
  double get investedValue => averagePrice * quantity;
  bool get isProfit => pnl >= 0;
  
  @override
  List<Object?> get props => [
    tradingsymbol,
    exchange,
    quantity,
    averagePrice,
    lastPrice,
    pnl,
    pnlPercent,
    product,
    dayChange,
    dayChangePercent,
  ];
}

/// Model for complete portfolio
class Portfolio extends Equatable {
  final List<Holding> holdings;
  final double totalValue;
  final double totalInvestment;
  final double totalPnL;
  final double totalPnLPercent;
  final double dayChange;
  final double dayChangePercent;
  
  const Portfolio({
    required this.holdings,
    required this.totalValue,
    required this.totalInvestment,
    required this.totalPnL,
    required this.totalPnLPercent,
    required this.dayChange,
    required this.dayChangePercent,
  });
  
  factory Portfolio.fromHoldings(List<Holding> holdings) {
    final totalValue = holdings.fold<double>(
      0.0,
      (sum, holding) => sum + holding.currentValue,
    );
    
    final totalInvestment = holdings.fold<double>(
      0.0,
      (sum, holding) => sum + holding.investedValue,
    );
    
    final totalPnL = totalValue - totalInvestment;
    final totalPnLPercent = totalInvestment > 0 
        ? (totalPnL / totalInvestment * 100) 
        : 0.0;
    
    final dayChange = holdings.fold<double>(
      0.0,
      (sum, holding) => sum + (holding.dayChange ?? 0.0),
    );
    
    final dayChangePercent = totalValue > 0 
        ? (dayChange / totalValue * 100) 
        : 0.0;
    
    return Portfolio(
      holdings: holdings,
      totalValue: totalValue,
      totalInvestment: totalInvestment,
      totalPnL: totalPnL,
      totalPnLPercent: totalPnLPercent,
      dayChange: dayChange,
      dayChangePercent: dayChangePercent,
    );
  }
  
  bool get isProfit => totalPnL >= 0;
  int get holdingsCount => holdings.length;
  
  @override
  List<Object?> get props => [
    holdings,
    totalValue,
    totalInvestment,
    totalPnL,
    totalPnLPercent,
    dayChange,
    dayChangePercent,
  ];
}

class Player {
  final String name;
  final String symbol;

  const Player({required this.name, required this.symbol});

  Map<String, dynamic> toMap() => {'name': name, 'symbol': symbol};

  factory Player.fromMap(Map<String, dynamic> map) {
    return Player(
      name: map['name'] as String? ?? '',
      symbol: map['symbol'] as String? ?? '',
    );
  }
}
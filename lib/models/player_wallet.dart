class PlayerWallet {
  int coins;
  int fragments;

  PlayerWallet({
    this.coins = 0,
    this.fragments = 0,
  });

  Map<String, dynamic> toJson() => {
        'coins': coins,
        'fragments': fragments,
      };

  factory PlayerWallet.fromJson(Map<String, dynamic> json) => PlayerWallet(
        coins: json['coins'] as int? ?? 0,
        fragments: json['fragments'] as int? ?? 0,
      );

  void addCoins(int amount) {
    if (amount > 0) coins += amount;
  }

  bool spendCoins(int amount) {
    if (coins >= amount) {
      coins -= amount;
      return true;
    }
    return false;
  }

  void addFragments(int amount) {
    if (amount > 0) fragments += amount;
  }

  bool spendFragments(int amount) {
    if (fragments >= amount) {
      fragments -= amount;
      return true;
    }
    return false;
  }
}

class ProductInfo {
  bool? active;
  int? amount;
  String? billingScheme;
  String? currency;
  num? groupSize;
  String? interval;
  int? intervalCount;
  String? nickname;
  List? tiers;
  int? trialPeriodDays;
  String? usageType;

  ProductInfo(
      {this.active,
      this.amount,
      this.billingScheme,
      this.currency,
      this.groupSize,
      this.interval,
      this.intervalCount,
      this.nickname,
      this.tiers,
      this.trialPeriodDays,
      this.usageType});

  ProductInfo.fromJson(Map<String, dynamic> json) {
    active = json['active'];
    amount = json['amount'];
    billingScheme = json['billingScheme'];
    currency = json['currency'];
    groupSize = json['groupSize'];
    interval = json['interval'];
    intervalCount = json['intervalCount'];
    nickname = json['nickname'];
    tiers = json['tiers'];
    trialPeriodDays = json['trialPeriodDays'];
    usageType = json['usageType'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['active'] = this.active;
    data['amount'] = this.amount;
    data['billingScheme'] = this.billingScheme;
    data['currency'] = this.currency;
    data['groupSize'] = this.groupSize;
    data['interval'] = this.interval;
    data['intervalCount'] = this.intervalCount;
    data['nickname'] = this.nickname;
    data['tiers'] = this.tiers;
    data['trialPeriodDays'] = this.trialPeriodDays;
    data['usageType'] = this.usageType;
    return data;
  }
}

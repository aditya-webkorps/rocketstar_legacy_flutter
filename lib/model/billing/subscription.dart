import 'package:boldcast_v3/model/billing/product.dart';

class Subscription {
  bool? hasTrial;
  int? id;
  String? interval;
  String? location;
  List<Product>? products;
  String? subscriptionName;
  String? tier;
  int? trialLength;

  Subscription({
    this.hasTrial,
    this.id,
    this.interval,
    this.location,
    this.products,
    this.subscriptionName,
    this.tier,
    this.trialLength,
  });

  Subscription.fromMap(Map<String, dynamic> json) {
    hasTrial = json['hasTrial'];
    id = json['id'];
    interval = json['interval'];
    products = <Product>[];
    location = json['location'];
    if (json['products'] != null) {
      json['products'].forEach((v) {
        products!.add(Product.fromMap(v));
      });
    }
    subscriptionName = json['subscriptionName'];
    tier = json['tier'];
    trialLength = json['trialLength'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['hasTrial'] = this.hasTrial;
    data['id'] = this.id;
    data['interval'] = this.interval;
    data['location'] = this.location;
    if (this.products != null) {
      data['products'] = this.products!.map((v) => v.toJson()).toList();
    }
    data['subscriptionName'] = this.subscriptionName;
    data['tier'] = this.tier;
    data['trialLength'] = this.trialLength;
    return data;
  }
}

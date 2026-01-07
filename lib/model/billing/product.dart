import 'package:boldcast_v3/model/billing/pruduct_info.dart';

class Product {
  int? id;
  ProductInfo? productInfo;
  String? productName;

  Product({this.id, this.productInfo, this.productName});

  Product.fromMap(Map<String, dynamic> json) {
    id = json['id'];
    productInfo = json['productInfo'] != null
        ? ProductInfo.fromJson(json['productInfo'])
        : null;
    productName = json['productName'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    if (this.productInfo != null) {
      data['productInfo'] = this.productInfo!.toJson();
    }
    data['productName'] = this.productName;
    return data;
  }
}

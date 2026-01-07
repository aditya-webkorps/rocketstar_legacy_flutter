import 'package:boldcast_v3/model/billing/subscription.dart';
import 'package:boldcast_v3/model/location.dart';

class BillingInfo {
  Location? account;
  String? billingAddressCity;
  String? billingAddressCountry;
  String? billingAddressLine1;
  String? billingAddressLine2;
  String? billingAddressPostalCode;
  String? billingAddressState;
  String? billingEmail;
  String? billingName;
  String? billingPhone;
  String? cardPreview;
  bool? isActive;
  String? location;
  int? numPhysicalLicenses;
  int? numStreamLicenses;
  int? numVirtualLicenses;
  int? numWebLicenses;
  String? reason;
  Subscription? subscription;
  num? subscriptionEnd;
  num? trialEnd;

  BillingInfo({
    this.account,
    this.billingAddressCity,
    this.billingAddressCountry,
    this.billingAddressLine1,
    this.billingAddressLine2,
    this.billingAddressPostalCode,
    this.billingAddressState,
    this.billingEmail,
    this.billingName,
    this.billingPhone,
    this.cardPreview,
    this.isActive,
    this.location,
    this.numPhysicalLicenses,
    this.numStreamLicenses,
    this.numVirtualLicenses,
    this.numWebLicenses,
    this.reason,
    this.subscription,
    this.subscriptionEnd = 0,
    this.trialEnd = 0,
  });

  BillingInfo.fromMap(Map<String, dynamic> json) {
    account =
        json['account'] != null ? Location.fromMap(json['account']) : null;
    billingAddressCity = json['billingAddressCity'];
    billingAddressCountry = json['billingAddressCountry'];
    billingAddressLine1 = json['billingAddressLine1'];
    billingAddressLine2 = json['billingAddressLine2'];
    billingAddressPostalCode = json['billingAddressPostalCode'];
    billingAddressState = json['billingAddressState'];
    billingEmail = json['billingEmail'];
    billingName = json['billingName'];
    billingPhone = json['billingPhone'];
    cardPreview = json['cardPreview'];
    isActive = json['isActive'];
    location = json['location'];
    numPhysicalLicenses = json['numPhysicalLicenses'];
    numStreamLicenses = json['numStreamLicenses'];
    numVirtualLicenses = json['numVirtualLicenses'];
    numWebLicenses = json['numWebLicenses'];
    reason = json['reason'];
    subscription = json['subscription'] != null
        ? new Subscription.fromMap(json['subscription'])
        : null;
    subscriptionEnd = json['subscriptionEnd'];
    trialEnd = json['trialEnd'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.account != null) {
      data['account'] = this.account!.toMap();
    }
    data['billingAddressCity'] = this.billingAddressCity;
    data['billingAddressCountry'] = this.billingAddressCountry;
    data['billingAddressLine1'] = this.billingAddressLine1;
    data['billingAddressLine2'] = this.billingAddressLine2;
    data['billingAddressPostalCode'] = this.billingAddressPostalCode;
    data['billingAddressState'] = this.billingAddressState;
    data['billingEmail'] = this.billingEmail;
    data['billingName'] = this.billingName;
    data['billingPhone'] = this.billingPhone;
    data['cardPreview'] = this.cardPreview;
    data['isActive'] = this.isActive;
    data['location'] = this.location;
    data['numPhysicalLicenses'] = this.numPhysicalLicenses;
    data['numStreamLicenses'] = this.numStreamLicenses;
    data['numVirtualLicenses'] = this.numVirtualLicenses;
    data['numWebLicenses'] = this.numWebLicenses;
    data['reason'] = this.reason;
    if (this.subscription != null) {
      data['subscription'] = this.subscription!.toJson();
    }
    data['subscriptionEnd'] = this.subscriptionEnd;
    data['trialEnd'] = this.trialEnd;
    return data;
  }
}

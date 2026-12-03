class PayRequest {
  final String amount;
  final String currency;
  final String? name;
  final String cardCryptogramPacket;
  final String? invoiceId;
  final String? description;
  final String? accountId;
  final String? jsonData;

  PayRequest({
    required this.amount,
    required this.currency,
    this.name,
    required this.cardCryptogramPacket,
    this.invoiceId,
    this.description,
    this.accountId,
    this.jsonData,
  });

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};

    map['Amount'] = amount;
    map['Currency'] = currency;
    map['Name'] = name;
    map['CardCryptogramPacket'] = cardCryptogramPacket;
    map['InvoiceId'] = invoiceId;
    map['Description'] = description;
    map['AccountId'] = accountId;
    map['JsonData'] = jsonData;

    return map;
  }
}

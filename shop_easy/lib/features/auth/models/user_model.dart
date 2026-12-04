class UserAddress {
  final String address;
  final String city;
  final String state;
  final String postalCode;
  final String country;

  const UserAddress({
    this.address = '',
    this.city = '',
    this.state = '',
    this.postalCode = '',
    this.country = '',
  });

  factory UserAddress.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const UserAddress();
    return UserAddress(
      address: json['address'] as String? ?? '',
      city: json['city'] as String? ?? '',
      state: json['state'] as String? ?? '',
      postalCode: json['postalCode'] as String? ?? '',
      country: json['country'] as String? ?? '',
    );
  }

  String get shortAddress {
    final cityAddress = [
      address,
      city,
    ].where((value) => value.isNotEmpty).join(', ');
    return cityAddress.isEmpty ? 'Chưa cập nhật địa chỉ' : cityAddress;
  }

  bool get isEmpty =>
      address.isEmpty &&
      city.isEmpty &&
      state.isEmpty &&
      postalCode.isEmpty &&
      country.isEmpty;
}

class UserBank {
  final String cardType;
  final String cardNumber;
  final String cardExpire;
  final String currency;

  const UserBank({
    this.cardType = '',
    this.cardNumber = '',
    this.cardExpire = '',
    this.currency = '',
  });

  factory UserBank.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const UserBank();
    return UserBank(
      cardType: json['cardType'] as String? ?? '',
      cardNumber: json['cardNumber']?.toString() ?? '',
      cardExpire: json['cardExpire'] as String? ?? '',
      currency: json['currency'] as String? ?? '',
    );
  }

  String get maskedCard {
    if (cardNumber.isEmpty) {
      return cardType.isEmpty
          ? 'Chưa cập nhật phương thức thanh toán'
          : cardType;
    }

    final digits = cardNumber.replaceAll(RegExp(r'\D'), '');
    final lastFour = digits.length >= 4
        ? digits.substring(digits.length - 4)
        : digits;
    final label = cardType.isEmpty ? 'Thẻ' : cardType;
    return '$label •••• $lastFour';
  }

  bool get isEmpty =>
      cardType.isEmpty &&
      cardNumber.isEmpty &&
      cardExpire.isEmpty &&
      currency.isEmpty;
}

class User {
  final int id;
  final String username;
  final String firstName;
  final String lastName;
  final String email;
  final String image;
  final String role;
  final UserAddress? address;
  final UserBank? bank;

  User({
    required this.id,
    required this.username,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.image,
    this.role = '',
    this.address,
    this.bank,
  });

  String get fullName => '$firstName $lastName'.trim();
  bool get isAdmin => role.toLowerCase() == 'admin';

  factory User.fromJson(Map<String, dynamic> json) {
    final addressJson = json['address'];
    final bankJson = json['bank'];

    int parseId(dynamic value) {
      if (value is int) return value;
      if (value is num) return value.toInt();
      return int.tryParse(value?.toString() ?? '') ?? 0;
    }

    return User(
      id: parseId(json['id']),
      username: json['username'] as String? ?? '',
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
      email: json['email'] as String? ?? '',
      image: json['image'] as String? ?? '',
      role: json['role'] as String? ?? '',
      address: addressJson is Map<String, dynamic>
          ? UserAddress.fromJson(addressJson)
          : null,
      bank: bankJson is Map<String, dynamic>
          ? UserBank.fromJson(bankJson)
          : null,
    );
  }
}

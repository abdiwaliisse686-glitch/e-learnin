class Learner {
  const Learner({
    required this.name,
    required this.email,
    required this.passwordHash,
    required this.salt,
  });

  final String name;
  final String email;
  final String passwordHash;
  final String salt;

  factory Learner.fromJson(Map<String, dynamic> json) => Learner(
    name: json['name'] as String,
    email: json['email'] as String,
    passwordHash: json['passwordHash'] as String,
    salt: json['salt'] as String,
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'email': email,
    'passwordHash': passwordHash,
    'salt': salt,
  };

  Learner copyWith({
    String? name,
    String? email,
    String? passwordHash,
    String? salt,
  }) => Learner(
    name: name ?? this.name,
    email: email ?? this.email,
    passwordHash: passwordHash ?? this.passwordHash,
    salt: salt ?? this.salt,
  );
}

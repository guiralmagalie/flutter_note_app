class User {
  int? id;
  String email;
  String password;

  User({this.id, required this.email, required this.password});

  User.sansId({required this.email, required this.password}) : id = null;

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'email': email,
      'password': password,
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'],
      email: map['email'],
      password: map['password'],
    );
  }

  @override
  String toString() => 'User{id: $id, email: $email}';
}

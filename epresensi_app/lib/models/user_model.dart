class UserModel {
  final int? id;
  final String nama;
  final String email;
  final String password;
  final String role; // 'admin' atau 'user'

  UserModel({this.id, required this.nama, required this.email, required this.password, required this.role});

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'],
      nama: map['nama'],
      email: map['email'],
      password: map['password'],
      role: map['role'],
    );
  }

  Map<String, dynamic> toMap() {
    return {'id': id, 'nama': nama, 'email': email, 'password': password, 'role': role};
  }
}
class UserModel {
  final int id;
  final String name;
  final String email;
  final String nim;
  final String jurusan;
  final int angkatan;
  final String? profilePhotoPath;
  final String role;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.nim,
    required this.jurusan,
    required this.angkatan,
    this.profilePhotoPath,
    required this.role,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      nim: json['nim'] ?? '',
      jurusan: json['jurusan'] ?? '',
      angkatan: json['angkatan'] is String
          ? int.tryParse(json['angkatan']) ?? 0
          : json['angkatan'] ?? 0,
      profilePhotoPath: json['profile_photo_path'],
      role: json['role'] ?? 'student',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'nim': nim,
      'jurusan': jurusan,
      'angkatan': angkatan,
      'profile_photo_path': profilePhotoPath,
      'role': role,
    };
  }

  UserModel copyWith({
    int? id,
    String? name,
    String? email,
    String? nim,
    String? jurusan,
    int? angkatan,
    String? profilePhotoPath,
    String? role,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      nim: nim ?? this.nim,
      jurusan: jurusan ?? this.jurusan,
      angkatan: angkatan ?? this.angkatan,
      profilePhotoPath: profilePhotoPath ?? this.profilePhotoPath,
      role: role ?? this.role,
    );
  }
}

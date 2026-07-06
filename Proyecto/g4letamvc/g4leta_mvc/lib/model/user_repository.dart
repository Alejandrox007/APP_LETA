/// Grupo 4 — G4 LETA
/// Réplica Flutter del prototipo TaskFlow con arquitectura MVC.
///
/// CAPA: MODEL
/// UserRepository - Persistencia del perfil de usuario.
///
/// Almacenamiento en memoria (User?). Los datos se pierden al cerrar la app.
library;

import 'user.dart';

abstract class UserRepository {
  Future<User> getProfile();
  Future<User> updateProfile(UpdateUserDto dto);
}

class InMemoryUserRepository implements UserRepository {
  InMemoryUserRepository({User? initial}) : _user = initial;

  User? _user;

  @override
  Future<User> getProfile() async {
    return _user ??= createDefaultUser();
  }

  @override
  Future<User> updateProfile(UpdateUserDto dto) async {
    final User current = _user ??= createDefaultUser();
    final String? newAvatar =
        dto.clearAvatar ? null : (dto.avatarUrl ?? current.avatarUrl);
    _user = User(
      id: current.id,
      name: dto.name ?? current.name,
      email: dto.email ?? current.email,
      avatarUrl: newAvatar,
      createdAt: current.createdAt,
      preferences: dto.preferences ?? current.preferences,
    );
    return _user!;
  }
}

/**
 * CAPA: MODEL
 * UserRepository - Persistencia local del perfil de usuario
 * Patrón MVC - Capa Model
 */

import AsyncStorage from '@react-native-async-storage/async-storage';
import { User, UpdateUserDTO, createDefaultUser } from './User';

const USER_STORAGE_KEY = '@taskflow:user';

export class UserRepository {
  /**
   * Obtiene el perfil del usuario (crea uno por defecto si no existe)
   */
  async getProfile(): Promise<User> {
    try {
      const json = await AsyncStorage.getItem(USER_STORAGE_KEY);
      if (!json) {
        const defaultUser = createDefaultUser();
        await this._persist(defaultUser);
        return defaultUser;
      }
      return JSON.parse(json) as User;
    } catch (error) {
      console.error('[UserRepository] getProfile error:', error);
      return createDefaultUser();
    }
  }

  /**
   * Actualiza el perfil del usuario
   */
  async updateProfile(dto: UpdateUserDTO): Promise<User> {
    const current = await this.getProfile();
    const updated: User = {
      ...current,
      ...dto,
      preferences: {
        ...current.preferences,
        ...(dto.preferences ?? {}),
      },
    };
    await this._persist(updated);
    return updated;
  }

  private async _persist(user: User): Promise<void> {
    await AsyncStorage.setItem(USER_STORAGE_KEY, JSON.stringify(user));
  }
}

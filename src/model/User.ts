/**
 * CAPA: MODEL
 * Entidad de dominio User (Usuario)
 * Patrón MVC - Paper: "Impacto del patrón MVC en el mantenimiento de apps móviles multiplataforma"
 */

export interface User {
  id: string;
  name: string;
  email: string;
  avatarUrl: string | null;
  createdAt: string;
  preferences: UserPreferences;
}

export interface UserPreferences {
  theme: 'dark' | 'light';
  notificationsEnabled: boolean;
  defaultPriority: 'low' | 'medium' | 'high';
}

export interface UpdateUserDTO {
  name?: string;
  email?: string;
  avatarUrl?: string | null;
  preferences?: Partial<UserPreferences>;
}

export function createDefaultUser(): User {
  return {
    id: 'user_01',
    name: 'Usuario TaskFlow',
    email: 'usuario@taskflow.app',
    avatarUrl: null,
    createdAt: new Date().toISOString(),
    preferences: {
      theme: 'dark',
      notificationsEnabled: true,
      defaultPriority: 'medium',
    },
  };
}

export interface UserStats {
  totalTasks: number;
  completedTasks: number;
  pendingTasks: number;
  overdueTasks: number;
  completionRate: number; // 0-100
  streak: number;         // días consecutivos con actividad
}

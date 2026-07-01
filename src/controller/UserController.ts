/**
 * CAPA: CONTROLLER
 * UserController - Lógica de presentación del perfil de usuario
 * Patrón MVC
 */

import { useState, useCallback } from 'react';
import { User, UpdateUserDTO, UserStats } from '../model/User';
import { UserRepository } from '../model/UserRepository';
import { Task, isTaskOverdue } from '../model/Task';

const userRepository = new UserRepository();

export function useUserController() {
  const [user, setUser] = useState<User | null>(null);
  const [isLoading, setIsLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const fetchProfile = useCallback(async () => {
    setIsLoading(true);
    setError(null);
    try {
      const profile = await userRepository.getProfile();
      setUser(profile);
    } catch (e) {
      setError('Error al cargar el perfil.');
    } finally {
      setIsLoading(false);
    }
  }, []);

  const updateProfile = useCallback(async (dto: UpdateUserDTO): Promise<boolean> => {
    setIsLoading(true);
    setError(null);
    try {
      const updated = await userRepository.updateProfile(dto);
      setUser(updated);
      return true;
    } catch (e) {
      setError('No se pudo actualizar el perfil.');
      return false;
    } finally {
      setIsLoading(false);
    }
  }, []);

  /**
   * Calcula estadísticas del usuario a partir de sus tareas
   * (lógica de presentación encapsulada en el Controller)
   */
  const computeStats = useCallback((tasks: Task[]): UserStats => {
    const total = tasks.length;
    const completed = tasks.filter((t) => t.status === 'completed').length;
    const pending = tasks.filter((t) => t.status === 'pending').length;
    const overdue = tasks.filter((t) => isTaskOverdue(t)).length;
    const completionRate = total > 0 ? Math.round((completed / total) * 100) : 0;

    // Calcular streak (días consecutivos - simplificado para prototipo)
    const streak = computeStreak(tasks);

    return { totalTasks: total, completedTasks: completed, pendingTasks: pending, overdueTasks: overdue, completionRate, streak };
  }, []);

  return {
    user,
    isLoading,
    error,
    fetchProfile,
    updateProfile,
    computeStats,
    clearError: () => setError(null),
    // Nombre corto para la UI
    displayName: user?.name.split(' ')[0] ?? 'Usuario',
    avatarInitials: user ? user.name.substring(0, 2).toUpperCase() : 'TF',
  };
}

function computeStreak(tasks: Task[]): number {
  const completedDates = tasks
    .filter((t) => t.status === 'completed')
    .map((t) => new Date(t.updatedAt).toDateString());

  const uniqueDates = [...new Set(completedDates)].sort().reverse();
  let streak = 0;
  const today = new Date();

  for (let i = 0; i < uniqueDates.length; i++) {
    const expected = new Date(today);
    expected.setDate(today.getDate() - i);
    if (uniqueDates[i] === expected.toDateString()) {
      streak++;
    } else {
      break;
    }
  }
  return streak;
}

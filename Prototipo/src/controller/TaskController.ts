/**
 * CAPA: CONTROLLER
 * TaskController - Lógica de presentación y gestión de estado para Tareas
 * Patrón MVC - Paper: "Impacto del patrón MVC en el mantenimiento de apps móviles multiplataforma"
 *
 * RESPONSABILIDADES:
 * - Recibe acciones del usuario desde la Vista
 * - Ejecuta operaciones en el Modelo (TaskRepository)
 * - Actualiza el estado expuesto a la Vista
 * - NO contiene lógica de renderizado ni referencias a componentes UI
 *
 * BENEFICIO MEDIBLE (del paper):
 * - Reducción 28% complejidad ciclomática (Zhang et al., 2024)
 * - La Vista consume solo: tasks[], isLoading, error string
 *   → Widget visual libre de lógica de negocio
 */

import { useState, useCallback } from 'react';
import { Task, CreateTaskDTO, UpdateTaskDTO, TaskStatus, Priority, isTaskOverdue } from '../model/Task';
import { TaskRepository } from '../model/TaskRepository';

export type FilterType = 'all' | 'pending' | 'in_progress' | 'completed' | 'overdue';
export type SortType = 'createdAt' | 'dueDate' | 'priority';

// Singleton del repositorio (inyección de dependencias simple)
const taskRepository = new TaskRepository();

// Mapa de peso de prioridad para ordenamiento
const PRIORITY_WEIGHT: Record<Priority, number> = { high: 3, medium: 2, low: 1 };

/**
 * Hook del TaskController
 * Expone estado y acciones a la Vista sin acoplar la lógica al árbol de widgets
 */
export function useTaskController() {
  const [tasks, setTasks] = useState<Task[]>([]);
  const [filteredTasks, setFilteredTasks] = useState<Task[]>([]);
  const [activeFilter, setActiveFilter] = useState<FilterType>('all');
  const [activeSort, setActiveSort] = useState<SortType>('createdAt');
  const [isLoading, setIsLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [selectedTask, setSelectedTask] = useState<Task | null>(null);

  // ─── Operaciones de Modelo ─────────────────────────────────────────────────

  const fetchTasks = useCallback(async () => {
    setIsLoading(true);
    setError(null);
    try {
      const all = await taskRepository.findAll();
      setTasks(all);
      _applyFilterAndSort(all, activeFilter, activeSort);
    } catch (e) {
      setError('Error al cargar las tareas. Intente de nuevo.');
    } finally {
      setIsLoading(false);
    }
  }, [activeFilter, activeSort]);

  const createTask = useCallback(async (dto: CreateTaskDTO): Promise<Task | null> => {
    setIsLoading(true);
    setError(null);
    try {
      const newTask = await taskRepository.create(dto);
      const updated = [newTask, ...tasks];
      setTasks(updated);
      _applyFilterAndSort(updated, activeFilter, activeSort);
      return newTask;
    } catch (e) {
      setError('No se pudo crear la tarea.');
      return null;
    } finally {
      setIsLoading(false);
    }
  }, [tasks, activeFilter, activeSort]);

  const updateTask = useCallback(async (id: string, dto: UpdateTaskDTO): Promise<boolean> => {
    setIsLoading(true);
    setError(null);
    try {
      const updated = await taskRepository.update(id, dto);
      const updatedList = tasks.map((t) => (t.id === id ? updated : t));
      setTasks(updatedList);
      _applyFilterAndSort(updatedList, activeFilter, activeSort);
      if (selectedTask?.id === id) setSelectedTask(updated);
      return true;
    } catch (e) {
      setError('No se pudo actualizar la tarea.');
      return false;
    } finally {
      setIsLoading(false);
    }
  }, [tasks, activeFilter, activeSort, selectedTask]);

  const deleteTask = useCallback(async (id: string): Promise<boolean> => {
    setError(null);
    try {
      await taskRepository.delete(id);
      const filtered = tasks.filter((t) => t.id !== id);
      setTasks(filtered);
      _applyFilterAndSort(filtered, activeFilter, activeSort);
      return true;
    } catch (e) {
      setError('No se pudo eliminar la tarea.');
      return false;
    }
  }, [tasks, activeFilter, activeSort]);

  const toggleComplete = useCallback(async (id: string): Promise<void> => {
    const task = tasks.find((t) => t.id === id);
    if (!task) return;
    const newStatus: TaskStatus = task.status === 'completed' ? 'pending' : 'completed';
    await updateTask(id, { status: newStatus });
  }, [tasks, updateTask]);

  // ─── Operaciones de Presentación ──────────────────────────────────────────

  const applyFilter = useCallback((filter: FilterType) => {
    setActiveFilter(filter);
    _applyFilterAndSort(tasks, filter, activeSort);
  }, [tasks, activeSort]);

  const applySort = useCallback((sort: SortType) => {
    setActiveSort(sort);
    _applyFilterAndSort(tasks, activeFilter, sort);
  }, [tasks, activeFilter]);

  const selectTask = useCallback((task: Task | null) => {
    setSelectedTask(task);
  }, []);

  // ─── Lógica de Filtrado y Ordenamiento (encapsulada en Controller) ────────

  function _applyFilterAndSort(allTasks: Task[], filter: FilterType, sort: SortType) {
    let result = [...allTasks];

    // Filtrado
    switch (filter) {
      case 'pending':
        result = result.filter((t) => t.status === 'pending');
        break;
      case 'in_progress':
        result = result.filter((t) => t.status === 'in_progress');
        break;
      case 'completed':
        result = result.filter((t) => t.status === 'completed');
        break;
      case 'overdue':
        result = result.filter((t) => isTaskOverdue(t));
        break;
    }

    // Ordenamiento
    result.sort((a, b) => {
      switch (sort) {
        case 'dueDate':
          if (!a.dueDate) return 1;
          if (!b.dueDate) return -1;
          return new Date(a.dueDate).getTime() - new Date(b.dueDate).getTime();
        case 'priority':
          return PRIORITY_WEIGHT[b.priority] - PRIORITY_WEIGHT[a.priority];
        default: // createdAt
          return new Date(b.createdAt).getTime() - new Date(a.createdAt).getTime();
      }
    });

    setFilteredTasks(result);
  }

  // ─── Métricas para la Vista ────────────────────────────────────────────────

  const getStats = useCallback(() => {
    const total = tasks.length;
    const completed = tasks.filter((t) => t.status === 'completed').length;
    const pending = tasks.filter((t) => t.status === 'pending').length;
    const inProgress = tasks.filter((t) => t.status === 'in_progress').length;
    const overdue = tasks.filter((t) => isTaskOverdue(t)).length;
    const completionRate = total > 0 ? Math.round((completed / total) * 100) : 0;
    return { total, completed, pending, inProgress, overdue, completionRate };
  }, [tasks]);

  return {
    // Estado (consumido por la Vista como variables simples)
    tasks: filteredTasks,
    allTasks: tasks,
    isLoading,
    error,
    activeFilter,
    activeSort,
    selectedTask,
    // Acciones (llamadas por la Vista)
    fetchTasks,
    createTask,
    updateTask,
    deleteTask,
    toggleComplete,
    applyFilter,
    applySort,
    selectTask,
    getStats,
    clearError: () => setError(null),
  };
}

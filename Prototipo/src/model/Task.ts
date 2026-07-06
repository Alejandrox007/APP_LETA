/**
 * CAPA: MODEL
 * Entidad de dominio Task (Tarea)
 * Patrón MVC - Paper: "Impacto del patrón MVC en el mantenimiento de apps móviles multiplataforma"
 *
 * El Modelo no posee conocimiento de la interfaz gráfica (ISO/IEC 25010)
 */

export type Priority = 'low' | 'medium' | 'high';
export type TaskStatus = 'pending' | 'in_progress' | 'completed';

export interface Task {
  id: string;
  title: string;
  description: string;
  priority: Priority;
  status: TaskStatus;
  dueDate: string | null;      // ISO 8601 date string
  createdAt: string;           // ISO 8601 date string
  updatedAt: string;           // ISO 8601 date string
  categoryId: string | null;
  tags: string[];
}

export interface CreateTaskDTO {
  title: string;
  description?: string;
  priority?: Priority;
  dueDate?: string | null;
  categoryId?: string | null;
  tags?: string[];
}

export interface UpdateTaskDTO {
  title?: string;
  description?: string;
  priority?: Priority;
  status?: TaskStatus;
  dueDate?: string | null;
  tags?: string[];
}

/**
 * Crea una nueva instancia de Task con valores por defecto (Factory method)
 */
export function createTask(dto: CreateTaskDTO): Task {
  const now = new Date().toISOString();
  return {
    id: generateId(),
    title: dto.title,
    description: dto.description ?? '',
    priority: dto.priority ?? 'medium',
    status: 'pending',
    dueDate: dto.dueDate ?? null,
    createdAt: now,
    updatedAt: now,
    categoryId: dto.categoryId ?? null,
    tags: dto.tags ?? [],
  };
}

/**
 * Verifica si una tarea está vencida
 */
export function isTaskOverdue(task: Task): boolean {
  if (!task.dueDate || task.status === 'completed') return false;
  return new Date(task.dueDate) < new Date();
}

/**
 * Genera un ID único simple (en producción usar uuid)
 */
function generateId(): string {
  return Date.now().toString(36) + Math.random().toString(36).substring(2);
}

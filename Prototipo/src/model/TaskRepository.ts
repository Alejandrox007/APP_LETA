/**
 * CAPA: MODEL
 * TaskRepository - Abstracción de persistencia local para Tareas
 * Patrón MVC - Capa Model
 *
 * El repositorio abstrae AsyncStorage para que el Controller
 * nunca dependa del mecanismo físico de almacenamiento.
 * Métricas: reduce CBO (acoplamiento) y mejora LCOM (cohesión)
 */

import AsyncStorage from '@react-native-async-storage/async-storage';
import { Task, CreateTaskDTO, UpdateTaskDTO, createTask } from './Task';

const TASKS_STORAGE_KEY = '@taskflow:tasks';

export class TaskRepository {
  /**
   * Obtiene todas las tareas persistidas
   */
  async findAll(): Promise<Task[]> {
    try {
      const json = await AsyncStorage.getItem(TASKS_STORAGE_KEY);
      if (!json) return this._getSeedTasks();
      return JSON.parse(json) as Task[];
    } catch (error) {
      console.error('[TaskRepository] findAll error:', error);
      return [];
    }
  }

  /**
   * Busca una tarea por su ID
   */
  async findById(id: string): Promise<Task | null> {
    const tasks = await this.findAll();
    return tasks.find((t) => t.id === id) ?? null;
  }

  /**
   * Crea y persiste una nueva tarea
   */
  async create(dto: CreateTaskDTO): Promise<Task> {
    const tasks = await this.findAll();
    const newTask = createTask(dto);
    tasks.unshift(newTask); // más reciente primero
    await this._persist(tasks);
    return newTask;
  }

  /**
   * Actualiza los campos de una tarea existente
   */
  async update(id: string, dto: UpdateTaskDTO): Promise<Task> {
    const tasks = await this.findAll();
    const index = tasks.findIndex((t) => t.id === id);
    if (index === -1) throw new Error(`Task ${id} not found`);

    const updated: Task = {
      ...tasks[index],
      ...dto,
      updatedAt: new Date().toISOString(),
    };
    tasks[index] = updated;
    await this._persist(tasks);
    return updated;
  }

  /**
   * Elimina una tarea por ID
   */
  async delete(id: string): Promise<void> {
    const tasks = await this.findAll();
    const filtered = tasks.filter((t) => t.id !== id);
    await this._persist(filtered);
  }

  /**
   * Persiste el array completo en AsyncStorage
   */
  private async _persist(tasks: Task[]): Promise<void> {
    await AsyncStorage.setItem(TASKS_STORAGE_KEY, JSON.stringify(tasks));
  }

  /**
   * Datos semilla para la primera ejecución (prototipo)
   */
  private _getSeedTasks(): Task[] {
    const now = new Date();
    const tomorrow = new Date(now);
    tomorrow.setDate(tomorrow.getDate() + 1);
    const yesterday = new Date(now);
    yesterday.setDate(yesterday.getDate() - 1);

    return [
      createTask({
        title: 'Revisar métricas de mantenibilidad',
        description: 'Analizar complejidad ciclomática con dart_code_metrics y comparar con implementación sin patrón.',
        priority: 'high',
        dueDate: tomorrow.toISOString(),
        tags: ['MVC', 'Flutter', 'análisis'],
      }),
      createTask({
        title: 'Implementar capa Controller de TaskFlow',
        description: 'Crear TaskController con métodos fetch, create, update, delete desacoplados de la UI.',
        priority: 'high',
        dueDate: now.toISOString(),
        tags: ['MVC', 'controller'],
      }),
      createTask({
        title: 'Documentar patrón MVC en Flutter',
        description: 'Escribir sección 3 del paper con diagrama de flujo de control e intermediación del estado.',
        priority: 'medium',
        dueDate: yesterday.toISOString(),
        tags: ['paper', 'documentación'],
      }),
      createTask({
        title: 'Configurar Zotero con referencias PRISMA',
        description: 'Organizar 9 estudios empíricos seleccionados y crear carpetas por categoría.',
        priority: 'low',
        dueDate: null,
        tags: ['bibliografía', 'PRISMA'],
      }),
      createTask({
        title: 'Pruebas unitarias del controlador',
        description: 'Escribir tests sin instanciar widgets: ventaja clave de MVC en Flutter.',
        priority: 'medium',
        dueDate: null,
        tags: ['testing', 'MVC'],
      }),
    ];
  }
}

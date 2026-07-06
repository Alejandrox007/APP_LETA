/**
 * Tipos de la navegación de React Navigation
 * Centralizar aquí evita strings sueltos en la app
 */

export type RootStackParamList = {
  Home: undefined;
  TaskDetail: {
    taskId: string | null;
    mode: 'create' | 'edit';
  };
  Profile: undefined;
};

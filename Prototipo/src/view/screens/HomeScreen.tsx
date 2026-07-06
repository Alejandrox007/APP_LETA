/**
 * CAPA: VIEW - Pantalla Completa
 * HomeScreen - Pantalla principal de gestión de tareas
 * Patrón MVC - Paper: "Impacto del patrón MVC en el mantenimiento de apps móviles multiplataforma"
 *
 * PRINCIPIO MVC APLICADO:
 * Esta Vista NO contiene lógica de negocio. Consume datos del TaskController
 * y delega todas las acciones al Controller inmediatamente.
 * Beneficio: cambiar el layout (lista → cuadrícula) sin tocar Controller/Model
 * → Reducción 35% en tiempo de cambios UI (Jabangwe et al., 2022)
 */

import React, { useEffect, useCallback } from 'react';
import {
  View,
  Text,
  FlatList,
  StyleSheet,
  SafeAreaView,
  TouchableOpacity,
  Alert,
  RefreshControl,
  StatusBar,
  ActivityIndicator,
} from 'react-native';
import { NativeStackNavigationProp } from '@react-navigation/native-stack';
import { useTaskController } from '../../controller/TaskController';
import { useUserController } from '../../controller/UserController';
import { Task, isTaskOverdue } from '../../model/Task';
import { TaskCard } from '../components/TaskCard';
import { FilterBar } from '../components/FilterBar';
import { StatsCard } from '../components/StatsCard';
import { Colors, Spacing, FontSize, FontWeight, BorderRadius, Shadow } from '../../theme/colors';
import { RootStackParamList } from '../../navigation/types';

type HomeScreenNavigationProp = NativeStackNavigationProp<RootStackParamList, 'Home'>;

interface HomeScreenProps {
  navigation: HomeScreenNavigationProp;
}

export const HomeScreen: React.FC<HomeScreenProps> = ({ navigation }) => {
  // ── Controller instantiation ─────────────────────────────────────────────
  // La Vista solo consume variables simples del Controller (string, boolean, array)
  const {
    tasks,
    allTasks,
    isLoading,
    error,
    activeFilter,
    fetchTasks,
    toggleComplete,
    deleteTask,
    applyFilter,
    getStats,
    clearError,
  } = useTaskController();

  const { user, fetchProfile, displayName, avatarInitials } = useUserController();

  // ── Ciclo de vida (equivalente a initState en Flutter) ───────────────────
  useEffect(() => {
    fetchTasks();
    fetchProfile();
  }, []);

  // Mostrar error si el Controller reporta uno
  useEffect(() => {
    if (error) {
      Alert.alert('Error', error, [{ text: 'OK', onPress: clearError }]);
    }
  }, [error]);

  const stats = getStats();

  // ── Acciones delegadas al Controller ─────────────────────────────────────
  const handleTaskPress = useCallback((task: Task) => {
    navigation.navigate('TaskDetail', { taskId: task.id, mode: 'edit' });
  }, [navigation]);

  const handleToggleComplete = useCallback((id: string) => {
    toggleComplete(id);
  }, [toggleComplete]);

  const handleDelete = useCallback((id: string) => {
    Alert.alert(
      'Eliminar tarea',
      '¿Estás seguro de que deseas eliminar esta tarea?',
      [
        { text: 'Cancelar', style: 'cancel' },
        {
          text: 'Eliminar',
          style: 'destructive',
          onPress: () => deleteTask(id),
        },
      ]
    );
  }, [deleteTask]);

  const handleCreateTask = () => {
    navigation.navigate('TaskDetail', { taskId: null, mode: 'create' });
  };

  // ── Render ────────────────────────────────────────────────────────────────

  const renderEmpty = () => (
    <View style={styles.emptyContainer}>
      <Text style={styles.emptyIcon}>🎉</Text>
      <Text style={styles.emptyTitle}>
        {activeFilter === 'completed' ? '¡Sin completadas aún!' :
         activeFilter === 'overdue' ? '¡Sin vencidas! Excelente.' :
         '¡Sin tareas aquí!'}
      </Text>
      <Text style={styles.emptySubtitle}>
        {activeFilter === 'all' ? 'Crea tu primera tarea con el botón +' : 'Cambia el filtro para ver otras tareas.'}
      </Text>
    </View>
  );

  const renderHeader = () => (
    <View>
      {/* Cabecera de usuario */}
      <View style={styles.userHeader}>
        <View>
          <Text style={styles.greeting}>Buenos días,</Text>
          <Text style={styles.userName}>{displayName} 👋</Text>
        </View>
        <TouchableOpacity
          style={styles.avatarButton}
          onPress={() => navigation.navigate('Profile')}
        >
          <Text style={styles.avatarText}>{avatarInitials}</Text>
        </TouchableOpacity>
      </View>

      {/* Tarjeta de estadísticas */}
      <StatsCard
        totalTasks={stats.total}
        completedTasks={stats.completed}
        pendingTasks={stats.pending}
        overdueTasks={stats.overdue}
        completionRate={stats.completionRate}
        streak={2}
      />

      {/* Sección de filtros */}
      <View style={styles.sectionHeader}>
        <Text style={styles.sectionTitle}>Mis Tareas</Text>
        <Text style={styles.taskCount}>{tasks.length} tareas</Text>
      </View>
      <FilterBar
        activeFilter={activeFilter}
        onFilterChange={applyFilter}
        counts={{
          all: allTasks.length,
          pending: allTasks.filter((t) => t.status === 'pending').length,
          inProgress: allTasks.filter((t) => t.status === 'in_progress').length,
          completed: allTasks.filter((t) => t.status === 'completed').length,
          overdue: allTasks.filter((t) => isTaskOverdue(t)).length,
        }}
      />
    </View>
  );

  return (
    <SafeAreaView style={styles.safeArea}>
      <StatusBar barStyle="light-content" backgroundColor={Colors.background} />

      {isLoading && tasks.length === 0 ? (
        <View style={styles.loadingContainer}>
          <ActivityIndicator size="large" color={Colors.primary} />
          <Text style={styles.loadingText}>Cargando tareas...</Text>
        </View>
      ) : (
        <FlatList
          data={tasks}
          keyExtractor={(item) => item.id}
          renderItem={({ item }) => (
            <TaskCard
              task={item}
              onPress={handleTaskPress}
              onToggleComplete={handleToggleComplete}
              onDelete={handleDelete}
            />
          )}
          ListHeaderComponent={renderHeader}
          ListEmptyComponent={renderEmpty}
          contentContainerStyle={styles.listContent}
          showsVerticalScrollIndicator={false}
          refreshControl={
            <RefreshControl
              refreshing={isLoading}
              onRefresh={fetchTasks}
              tintColor={Colors.primary}
              colors={[Colors.primary]}
            />
          }
        />
      )}

      {/* FAB - Botón crear tarea */}
      <TouchableOpacity style={styles.fab} onPress={handleCreateTask} activeOpacity={0.85}>
        <Text style={styles.fabIcon}>+</Text>
      </TouchableOpacity>
    </SafeAreaView>
  );
};

const styles = StyleSheet.create({
  safeArea: {
    flex: 1,
    backgroundColor: Colors.background,
  },
  loadingContainer: {
    flex: 1,
    alignItems: 'center',
    justifyContent: 'center',
    gap: Spacing.md,
  },
  loadingText: {
    color: Colors.textSecondary,
    fontSize: FontSize.md,
  },
  listContent: {
    paddingBottom: 100,
  },
  // Cabecera de usuario
  userHeader: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    paddingHorizontal: Spacing.lg,
    paddingTop: Spacing.lg,
    paddingBottom: Spacing.md,
  },
  greeting: {
    fontSize: FontSize.sm,
    color: Colors.textSecondary,
  },
  userName: {
    fontSize: FontSize.xxl,
    fontWeight: FontWeight.bold,
    color: Colors.textPrimary,
  },
  avatarButton: {
    width: 46,
    height: 46,
    borderRadius: 23,
    backgroundColor: Colors.primaryGlow,
    borderWidth: 2,
    borderColor: Colors.primary,
    alignItems: 'center',
    justifyContent: 'center',
  },
  avatarText: {
    color: Colors.primary,
    fontWeight: FontWeight.bold,
    fontSize: FontSize.md,
  },
  // Sección
  sectionHeader: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'center',
    paddingHorizontal: Spacing.lg,
    paddingTop: Spacing.lg,
    paddingBottom: Spacing.xs,
  },
  sectionTitle: {
    fontSize: FontSize.lg,
    fontWeight: FontWeight.bold,
    color: Colors.textPrimary,
  },
  taskCount: {
    fontSize: FontSize.sm,
    color: Colors.textSecondary,
  },
  // Empty state
  emptyContainer: {
    flex: 1,
    alignItems: 'center',
    justifyContent: 'center',
    padding: Spacing.xxl,
    gap: Spacing.md,
    marginTop: Spacing.xxl,
  },
  emptyIcon: {
    fontSize: 64,
  },
  emptyTitle: {
    fontSize: FontSize.xl,
    fontWeight: FontWeight.bold,
    color: Colors.textPrimary,
    textAlign: 'center',
  },
  emptySubtitle: {
    fontSize: FontSize.md,
    color: Colors.textSecondary,
    textAlign: 'center',
    lineHeight: 22,
  },
  // FAB
  fab: {
    position: 'absolute',
    bottom: Spacing.xl,
    right: Spacing.xl,
    width: 60,
    height: 60,
    borderRadius: 30,
    backgroundColor: Colors.primary,
    alignItems: 'center',
    justifyContent: 'center',
    ...Shadow.large,
  },
  fabIcon: {
    fontSize: 32,
    color: Colors.textOnPrimary,
    lineHeight: 36,
    fontWeight: FontWeight.regular,
  },
});

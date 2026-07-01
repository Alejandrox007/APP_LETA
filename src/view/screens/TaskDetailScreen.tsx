/**
 * CAPA: VIEW - Pantalla Completa
 * TaskDetailScreen - Crear / Editar tarea
 * Patrón MVC
 *
 * PRINCIPIO: La Vista solo renderiza el formulario y delega la lógica
 * de validación y guardado al Controller.
 */

import React, { useEffect, useState, useCallback } from 'react';
import {
  View,
  Text,
  TextInput,
  StyleSheet,
  SafeAreaView,
  ScrollView,
  TouchableOpacity,
  Alert,
  StatusBar,
  KeyboardAvoidingView,
  Platform,
} from 'react-native';
import { NativeStackNavigationProp } from '@react-navigation/native-stack';
import { RouteProp } from '@react-navigation/native';
import { useTaskController } from '../../controller/TaskController';
import { Priority, TaskStatus } from '../../model/Task';
import { PrimaryButton } from '../components/PrimaryButton';
import { Colors, Spacing, BorderRadius, FontSize, FontWeight, Shadow } from '../../theme/colors';
import { RootStackParamList } from '../../navigation/types';

type TaskDetailNavigationProp = NativeStackNavigationProp<RootStackParamList, 'TaskDetail'>;
type TaskDetailRouteProp = RouteProp<RootStackParamList, 'TaskDetail'>;

interface TaskDetailScreenProps {
  navigation: TaskDetailNavigationProp;
  route: TaskDetailRouteProp;
}

const PRIORITY_OPTIONS: { value: Priority; label: string; color: string; icon: string }[] = [
  { value: 'high', label: 'Alta', color: Colors.priorityHigh, icon: '🔴' },
  { value: 'medium', label: 'Media', color: Colors.priorityMedium, icon: '🟡' },
  { value: 'low', label: 'Baja', color: Colors.priorityLow, icon: '🟢' },
];

const STATUS_OPTIONS: { value: TaskStatus; label: string; icon: string }[] = [
  { value: 'pending', label: 'Pendiente', icon: '⏳' },
  { value: 'in_progress', label: 'En progreso', icon: '🔄' },
  { value: 'completed', label: 'Completada', icon: '✅' },
];

export const TaskDetailScreen: React.FC<TaskDetailScreenProps> = ({ navigation, route }) => {
  const { taskId, mode } = route.params;
  const isEditing = mode === 'edit';

  const { createTask, updateTask, allTasks, fetchTasks, isLoading, error, clearError } = useTaskController();

  // Cargar datos si es edición
  useEffect(() => {
    if (isEditing) fetchTasks();
  }, []);

  // Estado local del formulario (datos primitivos expuestos por Controller)
  const [title, setTitle] = useState('');
  const [description, setDescription] = useState('');
  const [priority, setPriority] = useState<Priority>('medium');
  const [status, setStatus] = useState<TaskStatus>('pending');
  const [dueDate, setDueDate] = useState('');
  const [tags, setTags] = useState('');

  // Cargar datos si es edición
  useEffect(() => {
    if (isEditing && taskId) {
      const task = allTasks.find((t) => t.id === taskId);
      if (task) {
        setTitle(task.title);
        setDescription(task.description);
        setPriority(task.priority);
        setStatus(task.status);
        setDueDate(task.dueDate ? new Date(task.dueDate).toISOString().split('T')[0] : '');
        setTags(task.tags.join(', '));
      }
    }
  }, [taskId, isEditing, allTasks]);

  useEffect(() => {
    if (error) {
      Alert.alert('Error', error, [{ text: 'OK', onPress: clearError }]);
    }
  }, [error]);

  // Guardar - delega al Controller
  const handleSave = useCallback(async () => {
    if (!title.trim()) {
      Alert.alert('Campo requerido', 'El título de la tarea es obligatorio.');
      return;
    }

    const tagsArray = tags.split(',').map((t) => t.trim()).filter(Boolean);
    const dueDateISO = dueDate ? new Date(dueDate).toISOString() : null;

    let success = false;
    if (isEditing && taskId) {
      success = await updateTask(taskId, {
        title: title.trim(),
        description: description.trim(),
        priority,
        status,
        dueDate: dueDateISO,
        tags: tagsArray,
      });
    } else {
      const created = await createTask({
        title: title.trim(),
        description: description.trim(),
        priority,
        dueDate: dueDateISO,
        tags: tagsArray,
      });
      success = !!created;
    }

    if (success) navigation.goBack();
  }, [title, description, priority, status, dueDate, tags, isEditing, taskId]);

  return (
    <SafeAreaView style={styles.safeArea}>
      <StatusBar barStyle="light-content" backgroundColor={Colors.background} />

      {/* Cabecera */}
      <View style={styles.header}>
        <TouchableOpacity onPress={() => navigation.goBack()} style={styles.backButton}>
          <Text style={styles.backIcon}>←</Text>
        </TouchableOpacity>
        <Text style={styles.headerTitle}>
          {isEditing ? 'Editar Tarea' : 'Nueva Tarea'}
        </Text>
        <View style={{ width: 40 }} />
      </View>

      <KeyboardAvoidingView
        style={{ flex: 1 }}
        behavior={Platform.OS === 'ios' ? 'padding' : undefined}
      >
        <ScrollView
          style={styles.form}
          showsVerticalScrollIndicator={false}
          contentContainerStyle={styles.formContent}
        >
          {/* Título */}
          <View style={styles.fieldGroup}>
            <Text style={styles.fieldLabel}>Título *</Text>
            <TextInput
              style={styles.input}
              value={title}
              onChangeText={setTitle}
              placeholder="¿Qué necesitas hacer?"
              placeholderTextColor={Colors.textMuted}
              maxLength={100}
              autoFocus={!isEditing}
            />
          </View>

          {/* Descripción */}
          <View style={styles.fieldGroup}>
            <Text style={styles.fieldLabel}>Descripción</Text>
            <TextInput
              style={[styles.input, styles.textArea]}
              value={description}
              onChangeText={setDescription}
              placeholder="Añade más detalles..."
              placeholderTextColor={Colors.textMuted}
              multiline
              numberOfLines={4}
              maxLength={500}
            />
          </View>

          {/* Prioridad */}
          <View style={styles.fieldGroup}>
            <Text style={styles.fieldLabel}>Prioridad</Text>
            <View style={styles.optionsRow}>
              {PRIORITY_OPTIONS.map((opt) => (
                <TouchableOpacity
                  key={opt.value}
                  style={[
                    styles.optionChip,
                    priority === opt.value && { borderColor: opt.color, backgroundColor: `${opt.color}20` },
                  ]}
                  onPress={() => setPriority(opt.value)}
                >
                  <Text style={styles.optionIcon}>{opt.icon}</Text>
                  <Text style={[styles.optionLabel, priority === opt.value && { color: opt.color, fontWeight: FontWeight.bold }]}>
                    {opt.label}
                  </Text>
                </TouchableOpacity>
              ))}
            </View>
          </View>

          {/* Estado (solo en edición) */}
          {isEditing && (
            <View style={styles.fieldGroup}>
              <Text style={styles.fieldLabel}>Estado</Text>
              <View style={styles.optionsColumn}>
                {STATUS_OPTIONS.map((opt) => (
                  <TouchableOpacity
                    key={opt.value}
                    style={[
                      styles.statusOption,
                      status === opt.value && styles.statusOptionActive,
                    ]}
                    onPress={() => setStatus(opt.value)}
                  >
                    <Text style={styles.optionIcon}>{opt.icon}</Text>
                    <Text style={[styles.statusLabel, status === opt.value && styles.statusLabelActive]}>
                      {opt.label}
                    </Text>
                    {status === opt.value && <Text style={styles.checkSelected}>✓</Text>}
                  </TouchableOpacity>
                ))}
              </View>
            </View>
          )}

          {/* Fecha de vencimiento */}
          <View style={styles.fieldGroup}>
            <Text style={styles.fieldLabel}>📅 Fecha límite (YYYY-MM-DD)</Text>
            <TextInput
              style={styles.input}
              value={dueDate}
              onChangeText={setDueDate}
              placeholder="Ej: 2026-07-15"
              placeholderTextColor={Colors.textMuted}
              keyboardType="numbers-and-punctuation"
              maxLength={10}
            />
          </View>

          {/* Etiquetas */}
          <View style={styles.fieldGroup}>
            <Text style={styles.fieldLabel}>🏷 Etiquetas (separadas por coma)</Text>
            <TextInput
              style={styles.input}
              value={tags}
              onChangeText={setTags}
              placeholder="Ej: MVC, Flutter, análisis"
              placeholderTextColor={Colors.textMuted}
            />
          </View>

          {/* Botones */}
          <View style={styles.actions}>
            <PrimaryButton
              label={isEditing ? 'Guardar cambios' : 'Crear tarea'}
              onPress={handleSave}
              loading={isLoading}
              icon={isEditing ? '💾' : '✚'}
              style={styles.saveButton}
            />
            <PrimaryButton
              label="Cancelar"
              onPress={() => navigation.goBack()}
              variant="ghost"
            />
          </View>
        </ScrollView>
      </KeyboardAvoidingView>
    </SafeAreaView>
  );
};

const styles = StyleSheet.create({
  safeArea: {
    flex: 1,
    backgroundColor: Colors.background,
  },
  header: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    paddingHorizontal: Spacing.lg,
    paddingVertical: Spacing.md,
    borderBottomWidth: 1,
    borderBottomColor: Colors.border,
  },
  backButton: {
    width: 40,
    height: 40,
    borderRadius: 20,
    backgroundColor: Colors.backgroundCard,
    alignItems: 'center',
    justifyContent: 'center',
  },
  backIcon: {
    fontSize: FontSize.xl,
    color: Colors.textPrimary,
  },
  headerTitle: {
    fontSize: FontSize.lg,
    fontWeight: FontWeight.bold,
    color: Colors.textPrimary,
  },
  form: { flex: 1 },
  formContent: {
    padding: Spacing.lg,
    gap: Spacing.lg,
    paddingBottom: Spacing.xxl,
  },
  fieldGroup: { gap: Spacing.sm },
  fieldLabel: {
    fontSize: FontSize.sm,
    fontWeight: FontWeight.semibold,
    color: Colors.textSecondary,
    textTransform: 'uppercase',
    letterSpacing: 0.8,
  },
  input: {
    backgroundColor: Colors.backgroundCard,
    borderWidth: 1,
    borderColor: Colors.border,
    borderRadius: BorderRadius.md,
    paddingHorizontal: Spacing.md,
    paddingVertical: Spacing.md,
    fontSize: FontSize.md,
    color: Colors.textPrimary,
  },
  textArea: {
    minHeight: 100,
    textAlignVertical: 'top',
  },
  optionsRow: {
    flexDirection: 'row',
    gap: Spacing.sm,
  },
  optionChip: {
    flex: 1,
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'center',
    gap: Spacing.xs,
    paddingVertical: Spacing.md,
    borderRadius: BorderRadius.md,
    backgroundColor: Colors.backgroundCard,
    borderWidth: 1.5,
    borderColor: Colors.border,
  },
  optionIcon: { fontSize: FontSize.md },
  optionLabel: {
    fontSize: FontSize.sm,
    color: Colors.textSecondary,
    fontWeight: FontWeight.medium,
  },
  optionsColumn: { gap: Spacing.sm },
  statusOption: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: Spacing.md,
    padding: Spacing.md,
    borderRadius: BorderRadius.md,
    backgroundColor: Colors.backgroundCard,
    borderWidth: 1.5,
    borderColor: Colors.border,
  },
  statusOptionActive: {
    borderColor: Colors.primary,
    backgroundColor: Colors.primaryGlow,
  },
  statusLabel: {
    flex: 1,
    fontSize: FontSize.md,
    color: Colors.textSecondary,
    fontWeight: FontWeight.medium,
  },
  statusLabelActive: {
    color: Colors.primary,
    fontWeight: FontWeight.semibold,
  },
  checkSelected: {
    color: Colors.primary,
    fontSize: FontSize.lg,
    fontWeight: FontWeight.bold,
  },
  actions: { gap: Spacing.sm, marginTop: Spacing.md },
  saveButton: {},
});

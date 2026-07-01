/**
 * CAPA: VIEW - Custom Widget
 * TaskCard - Componente atómico reutilizable de tarjeta de tarea
 * Patrón MVC - Paper: "Impacto del patrón MVC..."
 *
 * PRINCIPIO: Este widget recibe datos a través de props y emite eventos
 * a través de callbacks sin conocer la implementación de los controladores.
 * Maximiza su reutilización (Jabangwe et al., 2022)
 */

import React, { useRef } from 'react';
import {
  View,
  Text,
  TouchableOpacity,
  StyleSheet,
  Animated,
  Platform,
} from 'react-native';
import { Task, isTaskOverdue } from '../../model/Task';
import { Colors, Spacing, BorderRadius, FontSize, FontWeight, Shadow } from '../../theme/colors';

interface TaskCardProps {
  task: Task;
  onPress: (task: Task) => void;
  onToggleComplete: (id: string) => void;
  onDelete: (id: string) => void;
}

const PRIORITY_CONFIG = {
  high: { color: Colors.priorityHigh, label: 'Alta', bg: Colors.dangerBg },
  medium: { color: Colors.priorityMedium, label: 'Media', bg: Colors.warningBg },
  low: { color: Colors.priorityLow, label: 'Baja', bg: Colors.successBg },
};

export const TaskCard: React.FC<TaskCardProps> = ({
  task,
  onPress,
  onToggleComplete,
  onDelete,
}) => {
  const scaleAnim = useRef(new Animated.Value(1)).current;
  const priorityCfg = PRIORITY_CONFIG[task.priority];
  const overdue = isTaskOverdue(task);
  const isCompleted = task.status === 'completed';

  const handlePressIn = () => {
    Animated.spring(scaleAnim, {
      toValue: 0.97,
      useNativeDriver: true,
    }).start();
  };

  const handlePressOut = () => {
    Animated.spring(scaleAnim, {
      toValue: 1,
      friction: 3,
      useNativeDriver: true,
    }).start();
  };

  const formatDate = (dateStr: string | null) => {
    if (!dateStr) return null;
    const date = new Date(dateStr);
    return date.toLocaleDateString('es-EC', { day: '2-digit', month: 'short' });
  };

  return (
    <Animated.View style={[styles.container, { transform: [{ scale: scaleAnim }] }, isCompleted && styles.completedCard]}>
      <TouchableOpacity
        activeOpacity={1}
        onPressIn={handlePressIn}
        onPressOut={handlePressOut}
        onPress={() => onPress(task)}
        style={styles.touchable}
      >
        {/* Indicador de prioridad lateral */}
        <View style={[styles.priorityBar, { backgroundColor: priorityCfg.color }]} />

        <View style={styles.content}>
          {/* Cabecera: checkbox + título */}
          <View style={styles.header}>
            <TouchableOpacity
              onPress={() => onToggleComplete(task.id)}
              style={[styles.checkbox, isCompleted && styles.checkboxCompleted]}
              hitSlop={{ top: 10, bottom: 10, left: 10, right: 10 }}
            >
              {isCompleted && <Text style={styles.checkmark}>✓</Text>}
            </TouchableOpacity>

            <Text
              style={[styles.title, isCompleted && styles.titleCompleted]}
              numberOfLines={2}
            >
              {task.title}
            </Text>
          </View>

          {/* Descripción */}
          {task.description.length > 0 && (
            <Text style={styles.description} numberOfLines={1}>
              {task.description}
            </Text>
          )}

          {/* Pie: etiquetas + fecha */}
          <View style={styles.footer}>
            <View style={[styles.priorityBadge, { backgroundColor: priorityCfg.bg }]}>
              <Text style={[styles.priorityText, { color: priorityCfg.color }]}>
                {priorityCfg.label}
              </Text>
            </View>

            {task.tags.slice(0, 2).map((tag) => (
              <View key={tag} style={styles.tagBadge}>
                <Text style={styles.tagText}>#{tag}</Text>
              </View>
            ))}

            <View style={styles.spacer} />

            {task.dueDate && (
              <View style={[styles.dateBadge, overdue && !isCompleted && styles.dateBadgeOverdue]}>
                <Text style={[styles.dateText, overdue && !isCompleted && styles.dateTextOverdue]}>
                  {overdue && !isCompleted ? '⚠ ' : '📅 '}
                  {formatDate(task.dueDate)}
                </Text>
              </View>
            )}

            {/* Botón eliminar */}
            <TouchableOpacity
              onPress={() => onDelete(task.id)}
              style={styles.deleteBtn}
              hitSlop={{ top: 10, bottom: 10, left: 10, right: 10 }}
            >
              <Text style={styles.deleteIcon}>🗑</Text>
            </TouchableOpacity>
          </View>
        </View>
      </TouchableOpacity>
    </Animated.View>
  );
};

const styles = StyleSheet.create({
  container: {
    backgroundColor: Colors.backgroundCard,
    borderRadius: BorderRadius.lg,
    marginHorizontal: Spacing.md,
    marginVertical: Spacing.xs,
    borderWidth: 1,
    borderColor: Colors.border,
    flexDirection: 'row',
    overflow: 'hidden',
    ...Shadow.small,
  },
  completedCard: {
    opacity: 0.6,
  },
  touchable: {
    flexDirection: 'row',
    flex: 1,
  },
  priorityBar: {
    width: 4,
    borderTopLeftRadius: BorderRadius.lg,
    borderBottomLeftRadius: BorderRadius.lg,
  },
  content: {
    flex: 1,
    padding: Spacing.md,
    gap: Spacing.sm,
  },
  header: {
    flexDirection: 'row',
    alignItems: 'flex-start',
    gap: Spacing.sm,
  },
  checkbox: {
    width: 22,
    height: 22,
    borderRadius: BorderRadius.sm,
    borderWidth: 2,
    borderColor: Colors.primary,
    alignItems: 'center',
    justifyContent: 'center',
    marginTop: 1,
    flexShrink: 0,
  },
  checkboxCompleted: {
    backgroundColor: Colors.primary,
    borderColor: Colors.primary,
  },
  checkmark: {
    color: Colors.textOnPrimary,
    fontSize: FontSize.xs,
    fontWeight: FontWeight.bold,
  },
  title: {
    flex: 1,
    fontSize: FontSize.md,
    fontWeight: FontWeight.semibold,
    color: Colors.textPrimary,
    lineHeight: 22,
  },
  titleCompleted: {
    textDecorationLine: 'line-through',
    color: Colors.textMuted,
  },
  description: {
    fontSize: FontSize.sm,
    color: Colors.textSecondary,
    marginLeft: 30,
  },
  footer: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: Spacing.xs,
    flexWrap: 'wrap',
  },
  priorityBadge: {
    paddingHorizontal: Spacing.sm,
    paddingVertical: 2,
    borderRadius: BorderRadius.full,
  },
  priorityText: {
    fontSize: FontSize.xs,
    fontWeight: FontWeight.semibold,
  },
  tagBadge: {
    backgroundColor: Colors.primaryGlow,
    paddingHorizontal: Spacing.sm,
    paddingVertical: 2,
    borderRadius: BorderRadius.full,
  },
  tagText: {
    fontSize: FontSize.xs,
    color: Colors.primaryLight,
  },
  spacer: { flex: 1 },
  dateBadge: {
    backgroundColor: Colors.backgroundElevated,
    paddingHorizontal: Spacing.sm,
    paddingVertical: 2,
    borderRadius: BorderRadius.full,
  },
  dateBadgeOverdue: {
    backgroundColor: Colors.dangerBg,
  },
  dateText: {
    fontSize: FontSize.xs,
    color: Colors.textSecondary,
  },
  dateTextOverdue: {
    color: Colors.danger,
    fontWeight: FontWeight.semibold,
  },
  deleteBtn: {
    padding: Spacing.xs,
  },
  deleteIcon: {
    fontSize: FontSize.md,
  },
});

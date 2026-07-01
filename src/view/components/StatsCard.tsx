/**
 * CAPA: VIEW - Custom Widget
 * StatsCard - Tarjeta de estadísticas de productividad
 * Widget puro que consume datos primitivos del Controller
 */

import React, { useEffect, useRef } from 'react';
import { View, Text, StyleSheet, Animated } from 'react-native';
import { Colors, Spacing, BorderRadius, FontSize, FontWeight, Shadow } from '../../theme/colors';

interface StatItemProps {
  value: number;
  label: string;
  color: string;
  icon: string;
}

const StatItem: React.FC<StatItemProps> = ({ value, label, color, icon }) => {
  const countAnim = useRef(new Animated.Value(0)).current;

  useEffect(() => {
    Animated.timing(countAnim, {
      toValue: 1,
      duration: 800,
      useNativeDriver: true,
    }).start();
  }, [value]);

  return (
    <View style={styles.statItem}>
      <Text style={styles.statIcon}>{icon}</Text>
      <Text style={[styles.statValue, { color }]}>{value}</Text>
      <Text style={styles.statLabel}>{label}</Text>
    </View>
  );
};

interface ProgressBarProps {
  value: number; // 0-100
}

const ProgressBar: React.FC<ProgressBarProps> = ({ value }) => {
  const widthAnim = useRef(new Animated.Value(0)).current;

  useEffect(() => {
    Animated.timing(widthAnim, {
      toValue: value,
      duration: 1000,
      useNativeDriver: false,
    }).start();
  }, [value]);

  return (
    <View style={styles.progressTrack}>
      <Animated.View
        style={[
          styles.progressFill,
          {
            width: widthAnim.interpolate({
              inputRange: [0, 100],
              outputRange: ['0%', '100%'],
            }),
          },
        ]}
      />
    </View>
  );
};

interface StatsCardProps {
  totalTasks: number;
  completedTasks: number;
  pendingTasks: number;
  overdueTasks: number;
  completionRate: number;
  streak: number;
}

export const StatsCard: React.FC<StatsCardProps> = ({
  totalTasks,
  completedTasks,
  pendingTasks,
  overdueTasks,
  completionRate,
  streak,
}) => {
  return (
    <View style={styles.container}>
      {/* Header */}
      <View style={styles.header}>
        <View>
          <Text style={styles.title}>Resumen de productividad</Text>
          <Text style={styles.subtitle}>Tu progreso de hoy</Text>
        </View>
        <View style={styles.streakBadge}>
          <Text style={styles.streakIcon}>🔥</Text>
          <Text style={styles.streakText}>{streak}d</Text>
        </View>
      </View>

      {/* Tasa de completación */}
      <View style={styles.progressSection}>
        <View style={styles.progressHeader}>
          <Text style={styles.progressLabel}>Tasa de completación</Text>
          <Text style={styles.progressValue}>{completionRate}%</Text>
        </View>
        <ProgressBar value={completionRate} />
      </View>

      {/* Grid de estadísticas */}
      <View style={styles.statsGrid}>
        <StatItem value={totalTasks} label="Total" color={Colors.textPrimary} icon="📋" />
        <StatItem value={completedTasks} label="Completadas" color={Colors.success} icon="✅" />
        <StatItem value={pendingTasks} label="Pendientes" color={Colors.warning} icon="⏳" />
        <StatItem value={overdueTasks} label="Vencidas" color={Colors.danger} icon="⚠️" />
      </View>
    </View>
  );
};

const styles = StyleSheet.create({
  container: {
    backgroundColor: Colors.backgroundCard,
    borderRadius: BorderRadius.xl,
    padding: Spacing.lg,
    marginHorizontal: Spacing.md,
    marginVertical: Spacing.sm,
    borderWidth: 1,
    borderColor: Colors.border,
    gap: Spacing.lg,
    ...Shadow.medium,
  },
  header: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'flex-start',
  },
  title: {
    fontSize: FontSize.lg,
    fontWeight: FontWeight.bold,
    color: Colors.textPrimary,
  },
  subtitle: {
    fontSize: FontSize.sm,
    color: Colors.textSecondary,
    marginTop: 2,
  },
  streakBadge: {
    backgroundColor: 'rgba(245, 158, 11, 0.15)',
    borderRadius: BorderRadius.lg,
    paddingHorizontal: Spacing.sm,
    paddingVertical: Spacing.xs,
    alignItems: 'center',
    borderWidth: 1,
    borderColor: 'rgba(245, 158, 11, 0.3)',
    flexDirection: 'row',
    gap: 4,
  },
  streakIcon: { fontSize: FontSize.md },
  streakText: {
    color: Colors.warning,
    fontWeight: FontWeight.bold,
    fontSize: FontSize.md,
  },
  progressSection: { gap: Spacing.sm },
  progressHeader: {
    flexDirection: 'row',
    justifyContent: 'space-between',
  },
  progressLabel: {
    fontSize: FontSize.sm,
    color: Colors.textSecondary,
    fontWeight: FontWeight.medium,
  },
  progressValue: {
    fontSize: FontSize.sm,
    color: Colors.primary,
    fontWeight: FontWeight.bold,
  },
  progressTrack: {
    height: 8,
    backgroundColor: Colors.backgroundElevated,
    borderRadius: BorderRadius.full,
    overflow: 'hidden',
  },
  progressFill: {
    height: '100%',
    backgroundColor: Colors.primary,
    borderRadius: BorderRadius.full,
  },
  statsGrid: {
    flexDirection: 'row',
    justifyContent: 'space-between',
  },
  statItem: {
    alignItems: 'center',
    gap: 4,
    flex: 1,
  },
  statIcon: {
    fontSize: FontSize.xl,
  },
  statValue: {
    fontSize: FontSize.xl,
    fontWeight: FontWeight.extrabold,
  },
  statLabel: {
    fontSize: FontSize.xs,
    color: Colors.textSecondary,
    textAlign: 'center',
  },
});

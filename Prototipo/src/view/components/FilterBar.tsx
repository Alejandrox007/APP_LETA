/**
 * CAPA: VIEW - Custom Widget
 * FilterBar - Componente de filtros y ordenamiento
 * Widget puro: solo emite callbacks al Controller
 */

import React from 'react';
import { View, Text, TouchableOpacity, StyleSheet, ScrollView } from 'react-native';
import { FilterType } from '../../controller/TaskController';
import { Colors, Spacing, BorderRadius, FontSize, FontWeight } from '../../theme/colors';

interface FilterBarProps {
  activeFilter: FilterType;
  onFilterChange: (filter: FilterType) => void;
  counts: { all: number; pending: number; inProgress: number; completed: number; overdue: number };
}

const FILTERS: { key: FilterType; label: string; icon: string }[] = [
  { key: 'all', label: 'Todas', icon: '📋' },
  { key: 'pending', label: 'Pendientes', icon: '⏳' },
  { key: 'in_progress', label: 'En curso', icon: '🔄' },
  { key: 'completed', label: 'Completadas', icon: '✅' },
  { key: 'overdue', label: 'Vencidas', icon: '⚠️' },
];

export const FilterBar: React.FC<FilterBarProps> = ({ activeFilter, onFilterChange, counts }) => {
  const getCount = (key: FilterType) => {
    switch (key) {
      case 'all': return counts.all;
      case 'pending': return counts.pending;
      case 'in_progress': return counts.inProgress;
      case 'completed': return counts.completed;
      case 'overdue': return counts.overdue;
    }
  };

  return (
    <ScrollView
      horizontal
      showsHorizontalScrollIndicator={false}
      contentContainerStyle={styles.container}
    >
      {FILTERS.map(({ key, label, icon }) => {
        const isActive = activeFilter === key;
        const count = getCount(key);
        return (
          <TouchableOpacity
            key={key}
            style={[styles.chip, isActive && styles.chipActive, key === 'overdue' && count > 0 && styles.chipOverdue]}
            onPress={() => onFilterChange(key)}
            activeOpacity={0.7}
          >
            <Text style={styles.chipIcon}>{icon}</Text>
            <Text style={[styles.chipLabel, isActive && styles.chipLabelActive]}>
              {label}
            </Text>
            {count > 0 && (
              <View style={[styles.badge, isActive && styles.badgeActive]}>
                <Text style={[styles.badgeText, isActive && styles.badgeTextActive]}>
                  {count}
                </Text>
              </View>
            )}
          </TouchableOpacity>
        );
      })}
    </ScrollView>
  );
};

const styles = StyleSheet.create({
  container: {
    paddingHorizontal: Spacing.md,
    paddingVertical: Spacing.sm,
    gap: Spacing.sm,
    flexDirection: 'row',
  },
  chip: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: Spacing.xs,
    paddingHorizontal: Spacing.md,
    paddingVertical: Spacing.sm,
    borderRadius: BorderRadius.full,
    backgroundColor: Colors.backgroundCard,
    borderWidth: 1,
    borderColor: Colors.border,
  },
  chipActive: {
    backgroundColor: Colors.primaryGlow,
    borderColor: Colors.primary,
  },
  chipOverdue: {
    borderColor: Colors.danger,
  },
  chipIcon: {
    fontSize: FontSize.sm,
  },
  chipLabel: {
    fontSize: FontSize.sm,
    color: Colors.textSecondary,
    fontWeight: FontWeight.medium,
  },
  chipLabelActive: {
    color: Colors.primary,
    fontWeight: FontWeight.semibold,
  },
  badge: {
    backgroundColor: Colors.backgroundElevated,
    borderRadius: BorderRadius.full,
    minWidth: 18,
    height: 18,
    alignItems: 'center',
    justifyContent: 'center',
    paddingHorizontal: 4,
  },
  badgeActive: {
    backgroundColor: Colors.primary,
  },
  badgeText: {
    fontSize: FontSize.xs,
    color: Colors.textSecondary,
    fontWeight: FontWeight.bold,
  },
  badgeTextActive: {
    color: Colors.textOnPrimary,
  },
});

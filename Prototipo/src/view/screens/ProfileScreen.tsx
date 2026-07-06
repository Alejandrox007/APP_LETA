/**
 * CAPA: VIEW - Pantalla Completa
 * ProfileScreen - Perfil de usuario y métricas de productividad
 * Patrón MVC
 */

import React, { useEffect } from 'react';
import {
  View,
  Text,
  StyleSheet,
  SafeAreaView,
  ScrollView,
  TouchableOpacity,
  StatusBar,
} from 'react-native';
import { NativeStackNavigationProp } from '@react-navigation/native-stack';
import { useUserController } from '../../controller/UserController';
import { useTaskController } from '../../controller/TaskController';
import { StatsCard } from '../components/StatsCard';
import { Colors, Spacing, BorderRadius, FontSize, FontWeight, Shadow } from '../../theme/colors';
import { RootStackParamList } from '../../navigation/types';

type ProfileNavigationProp = NativeStackNavigationProp<RootStackParamList, 'Profile'>;

interface ProfileScreenProps {
  navigation: ProfileNavigationProp;
}

export const ProfileScreen: React.FC<ProfileScreenProps> = ({ navigation }) => {
  const { user, fetchProfile, computeStats, displayName, avatarInitials } = useUserController();
  const { allTasks, fetchTasks } = useTaskController();

  useEffect(() => {
    fetchProfile();
    fetchTasks();
  }, []);

  const stats = computeStats(allTasks);

  // Métricas MVC del paper (datos estáticos del prototipo)
  const mvcMetrics = [
    { label: 'Reducción Complejidad Ciclomática', value: '28%', source: 'Zhang et al., 2024', icon: '📉' },
    { label: 'Ahorro en Cambios de UI', value: '35%', source: 'Jabangwe et al., 2022', icon: '⚡' },
    { label: 'Reducción Deuda Técnica', value: '3x', source: 'Minelli et al., 2018', icon: '🛡' },
    { label: 'Cobertura de Mantenimiento', value: '80%', source: 'Pressman & Maxim, 2020', icon: '🔧' },
  ];

  return (
    <SafeAreaView style={styles.safeArea}>
      <StatusBar barStyle="light-content" backgroundColor={Colors.background} />

      {/* Cabecera */}
      <View style={styles.header}>
        <TouchableOpacity onPress={() => navigation.goBack()} style={styles.backButton}>
          <Text style={styles.backIcon}>←</Text>
        </TouchableOpacity>
        <Text style={styles.headerTitle}>Mi Perfil</Text>
        <View style={{ width: 40 }} />
      </View>

      <ScrollView
        showsVerticalScrollIndicator={false}
        contentContainerStyle={styles.content}
      >
        {/* Avatar y nombre */}
        <View style={styles.profileCard}>
          <View style={styles.avatarLarge}>
            <Text style={styles.avatarTextLarge}>{avatarInitials}</Text>
          </View>
          <Text style={styles.profileName}>{user?.name ?? 'Usuario TaskFlow'}</Text>
          <Text style={styles.profileEmail}>{user?.email ?? 'usuario@taskflow.app'}</Text>
          <View style={styles.memberBadge}>
            <Text style={styles.memberText}>⭐ Desarrollador MVC</Text>
          </View>
        </View>

        {/* Estadísticas personales */}
        <Text style={styles.sectionTitle}>📊 Estadísticas</Text>
        <StatsCard
          totalTasks={stats.totalTasks}
          completedTasks={stats.completedTasks}
          pendingTasks={stats.pendingTasks}
          overdueTasks={stats.overdueTasks}
          completionRate={stats.completionRate}
          streak={stats.streak}
        />

        {/* Métricas del paper */}
        <Text style={styles.sectionTitle}>🔬 Métricas MVC (del paper)</Text>
        <Text style={styles.sectionSubtitle}>
          Beneficios medibles del patrón MVC según la RSL con metodología PRISMA
        </Text>
        {mvcMetrics.map((metric, index) => (
          <View key={index} style={styles.metricCard}>
            <View style={styles.metricIcon}>
              <Text style={styles.metricIconText}>{metric.icon}</Text>
            </View>
            <View style={styles.metricInfo}>
              <Text style={styles.metricLabel}>{metric.label}</Text>
              <Text style={styles.metricSource}>{metric.source}</Text>
            </View>
            <Text style={styles.metricValue}>{metric.value}</Text>
          </View>
        ))}

        {/* Arquitectura MVC */}
        <Text style={styles.sectionTitle}>🏗 Arquitectura del Prototipo</Text>
        <View style={styles.architectureCard}>
          {[
            { layer: 'Model', files: 'Task.ts, User.ts, TaskRepository, UserRepository', color: Colors.accent, icon: '🗃' },
            { layer: 'View', files: 'HomeScreen, TaskDetailScreen, ProfileScreen + widgets', color: Colors.primary, icon: '🎨' },
            { layer: 'Controller', files: 'TaskController, UserController (hooks)', color: Colors.warning, icon: '⚙️' },
          ].map(({ layer, files, color, icon }) => (
            <View key={layer} style={styles.layerRow}>
              <View style={[styles.layerBadge, { backgroundColor: `${color}20`, borderColor: color }]}>
                <Text style={styles.layerIcon}>{icon}</Text>
                <Text style={[styles.layerName, { color }]}>{layer}</Text>
              </View>
              <Text style={styles.layerFiles}>{files}</Text>
            </View>
          ))}
        </View>

        {/* Estándar ISO/IEC 25010 */}
        <View style={styles.isoCard}>
          <Text style={styles.isoTitle}>📐 ISO/IEC 25010</Text>
          <Text style={styles.isoText}>
            Este prototipo mide cohesión (LCOM) y acoplamiento (CBO) como métricas de mantenibilidad
            siguiendo el estándar internacional de calidad del software.
          </Text>
        </View>
      </ScrollView>
    </SafeAreaView>
  );
};

const styles = StyleSheet.create({
  safeArea: { flex: 1, backgroundColor: Colors.background },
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
    width: 40, height: 40, borderRadius: 20,
    backgroundColor: Colors.backgroundCard,
    alignItems: 'center', justifyContent: 'center',
  },
  backIcon: { fontSize: FontSize.xl, color: Colors.textPrimary },
  headerTitle: { fontSize: FontSize.lg, fontWeight: FontWeight.bold, color: Colors.textPrimary },
  content: {
    padding: Spacing.md,
    gap: Spacing.md,
    paddingBottom: Spacing.xxl,
  },
  profileCard: {
    backgroundColor: Colors.backgroundCard,
    borderRadius: BorderRadius.xl,
    padding: Spacing.xl,
    alignItems: 'center',
    gap: Spacing.sm,
    borderWidth: 1,
    borderColor: Colors.border,
    ...Shadow.medium,
  },
  avatarLarge: {
    width: 80, height: 80, borderRadius: 40,
    backgroundColor: Colors.primaryGlow,
    borderWidth: 3, borderColor: Colors.primary,
    alignItems: 'center', justifyContent: 'center',
    marginBottom: Spacing.sm,
  },
  avatarTextLarge: {
    fontSize: FontSize.xxl,
    fontWeight: FontWeight.bold,
    color: Colors.primary,
  },
  profileName: {
    fontSize: FontSize.xl,
    fontWeight: FontWeight.bold,
    color: Colors.textPrimary,
  },
  profileEmail: {
    fontSize: FontSize.sm,
    color: Colors.textSecondary,
  },
  memberBadge: {
    backgroundColor: Colors.primaryGlow,
    paddingHorizontal: Spacing.md,
    paddingVertical: Spacing.xs,
    borderRadius: BorderRadius.full,
    borderWidth: 1,
    borderColor: Colors.primary,
    marginTop: Spacing.xs,
  },
  memberText: { fontSize: FontSize.sm, color: Colors.primary, fontWeight: FontWeight.semibold },
  sectionTitle: {
    fontSize: FontSize.lg,
    fontWeight: FontWeight.bold,
    color: Colors.textPrimary,
    marginTop: Spacing.sm,
    paddingHorizontal: Spacing.xs,
  },
  sectionSubtitle: {
    fontSize: FontSize.sm,
    color: Colors.textSecondary,
    paddingHorizontal: Spacing.xs,
    lineHeight: 20,
  },
  metricCard: {
    backgroundColor: Colors.backgroundCard,
    borderRadius: BorderRadius.lg,
    padding: Spacing.md,
    flexDirection: 'row',
    alignItems: 'center',
    gap: Spacing.md,
    borderWidth: 1,
    borderColor: Colors.border,
  },
  metricIcon: {
    width: 44, height: 44, borderRadius: 22,
    backgroundColor: Colors.backgroundElevated,
    alignItems: 'center', justifyContent: 'center',
  },
  metricIconText: { fontSize: FontSize.xl },
  metricInfo: { flex: 1 },
  metricLabel: { fontSize: FontSize.sm, fontWeight: FontWeight.semibold, color: Colors.textPrimary },
  metricSource: { fontSize: FontSize.xs, color: Colors.textMuted, marginTop: 2 },
  metricValue: {
    fontSize: FontSize.xl,
    fontWeight: FontWeight.extrabold,
    color: Colors.accent,
  },
  architectureCard: {
    backgroundColor: Colors.backgroundCard,
    borderRadius: BorderRadius.lg,
    padding: Spacing.lg,
    gap: Spacing.md,
    borderWidth: 1,
    borderColor: Colors.border,
  },
  layerRow: { gap: Spacing.sm },
  layerBadge: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: Spacing.sm,
    paddingHorizontal: Spacing.md,
    paddingVertical: Spacing.xs,
    borderRadius: BorderRadius.full,
    borderWidth: 1,
    alignSelf: 'flex-start',
  },
  layerIcon: { fontSize: FontSize.md },
  layerName: { fontSize: FontSize.sm, fontWeight: FontWeight.bold },
  layerFiles: { fontSize: FontSize.xs, color: Colors.textSecondary, marginLeft: 4 },
  isoCard: {
    backgroundColor: Colors.infoBg,
    borderRadius: BorderRadius.lg,
    padding: Spacing.lg,
    borderWidth: 1,
    borderColor: Colors.info,
    gap: Spacing.sm,
  },
  isoTitle: { fontSize: FontSize.md, fontWeight: FontWeight.bold, color: Colors.info },
  isoText: { fontSize: FontSize.sm, color: Colors.textSecondary, lineHeight: 20 },
});

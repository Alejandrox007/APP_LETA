/**
 * Design System - TaskFlow
 * Paleta de colores dark mode premium, tipografía y espaciado
 */

export const Colors = {
  // Fondo principal - deep dark
  background: '#0D0F14',
  backgroundCard: '#161A22',
  backgroundElevated: '#1E2330',

  // Acentos primarios - violeta/índigo premium
  primary: '#6C63FF',
  primaryLight: '#9C8FFF',
  primaryDark: '#4A41CC',
  primaryGlow: 'rgba(108, 99, 255, 0.2)',

  // Acento secundario - cian eléctrico
  accent: '#00D4AA',
  accentLight: '#4DE8CC',
  accentGlow: 'rgba(0, 212, 170, 0.2)',

  // Semánticos
  success: '#22C55E',
  successBg: 'rgba(34, 197, 94, 0.15)',
  warning: '#F59E0B',
  warningBg: 'rgba(245, 158, 11, 0.15)',
  danger: '#EF4444',
  dangerBg: 'rgba(239, 68, 68, 0.15)',
  info: '#3B82F6',
  infoBg: 'rgba(59, 130, 246, 0.15)',

  // Prioridades
  priorityHigh: '#EF4444',
  priorityMedium: '#F59E0B',
  priorityLow: '#22C55E',

  // Textos
  textPrimary: '#F1F5F9',
  textSecondary: '#94A3B8',
  textMuted: '#475569',
  textOnPrimary: '#FFFFFF',

  // Bordes
  border: '#1E2A3A',
  borderLight: 'rgba(255, 255, 255, 0.08)',

  // Overlay
  overlay: 'rgba(0, 0, 0, 0.6)',

  // Gradientes (strings para LinearGradient)
  gradientPrimary: ['#6C63FF', '#4A41CC'],
  gradientAccent: ['#00D4AA', '#0099CC'],
  gradientCard: ['#161A22', '#1E2330'],
};

export const Spacing = {
  xs: 4,
  sm: 8,
  md: 16,
  lg: 24,
  xl: 32,
  xxl: 48,
};

export const BorderRadius = {
  sm: 8,
  md: 12,
  lg: 16,
  xl: 24,
  full: 999,
};

export const FontSize = {
  xs: 11,
  sm: 13,
  md: 15,
  lg: 18,
  xl: 22,
  xxl: 28,
  display: 36,
};

export const FontWeight = {
  regular: '400' as const,
  medium: '500' as const,
  semibold: '600' as const,
  bold: '700' as const,
  extrabold: '800' as const,
};

export const Shadow = {
  small: {
    shadowColor: '#000',
    shadowOffset: { width: 0, height: 2 },
    shadowOpacity: 0.25,
    shadowRadius: 4,
    elevation: 3,
  },
  medium: {
    shadowColor: '#6C63FF',
    shadowOffset: { width: 0, height: 4 },
    shadowOpacity: 0.2,
    shadowRadius: 12,
    elevation: 6,
  },
  large: {
    shadowColor: '#6C63FF',
    shadowOffset: { width: 0, height: 8 },
    shadowOpacity: 0.3,
    shadowRadius: 20,
    elevation: 10,
  },
};

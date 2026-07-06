/**
 * CAPA: VIEW - Custom Widget
 * PrimaryButton - Botón reutilizable estilizado
 */

import React, { useRef } from 'react';
import {
  TouchableOpacity,
  Text,
  StyleSheet,
  Animated,
  ActivityIndicator,
  ViewStyle,
} from 'react-native';
import { Colors, Spacing, BorderRadius, FontSize, FontWeight, Shadow } from '../../theme/colors';

interface PrimaryButtonProps {
  label: string;
  onPress: () => void;
  loading?: boolean;
  disabled?: boolean;
  variant?: 'primary' | 'secondary' | 'danger' | 'ghost';
  icon?: string;
  style?: ViewStyle;
}

export const PrimaryButton: React.FC<PrimaryButtonProps> = ({
  label,
  onPress,
  loading = false,
  disabled = false,
  variant = 'primary',
  icon,
  style,
}) => {
  const scaleAnim = useRef(new Animated.Value(1)).current;

  const handlePressIn = () => {
    Animated.spring(scaleAnim, { toValue: 0.95, useNativeDriver: true }).start();
  };

  const handlePressOut = () => {
    Animated.spring(scaleAnim, { toValue: 1, friction: 4, useNativeDriver: true }).start();
  };

  const getVariantStyle = () => {
    switch (variant) {
      case 'secondary': return styles.variantSecondary;
      case 'danger': return styles.variantDanger;
      case 'ghost': return styles.variantGhost;
      default: return styles.variantPrimary;
    }
  };

  const getTextStyle = () => {
    switch (variant) {
      case 'secondary': return styles.textSecondary;
      case 'danger': return styles.textDanger;
      case 'ghost': return styles.textGhost;
      default: return styles.textPrimary;
    }
  };

  return (
    <Animated.View style={[{ transform: [{ scale: scaleAnim }] }, style]}>
      <TouchableOpacity
        onPress={onPress}
        onPressIn={handlePressIn}
        onPressOut={handlePressOut}
        disabled={disabled || loading}
        style={[styles.base, getVariantStyle(), (disabled || loading) && styles.disabled]}
        activeOpacity={1}
      >
        {loading ? (
          <ActivityIndicator size="small" color={variant === 'primary' ? '#fff' : Colors.primary} />
        ) : (
          <>
            {icon && <Text style={styles.icon}>{icon}</Text>}
            <Text style={[styles.label, getTextStyle()]}>{label}</Text>
          </>
        )}
      </TouchableOpacity>
    </Animated.View>
  );
};

const styles = StyleSheet.create({
  base: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'center',
    gap: Spacing.sm,
    paddingVertical: Spacing.md,
    paddingHorizontal: Spacing.lg,
    borderRadius: BorderRadius.lg,
    minHeight: 52,
  },
  variantPrimary: {
    backgroundColor: Colors.primary,
    ...Shadow.medium,
  },
  variantSecondary: {
    backgroundColor: Colors.backgroundCard,
    borderWidth: 1,
    borderColor: Colors.primary,
  },
  variantDanger: {
    backgroundColor: Colors.dangerBg,
    borderWidth: 1,
    borderColor: Colors.danger,
  },
  variantGhost: {
    backgroundColor: 'transparent',
  },
  disabled: {
    opacity: 0.5,
  },
  label: {
    fontSize: FontSize.md,
    fontWeight: FontWeight.semibold,
  },
  textPrimary: { color: Colors.textOnPrimary },
  textSecondary: { color: Colors.primary },
  textDanger: { color: Colors.danger },
  textGhost: { color: Colors.textSecondary },
  icon: { fontSize: FontSize.md },
});

/**
 * TaskFlow - Prototipo experimental de aplicación de gestión de tareas
 * Implementación con Patrón MVC en React Native + TypeScript
 *
 * Paper: "Impacto del patrón MVC en el mantenimiento de aplicaciones
 * móviles multiplataforma"
 * Autores: Egas Jacome, Montufar Calvache, Villacres Guerrero
 * NRC: 31139 — LECTURA Y ESCRITURA DE TEXTOS ACADÉMICOS
 *
 * Este archivo es el punto de entrada que configura la navegación.
 * NO contiene lógica de negocio — sigue el principio MVC.
 */

import React from 'react';
import { NavigationContainer, DefaultTheme } from '@react-navigation/native';
import { createNativeStackNavigator } from '@react-navigation/native-stack';
import { HomeScreen } from './src/view/screens/HomeScreen';
import { TaskDetailScreen } from './src/view/screens/TaskDetailScreen';
import { ProfileScreen } from './src/view/screens/ProfileScreen';
import { RootStackParamList } from './src/navigation/types';
import { Colors } from './src/theme/colors';

const Stack = createNativeStackNavigator<RootStackParamList>();

// Tema de navegación consistente con el design system dark mode
const NavigationTheme = {
  ...DefaultTheme,
  dark: true,
  colors: {
    ...DefaultTheme.colors,
    background: Colors.background,
    card: Colors.backgroundCard,
    text: Colors.textPrimary,
    border: Colors.border,
    primary: Colors.primary,
    notification: Colors.primary,
  },
};

export default function App() {
  return (
    <NavigationContainer theme={NavigationTheme}>
      <Stack.Navigator
        initialRouteName="Home"
        screenOptions={{
          headerShown: false, // Cabeceras personalizadas en cada pantalla
          animation: 'slide_from_right',
          contentStyle: { backgroundColor: Colors.background },
        }}
      >
        <Stack.Screen name="Home" component={HomeScreen} />
        <Stack.Screen
          name="TaskDetail"
          component={TaskDetailScreen}
          options={{ animation: 'slide_from_bottom' }}
        />
        <Stack.Screen name="Profile" component={ProfileScreen} />
      </Stack.Navigator>
    </NavigationContainer>
  );
}

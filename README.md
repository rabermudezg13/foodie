# Foodie iOS App

Una aplicación iOS para rastrear y compartir tus platos favoritos.

## Características

- 🔐 Autenticación de usuarios con CloudKit
- 📝 Guardar y organizar platos favoritos
- 📸 Agregar fotos a tus platos
- 🌟 Sistema de calificación (1-5 estrellas)
- 📂 Categorización de platos
- 👥 Compartir platos con otros usuarios
- 🔍 Búsqueda y filtrado de platos

## Requisitos

- iOS 16.2+
- Xcode 15+
- Cuenta de desarrollador de Apple (para CloudKit)

## Configuración

1. Abre el proyecto en Xcode
2. Configura tu Team ID en las configuraciones del proyecto
3. Asegúrate de que CloudKit esté habilitado en tu cuenta de desarrollador

## Tecnologías

- SwiftUI
- CloudKit
- UserDefaults (almacenamiento local como respaldo)

## Estructura del Proyecto

```
foodie/
├── Models/          # Modelos de datos (Dish, User)
├── Views/           # Vistas de SwiftUI
├── ViewModels/      # ViewModels para manejo de estado
├── Services/        # Servicios (CloudKit, Auth, Storage)
└── Utilities/       # Utilidades y localización
```

## Licencia

Este proyecto es privado.


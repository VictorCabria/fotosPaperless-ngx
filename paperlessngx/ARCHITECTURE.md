# Arquitectura de la Aplicación Paperless-ngx OCR

## Diagrama de Arquitectura

```
┌─────────────────────────────────────────────────────────────────┐
│                        FLUTTER APP                              │
├─────────────────────────────────────────────────────────────────┤
│  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐  │
│  │   UI LAYER      │  │  STATE LAYER    │  │  SERVICE LAYER  │  │
│  │                 │  │                 │  │                 │  │
│  │ • HomeScreen    │  │ • AppProvider   │  │ • PaperlessSvc  │  │
│  │ • ConfigScreen  │  │                 │  │ • OCRService    │  │
│  │ • DocumentsScr  │  │                 │  │                 │  │
│  │ • OCRResultScr  │  │                 │  │                 │  │
│  │ • Widgets       │  │                 │  │                 │  │
│  └─────────────────┘  └─────────────────┘  └─────────────────┘  │
└─────────────────────────────────────────────────────────────────┘
                                │
                                ▼
┌─────────────────────────────────────────────────────────────────┐
│                    PAPERLESS-NGX SERVER                        │
├─────────────────────────────────────────────────────────────────┤
│  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐  │
│  │   API LAYER     │  │  OCR ENGINE     │  │  STORAGE        │  │
│  │                 │  │                 │  │                 │  │
│  │ • REST API      │  │ • Tesseract     │  │ • Documents     │  │
│  │ • Authentication│  │ • Image Proc    │  │ • Metadata      │  │
│  │ • File Upload   │  │ • Text Extract  │  │ • Search Index  │  │
│  └─────────────────┘  └─────────────────┘  └─────────────────┘  │
└─────────────────────────────────────────────────────────────────┘
```

## Flujo de Datos

### 1. Captura de Imagen
```
Usuario → Cámara/Galería → ImagePicker → File → AppProvider
```

### 2. Procesamiento OCR
```
File → OCRService → Preprocessing → PaperlessService → Upload → Paperless-ngx
```

### 3. Resultado OCR
```
Paperless-ngx → OCR Processing → Document → AppProvider → OCRResult → UI
```

## Componentes Principales

### Models
- **Document**: Representa un documento en Paperless-ngx
- **OCRResult**: Resultado del procesamiento OCR
- **PaperlessConfig**: Configuración de conexión

### Services
- **PaperlessService**: Comunicación con API de Paperless-ngx
- **OCRService**: Preprocesamiento de imágenes

### Providers
- **AppProvider**: Gestión de estado global usando Provider pattern

### Screens
- **HomeScreen**: Pantalla principal con captura de imágenes
- **ConfigScreen**: Configuración del servidor
- **DocumentsScreen**: Lista de documentos
- **OCRResultScreen**: Visualización de resultados OCR

## Patrones de Diseño

### 1. Provider Pattern
- Gestión de estado reactiva
- Separación de lógica de negocio y UI
- Fácil testing y mantenimiento

### 2. Service Layer Pattern
- Separación de responsabilidades
- Reutilización de código
- Fácil mocking para tests

### 3. Repository Pattern (implícito)
- Abstracción de fuentes de datos
- Centralización de lógica de acceso a datos

## Comunicación con Paperless-ngx

### Endpoints Utilizados
```
POST /api/documents/post_document/     # Subir documento
GET  /api/documents/                   # Listar documentos
GET  /api/documents/{id}/              # Obtener documento
DELETE /api/documents/{id}/            # Eliminar documento
GET  /api/tags/                        # Obtener etiquetas
GET  /api/correspondents/              # Obtener corresponsales
GET  /api/document_types/              # Obtener tipos de documento
```

### Autenticación
- Basic Authentication con usuario/contraseña
- Almacenamiento seguro de credenciales
- Validación de conexión

## Optimizaciones

### 1. Procesamiento de Imágenes
- Conversión a escala de grises
- Aumento de contraste
- Redimensionado automático
- Validación de formatos soportados

### 2. Gestión de Estado
- Caché local de configuración
- Estado reactivo con Provider
- Manejo de errores centralizado

### 3. UX/UI
- Loading states
- Error handling
- Feedback visual
- Navegación intuitiva

## Seguridad

### 1. Almacenamiento
- SharedPreferences para configuración
- No almacenamiento de contraseñas en texto plano
- Validación de URLs

### 2. Comunicación
- HTTPS obligatorio
- Autenticación básica
- Timeout de conexión

### 3. Permisos
- Solicitud explícita de permisos
- Manejo de denegación de permisos
- Fallback graceful

## Escalabilidad

### 1. Arquitectura Modular
- Separación clara de responsabilidades
- Fácil adición de nuevas funcionalidades
- Componentes reutilizables

### 2. Configuración Flexible
- Soporte para múltiples servidores
- Configuración dinámica
- Validación de configuración

### 3. Manejo de Errores
- Error handling robusto
- Mensajes de error informativos
- Recuperación automática cuando es posible

# Paperless-ngx OCR App

Una aplicación Flutter para capturar documentos con OCR usando Paperless-ngx como backend.

## Características

- 📸 **Captura de imágenes**: Tomar fotos o seleccionar desde la galería
- 🔍 **OCR automático**: Procesamiento de texto usando Paperless-ngx
- ☁️ **Sincronización**: Subida automática a tu servidor Paperless-ngx
- 📱 **Interfaz moderna**: UI intuitiva y fácil de usar
- 🔧 **Configuración flexible**: Conecta con tu instancia de Paperless-ngx

## Requisitos

- Flutter SDK 3.9.2 o superior
- Una instancia de Paperless-ngx funcionando
- Permisos de cámara y galería en el dispositivo

## Instalación

1. Clona el repositorio:
```bash
git clone <tu-repositorio>
cd paperlessngx
```

2. Instala las dependencias:
```bash
flutter pub get
```

3. Ejecuta la aplicación:
```bash
flutter run
```

## Configuración

1. **Primera ejecución**: La aplicación te pedirá configurar la conexión con Paperless-ngx
2. **Servidor**: Ingresa la URL de tu instancia de Paperless-ngx (ej: `https://paperless.example.com`)
3. **Credenciales**: Usa tu usuario y contraseña de Paperless-ngx
4. **Prueba**: Verifica la conexión antes de guardar

## Uso

### Capturar Documentos

1. **Tomar foto**: Usa el botón flotante para abrir la cámara
2. **Seleccionar imagen**: O elige una imagen de la galería
3. **Procesar**: La imagen se sube automáticamente a Paperless-ngx
4. **OCR**: Paperless-ngx procesa el texto automáticamente
5. **Resultado**: Ve el texto extraído en la pantalla de resultados

### Gestionar Documentos

- **Ver documentos**: Accede a la lista de documentos subidos
- **Buscar**: Usa la barra de búsqueda para encontrar documentos
- **Eliminar**: Elimina documentos directamente desde la app
- **Ver detalles**: Consulta el contenido completo de cualquier documento

## Arquitectura

```
lib/
├── models/           # Modelos de datos
│   ├── document.dart
│   ├── ocr_result.dart
│   └── paperless_config.dart
├── services/         # Servicios de negocio
│   ├── paperless_service.dart
│   └── ocr_service.dart
├── providers/        # Gestión de estado
│   └── app_provider.dart
├── screens/          # Pantallas de la aplicación
│   ├── home_screen.dart
│   ├── config_screen.dart
│   ├── documents_screen.dart
│   └── ocr_result_screen.dart
├── widgets/          # Widgets reutilizables
│   ├── image_preview_widget.dart
│   └── loading_widget.dart
└── main.dart         # Punto de entrada
```

## Dependencias Principales

- **image_picker**: Captura de imágenes desde cámara/galería
- **dio**: Cliente HTTP para comunicación con Paperless-ngx
- **provider**: Gestión de estado de la aplicación
- **shared_preferences**: Almacenamiento local de configuración
- **image**: Procesamiento de imágenes para optimizar OCR

## API de Paperless-ngx

La aplicación se integra con la API REST de Paperless-ngx:

- **POST /api/documents/post_document/**: Subir documentos
- **GET /api/documents/**: Listar documentos
- **GET /api/documents/{id}/**: Obtener documento específico
- **DELETE /api/documents/{id}/**: Eliminar documento
- **GET /api/tags/**: Obtener etiquetas
- **GET /api/correspondents/**: Obtener corresponsales

## Permisos

La aplicación requiere los siguientes permisos:

- **android.permission.CAMERA**: Para tomar fotos
- **android.permission.READ_EXTERNAL_STORAGE**: Para acceder a la galería
- **android.permission.INTERNET**: Para comunicación con Paperless-ngx

## Desarrollo

### Estructura del Proyecto

- **Models**: Definen la estructura de datos
- **Services**: Lógica de negocio y comunicación con APIs
- **Providers**: Gestión de estado usando Provider pattern
- **Screens**: Pantallas de la aplicación
- **Widgets**: Componentes reutilizables

### Agregar Nuevas Funcionalidades

1. **Nuevos modelos**: Agrega en `lib/models/`
2. **Nuevos servicios**: Implementa en `lib/services/`
3. **Nuevas pantallas**: Crea en `lib/screens/`
4. **Widgets personalizados**: Agrega en `lib/widgets/`

## Troubleshooting

### Problemas Comunes

1. **Error de conexión**: Verifica la URL del servidor y credenciales
2. **Permisos denegados**: Asegúrate de otorgar permisos de cámara/galería
3. **Imagen no se sube**: Verifica la conexión a internet y el servidor

### Logs

Para debug, revisa los logs de Flutter:
```bash
flutter logs
```

## Contribuir

1. Fork el proyecto
2. Crea una rama para tu feature (`git checkout -b feature/nueva-funcionalidad`)
3. Commit tus cambios (`git commit -am 'Agrega nueva funcionalidad'`)
4. Push a la rama (`git push origin feature/nueva-funcionalidad`)
5. Abre un Pull Request

## Licencia

Este proyecto está bajo la Licencia MIT. Ver el archivo `LICENSE` para más detalles.

## Soporte

Si tienes problemas o preguntas:

1. Revisa la documentación de [Paperless-ngx](https://docs.paperless-ngx.com/)
2. Consulta los [issues del proyecto](https://github.com/tu-usuario/paperlessngx/issues)
3. Crea un nuevo issue si no encuentras la solución

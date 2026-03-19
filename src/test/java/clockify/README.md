# Automatización Karate - Clockify API

Suite de automatización completa para la API de Clockify usando Karate DSL.

## Estructura del Proyecto

```
src/test/java/
├── clockify/
│   ├── features/
│   │   ├── user-info.feature          # Obtener información del usuario
│   │   ├── time-entries-crud.feature  # Operaciones CRUD completas
│   │   └── get-user-info.js           # Helper para obtener userId y workspaceId
│   └── data/
│       ├── time-entry-create.json     # Payload para crear time entries
│       ├── time-entry-update.json     # Payload para actualizar time entries
│       └── time-entries-data.csv      # Datos para data-driven tests
├── karate-config.js                   # Configuración global
└── logback-test.xml                   # Configuración de logs
```

## Requisitos Previos

### 1. Configuración de Clockify
1. Crear cuenta en [Clockify](https://clockify.me)
2. Iniciar sesión y acceder a **Settings → API**
3. Copiar tu **API Key Personal**
4. Crear al menos 1 proyecto en tu workspace

### 2. Configuración Local
1. Actualizar `karate-config.js`:
   ```javascript
   apiKey: 'TU_API_KEY_AQUI'
   ```

### 3. Requisitos del Sistema
- JDK 11+
- Maven 3.6+
- Karate 1.4.0+

## Endpoints Automatizados

### 1. Información del Usuario
- **GET** `/user` - Obtiene userId y workspaceId del usuario autenticado

### 2. Time Entries CRUD

#### CREATE (Crear)
- **POST** `/workspaces/{workspaceId}/time-entries`
- Crea nuevo registro de tiempo
- Validaciones: ID generado, descripción, estado billable

#### READ (Leer)
- **GET** `/workspaces/{workspaceId}/user/{userId}/time-entries` - Lista todos
- **GET** `/workspaces/{workspaceId}/time-entries/{timeEntryId}` - Obtiene uno específico
- Validaciones: estructura de datos, tipos de campos

#### UPDATE (Actualizar)
- **PUT** `/workspaces/{workspaceId}/time-entries/{timeEntryId}`
- Modifica un time entry existente
- Validaciones: cambios reflejados en response

#### DELETE (Eliminar)
- **DELETE** `/workspaces/{workspaceId}/time-entries/{timeEntryId}`
- Elimina un time entry
- Validaciones: Status 204, verificación posterior devuelve 404

## Cómo Ejecutar las Pruebas

### Ejecutar todos los tests
```bash
mvn test -Dtest=ClockifyRunner
```

### Ejecutar solo tests smoke
```bash
mvn test -Dtest=ClockifyRunner -Dkarate.tags=@smoke
```

### Ejecutar tests específicos
```bash
# Solo CREATE
mvn test -Dtest=ClockifyRunner -Dkarate.tags=@create

# Solo DELETE
mvn test -Dtest=ClockifyRunner -Dkarate.tags=@delete

# Solo data-driven
mvn test -Dtest=ClockifyRunner -Dkarate.tags=@data-driven

# Solo error handling
mvn test -Dtest=ClockifyRunner -Dkarate.tags=@error-handling
```

### Especificar ambiente
```bash
mvn test -Dtest=ClockifyRunner -Dkarate.env=dev
mvn test -Dtest=ClockifyRunner -Dkarate.env=cert
```

## Características Implementadas

### 1. Parametrización
✅ API Key en karate-config.js  
✅ URLs base configurables  
✅ WorkspaceId y UserId dinámicos  
✅ ProjectId obtenido automáticamente  
✅ Datos externalizados en JSON y CSV  

### 2. Validaciones
✅ Validación de schema completo (match statements)  
✅ Validación de tipos de datos  
✅ Validación de campos obligatorios  
✅ Validación de campos opcionales  
✅ Validación de códigos de error  
✅ Validación de respuestas negativas  

### 3. Test Tags
- `@smoke` - Tests críticos
- `@create` - Tests de creación
- `@read` - Tests de lectura
- `@update` - Tests de actualización
- `@delete` - Tests de eliminación
- `@data-driven` - Tests parametrizados con múltiples datos
- `@error-handling` - Tests de validación de errores
- `@validation` - Tests de validación de schema

### 4. Data-Driven Testing
Incluye Scenario Outline con múltiples ejemplos:
- Análisis de requisitos
- Diseño de arquitectura
- Testing de features
- Documentación

### 5. Error Handling
✅ Validación de errores 400 (Bad Request)  
✅ Validación de errores 404 (Not Found)  
✅ Validación de errores 401 (Unauthorized)  

## Reportes

Después de ejecutar los tests, los reportes se generan en:
```
target/karate-reports/
├── karate-summary.html
├── karate-timeline.html
├── karate-tags.html
└── karate-report.js
```

## Ejemplos de Uso

### Crear un Time Entry
```gherkin
Given url baseURL + '/workspaces/' + workspaceId + '/time-entries'
And headers headers
And request timeEntryPayload
When method POST
Then status 201
And match response.id == '#string'
```

### Validar Schema Completo
```gherkin
And match response == 
"""
{
  id: '#string',
  workspaceId: '#string',
  userId: '#string',
  description: '#string',
  start: '#string',
  end: '#string',
  billable: '#boolean'
}
"""
```

### Data-Driven Testing
```gherkin
Scenario Outline: Crear múltiples time entries
  ...
  Examples:
    | description | start | end | billable |
    | Análisis    | ...   | ... | true     |
    | Diseño      | ...   | ... | true     |
```

## Troubleshooting

### Error: "401 Unauthorized"
- Verificar que la API Key sea correcta
- Verificar que esté en `karate-config.js`
- Confirmar que la API Key no tenga caracteres extra (espacios)

### Error: "404 Not Found" en workspaceId
- El archivo `get-user-info.js` obtiene automáticamente el workspaceId
- Si falla, verificar que el usuario tenga al menos 1 workspace

### Error: "400 Bad Request" al crear time entry
- Verificar que `projectId` no esté vacío
- Asegurar que las fechas `start` y `end` sean válidas (formato ISO 8601)
- `end` debe ser posterior a `start`

### Los tests no se ejecutan
```bash
# Limpiar caché de Maven
mvn clean

# Verificar estructura de carpetas
# Asegurar que los .feature están en src/test/java/clockify/features/
```

## Mejoras Futuras

1. Agregar validación de permisos y roles
2. Implementar tests de performance/carga
3. Agregar integración con herramientas de reporte
4. Implementar retry logic para operaciones flaky
5. Agregar validación de webhooks
6. Extender con tests de autenticación OAuth

## Documentación Oficial

- [Clockify API Documentation](https://clockify.me/developers/time-entries)
- [Karate Documentation](https://karatelabs.github.io/karate/)
- [Maven](https://maven.apache.org)

---

**Autor**: Tutor de Automatización  
**Versión**: 1.0  
**Última actualización**: Marzo 2024

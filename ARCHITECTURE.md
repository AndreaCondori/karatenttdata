# Arquitectura de la Solución - Clockify Automation

## 📊 Diagrama General de Flujo

```
┌─────────────────────────────────────────────────────────────────────┐
│                      CLOCKIFY AUTOMATION SUITE                       │
└─────────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────────┐
│                         CONFIGURACIÓN                                │
│                    (karate-config.js)                               │
│  - API Key: x-api-key header                                        │
│  - Base URL: https://api.clockify.me/api/v1                        │
│  - SSL: enabled                                                     │
│  - Pretty Logs: enabled                                            │
└─────────────────────────────────────────────────────────────────────┘
                              │
                              ▼
        ┌─────────────────────────────────────────┐
        │       TEST RUNNERS (Java/Karate)        │
        │  ClockifyRunner.java                    │
        │  - testAll()                            │
        │  - testSmoke()                          │
        │  - testCreate()                         │
        │  - testRead()                           │
        │  - testUpdate()                         │
        │  - testDelete()                         │
        │  - testDataDriven()                     │
        │  - testErrorHandling()                  │
        └─────────────────────────────────────────┘
                              │
                              ▼
        ┌─────────────────────────────────────────────────────────────┐
        │                   FEATURES (Karate DSL)                      │
        │  ┌──────────────────────────────────────────────────────────┤
        │  │ setup-validation.feature (@setup, @validation)           │
        │  │ ✓ Validar API Key configurada                           │
        │  │ ✓ Validar conexión a API                               │
        │  │ ✓ Validar usuario tiene workspace                      │
        │  │ ✓ Validar workspace tiene proyecto                     │
        │  └──────────────────────────────────────────────────────────┤
        │  ┌──────────────────────────────────────────────────────────┤
        │  │ user-info.feature (@smoke, @user-info, @validation)     │
        │  │ ✓ Obtener información del usuario                       │
        │  │ ✓ Obtener userId (requerido para otros tests)          │
        │  │ ✓ Obtener workspaceId (requerido para otros tests)     │
        │  │ ✓ Validar schema de usuario                            │
        │  └──────────────────────────────────────────────────────────┤
        │  ┌──────────────────────────────────────────────────────────┤
        │  │ time-entries-crud.feature (main tests)                   │
        │  │                                                           │
        │  │ ┌─ @create, @smoke ──────────────────────────────────┐  │
        │  │ │ Crear time entry                                   │  │
        │  │ │ POST /workspaces/{wid}/time-entries               │  │
        │  │ │ ✓ Valida ID generado                             │  │
        │  │ │ ✓ Valida descripción                             │  │
        │  │ │ ✓ Valida estado billable                         │  │
        │  │ └────────────────────────────────────────────────────┘  │
        │  │                                                           │
        │  │ ┌─ @read, @smoke ────────────────────────────────────┐  │
        │  │ │ Listar time entries del usuario                    │  │
        │  │ │ GET /workspaces/{wid}/user/{uid}/time-entries     │  │
        │  │ │ ✓ Retorna array de entries                        │  │
        │  │ │ ✓ Valida estructura de cada entry                │  │
        │  │ │                                                     │  │
        │  │ │ Obtener time entry específico                     │  │
        │  │ │ GET /workspaces/{wid}/time-entries/{id}           │  │
        │  │ │ ✓ Valida todos los campos                        │  │
        │  │ │ ✓ Valida IDs coinciden                           │  │
        │  │ └────────────────────────────────────────────────────┘  │
        │  │                                                           │
        │  │ ┌─ @update, @smoke ──────────────────────────────────┐  │
        │  │ │ Actualizar time entry                              │  │
        │  │ │ PUT /workspaces/{wid}/time-entries/{id}            │  │
        │  │ │ ✓ Valida cambios en response                      │  │
        │  │ │ ✓ Valida ID se mantiene                           │  │
        │  │ │ ✓ Valida datos actualizados                       │  │
        │  │ └────────────────────────────────────────────────────┘  │
        │  │                                                           │
        │  │ ┌─ @delete, @smoke ──────────────────────────────────┐  │
        │  │ │ Eliminar time entry                                │  │
        │  │ │ DELETE /workspaces/{wid}/time-entries/{id}         │  │
        │  │ │ ✓ Valida status 204                               │  │
        │  │ │ ✓ Verifica que 404 al intentar obtener después    │  │
        │  │ └────────────────────────────────────────────────────┘  │
        │  │                                                           │
        │  │ ┌─ @data-driven ─────────────────────────────────────┐  │
        │  │ │ Crear múltiples time entries (Scenario Outline)    │  │
        │  │ │ ✓ Análisis de requisitos                          │  │
        │  │ │ ✓ Diseño de arquitectura                          │  │
        │  │ │ ✓ Testing de features                             │  │
        │  │ │ ✓ Documentación                                   │  │
        │  │ └────────────────────────────────────────────────────┘  │
        │  │                                                           │
        │  │ ┌─ @error-handling ──────────────────────────────────┐  │
        │  │ │ Validar errores esperados                          │  │
        │  │ │ ✓ 400 Bad Request con datos inválidos             │  │
        │  │ │ ✓ 404 Not Found con ID inexistente                │  │
        │  │ └────────────────────────────────────────────────────┘  │
        │  └──────────────────────────────────────────────────────────┤
        └─────────────────────────────────────────────────────────────┘
                              │
                              ▼
        ┌─────────────────────────────────────────────────────────────┐
        │                   HELPERS & UTILITIES                        │
        │  ┌──────────────────────────────────────────────────────────┤
        │  │ get-user-info.js (Background step)                       │
        │  │ - Obtiene automáticamente:                              │
        │  │   • userId                                              │
        │  │   • workspaceId                                         │
        │  │   • projectId (del primer proyecto del workspace)       │
        │  └──────────────────────────────────────────────────────────┤
        │  ┌──────────────────────────────────────────────────────────┤
        │  │ clockify-utils.js (Funciones de utilidad)               │
        │  │ - validateTimeEntryStructure()                         │
        │  │ - getCurrentTimeISO()                                  │
        │  │ - getTimeAfterMinutes()                               │
        │  │ - isValidISO8601()                                    │
        │  │ - generateDescription()                               │
        │  │ - calculateDurationMinutes()                          │
        │  └──────────────────────────────────────────────────────────┤
        └─────────────────────────────────────────────────────────────┘
                              │
                              ▼
        ┌─────────────────────────────────────────────────────────────┐
        │                   DATA FILES                                 │
        │  ┌──────────────────────────────────────────────────────────┤
        │  │ time-entry-create.json                                  │
        │  │ {                                                        │
        │  │   "start": "2024-03-01T09:00:00Z",                      │
        │  │   "end": "2024-03-01T10:30:00Z",                       │
        │  │   "billable": true,                                     │
        │  │   "description": "Desarrollo de nuevas features",       │
        │  │   "projectId": "" (inyectado durante test)             │
        │  │ }                                                        │
        │  └──────────────────────────────────────────────────────────┤
        │  ┌──────────────────────────────────────────────────────────┤
        │  │ time-entry-update.json                                  │
        │  │ {                                                        │
        │  │   "start": "2024-03-01T09:00:00Z",                      │
        │  │   "end": "2024-03-01T11:00:00Z",                       │
        │  │   "billable": false,                                    │
        │  │   "description": "Desarrollo actualizado",              │
        │  │   "projectId": "" (inyectado durante test)             │
        │  │ }                                                        │
        │  └──────────────────────────────────────────────────────────┤
        │  ┌──────────────────────────────────────────────────────────┤
        │  │ time-entries-data.csv (Data-Driven)                     │
        │  │ description,start,end,billable,projectId                │
        │  │ Análisis de requisitos,2024-03-05T08:00:00Z,...,true   │
        │  │ Diseño de arquitectura,2024-03-05T10:00:00Z,...,true   │
        │  │ Testing de features,2024-03-05T14:00:00Z,...,false     │
        │  │ Documentación,2024-03-05T15:30:00Z,...,false           │
        │  └──────────────────────────────────────────────────────────┤
        └─────────────────────────────────────────────────────────────┘
                              │
                              ▼
        ┌─────────────────────────────────────────────────────────────┐
        │                CLOCKIFY API CALLS                            │
        │  Base URL: https://api.clockify.me/api/v1                  │
        │  Auth: x-api-key header                                    │
        └─────────────────────────────────────────────────────────────┘
                    ┌────────┬─────────┬────────────┬─────────┐
                    │        │         │            │         │
                    ▼        ▼         ▼            ▼         ▼
              GET /user  GET /wid/  GET /wid/te/  POST /wid/  PUT /wid/
                      user/{uid}/te  {id}      te       te/{id}
                            te
                    │        │         │            │         │
                    └────────┴─────────┴────────────┴─────────┘
                              │
                              ▼
        ┌─────────────────────────────────────────────────────────────┐
        │                VALIDACIONES IN KARATE                        │
        │  ┌──────────────────────────────────────────────────────────┤
        │  │ Match Statements (Schema Validation)                    │
        │  │ match response == { id: '#string', name: '#string' }   │
        │  └──────────────────────────────────────────────────────────┤
        │  ┌──────────────────────────────────────────────────────────┤
        │  │ Status Code Assertions                                  │
        │  │ Then status 200/201/204/400/404                        │
        │  └──────────────────────────────────────────────────────────┤
        │  ┌──────────────────────────────────────────────────────────┤
        │  │ Value Assertions                                        │
        │  │ assert response.id != null                             │
        │  │ assert response.description == expectedValue           │
        │  └──────────────────────────────────────────────────────────┤
        └─────────────────────────────────────────────────────────────┘
                              │
                              ▼
        ┌─────────────────────────────────────────────────────────────┐
        │              KARATE REPORTS (HTML)                           │
        │  Location: target/karate-reports/                           │
        │  - karate-summary.html (Resumen general)                   │
        │  - karate-timeline.html (Timeline de ejecución)           │
        │  - karate-tags.html (Análisis por tags)                   │
        │  - karate-report.js (Datos para visualización)            │
        └─────────────────────────────────────────────────────────────┘
```

---

## 🔄 Flujo de Ejecución de un Test

```
1. Maven invoca ClockifyRunner.java
                    │
                    ▼
2. Karate carga karate-config.js
   - Obtiene API Key
   - Configura Base URL
                    │
                    ▼
3. Karate ejecuta feature file (.feature)
                    │
                    ▼
4. Background steps se ejecutan:
   - Obtiene baseURL, apiKey, headers
   - Llama get-user-info.js para obtener IDs
   - userId, workspaceId, projectId quedan en memoria
                    │
                    ▼
5. Scenario se ejecuta:
   - Prepara datos (read JSON/CSV files)
   - Inyecta valores dinámicos (projectId, etc)
   - Construye request HTTP
   - Envía a API de Clockify
                    │
                    ▼
6. Validaciones (Match & Assert):
   - Valida status code
   - Valida schema de response
   - Valida tipos de datos
   - Valida valores específicos
                    │
                    ▼
7. Resultado:
   - ✅ PASSED si todas las validaciones pasan
   - ❌ FAILED si alguna validación falla
   - ⏩ SKIPPED si está condicionado
```

---

## 📦 Parametrización de Datos

```
karate-config.js (Global config)
         │
         ▼
    baseURL
    apiKey ◄─────────── Ingresa aquí tu API Key
    getClockifyHeaders()
         │
         ▼
Background (cada feature)
         │
    ┌────┴────┐
    ▼         ▼
JSON Files   get-user-info.js
 │           │
 ├─ time-entry-create.json     userId ◄─ Obtenido automáticamente
 ├─ time-entry-update.json     workspaceId ◄─ Obtenido automáticamente
 │           │                 projectId ◄─ Obtenido automáticamente
 │           ▼
 │      Request HTTP
 │      en tiempo de ejecución
 │
 └─ time-entries-data.csv
    (Data-Driven Test)
    ┌──────────────────────┐
    │ Fila 1 → Ejecuta test│
    │ Fila 2 → Ejecuta test│
    │ Fila 3 → Ejecuta test│
    │ Fila 4 → Ejecuta test│
    └──────────────────────┘
```

---

## 🔐 Seguridad & Autorización

```
┌─────────────────────────────────┐
│  karate-config.js               │
│  apiKey: 'TU_API_KEY'           │
│  ✓ En memoria durante tests     │
│  ✓ No se guarda en repositorio  │
│  ✓ Se inyecta en cada header    │
│  ✓ Validado en @setup tests     │
└─────────────────────────────────┘
         │
         ▼
┌─────────────────────────────────┐
│  HTTP Header: x-api-key         │
│  Enviado en CADA request        │
│  Validado por Clockify API      │
└─────────────────────────────────┘
         │
         ▼
┌─────────────────────────────────┐
│  Clockify API                   │
│  ✓ 401 si API Key es inválida   │
│  ✓ 403 si permisos insuficientes│
│  ✓ 404 si recurso no existe     │
└─────────────────────────────────┘
```

---

## 📊 Cobertura de Operaciones CRUD

| Operación | Endpoint | Método | Feature | Status |
|-----------|----------|--------|---------|--------|
| **CREATE** | `/workspaces/{wid}/time-entries` | POST | time-entries-crud | ✅ |
| **READ (List)** | `/workspaces/{wid}/user/{uid}/time-entries` | GET | time-entries-crud | ✅ |
| **READ (Single)** | `/workspaces/{wid}/time-entries/{id}` | GET | time-entries-crud | ✅ |
| **UPDATE** | `/workspaces/{wid}/time-entries/{id}` | PUT | time-entries-crud | ✅ |
| **DELETE** | `/workspaces/{wid}/time-entries/{id}` | DELETE | time-entries-crud | ✅ |
| **User Info** | `/user` | GET | user-info | ✅ |
| **Error Handling** | Multiple | Multiple | time-entries-crud | ✅ |
| **Data-Driven** | `/workspaces/{wid}/time-entries` | POST | time-entries-crud | ✅ |

---

## 🏆 Validaciones por Tipo

### Schema Validation
```gherkin
And match response == 
"""
{
  id: '#string',
  userId: '#string',
  workspaceId: '#string',
  description: '#string',
  start: '#string',
  end: '#string',
  billable: '#boolean'
}
"""
```

### Value Assertions
```gherkin
And assert response.id != null
And assert response.description == 'Desarrollo'
And assert response.billable == true
And assert response.start < response.end
```

### Status Code Validations
```gherkin
Then status 200      # GET, PUT exitosos
Then status 201      # POST exitoso (creado)
Then status 204      # DELETE exitoso (sin contenido)
Then status 400      # Bad Request
Then status 401      # Unauthorized
Then status 404      # Not Found
```

---

## 🎯 Test Execution Matrix

```
@setup (Validación Inicial)
├─ Validar API Key configurada
├─ Validar conexión a API
├─ Validar usuario tiene workspace
└─ Validar workspace tiene proyecto

@smoke (Tests Críticos)
├─ Crear time entry
├─ Listar time entries
├─ Obtener un time entry
├─ Actualizar time entry
└─ Eliminar time entry

@create (Creación)
├─ Crear time entry simple
└─ Validar respuesta

@read (Lectura)
├─ Listar time entries
└─ Obtener time entry específico

@update (Actualización)
├─ Actualizar un time entry
└─ Validar cambios

@delete (Eliminación)
├─ Eliminar time entry
└─ Verificar que 404 después

@data-driven (Múltiples Datos)
├─ Crear Análisis de requisitos
├─ Crear Diseño de arquitectura
├─ Crear Testing de features
└─ Crear Documentación

@error-handling (Manejo de Errores)
├─ 400 con datos inválidos
└─ 404 con ID inexistente
```

---

**Versión:** 1.0  
**Última actualización:** Marzo 2024

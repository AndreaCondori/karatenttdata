# API Endpoints - Clockify

Documentación detallada de todos los endpoints automatizados.

## Base URL
```
https://api.clockify.me/api/v1
```

## Autenticación
Todos los endpoints requieren:
- **Header**: `Content-Type: application/json`
- **Header**: `x-api-key: {TU_API_KEY}`

## 1. Obtener Información del Usuario

### GET /user

Obtiene la información del usuario autenticado, incluyendo userId y workspaceId.

**Request:**
```http
GET /user HTTP/1.1
Host: api.clockify.me
Content-Type: application/json
x-api-key: abc123...
```

**Response (200):**
```json
{
  "id": "user-123-abc",
  "email": "usuario@example.com",
  "name": "Juan",
  "surname": "Pérez",
  "avatarUrl": "https://...",
  "memberships": [
    {
      "workspaceId": "ws-456-def",
      "userId": "user-123-abc",
      "hourlyRate": 50,
      "roles": ["WORKSPACE_ADMIN"]
    }
  ],
  "preferences": {},
  "settings": {}
}
```

**Validaciones Karate:**
```gherkin
And match response.id == '#string'
And match response.email == '#string'
And match response.memberships[0].workspaceId == '#string'
```

**Test Tag:** `@smoke`, `@user-info`

---

## 2. Listar Time Entries del Usuario

### GET /workspaces/{workspaceId}/user/{userId}/time-entries

Obtiene la lista completa de time entries del usuario para un workspace específico.

**Parámetros:**
- `workspaceId` (path): ID del workspace
- `userId` (path): ID del usuario

**Query Parameters (opcionales):**
- `page` (int): Número de página (default: 1)
- `pageSize` (int): Cantidad de resultados por página (default: 50)
- `start` (ISO 8601): Fecha mínima
- `end` (ISO 8601): Fecha máxima

**Request:**
```http
GET /workspaces/ws-456/user/user-123/time-entries HTTP/1.1
Host: api.clockify.me
Content-Type: application/json
x-api-key: abc123...
```

**Response (200):**
```json
[
  {
    "id": "time-entry-1",
    "workspaceId": "ws-456",
    "userId": "user-123",
    "description": "Desarrollo de features",
    "start": "2024-03-01T09:00:00Z",
    "end": "2024-03-01T10:30:00Z",
    "billable": true,
    "projectId": "proj-789",
    "taskId": null,
    "tagIds": [],
    "customFieldValues": [],
    "timeInterval": {
      "start": "2024-03-01T09:00:00Z",
      "end": "2024-03-01T10:30:00Z",
      "duration": null
    },
    "isLocked": false,
    "reminder": null
  },
  {
    "id": "time-entry-2",
    "workspaceId": "ws-456",
    ...
  }
]
```

**Validaciones Karate:**
```gherkin
And assert response instanceof Array
And match response[0].id == '#string'
And match response[0].userId == userId
```

**Test Tag:** `@smoke`, `@read`

---

## 3. Obtener Time Entry Específico

### GET /workspaces/{workspaceId}/time-entries/{timeEntryId}

Obtiene los detalles de un time entry específico.

**Parámetros:**
- `workspaceId` (path): ID del workspace
- `timeEntryId` (path): ID del time entry

**Request:**
```http
GET /workspaces/ws-456/time-entries/time-entry-1 HTTP/1.1
Host: api.clockify.me
Content-Type: application/json
x-api-key: abc123...
```

**Response (200):**
```json
{
  "id": "time-entry-1",
  "workspaceId": "ws-456",
  "userId": "user-123",
  "description": "Desarrollo de features",
  "start": "2024-03-01T09:00:00Z",
  "end": "2024-03-01T10:30:00Z",
  "billable": true,
  "projectId": "proj-789",
  "taskId": null,
  "tagIds": [],
  "customFieldValues": [],
  "timeInterval": {
    "start": "2024-03-01T09:00:00Z",
    "end": "2024-03-01T10:30:00Z",
    "duration": null
  },
  "isLocked": false,
  "reminder": null
}
```

**Validaciones Karate:**
```gherkin
And match response.id == timeEntryId
And match response.workspaceId == workspaceId
```

**Test Tag:** `@read`

---

## 4. Crear Time Entry

### POST /workspaces/{workspaceId}/time-entries

Crea un nuevo registro de tiempo.

**Parámetros:**
- `workspaceId` (path): ID del workspace

**Request Body:**
```json
{
  "start": "2024-03-01T09:00:00Z",
  "end": "2024-03-01T10:30:00Z",
  "billable": true,
  "description": "Desarrollo de nuevas features",
  "projectId": "proj-789",
  "taskId": null,
  "tagIds": [],
  "customFieldValues": []
}
```

**Request:**
```http
POST /workspaces/ws-456/time-entries HTTP/1.1
Host: api.clockify.me
Content-Type: application/json
x-api-key: abc123...

{
  "start": "2024-03-01T09:00:00Z",
  "end": "2024-03-01T10:30:00Z",
  "billable": true,
  "description": "Desarrollo de nuevas features",
  "projectId": "proj-789"
}
```

**Response (201):**
```json
{
  "id": "time-entry-1",
  "workspaceId": "ws-456",
  "userId": "user-123",
  "description": "Desarrollo de nuevas features",
  "start": "2024-03-01T09:00:00Z",
  "end": "2024-03-01T10:30:00Z",
  "billable": true,
  "projectId": "proj-789",
  "taskId": null,
  "tagIds": [],
  "customFieldValues": [],
  "timeInterval": {
    "start": "2024-03-01T09:00:00Z",
    "end": "2024-03-01T10:30:00Z",
    "duration": null
  },
  "isLocked": false,
  "reminder": null
}
```

**Validaciones Karate:**
```gherkin
Then status 201
And match response.id == '#string'
And match response.description == 'Desarrollo de nuevas features'
And match response.billable == true
```

**Test Tag:** `@create`, `@smoke`

**Ejemplos de Errores:**

| Código | Descripción |
|--------|------------|
| 400 | Bad Request - Datos inválidos (end antes de start, etc) |
| 401 | Unauthorized - API Key inválida |
| 404 | Not Found - Workspace no existe |

---

## 5. Actualizar Time Entry

### PUT /workspaces/{workspaceId}/time-entries/{timeEntryId}

Modifica un time entry existente.

**Parámetros:**
- `workspaceId` (path): ID del workspace
- `timeEntryId` (path): ID del time entry a actualizar

**Request Body (solo incluir campos a actualizar):**
```json
{
  "start": "2024-03-01T09:15:00Z",
  "end": "2024-03-01T11:00:00Z",
  "billable": false,
  "description": "Desarrollo actualizado",
  "projectId": "proj-789"
}
```

**Request:**
```http
PUT /workspaces/ws-456/time-entries/time-entry-1 HTTP/1.1
Host: api.clockify.me
Content-Type: application/json
x-api-key: abc123...

{
  "description": "Desarrollo actualizado",
  "billable": false,
  "end": "2024-03-01T11:00:00Z"
}
```

**Response (200):**
```json
{
  "id": "time-entry-1",
  "workspaceId": "ws-456",
  "userId": "user-123",
  "description": "Desarrollo actualizado",
  "start": "2024-03-01T09:00:00Z",
  "end": "2024-03-01T11:00:00Z",
  "billable": false,
  "projectId": "proj-789",
  "taskId": null,
  "tagIds": [],
  "customFieldValues": [],
  "timeInterval": {
    "start": "2024-03-01T09:00:00Z",
    "end": "2024-03-01T11:00:00Z",
    "duration": null
  },
  "isLocked": false,
  "reminder": null
}
```

**Validaciones Karate:**
```gherkin
Then status 200
And match response.id == timeEntryId
And match response.description == 'Desarrollo actualizado'
And match response.billable == false
```

**Test Tag:** `@update`, `@smoke`

---

## 6. Eliminar Time Entry

### DELETE /workspaces/{workspaceId}/time-entries/{timeEntryId}

Elimina un time entry específico.

**Parámetros:**
- `workspaceId` (path): ID del workspace
- `timeEntryId` (path): ID del time entry a eliminar

**Request:**
```http
DELETE /workspaces/ws-456/time-entries/time-entry-1 HTTP/1.1
Host: api.clockify.me
Content-Type: application/json
x-api-key: abc123...
```

**Response (204):**
```
(Sin contenido)
```

**Validaciones Karate:**
```gherkin
Then status 204
# Verificar que fue eliminado
Given url baseURL + '/workspaces/' + workspaceId + '/time-entries/' + timeEntryId
When method GET
Then status 404
```

**Test Tag:** `@delete`, `@smoke`

---

## Códigos de Estado HTTP

| Código | Significado | Acción |
|--------|------------|--------|
| 200 | OK | Solicitud exitosa |
| 201 | Created | Recurso creado exitosamente |
| 204 | No Content | Eliminación exitosa (sin respuesta) |
| 400 | Bad Request | Datos inválidos (revisar payload) |
| 401 | Unauthorized | API Key inválida o ausente |
| 403 | Forbidden | Permisos insuficientes |
| 404 | Not Found | Recurso no encontrado |
| 429 | Too Many Requests | Límite de rate limiting alcanzado |
| 500 | Internal Server Error | Error en el servidor de Clockify |

---

## Validaciones de Campos

### Time Entry CREATE/UPDATE

| Campo | Tipo | Obligatorio | Validación |
|-------|------|------------|-----------|
| start | ISO 8601 | ✅ Sí | Formato válido, debe ser <= end |
| end | ISO 8601 | ✅ Sí | Formato válido, debe ser >= start |
| description | string | ❌ No | Max 500 caracteres |
| billable | boolean | ❌ No | Default: false |
| projectId | string | ❌ No | Debe existir en el workspace |
| taskId | string | ❌ No | Debe asociarse a un proyecto |
| tagIds | array | ❌ No | Array de IDs válidos |
| customFieldValues | array | ❌ No | Debe cumplir definición de campos |

---

## Ejemplos de Curl

### Obtener usuario
```bash
curl -X GET https://api.clockify.me/api/v1/user \
  -H "Content-Type: application/json" \
  -H "x-api-key: abc123..."
```

### Crear time entry
```bash
curl -X POST https://api.clockify.me/api/v1/workspaces/ws-456/time-entries \
  -H "Content-Type: application/json" \
  -H "x-api-key: abc123..." \
  -d '{
    "start": "2024-03-01T09:00:00Z",
    "end": "2024-03-01T10:30:00Z",
    "billable": true,
    "description": "Desarrollo",
    "projectId": "proj-789"
  }'
```

### Actualizar time entry
```bash
curl -X PUT https://api.clockify.me/api/v1/workspaces/ws-456/time-entries/time-entry-1 \
  -H "Content-Type: application/json" \
  -H "x-api-key: abc123..." \
  -d '{
    "billable": false,
    "description": "Desarrollo (actualizado)"
  }'
```

### Eliminar time entry
```bash
curl -X DELETE https://api.clockify.me/api/v1/workspaces/ws-456/time-entries/time-entry-1 \
  -H "Content-Type: application/json" \
  -H "x-api-key: abc123..."
```

---

## Referencias

- [Documentación Oficial de Clockify API](https://clockify.me/developers/time-entries)
- [ISO 8601 Datetime Format](https://en.wikipedia.org/wiki/ISO_8601)
- [HTTP Status Codes](https://developer.mozilla.org/en-US/docs/Web/HTTP/Status)

---

**Última actualización:** Marzo 2024

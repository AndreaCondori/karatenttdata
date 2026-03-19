# GUÍA RÁPIDA - Clockify Automation

## Paso 1: Obtener tu API Key de Clockify

1. Accede a https://clockify.me/login
2. Inicia sesión con tu cuenta
3. Ve a **Configuración** (Settings) → **Perfil** (Profile)
4. En la sección **API**, copia tu **API Key Personal**

## Paso 2: Configurar la API Key en el Proyecto

Abre el archivo `src/test/java/karate-config.js` y reemplaza:

```javascript
apiKey: '', // TODO: Ingresa tu API Key aquí
```

Con:

```javascript
apiKey: 'TU_API_KEY_AQUI',
```

**Ejemplo:**
```javascript
apiKey: 'abc123def456ghi789jkl012mno345pqr',
```

## Paso 3: Crear un Proyecto en Clockify

1. En Clockify, ve al panel de control
2. Haz clic en **+ Nuevo Proyecto**
3. Asigna un nombre (ejemplo: "Proyecto Test")
4. Haz clic en **Guardar**

## Paso 4: Verificar la Configuración

Ejecuta el comando para validar que todo esté bien:

```bash
mvn clean test -Dtest=ClockifyRunner -Dkarate.tags=@setup
```

Deberías ver salidas como:
```
✓ API Key configurada correctamente
✓ Conexión a Clockify API exitosa
✓ Usuario autenticado: tu-email@example.com
✓ Workspaces disponibles: 1
✓ Proyectos disponibles: 1
```

## Paso 5: Ejecutar los Tests

### Tests básicos (smoke)
```bash
mvn test -Dtest=ClockifyRunner -Dkarate.tags=@smoke
```

### Todos los tests
```bash
mvn test -Dtest=ClockifyRunner
```

### Solo crear (CREATE)
```bash
mvn test -Dtest=ClockifyRunner -Dkarate.tags=@create
```

### Solo leer (READ)
```bash
mvn test -Dtest=ClockifyRunner -Dkarate.tags=@read
```

### Solo actualizar (UPDATE)
```bash
mvn test -Dtest=ClockifyRunner -Dkarate.tags=@update
```

### Solo eliminar (DELETE)
```bash
mvn test -Dtest=ClockifyRunner -Dkarate.tags=@delete
```

### Tests con múltiples datos (Data-Driven)
```bash
mvn test -Dtest=ClockifyRunner -Dkarate.tags=@data-driven
```

### Manejo de errores
```bash
mvn test -Dtest=ClockifyRunner -Dkarate.tags=@error-handling
```

## Paso 6: Ver Reportes

Después de ejecutar los tests, abre:

```
target/karate-reports/karate-summary.html
```

En tu navegador para ver un reporte visual detallado de todos los tests.

## Estructura de Archivos

```
src/test/java/
├── clockify/                      # 📁 Carpeta principal de Clockify
│   ├── features/
│   │   ├── user-info.feature            # ✅ Obtener información del usuario
│   │   ├── time-entries-crud.feature    # ✅ CRUD completo de time entries
│   │   ├── setup-validation.feature     # ✅ Validación de configuración
│   │   ├── get-user-info.js             # 🛠️ Helper para obtener IDs
│   │   └── clockify-utils.js            # 🛠️ Utilidades generales
│   ├── data/
│   │   ├── time-entry-create.json       # 📋 Datos para crear
│   │   ├── time-entry-update.json       # 📋 Datos para actualizar
│   │   └── time-entries-data.csv        # 📋 Datos para tests data-driven
│   └── README.md                        # 📖 Documentación completa
├── karate-config.js                     # ⚙️ Configuración global (EDITAR AQUÍ)
└── logback-test.xml                     # 📊 Configuración de logs
```

## Features Implementadas

### 1️⃣ User Info (`user-info.feature`)
- ✅ Obtener información del usuario autenticado
- ✅ Validar estructura completa del usuario
- **Tags**: `@smoke`, `@user-info`, `@validation`

### 2️⃣ Time Entries CRUD (`time-entries-crud.feature`)
- ✅ **CREATE**: Crear nuevo time entry
- ✅ **READ**: Listar todos los time entries
- ✅ **READ**: Obtener un time entry específico
- ✅ **UPDATE**: Actualizar un time entry existente
- ✅ **DELETE**: Eliminar un time entry
- ✅ **Data-Driven**: Crear múltiples entries con diferentes datos
- ✅ **Error Handling**: Validar respuestas de error
- **Tags**: `@create`, `@read`, `@update`, `@delete`

### 3️⃣ Setup Validation (`setup-validation.feature`)
- ✅ Validar configuración de API Key
- ✅ Validar conexión a API
- ✅ Validar que usuario tiene workspace
- ✅ Validar que workspace tiene proyecto
- **Tags**: `@setup`, `@validation`

## Validaciones Implementadas

### Validaciones de Schema
- struture completa del usuario
- Estructura de time entries
- Tipos de datos (string, boolean, array, etc)
- Campos obligatorios vs opcionales

### Validaciones de Respuestas
- Status codes (200, 201, 204, 400, 404)
- IDs generados correctamente
- Datos creados/actualizados reflejados
- Eliminación confirmada

### Validaciones de Error
- Errores 400 (Bad Request) con datos inválidos
- Errores 404 (Not Found) con IDs inexistentes
- Errores 401 (Unauthorized) si API Key es inválida

## Ejemplos de Uso

### Crear un Time Entry
```gherkin
Scenario: Crear un nuevo time entry
  * def timeEntryPayload = read('classpath:clockify/data/time-entry-create.json')
  * set timeEntryPayload.projectId = projectId
  
  Given url baseURL + '/workspaces/' + workspaceId + '/time-entries'
  And headers headers
  And request timeEntryPayload
  When method POST
  Then status 201
  And match response.id == '#string'
```

### Actualizar un Time Entry
```gherkin
Scenario: Actualizar un time entry existente
  * def updatePayload = read('classpath:clockify/data/time-entry-update.json')
  
  Given url baseURL + '/workspaces/' + workspaceId + '/time-entries/' + timeEntryId
  And headers headers
  And request updatePayload
  When method PUT
  Then status 200
  And match response.description == updatePayload.description
```

### Eliminar un Time Entry
```gherkin
Scenario: Eliminar un time entry
  Given url baseURL + '/workspaces/' + workspaceId + '/time-entries/' + timeEntryId
  And headers headers
  When method DELETE
  Then status 204
```

## Errores Comunes y Soluciones

### ❌ "401 Unauthorized"
**Problema**: API Key incorrecta o no está configurada  
**Solución**: 
1. Verifica que copiaste la API Key completa sin espacios
2. Verifica que está en `karate-config.js`
3. Intenta regenerar la API Key en Clockify

### ❌ "404 Not Found para workspaceId"
**Problema**: No se puede obtener el workspace  
**Solución**:
1. Verifica que tienes al menos 1 workspace en Clockify
2. Revisa que tengas acceso al workspace
3. Intenta ejecutar `@setup` tags primero

### ❌ "400 Bad Request al crear time entry"
**Problema**: Datos del time entry inválidos  
**Solución**:
1. Verifica que `projectId` no esté vacío (crea un proyecto en Clockify)
2. Verifica que `end` sea posterior a `start`
3. Verifica que las fechas sean en formato ISO 8601 (ejemplo: `2024-03-01T09:00:00Z`)

### ❌ "Tests no se ejecutan"
**Solución**:
```bash
# Limpiar y reconstruir
mvn clean install

# Verificar que Maven está correctamente instalado
mvn -version

# Ejecutar con verbose para ver más detalles
mvn test -Dtest=ClockifyRunner -X
```

## Tips y Mejores Prácticas

### 💡 Ejecutar antes de cada cambio
```bash
mvn clean test -Dtest=ClockifyRunner -Dkarate.tags=@setup
```

### 💡 Ver logs detallados
Los logs se muestran en la consola durante la ejecución:
```
[INFO] 1. Obtener usuario...
[INFO] usuario: Juan Pérez
[INFO] workspace: ws-123456
```

### 💡 Agregar tus propios tests
1. Abre `src/test/java/clockify/features/`
2. Crea un nuevo `.feature` file
3. Usa los mismos patterns que los archivos existentes
4. Ejecuta con tu nuevo tag

### 💡 Modificar datos de prueba
Edita los archivos en `src/test/java/clockify/data/`:
- `time-entry-create.json` - Para cambiar datos de creación
- `time-entry-update.json` - Para cambiar datos de actualización
- `time-entries-data.csv` - Para agregar más ejemplos data-driven

## Próximos Pasos

1. ✅ Ejecutar `@setup` para validar configuración
2. ✅ Ejecutar `@smoke` para verificar flujos principal
3. ✅ Ejecutar `@create`, `@read`, `@update`, `@delete` por separado
4. ✅ Ejecutar `@data-driven` para tests parametrizados
5. ✅ Ejecutar `@error-handling` para validar errores
6. ✅ Crear nuevos tests según tus necesidades

## Soporte

Si tienes problemas:

1. Verifica la configuración en `karate-config.js`
2. Revisa los logs en la consola
3. Consulta el archivo `README.md` en `clockify/`
4. Revisa la documentación oficial:
   - Clockify: https://clockify.me/developers/time-entries
   - Karate: https://karatelabs.github.io/karate/

---

**¡Listo para comenzar!** 🚀

Ejecuta:
```bash
mvn clean test -Dtest=ClockifyRunner -Dkarate.tags=@setup
```

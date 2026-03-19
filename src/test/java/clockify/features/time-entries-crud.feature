Feature: Operaciones CRUD - Time Entries de Clockify

  Background:
    * def baseURL = karate.properties['clockify.baseURL'] || config.clockify.baseURL
    * def apiKey = karate.properties['clockify.apiKey'] || config.clockify.apiKey
    * def headers = { 'Content-Type': 'application/json', 'x-api-key': '#(apiKey)' }
    
    # Obtener userId y workspaceId (requerido para otros endpoints)
    * call read('get-user-info.js') { baseURL: '#(baseURL)', apiKey: '#(apiKey)' }
    * def userId = response.userId
    * def workspaceId = response.workspaceId
    * def projectId = response.projectId
    * karate.log('Using workspace:', workspaceId, 'User:', userId)

  @create @smoke
  Scenario: Crear un nuevo time entry
    * def timeEntryPayload = read('classpath:clockify/data/time-entry-create.json')
    * set timeEntryPayload.projectId = projectId
    
    Given url baseURL + '/workspaces/' + workspaceId + '/time-entries'
    And headers headers
    And request timeEntryPayload
    When method POST
    Then status 201
    
    # Validaciones del response
    And match response.id == '#string'
    And match response.workspaceId == workspaceId
    And match response.userId == userId
    And match response.description == timeEntryPayload.description
    And match response.billable == true
    And assert response.id != null
    
    # Guardar el ID para uso posterior
    * def createdTimeEntryId = response.id
    * karate.log('Time entry created with ID:', createdTimeEntryId)

  @read @smoke
  Scenario: Listar todos los time entries del usuario
    Given url baseURL + '/workspaces/' + workspaceId + '/user/' + userId + '/time-entries'
    And headers headers
    When method GET
    Then status 200
    
    # Validaciones
    And assert response instanceof Array
    And karate.log('Total time entries:', response.length)
    
    # Validar estructura de cada time entry
    * def validateTimeEntry = 
    """
    function(entry) {
      var validates = entry.id != null && entry.userId != null && entry.workspaceId != null;
      return validates;
    }
    """

  @read
  Scenario: Obtener un time entry específico
    # Primero, crear un time entry
    * def timeEntryPayload = read('classpath:clockify/data/time-entry-create.json')
    * set timeEntryPayload.projectId = projectId
    
    Given url baseURL + '/workspaces/' + workspaceId + '/time-entries'
    And headers headers
    And request timeEntryPayload
    When method POST
    Then status 201
    * def timeEntryId = response.id
    
    # Ahora obtener el time entry específico
    Given url baseURL + '/workspaces/' + workspaceId + '/time-entries/' + timeEntryId
    And headers headers
    When method GET
    Then status 200
    
    # Validaciones
    And match response.id == timeEntryId
    And match response.workspaceId == workspaceId
    And match response.userId == userId
    And assert response.description != null
    And karate.log('Time entry retrieved successfully:', timeEntryId)

  @update @smoke
  Scenario: Actualizar un time entry existente
    # Crear un time entry primero
    * def timeEntryPayload = read('classpath:clockify/data/time-entry-create.json')
    * set timeEntryPayload.projectId = projectId
    
    Given url baseURL + '/workspaceId' + workspaceId + '/time-entries'
    And headers headers
    And request timeEntryPayload
    When method POST
    Then status 201
    * def timeEntryId = response.id
    
    # Preparar datos de actualización
    * def updatePayload = read('classpath:clockify/data/time-entry-update.json')
    * set updatePayload.projectId = projectId
    
    # Actualizar el time entry
    Given url baseURL + '/workspaces/' + workspaceId + '/time-entries/' + timeEntryId
    And headers headers
    And request updatePayload
    When method PUT
    Then status 200
    
    # Validaciones
    And match response.id == timeEntryId
    And match response.description == updatePayload.description
    And match response.billable == false
    And karate.log('Time entry updated successfully:', timeEntryId)

  @delete @smoke
  Scenario: Eliminar un time entry
    # Crear un time entry primero
    * def timeEntryPayload = read('classpath:clockify/data/time-entry-create.json')
    * set timeEntryPayload.projectId = projectId
    
    Given url baseURL + '/workspaces/' + workspaceId + '/time-entries'
    And headers headers
    And request timeEntryPayload
    When method POST
    Then status 201
    * def timeEntryId = response.id
    
    # Eliminar el time entry
    Given url baseURL + '/workspaces/' + workspaceId + '/time-entries/' + timeEntryId
    And headers headers
    When method DELETE
    Then status 204
    
    # Verificar que fue eliminado intentando obtenerlo
    Given url baseURL + '/workspaces/' + workspaceId + '/time-entries/' + timeEntryId
    And headers headers
    When method GET
    Then status 404
    And karate.log('Time entry deleted successfully:', timeEntryId)

  @data-driven @create
  Scenario Outline: Crear múltiples time entries (Data-Driven)
    * def payload = 
    """
    {
      description: '<description>',
      start: '<start>',
      end: '<end>',
      billable: <billable>,
      projectId: '#(projectId)'
    }
    """
    
    Given url baseURL + '/workspaces/' + workspaceId + '/time-entries'
    And headers headers
    And request payload
    When method POST
    Then status 201
    And match response.description == '<description>'
    And match response.billable == <billable>
    And karate.log('Created entry:', response.id, '- Description:', '<description>')
    
    Examples:
      | description              | start                | end                  | billable |
      | Análisis de requisitos   | 2024-03-05T08:00:00Z | 2024-03-05T09:30:00Z | true     |
      | Diseño de arquitectura   | 2024-03-05T10:00:00Z | 2024-03-05T11:30:00Z | true     |
      | Testing de features      | 2024-03-05T14:00:00Z | 2024-03-05T15:00:00Z | false    |
      | Documentación            | 2024-03-05T15:30:00Z | 2024-03-05T16:30:00Z | false    |

  @error-handling
  Scenario: Validar error al crear time entry con datos inválidos
    * def invalidPayload = { description: 'Test' }
    
    Given url baseURL + '/workspaces/' + workspaceId + '/time-entries'
    And headers headers
    And request invalidPayload
    When method POST
    Then status 400
    And assert response.code != null
    And karate.log('Error validation passed - Code:', response.code)

  @error-handling
  Scenario: Validar error al intentar obtener time entry inexistente
    * def fakeTimeEntryId = 'invalid-id-123456'
    
    Given url baseURL + '/workspaces/' + workspaceId + '/time-entries/' + fakeTimeEntryId
    And headers headers
    When method GET
    Then status 404
    And karate.log('Expected 404 error for non-existent time entry')

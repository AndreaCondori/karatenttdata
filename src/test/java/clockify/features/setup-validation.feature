Feature: Configuración y Validación de API Clockify

  # Este feature verifica que la configuración de Clockify es correcta

  @setup @validation
  Scenario: Validar configuración de API Key
    * def apiKey = karate.properties['clockify.apiKey'] || config.clockify.apiKey
    * assert apiKey != null && apiKey != '', 'API Key no configurada. Por favor, actualiza karate-config.js'
    * karate.log('✓ API Key configurada correctamente')

  @setup @validation
  Scenario: Validar conexión a Clockify API
    * def baseURL = karate.properties['clockify.baseURL'] || config.clockify.baseURL
    * def apiKey = karate.properties['clockify.apiKey'] || config.clockify.apiKey
    * def headers = { 'Content-Type': 'application/json', 'x-api-key': '#(apiKey)' }
    
    Given url baseURL + '/user'
    And headers headers
    When method GET
    Then status 200
    And assert response.id != null, 'No se pudo obtener ID de usuario'
    And karate.log('✓ Conexión a Clockify API exitosa')
    And karate.log('✓ Usuario autenticado:', response.email)

  @setup @validation
  Scenario: Validar que el usuario tiene al menos un workspace
    * def baseURL = karate.properties['clockify.baseURL'] || config.clockify.baseURL
    * def apiKey = karate.properties['clockify.apiKey'] || config.clockify.apiKey
    * def headers = { 'Content-Type': 'application/json', 'x-api-key': '#(apiKey)' }
    
    Given url baseURL + '/user'
    And headers headers
    When method GET
    Then status 200
    And assert response.memberships.length > 0, 'Usuario no tiene ningún workspace configurado'
    And karate.log('✓ Workspaces disponibles:', response.memberships.length)

  @setup @validation
  Scenario: Validar que el workspace tiene al menos un proyecto
    * def baseURL = karate.properties['clockify.baseURL'] || config.clockify.baseURL
    * def apiKey = karate.properties['clockify.apiKey'] || config.clockify.apiKey
    * def headers = { 'Content-Type': 'application/json', 'x-api-key': '#(apiKey)' }
    
    # Obtener usuario y workspace
    Given url baseURL + '/user'
    And headers headers
    When method GET
    Then status 200
    * def userId = response.id
    * def workspaceId = response.memberships[0].workspaceId
    
    # Obtener proyectos
    Given url baseURL + '/workspaces/' + workspaceId + '/projects'
    And headers headers
    When method GET
    Then status 200
    And assert response.length > 0, 'El workspace no tiene proyectos. Por favor, crea al menos uno.'
    And karate.log('✓ Proyectos disponibles:', response.length)
    And karate.log('✓ Primer proyecto:', response[0].id, '-', response[0].name)

Feature: Autenticación y Información del Usuario - Clockify API

  Background:
    * def baseURL = karate.properties['clockify.baseURL'] || config.clockify.baseURL
    * def apiKey = karate.properties['clockify.apiKey'] || config.clockify.apiKey
    * def headers = { 'Content-Type': 'application/json', 'x-api-key': '#(apiKey)' }

  @smoke @user-info
  Scenario: Obtener información del usuario autenticado
    Given url baseURL + '/user'
    And headers headers
    When method GET
    Then status 200
    And match response.id == '#string'
    And match response.email == '#string'
    And match response.name == '#string'
    And match responseType == 'io.clockify.api.domain.User'
    # Validar campos obligatorios
    And assert response.id != null
    And assert response.email != null
    # Guardar para usar en otras pruebas
    * def userId = response.id
    * def userEmail = response.email
    And karate.log('User Info - ID:', userId, 'Email:', userEmail)

  @validation
  Scenario: Validar estructura completa del usuario
    Given url baseURL + '/user'
    And headers headers
    When method GET
    Then status 200
    # Validar schema completo
    And match response == 
    """
    {
      id: '#string',
      email: '#string',
      name: '#string',
      surname: '#string',
      avatarUrl: '#string',
      memberships: '#array',
      preferences: '#object',
      settings: '#object'
    }
    """
    And karate.log('Schema validation passed')

function(config) {
  // Obtener información del usuario
  var getUserInfo = {
    url: config.baseURL + '/user',
    headers: {
      'Content-Type': 'application/json',
      'x-api-key': config.apiKey
    },
    method: 'GET'
  };
  
  karate.log('Obteniendo información del usuario...');
  
  var response = karate.http(getUserInfo);
  
  if (response.status !== 200) {
    karate.fail('Error al obtener información del usuario. Status: ' + response.status);
  }
  
  var userId = response.response.id;
  var workspaceId = response.response.memberships[0].workspaceId;
  
  karate.log('Usuario obtenido - ID:', userId);
  karate.log('Workspace obtenido - ID:', workspaceId);
  
  // Obtener proyectos para usar uno en los tests
  var getProjects = {
    url: config.baseURL + '/workspaces/' + workspaceId + '/projects',
    headers: {
      'Content-Type': 'application/json',
      'x-api-key': config.apiKey
    },
    method: 'GET'
  };
  
  var projectsResponse = karate.http(getProjects);
  var projectId = '';
  
  if (projectsResponse.status === 200 && projectsResponse.response.length > 0) {
    projectId = projectsResponse.response[0].id;
    karate.log('Proyecto obtenido - ID:', projectId);
  } else {
    karate.log('Advertencia: No se encontraron proyectos. Algunos tests pueden fallar.');
  }
  
  return {
    userId: userId,
    workspaceId: workspaceId,
    projectId: projectId
  };
}

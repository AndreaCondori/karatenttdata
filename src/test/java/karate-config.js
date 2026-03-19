function fn() {
  var env = karate.env; // get system property 'karate.env'
  karate.log('karate.env system property was:', env);
  if (!env) {
    env = 'dev';
  }

  // Configuration para Clockify API
  var clockifyConfig = {
    baseURL: 'https://api.clockify.me/api/v1',
    apiKey: '', // TODO: Ingresa tu API Key aquí
    contentType: 'application/json'
  };

  var config = {
    env: env,
    baseURL: '',
    auth:{
      username: '',
      password: ''
    },
    clockify: clockifyConfig,
    // Helper function para headers de Clockify
    getClockifyHeaders: function() {
      return {
        'Content-Type': 'application/json',
        'x-api-key': clockifyConfig.apiKey
      };
    }
  }

  if (env == 'dev') {
    config.baseURL = 'https://restful-booker.herokuapp.com';
    config.auth.username = 'admin';
    config.auth.password = 'password123';
  } else if (env == 'cert') {
    config.baseURL = 'https://restful-booker.herokuapp.com';
    config.auth.username = 'admin';
    config.auth.password = 'password123';
  }

  karate.configure('ssl', true);
  karate.configure('logPrettyRequest', true);
  karate.configure('logPrettyResponse', true);
  
  return config;
}
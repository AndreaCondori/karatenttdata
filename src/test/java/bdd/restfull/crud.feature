Feature: Restfull booking CRUD

  Background:
    * url baseURL
    * configure headers = { Accept: 'application/json', 'Content-Type': 'application/json' }
    * configure retry = { count: 4, interval: 800 }

    * def bookingUtil = call read('classpath:utils/bookingData.js')

    * def tokenResult = callonce read('classpath:token/generarToken.feature')
    * def token = tokenResult.valorToken
    * print 'TOKEN:', token

    * def BookingDatesSchema =
    """
    { checkin: '#string', checkout: '#string' }
    """

    * def BookingSchema =
    """
    {
        firstname: '#string',
        lastname: '#string',
        totalprice: '#number',
        depositpaid: '#boolean',
        bookingdates: '#(BookingDatesSchema)',
        additionalneeds: '##string'
    }
    """

    * def CreatBookingResponseSchema =
    """
    { bookingid: '#number', booking: '#(BookingSchema)'}
    """

  Scenario: creacion booking
    * def payload = bookingUtil.build()

    Given path 'booking'
    And request payload
    When method post
    Then status 200
    * print response
    And match response == CreatBookingResponseSchema
    And match response.booking == BookingSchema
    And match response.booking.firstname == payload.firstname
    And match response.booking.lastname  == payload.lastname
    And match response.booking.bookingdates.checkin == payload.bookingdates.checkin
    And match response.booking.bookingdates.checkout == payload.bookingdates.checkout

  Scenario: Consultar booking creado
    * def payload = bookingUtil.build()

    Given path 'booking'
    And request payload
    When method post
    Then status 200
    * def bookingID = response.bookingid

    Given path 'booking', bookingID
    When method get
    Then status 200
    * print response
    And match response == BookingSchema
    And match response.firstname == payload.firstname
    And match response.lastname  == payload.lastname

  Scenario: Actualizar Bookin
    * def payload = bookingUtil.build()
    Given path 'booking'
    And request payload
    When method post
    Then status 200
    * def bookingID = response.bookingid
    * def updatePayload = bookingUtil.build({ additionalneeds: 'Late checkout', depositpaid: false})
    Given path 'booking', bookingID
    And header Cookie = 'token=' + token
    And request updatePayload
    When method put
    Then status 200
    * print response

  Scenario: Actualizacion parcial
    * def payload = bookingUtil.build()

    Given path 'booking'
    And request payload
    When method post
    Then status 200
    * def bookingID = response.bookingid
    * def patchPayload =
        """
        {
        firstname : 'James',
        lastname : 'Brown'
        }
        """
    Given path 'booking', bookingID
    And header Cookie = 'token=' + token
    And request patchPayload
    When method patch
    Then status 200
    * print response

  Scenario: Eiminar booking
    * def payload = bookingUtil.build()

    Given path 'booking'
    And request payload
    When method post
    Then status 200
    * def bookingID = response.bookingid

    Given path 'booking', bookingID
    And header Cookie = 'token=' + token
    When method delete
    Then status 201
    * print response


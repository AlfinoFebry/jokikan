Feature: Service Offer Creation (Provide)
  As a Provider
  I want to list the services I can offer with my base price and service area
  So that Requesters who need help can find me and propose tasks

  Background:
    Given the user is logged into the Jokikan app
    And the user is on the "Jokikan Home Dashboard"

  @mvp @high @marketplace @positive
  Scenario: Successfully publishing a service offer
    When the user navigates to the Create Provider Offer section
    And the user fills in the Offer Title with "Jasa Antar Barang Cepat"
    And the user selects Category "Pengantaran & Logistik"
    And the user enters the Area of Service "radius 5km dari Kuningan"
    And the user fills in the Description with "Siap antar barang kecil menggunakan motor."
    And the user enters a Base Price (IDR) of "25000"
    And the user taps the Publish Offer button
    Then the offer should be created successfully
    And the offer status should be active
    And the offer should be visible in the "Jokikan Explore & Browse" for Requesters

  @mvp @marketplace @negative @validation
  Scenario: Attempting to publish more than 5 active offers
    Given the Provider already has 5 active offers
    When the Provider attempts to publish a 6th offer
    Then the system should display an error message indicating the 5-offer maximum limit is reached
    And the new offer should not be published

  @mvp @marketplace @negative @validation
  Scenario: Submitting an offer with a base price below minimum
    When the user creates an offer and enters a Base Price (IDR) of "5000"
    And the user taps the Publish Offer button
    Then the system should display a validation error indicating the minimum base price is IDR 10,000

  @mvp @marketplace @positive
  Scenario: Toggling an offer to inactive state
    Given the Provider has an active offer titled "Instalasi Windows & Software"
    When the Provider navigates to "Aktivitasku - My Activity" to view their offers
    And the Provider toggles the "Instalasi Windows & Software" offer to inactive
    Then the offer should no longer appear in the "Jokikan Explore & Browse" feed
    And the offer status should be saved as inactive

  @mvp @marketplace @positive
  Scenario: Receiving a task proposal from an offer
    Given the Provider has an active offer
    And a Requester browses to the offer details
    When the Requester submits a task proposal indicating a specific description and offered budget
    Then the Provider should receive a push notification for the incoming proposal
    And the proposal should appear in the Provider's pending requests list

Feature: Service Request Creation (Ask)
  As a Requester
  I want to post a service request with my budget and location
  So that nearby Providers can see what I need and offer to help

  Background:
    Given the user is logged into the Jokikan app
    And the user is on the "Jokikan Home Dashboard"

  @mvp @high @marketplace @positive
  Scenario: Successfully publishing a service request (Buat Request)
    When the user navigates to "Buat Request (Create Ask)"
    And the user fills in the "Judul Task" with "Perbaikan AC Bocor"
    And the user selects Category "Perbaikan & Cleaning"
    And the user enters the Location "Jl. Kemenangan No 1, Jakarta"
    And the user selects the Urgency "Urgent"
    And the user fills in the Description with "AC kamar bocor terus, butuh segera diperbaiki hari ini."
    And the user enters a "Budget Maksimal (IDR)" of "150000"
    And the user taps the "Publish Request" button
    Then the request should be created with status "OPEN"
    And the user should see the published request in the "Aktivitasku - My Activity" screen
    And the request should be visible in the "Jokikan Explore & Browse" for Providers

  @mvp @marketplace @positive
  Scenario: Saving a service request as a Draft
    When the user navigates to "Buat Request (Create Ask)"
    And the user fills in the "Judul Task" with "Setting WiFi Router"
    And the user taps the "Simpan Draft" button
    Then the request should be saved with status "DRAFT"
    And the user should be able to view it under the draft section in "Aktivitasku - My Activity"

  @mvp @marketplace @negative @validation
  Scenario: Submitting a request with an invalid budget sum
    When the user navigates to "Buat Request (Create Ask)"
    And the user fills in the "Judul Task" with "Pembersihan Taman"
    And the user enters a "Budget Maksimal (IDR)" of "5000"
    And the user taps the "Publish Request" button
    Then the system should display a validation error indicating the budget must be between IDR 10,000 and 10,000,000

  @mvp @marketplace @negative @validation
  Scenario: Submitting a request with missing required fields
    When the user navigates to "Buat Request (Create Ask)"
    And the user leaves the "Judul Task" and Description empty
    And the user taps the "Publish Request" button
    Then the system should display validation errors for the required fields

  @mvp @marketplace @positive
  Scenario: Cancelling an OPEN request before bids are received
    Given the user has an "OPEN" request titled "Perbaikan AC Bocor"
    And no bids have been received for the request yet
    When the user views the request details in "Aktivitasku - My Activity"
    And the user taps the cancel request button
    Then the request status should transition to "CANCELLED"
    And the request should no longer be visible in "Jokikan Explore & Browse"

  @mvp @marketplace @positive @edge
  Scenario: Open request expires after 24 hours without accepted bids
    Given the user has an "OPEN" request
    And 24 hours have passed since the request was published
    And the user has not accepted any bids for the request
    Then the system should transition the request status to "EXPIRED"
    And the user should receive an "EXPIRED" push notification

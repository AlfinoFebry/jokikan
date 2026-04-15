Feature: User Registration & Profile Management
  As a new user
  I want to register with my phone number and create a profile
  So that I can start using the marketplace as either a Requester or a Provider

  Background:
    Given the user has installed the Jokikan app
    And the user is on the registration screen

  @mvp @high @auth @positive
  Scenario: Successful registration and profile creation
    When the user enters a valid Indonesian phone number "+6281234567890"
    And the user submits the phone number
    Then the system should send a 6-digit OTP to "+6281234567890"
    And the user should be redirected to the OTP verification screen
    When the user enters the correct OTP "123456"
    Then the user should see the profile creation screen
    When the user enters the Display Name "Budi Santoso"
    And the user optionally uploads a Profile Photo
    And the user optionally enters a Bio
    And the user checks the "Terms of Service and Privacy Policy" checkbox
    And the user taps the finish registration button
    Then the user's account should be created successfully
    And the user should be redirected to the "Jokikan Home Dashboard"
    And the user session should be persisted

  @mvp @auth @negative @validation
  Scenario: Duplicate phone number registration
    Given the phone number "+6281234567890" is already registered
    When the user enters the phone number "+6281234567890"
    And the user submits the phone number
    Then the user should see an error message indicating the number is already taken

  @mvp @auth @negative @validation
  Scenario: OTP verification max attempts exceeded
    Given the system has sent a 6-digit OTP to the user
    And the user is on the OTP verification screen
    When the user enters an incorrect OTP 3 times
    Then the user should see an error message "Maximum attempts reached"
    And the OTP input should be locked for 60 seconds

  @mvp @auth @positive
  Scenario: Viewing and editing user profile ("My Profile")
    Given the user is logged into the Jokikan app
    When the user navigates to "My Profile"
    Then the user should see their Display Name, Photo, and Bio
    And the user should see their "Rating" and completed tasks count
    When the user taps to edit their profile
    And the user updates their Display Name to "Sari W."
    And the user taps save
    Then the "My Profile" screen should display the updated Display Name "Sari W."

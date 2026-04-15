Feature: Rating & Review System
  As a user who just completed a transaction
  I want to rate and review my counterpart
  So that trust and reputation signals are built for the marketplace

  Background:
    Given a task between a Requester and Provider just reached "RELEASED" or "REFUNDED" status
    And the transaction completion confirmation triggers the rating workflow

  @mvp @high @trust @positive
  Scenario: Submitting a valid rating and review
    When the user is prompted with the full-screen rating UI
    And the user selects a star rating of "4"
    And the user optionally types a review text "Hasil kerja rapi, tapi agak telat sedikit."
    And the user submits the rating
    Then the database should record the score
    And the rating UI should be dismissed, returning the user to the Home Dashboard
    And the user is not permitted to edit the submission

  @mvp @trust @negative @validation
  Scenario: Blind rating enforcement
    Given the Provider has submitted a rating for the Requester
    But the Requester has NOT YET submitted a rating for the Provider
    When the Requester checks the Provider's profile or "My Profile"
    Then the Provider's new review text and score should be completely hidden (blind)
    And it should remain hidden until the Requester submits their own rating OR 72 hours have elapsed

  @mvp @trust @positive
  Scenario: Updating aggregate reputation
    Given the 72-hour blind period passes or both parties have reviewed each other
    Then the new ratings should become publicly visible on both profiles
    And the profile's average "Rating" value (e.g., "4.9 ⭐") should update to reflect the new average
    And the new review text should appear in the "Riwayat Ulasan" section of the target's profile

  @mvp @trust @negative @edge
  Scenario: Automatic flagging for extreme low average ratings
    Given a user finishes their 5th transaction
    And their accumulated average rating falls to "1.8 ⭐"
    Then the platform backend should automatically flag this user for Admin review
    And the user should appear in the Admin "Manajemen Pengguna" list with a flagged warning and reason "Rating di bawah 2.0 setelah 5+ transaksi"

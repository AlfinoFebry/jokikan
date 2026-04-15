Feature: Bidding & Acceptance Workflow
  As a Provider, I want to bid on service requests
  As a Requester, I want to review and compare bids
  So that we can find the best match for the task

  Background:
    Given the Jokikan app is running
    And there is an "OPEN" request titled "Bersih kos 2 kamar" with a budget cap of "80000" IDR

  @mvp @high @marketplace @positive
  Scenario: Provider submits a valid bid on an open request
    Given a Provider is viewing the "OPEN" request
    When the Provider enters a bid price of "75000" IDR
    And the Provider enters an estimated completion time of "Siang ini, jam 2"
    And the Provider enters a note "Peralatan bawa sendiri"
    And the Provider taps the submit bid button
    Then the bid should be recorded successfully
    And the Requester should receive a real-time push notification for the new bid

  @mvp @marketplace @negative @validation
  Scenario: Provider attempts to submit a bid exceeding the budget cap
    Given a Provider is viewing the "OPEN" request with a budget cap of "80000" IDR
    When the Provider enters a bid price of "90000" IDR
    And the Provider taps the submit bid button
    Then the system should display an error message that the bid cannot exceed the budget cap
    And the bid should not be submitted

  @mvp @marketplace @negative @edge
  Scenario: Provider attempts to submit multiple bids on the same request
    Given the Provider has already submitted a bid on the "OPEN" request
    When the Provider attempts to submit a second bid
    Then the system should reject the second bid and show an error indicating only one bid is allowed per Provider per request

  @mvp @marketplace @positive
  Scenario: Requester accepts a bid and triggers matching protocol
    Given the "OPEN" request has multiple bids
    When the Requester views the bids list
    And the Requester taps "Accept" on a specific bid from "Rina S."
    Then the request status should transition from "OPEN" to "MATCHED"
    And all pending bids from other Providers should be automatically declined
    And those other Providers should receive a notification that their bids were declined
    And the Requester should be navigated to the Escrow deposit payment flow

  @mvp @marketplace @positive
  Scenario: Provider withdraws a bid before acceptance
    Given the Provider has submitted a bid on the "OPEN" request
    And the Requester has not yet accepted the bid
    When the Provider views their submitted bid in "Aktivitasku - My Activity"
    And the Provider taps "Withdraw Bid"
    Then the bid should be removed from the Requester's bid list
    And the Provider should no longer be tied to the request

  @mvp @marketplace @positive
  Scenario: Sorting bids on the Requester bid review list
    Given the "OPEN" request has bids with different prices and ratings
    When the Requester views the bid list
    And the Requester selects sort by "Harga (Tertinggi-Terendah)"
    Then the bids should be reordered correctly by proposed price
    When the Requester selects sort by "Rating Provider"
    Then the bids are reordered to show the highest rated Providers at the top

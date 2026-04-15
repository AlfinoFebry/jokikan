Feature: Admin Dispute Management
  As a super admin
  I want to review and resolve transactions in dispute
  So that user complaints regarding payments are handled fairly

  Background:
    Given an Admin is logged into the Jokikan admin dashboard
    And there is an active transaction in the "DISPUTED" status (red pill ⚠️)

  @mvp @high @admin @negative
  Scenario: Viewing disputed transaction details
    When the Admin navigates to the "Manajemen Sengketa" or clicks "Review Sengketa" on a transaction
    Then a custom layout or detail panel should open containing the dispute record
    And the panel should show the task information, escrow deposit amounts, and chat history excerpt indicating the dispute reason

  @mvp @admin @positive
  Scenario: Resolving a dispute by refunding the Requester
    Given the Admin is reviewing a "DISPUTED" transaction
    When the Admin reads the case and determines the Provider failed to deliver
    And the Admin clicks the "Refund" resolution button
    And the Admin confirms the action
    Then the escrow funds should be reversed to the Requester
    And the transaction status should transition to "REFUNDED"
    And no platform fee should be deducted
    And both parties should be notified of the resolution

  @mvp @admin @positive
  Scenario: Resolving a dispute by releasing to the Provider
    Given the Admin is reviewing a "DISPUTED" transaction
    When the Admin reads the case and determines the Requester is at fault and the Provider delivered the service properly
    And the Admin clicks the "Release" resolution button
    And the Admin confirms the action
    Then the transaction should transition to "RELEASED"
    And the platform fee (10%) should be deducted
    And the remaining funds should be disbursed to the Provider
    And both parties should be notified of the resolution

  @mvp @admin @edge
  Scenario: Splitting a disputed transaction (Post-MVP consideration but UI visible)
    Given the Admin is reviewing a "DISPUTED" transaction
    When the Admin determines partial fault or compromise
    Then the Admin should have an option to trigger a "Split" (to be manually processed or partially automated based on UI capabilities)
    And selecting "Split" should prompt the Admin to input percentage distributions before confirmation

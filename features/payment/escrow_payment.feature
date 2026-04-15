Feature: Escrow Payment System
  As a Requester, I want my payment held safely until the task is done
  As a Provider, I want to know the payment is secured before I start working
  So that trust is established for the transaction

  Background:
    Given a task request is in the "MATCHED" state
    And the Requester has accepted a bid of "50000" IDR

  @mvp @high @payment @positive
  Scenario: Requester successfully deposits escrow funds
    When the Requester proceeds to the payment screen
    And the Requester selects "GoPay" as the payment method
    And the Requester completes the payment via the Midtrans gateway
    Then the Midtrans webhook confirms the payment success
    And the transaction status should transition to "HELD" (Escrow locked)
    And both the Requester and Provider should receive a notification
    And the "Active Chat" room between them should be unlocked
    And the "Aktivitasku - My Activity" screen should show a lock icon 🔒 for the funds

  @mvp @payment @negative @timeout
  Scenario: Escrow deposit times out (match rollback)
    Given the transaction is pending the Requester's deposit
    And 30 minutes pass without successful payment confirmation
    Then the match should be rolled back automatically
    And the transaction status should return to "OPEN"
    And the previously accepted bid should remain valid for another 30 minutes
    And the matching Provider should be notified of the failed payment

  @mvp @payment @positive
  Scenario: Releasing escrow after task completion
    Given the transaction is in the "HELD" state
    When the Provider taps "Tandai Selesai" (Mark as Complete)
    And the Requester subsequently taps "Konfirmasi Selesai" (Verify Completion)
    Then the platform should calculate the 10% platform fee "5000" IDR
    And the Provider payout should be calculated as "45000" IDR
    And the platform should automatically initiate the payout disbursement via the payment gateway
    And the transaction status should transition to "RELEASED" ✅
    And the chat channel should inform both parties of completion

  @mvp @payment @positive @timeout
  Scenario: Auto-release escrow when Requester is unresponsive
    Given the Provider has tapped "Tandai Selesai"
    And 48 hours have passed without the Requester confirming or disputing
    Then the system should auto-release the funds to the Provider
    And the platform fee (10%) should be deducted normally
    And the transaction status should become "RELEASED"

  @mvp @payment @positive
  Scenario: Viewing transaction receipt summary
    Given a transaction has reached the "RELEASED" status
    When the Provider views the completed task details
    Then the summary should explicitly show:
      | Field                 | Value       |
      | Harga Disepakati      | Rp 50.000   |
      | Fee Platform (10%)    | Rp 5.000    |
      | Pendapatan Diterima   | Rp 45.000   |
    And a warning should trigger in "Pengaturan (Settings)" if the Provider has not linked a payout bank/e-wallet account

  @mvp @payment @negative
  Scenario: Failed payout disbursement retry mechanism
    Given the transaction is "RELEASED" and a payout is initiated to the Provider
    And the payment gateway disbursement API returns an error
    Then the transaction should be queued for automatic retry
    And the retry should use an exponential backoff strategy (up to 5 attempts over 24 hours)
    And if the 5th attempt fails, the Admin should receive a critical alert for manual processing

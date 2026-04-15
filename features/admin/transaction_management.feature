Feature: Admin Transaction Management
  As a super admin
  I want to monitor transaction flows, fees, and payout status
  So that I can verify the financial health of the platform and resolve stuck transactions

  Background:
    Given an Admin is logged into the Jokikan admin dashboard
    And the Admin navigates to the "Transaksi" sidebar menu
    And the Admin is on the "Manajemen Transaksi" screen

  @mvp @high @admin @positive
  Scenario: Viewing transaction list and fee summaries
    Then the Admin should see a revenue summary banner displaying "Total Revenue Platform", completed transactions, and the average fee per transaction
    And the transaction table should list columns: "Tx ID", "Task", "Requester", "Provider", "Jumlah", "Fee Platform", "Payout Provider", "Escrow Status", "Metode Bayar", "Tanggal", and "Aksi"
    And the Admin should see a row for transaction "TRX-0328" with a 10% calculated Fee Platform shown in cyan
    And the Payout Provider amount should be shown in green

  @mvp @admin @positive @filter
  Scenario: Filtering transactions by Escrow Status
    When the Admin clicks the status filter chips and selects "Held 🔒"
    Then the table should only show transactions where the Escrow Status is "HELD"
    When the Admin changes the filter to "Refunded ↩️"
    Then the table should show transactions with the amber "REFUNDED" pill

  @mvp @admin @positive
  Scenario: Opening transaction details side panel
    When the Admin clicks the "Detail" button for a transaction row
    Then a 360px right-side glassmorphism panel should appear
    And the panel header should display the transaction ID and status badge
    And the timeline section should show timestamps for escrow deposited, task started, and released
    And the payment gateway reference number should be visible to assist with manual audits

  @mvp @admin @negative @edge
  Scenario: Admin override to force release a stuck transaction
    Given a transaction has been "HELD" for an abnormally long time and is stuck
    When the Admin opens the details panel for this transaction
    And the Admin clicks the red/amber "Paksa Release" button at the bottom of the drawer
    And the Admin confirms the forced override action in the confirmation modal
    Then the escrow funds should be released to the Provider
    And the status should update to "RELEASED"
    And the system should automatically apply the 10% platform fee

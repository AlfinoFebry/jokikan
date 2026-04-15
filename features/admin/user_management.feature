Feature: Admin User Management
  As a super admin
  I want to manage user accounts, status, and permissions
  So that I can maintain platform integrity and enforce guidelines

  Background:
    Given an Admin is logged into the Jokikan admin dashboard
    And the Admin navigates to the "Pengguna" sidebar menu
    And the Admin is on the "Manajemen Pengguna" screen

  @mvp @high @admin @positive
  Scenario: Viewing the user list and filtering by role
    Then the user table should load displaying "No.", "Pengguna", "No. HP", "Role", "Rating", "Task", "Bergabung", "Status", and "Aksi"
    When the Admin clicks the Role filter dropdown and selects "Provider only"
    Then the list should filter to display users showing only the cyan "Provider" role pill
    And the row for "Budi Santoso" should be visible with "AKTIF" status

  @mvp @admin @positive @search
  Scenario: Searching for a specific user
    When the Admin types "Andi" into the "Cari nama atau nomor HP..." search input
    Then the table should filter to rows where the name or phone number matches "Andi"
    And the Admin should see the user "Andi Pratama" with the purple "Requester" and cyan "Provider" role chips

  @mvp @admin @negative
  Scenario: Suspending a user and viewing the dimmed state
    Given a user named "Andi Pratama" is active
    When the Admin clicks the "Suspend" amber icon button on their row
    And the Admin confirms the suspension in a modal with a reason
    Then the user's status pill should change to amber "SUSPENDED"
    And the table row for "Andi Pratama" should appear visually dimmed
    And the suspended user should immediately lose ability to post Asks, Offers, or Bids

  @mvp @admin @negative
  Scenario: Viewing a permanently banned user
    Given there is a user row for an "Anonymous User" masking the name
    When the Admin looks at that row
    Then the status pill should show red "BANNED"
    And the row should be visually muted
    And the action buttons should only display ghost styling for "Detail" (no active action buttons)

  @mvp @admin @positive
  Scenario: Opening the user detail drawer panel
    When the Admin clicks the "Detail" ghost button on a user row
    Then a 360px glassmorphism right-side drawer panel should open
    And the panel header should display the user's avatar, name, and status badge
    And the panel should show sections for "Info Akun", "Statistik Transaksi", "Riwayat Ulasan", and "Log Aktivitas"
    And the bottom of the drawer should contain quick access "Suspend Akun" and "Ban Permanen" buttons

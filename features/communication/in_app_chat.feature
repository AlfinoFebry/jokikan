Feature: In-App Text Chat
  As a matched Requester or Provider
  I want to chat in real-time with my counterpart
  So that we can coordinate the details and logistics of the task

  Background:
    Given the Jokikan app is actively running
    And a transaction has reached the "HELD" (escrow secured) status between "Budi S." and "Reza A."

  @mvp @high @communication @positive
  Scenario: Real-time chat channel initialization
    When "Budi S." opens the "Active Chat" screen for this transaction
    Then the "Active Chat" screen should display the counterpart's name "Reza A."
    And the empty state should display a prompt suggesting "Say hello and coordinate the task details!"
    And "Budi S." should be able to type a basic text message

  @mvp @communication @positive
  Scenario: Sending and receiving messages in real-time
    Given "Budi S." and "Reza A." both have the "Active Chat" screen open
    When "Budi S." types "Halo, alamat pasnya di mana ya?" and taps Send
    Then the message should appear instantly in "Budi S."'s chat UI
    And the message should be delivered to "Reza A." in under 2 seconds latency
    And messages should be ordered by server-side timestamps

  @mvp @communication @positive
  Scenario: System messages displayed inline
    When the Provider taps "Tandai Selesai" via another screen
    Then the "Active Chat" UI should insert a system message item indicating "Task marked as complete by Provider"
    And similarly, system messages should appear when the transaction is "RELEASED" or a dispute is raised

  @mvp @communication @negative @validation
  Scenario: Anti-bypass detection for contact information
    When the Requester sends a chat message containing a phone number "Bisa hubungi ke 081234567890 aja"
    Then the message should still be delivered to the other party
    And the chat system should display a localized warning banner to the sender about not bypassing the platform fees
    And the message should be silently logged to the Admin dashboard for evaluation

  @mvp @communication @negative @validation
  Scenario: Chat input limits (text-only)
    When a user attempts to paste a long text message exceeding 2000 characters
    Then the UI should prevent sending the message
    And there should be no attachment button (no images, files, or voice notes) in the MVP UI

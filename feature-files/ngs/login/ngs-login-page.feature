Feature: NGS Login page

This is the NGS branded login page for NGS customers
- Based on EPS LOGIN PAGE

- OUP logo is replaced with "Kerboodle" or "Oxford Digital" logo according to market
- No OUP building image is shown

@ngslogin01
Scenario: When a user arrives on this page from the UK
Given the user's account was registered in the UK
When the user arrives on the NGS login page
Then the logo shown is "Kerboodle"

@Loginpage02
Scenario: When a user arrives on this page from ANZ
Given the user's account was registered in the ANZ (simulated by selecting ANZ in the drop down)
When the user arrives on the NGS login page
Then the logo shown is "Oxford Digital"

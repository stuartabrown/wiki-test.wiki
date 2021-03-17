Feature: NGS Homepage (ie pre-login page)
This is the pre-login page for customers of NGS. Based on EPS HOMEPAGE (https://account.oup.com/)

Rules:

- Masthead: A ‘Kerboodle’ or ‘Oxford Digital’ logo shows in place of the OUP logo depending on where user has come from (NGS ANZ/UK DROPDOWN SELECTOR PAGE)
-The logos are responsive (i.e. they will size according to their parent div)
# Dev note (from Seb Burge): if this isn’t the desired behaviour I can re-export
- The logos are to be sized so that their height is constrained to Height 40px
- Desktop view (Width greater than or equal to 1024px):
  + kerboodle_logo.svg
  + oxford-digital_logo.svg
  + Logo to be centred vertically and left aligned
- In mobile view (width less than 1024px):
 + kerboodle_logo_shorthand.svg
 + oxford-digital_logo_shorthand.svg
 + Logo to be centred vertically and horizontally

- “My Account” does not appear in the banner
- Help button does appear
- Sign In button appear
- Register button appears

- The large image is replaced with a plain blue panel ("#4776ae")
- The heading is replaced with the wording ‘Welcome to NGS’
- the Register for free button is left unchanged
- the paragraph text is left empty
# Dev note: this is placeholder content - the exact content will be supplied at a later date)

- Everything else on the page is removed apart from the footer (Carousel and "One Account" area)

@manual @homepage01
Scenario: User arrives from the UK
Given the user’s account was registered in the UK
When the user arrives on the homepage (pre-login) page
Then the logo is "Kerboodle"
And the user can click on the sign in or register button

@manual @homepage02
Scenario: User arrives from Oxford Digital - Australian platform
Given the user account was registered in Australia
When the user arrives on the homepage (pre-login) page
Then the logo is "Oxford Digital"
And the user can click on the sign in or register button

Feature: ANZ / UK selector page

Make there be a page that allows you to navigate between the different versions of NGS
This is not for production use

- Include a drop down which allows (existing EAC)  users to choose to log on as either UK, or ANZ. We temporarily need to have two different views for the two user types, but we have not yet defined how each of these user types will _really_ log in to the final platform.
- Include a “View homepage” button
- Selecting a country from the drop down then clicking “View Homepage” will take the user to the NGS HOMEPAGE
- This page must not appear beyond UAT
- The page should have the URL “ngs-demo”
- There need not be any specific styling or responsiveness
- The chosen market should persist until logout
- If two tabs are open, the latest chosen market will be saved

# Dev note: we will store the current NGS market in localStorage

@manual @anyukselector01
Scenario: OUP user chooses UK market
Given I am any visitor to EPS on a non-production environment
And I visit "/ngs-demo" on EPS
When I choose "UK"
Then I am redirected to "/ngs"
And the "UK" styling is applied

@manual @anyukselector02
Scenario: OUP user chooses ANZ market
Given I am any visitor to EPS on a non-production environment
And I visit "/ngs-demo" on EPS
When I choose "ANZ"
Then I am redirected to "/ngs"
And the "ANZ" styling is applied

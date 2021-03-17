Feature: NGS tab bar

- Based on the EPS TAB BAR
# DEV NOTE  use the pre-existing GEL tab styling, for now. We will raise tickets to review and adjust styling for NGS in a later sprint.
- The tabs in the bar differ depending on the user role
- The tab the user is viewing is identified as active
- For the teacher role, the bar will contain the following tabs:
  + Home (default)
  + Assignments
  + Reports
  + My organization
  + My account

- For the student role, the bar will contain the following tabs:
  + Home (default)
  + Homework
  + Marks
  + My organization
  + My account

Each tab will open the relevant page
  + Home (default) - Uses NGS PRODUCTS DASHBOARD
  + Assignments/Homework -  Uses NGS ASSIGNMENTS / HOMEWORK PAGE
  + Reports/Marks - Uses NGS REPORTS / MARKS PAGE
  + My organization -  Maintain the My account page as it is for now, ie as per CES
  + My account - Maintain the My organization page as it is for now, ie as per CES

@ngstabbar01 @manual
Scenario: an NGS teacher sees appropriate tabs
Given a teacher has logged in
When the teacher visits their NGS landing page
Then the tabs shown are "Home", "Assignments", "Reports", "My organization", "My account"
And the "Home" tab is marked as active

@ngstabbar02 @manual
Scenario: an NGS learner sees appropriate tabs
Given a student has logged in
When the student visits their NGS landing page
Then the tabs shown are "Home", "Homework", "Marks", "My organization", "My account"
And the "Home" tab is marked as active

Feature: NGS Products Dashboard

- This is the first logged in page of NGS - the default landing page for anyone with an NGS-related licence (note: we don’t have licences at present, so for time being let any user in EAC see all NGS products)
- This is a new page
- Uses the NGS BANNER
- Uses the NGS TAB BAR
- The student and teacher roles will see a different view of the features on this page - the features will be described in separate feature files later. 
- For now, include some placeholder text (balck text on white background):
    - For student role:  ‘Hello student, Welcome to the NGS homepage’ 
    - For teacher role: ‘Hello teacher, Welcome to the NGS homepage’ 

@productdashboard01
Scenario: CES teacher user logs in and is taken to NGS products dashboard page
Given user is an EAC user 
When they login
Then they see the version of the NGS products dashboard page which is relevant for their role. They see the welcome text:
‘Hello teacher
Welcome to the NGS homepage’

@productdashboard02
Scenario: CES Secondary student learner logs in and is taken to NGS products dashboard page
Given user is an EAC user 
When they login
Then they see the version of the NGS products dashboard page which is relevant for their role. They see the welcome text:
‘Hello student
Welcome to the NGS homepage’










Feature: NGS banner

- The NGS banner will appear on all pages within the NGS platform
- Based on the standard EPS BANNER
- Replace OUP logo with "Kerboodle" or "Oxford Digital" logo (depending on where user has come from)

# DEV NOTE: include all other existing features of masthead for now - other features tbc later

@ngsbanner01 @manual
Scenario: UK teacher is shown a Kerboodle branded banner
Given a UK teacher has logged in
When the teacher visits their NGS landing page
Then a Kerboodle logo is shown on the top banner

@ngsbanner02 @manual
Scenario: ANZ teacher is shown an Oxford Digital branded banner
Given an ANZ teacher has logged in
When the teacher visits their NGS landing page
Then an Oxford Digital logo is shown on the top banner

@ngsbanner03 @manual
Scenario: UK learner is shown a Kerboodle branded banner
Given a UK learner has logged in
When the UK learner visits their NGS landing page
Then a Kerboodle logo is shown on the top banner

@ngsbanner04 @manual
Scenario: ANZ learner is shown a Kerboodle branded banner
Given a ANZ learner has logged in
When the ANZ learner visits their NGS landing page
Then a Oxford Digital logo is shown on the top banner

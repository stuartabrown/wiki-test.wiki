# EPS Testing Practices

This document is intended to assist developers working on OUP EPS code. It is not intended as a universal rulebook of BDD, TDD or any other testing methodology. The chances of two humans even agreeing on those are low.

Whether you like to test first or not, your code is unlikely to test itself comprehensively now or ever.

So, before we even consider testing in terms of unit, integration, smoke or performance tests...

How can we make our changes less likely to cause bugs in the first place?

## Development practices that aid testing

- aim for readable code
- prefer small changes to large ones
- understand the scope of any change
- make commits small and self-contained
- make commit messages meaningful and describe the change you are making (*not* a JIRA ticket number)
- try out all the UI and APIs you affected before and after your change
- avoid copy/paste
- read the Problems tab in VS Code and where relevant the JavaScript console

Try to resolve any lint errors in the files you are working on before coding, within reason and following the rules above.

## Code Review

You are expected to have your code reviewed both by at least:

1. someone familiar with the feature
2. someone familiar with the codebase as a whole (i.e. the impacts beyond the scope of your feature).

And please read your own PR file changes through in full before assigning it to someone else.

## Feature files and BDD

You will often follow requirements within Jira closely when developing new features. But when dealing with bugs and amending existing features, be aware of feature files and automated tests using BDD.

Feature specs often originate in Word or Excel, get added to Jira. They are then committed to the repo by testers who implement tests. When features change, the existing feature files and tests are updated.

The definition of features is chiefly handled by Product Owners and Business Analysts. Many EPS features affect more than one "Product" or Platform, so it is common for multiple Product Owners to be consulted if a feature changes or impacts many systems.

You can refer to feature files in the `/test` folder repo to help understand how features are supposed to work and especially user role, or licence related variants of rules.

### Gherkin syntax

A feature is defined in "Gherkin" syntax as follows:

	  Scenario: {A1}
		Given the user wants to create the class
		And has entered the class Name
		And has added the teachers
		And has set the seat limit
		When the service returns the success response
		Then the user checks to see who will receive the learning material

These rules will be checked in as code. They are run as code and they match features in Git, so they need to travel along with the code and change with it.

Automation testers will match the lines with automated test running code also in ES6 JavaScript using the OUP Automation Testing Framework using Cucumber (and run via BrowserStack):

	Then(/^the user checks to see who will receive the learning material$/, async () => {
	  elem = await browser.$(pageElement.AddCourseMaterial);
	  await elem.click();
	  await browser.pause(DELAY_5s);
	  // ... etc
	});

Again, these tests are checked into the repo in the `/test` folder.

Such tests can be run manually but will typically be run on the TEST server on a schedule.

At present, features are manually tested on DEV before integration tests are run. Full integration tests take a long time to run and we do not want to block the development pipeline.

So, test your own features after merge on DEV and before passing to the test team for review. They will often pick up breaking issues before the automated test suite even sees them.

## Data testing

If you are trying to ensure the shape of your data, you should use JSON Schema Draft 4.

For example, if you have a JSON file such as this glossary:

    lambda\language\glossaries\en\ces\curriculumTypeNames.glossary.json

You will see that it has a `$schema` property and that this has a relative link to:

    lambda\language\glossaries\schema\ces\curriculumTypeNames.schema.json

VS Code is natively able to read these local refereances and will schema check to ensure there are no errors.

You can use `ajv` to run tests on objects at runtime against these schemas. There are various examples because different validation rules apply depending on context but [lambda/data/validate](https://github.com/OUP/oup-common-front/blob/a66d06ca086401164da4465cd3dfedf1ad0e6155/lambda/data/validate.js#L43) is a good example.

JSON Schema is also used to validate the inputs and sometimes outputs of our APIs, so there is typically no need to run tests on the shape of objects within our Lambda code. However, we do often need to check the values (e.g. we may be sure that something is a standard GUID but not that it is a student visible to the user calling the API).

## Functional testing

Although our BDD and JSON Schema checks will cover much of the UI and API functionality, it is often sensible to test lower level functions.

Generally, add at least one unit test for any non-trivial function exposed to another function via an export.

However, please do not unit tests for a self-explanatory, trivial internal function such as this one:

	function getRelativeSchemaLocation(uri) {
	  const rootFolder = getRootFolder();
	  return `${rootFolder}data/schema/${uri}`;
	}

To unit test this, we'd simply have to rewrite the function. That would be futile and wasteful.

### Unit test example: Mongo connect

Our `connect.js` library creates READ and WRITE connections with MongoDB Atlas and pools them. This is system critical. Therefore, some unit tests on the core exposed functions are reasonable even for quite simple functions.

Here are the function exposed by `lambda/database/mongo-atlas/connect.js`:

	module.exports = {
	  readOnlyConnection,
	  hasReadOnlyConnection,
	  hasReadWriteConnection,
	  readWriteConnection,
	  closeAllConnections,
	  logCachedConnections,
	  isConnected
	};

In the same folder we can see the matching `connect.spec.js`. The naming convention allows our test runner can find this unit test.

	const {
	  readOnlyConnection,
	  readWriteConnection,
	  hasReadOnlyConnection,
	  hasReadWriteConnection,
	  closeAllConnections,
	  isConnected
	} = require('./connect.js');

We have imported all the functions from connect except `logCachedConnections` because that function deals with a side-effect and is both hard and unimportant to test.

Some developers would say this function itself should not even exist, precisely because it's untestable. I will not investigate that rabbit hole. Suffice to say, there exists a function that was useful enough to exist but did not seem to warrant testing. If you are writing the function, you can decide and hopefully your reviewers will agree.

### Test boilerplate

A little code is needed to set up a "local-like" environment for our tests so they can rely on environment variables etc.

At the start of your test file:

	  require('../../localServer/loadLocalDevEnv.js');

And at the end of any test that speaks to a database, don't forget:

		afterAll(async () => {
			await closeAllConnections();
		});

Without that, your test runner will hang.

### Adding functions to your Lambda code

Add units tests to cover each non-trivial exposed function. Do this before you PR.

Make sure your own test works as follows:

   cd lambda
   npm run test yourFileName

Or run the tests from the folder you are working in

   cd lambda/data/models
   npm run test

These tests are not currently run automatically because too many older spec files contained bugs or have drifted over time through disuse.

So, for the time being it is recommended to use `npm run test` in a folder context.

### Modifying functions

You will not find unit tests for every function. So you will need to decide how likely your changes are to break the function and whether adding a unit test is helpful.

If you can check the current inputs and outputs of a function meaningfully before a refactor, that is always wise.

Use safe approaches like `Rename Symbol` on right click within a function context in VS Code over unsafe approaches like search and replace.

Generally, avoid large scale refactor unless absolutely necessary as part of your PR. Prefer small scale, safe tidy-ups and corrections of lint errors in the Problems tab to multi-file changes affecting function signatures etc.

### Backwards compatibility

Aim to stay backwards compatible for any API (including functions and variables exposed) unless you are certain you control all consumers of that API - this is rare in EPS.

If you're not sure, ask. Just because it looks like EPS consumes an API internally does not mean that no other consuming platform exists.

## UI Components

Please always create a `.stories` file for your component in all its typical states. For example here is the Account Menu widget:

    src\components\AccountMenu\AccountMenu.stories.js

See how easy it is to show lots of variants:

	  .add('with long text', () =>
		renderAccountWidgetPopup({
		  ...initialProps,
		  orgName: 'My School with very long name',
		  userName: 'john.johnson.smith@emailproviderwithlongtext.co.uk'
		})
	  )
	  .add('with only firstname and username', () =>
		renderAccountWidgetPopup({
		  ...initialProps,
		  userFirstName: 'John',
		  userLastName: undefined
		})
	  )

Use `npm run storybook` to see this in action.

This makes it easier to see visually if you have created defects in a mode of a component you don't often use or using atypical data.

For composition of components into pages, you can create a separate story. More commonly, since this usually involves dynamic state, we would test this using BDD (see above).

Note: visual regression tests are not currently run on these but may be in future using the OUP Test Framework.

## What not to test

If you find yourself testing the inbuilt functions of an external library, you are probably wasting time or using the wrong library.

There are plenty of examples of `spec` files in the repo that seem to test whether React outputs the HTML you tell it to, or that a given mock is a particular shape. These are not useful. Please avoid trying to create a test for its own sake.

### Last but not least

Please be forgiving. Don't assume everyone was given the time, means or instruction to cover everything in a test like the one you imagine or are used to.

The very fact that you have been assigned a bug or a feature is a sign that it was not tested for every eventuality or that a business requirement has changed.

While humans have opinions and lack perfect knowledge of each other's intentions, we'll still be trying to understand what the old code was trying to do - and often why a passing test is not finding a bug! Positive results on a test suites will never tell you if your change is reasonable.

So use your experience to guide you, make things better and/or ask your peers and project colleagues if you're not clear.

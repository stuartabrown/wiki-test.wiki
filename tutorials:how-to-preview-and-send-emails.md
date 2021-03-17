# How to preview and send emails

This document discusses how emails are previewed and sent using OUP's educational platform Lambdas.

It assumes a familiarity with calling REST APIs.

It will also help if you have read the 'how to use language packs' documentation, because
 this feature is based on the same JSON format and processing, but it's not essential.

## Basic example

To preview an email, send a POST request to `/ces/open/email/preview`.

To send the same email as you previewed, send exactly the same payload to `/ces/system/email/send`. (Note that this API has not been publised as of July 26th 2018 but will be available soon.)

The API takes a JSON payload containing:

- an email template to use (e.g. the "password changed" template)
- parameters to be added to the email template (e.g. the user's name, the number of students added by a bulk import)
- targets for the email (to, cc and/or bcc)

By default the API returns HTML (`application/html`).

Note that you will need to use an `X-Api-Key` header in future but currently this is not enforced. Send it anyway to prevent your emails calls being blocked in future. If you don't have an API key, speak to Platforms SDC.

### JSON data

The JSON payload differs depending on the email template used.

Payloads not matching the chosen template will result in the API call being rejected and this may include sending too many fields (because  implies that the wrong template is being used).

For the CES email variant
 `classArchivedNotification`, the following JSON is allowed.

    {
      "template":"ces/classArchivedNotification",
      "targets": {
        "to":["someone@example.com"]
      },
      "parameters": {
        "activityUserName": "Bobby McGee",
        "activityDate": "20/10/2010",
        "className": "Tadpoles",
        "orgName": "Fictional Primary"
      }
    }

This is because `classArchivedNotification` takes 4 required parameters (`activityUserName` etc) and
 1 optional parameter (`firstName`) which we chose not to send.

We can tell this by searching the oup-common-front codebase for a file with the same name as the email template.

    {
        ...
        "context":"classCreatedConfirmation",
        ...
        "glossary":{
          "@requiredParams": "className",
          "@optionalParams": "orgName, activityUserName, activityDate, firstName"
          ...
        },
        ...
      }

The data above generates an HTML email with the textual content:

    This is an automated email from Oxford University Press to let you know that Tadpoles at Fictional Primary has been archived.

    This class was archived by Bobby McGee on 20/10/2010.

    Any unused licences have been returned to the organization.

    Go to my class list

This is all presented as HTML with appropriate styles and formatting etc.

A snippet from this generated email HTML happens to be:

        <table border="0" cellspacing="0" width="100%" style="background-color:#fff;border-radius:5px 5px 0 0;">
          <tr>
            <td style="padding: 0 12px 10px;"></td>
            <td width="650" style="text-align: center;">
              <p style="font-family: sans-serif;font-size: 28px;line-height: 1.3em;margin:0;"> This is an automated email from Oxford University Press to let you know that <strong>Tadpoles</strong> at <strong>Fictional Primary</strong> has been archived.<em style="font-style:normal;font-weight:bold;"></p>
            </td>
            <td style="padding: 0 12px 10px;"></td>
          </tr>
        </table>

The email subject is not part of the HTML. So for convenience when previewing it is added as a comment to the `<head>` of the output HTML:

    <!DOCTYPE html>
    <html style="background-color: #e6e5e5; margin: 0;">

    <head>
      <title>Oxford University Press</title>
      <meta charset="UTF-8">
      <meta name="viewport" content="width=device-width, initial-scale=1">
      <!-- Your class Tadpoles at Fictional Primary has been archived -->
    </head>

### API JSON data format

The JSON format of data payload is identical for preview and send APIs.

Of course the to/cc/bcc params in "targets" will not have any effect in preview mode.

Always use bcc when sending mail to customers to prevent them seeing each others' email details.

### How the email is generated

The email is generated automatically by combining:

1. the `parameters` sent to the API
2. a localised JSON template variant: `ces-email\classArchivedNotification.email.json`
3. the shared language terms for the locale e.g. `\en\shared\sharedTerms.glossary.json`
4. environmental variables e.g. contextual URLs such as `{OLB_BASE_URL}`
5. the HTML source used by the template

All this happens automatically in the Lambda layer.

**WARNING**: *using non-existent language terms e.g `{I_GUESSED_THIS_TERM}` or non-existent variables e.g. `{varSpelltWrong}` will result in the API failing completely. Shared terms can be found in `sharedTerms.glossary.json`. Always preview your email calls.*

The Accept-Language header defines the locale but at this time only 'en' is supported.

### Email Templates

As should be apparent from the above, the "template" is in two parts: project code ('ces') and email
 variant ('classArchivedNotification').

#### 1. PROJECT CODE

This defines the folder containing the source HTML for the email.

    \lambda\email\templates\ces\emailSource.html

In this example, the project code "ces" before the `/` character defines the email source. There is currently a one-to-one mapping between the source HTML and  a project code (e.g. 'orb', 'gradebook').

This in turn defines what fields are necessary (e.g. title, subtitle) and which are optional (e.g. footerText). Each email source has therefore got a matching JSON schema:

    "$schema":"../../schema/ces-email/genericEmail.schema.json",

#### 2. VARIANT

In this example, "activationCodeRecalled" is the email variant.

We use the term variant here because the same HTML source is
 used but the JSON allows us to vary the wording and the fields which are shown.

The emails variants are stored as language pack controlled JSON files with accompanying JSON Schemas

    \lambda\language\glossaries\en\ces-email

Note that these can be localised - the folder in the snippet above contains the 'en' language emails.

The email variants that fit this template are all added via require statements here:

    \lambda\language\glossaries\en\ces-email.language.js

Therefore at this time, creating the JSON variant does not expose it for preview or send. You must add it to its `.language.js` glossary file, just as for 'CMS' content.

#### Email JSON files

Email JSON files are in exactly the same format as language pack JSON.

Here is a trivial and unlikely example that always returns the same email, with no parameters.

    {
      "$schema":"../../schema/ces-email/genericEmail.schema.json",
      "context":"activationCodeRecalled",
      "language":"en",
      "terminology":{
      },
      "glossary":{
        "@requiredParams": "",
        "@optionalParams": "",
        "subject": "Access to products on your Oxford University Press account",
        "title": "This is an automated email to let you know that a licence has been removed from your account.",
        "subtitle": "To continue using it, you might need to buy an access code. <br>If you have any questions about this, please speak to your teacher or administrator.",
        "linkText": "Go to my course material",
        "linkTarget": "{CES_PROFILE_URL}"
      },
      "locales":{
      }
    }

Email JSON files expect two special fields, `@requiredParams` and `@optionalParams` that are strings containing
 a list of comma-delimited parameter values that the email either must or can receive from the API request body:

    {
      "$schema":"../../schema/ces-email/genericEmail.schema.json",
      "context":"activationCodeRecalled",
      "language":"en",
      "terminology":{
      },
      "glossary":{
        "@requiredParams": "firstName, productTitle, productSubtitle",
        "@optionalParams": "",
        "subject": "Access to ${productTitle} - ${suproductSubtitlebtitle} on your Oxford University Press account",
        "title": "Dear ${firstName},<br>This is an automated email to let you know that your licence for <i>${productTitle} - ${productSubtitle}</i> has been removed from your account.",
        "subtitle": "To continue using <i>${productTitle} - ${productSubtitle}</i>, you might need to buy an access code. <br>If you have any questions about this, please speak to your teacher or administrator.",
        "linkText": "Go to my course material",
        "linkTarget": "{CES_PROFILE_URL}"
      },
      "locales":{

      }
    }

In this example the email API *must* be sent firstName, productTitle and productSubtitle.

If these are *not* in the JSON payload sent to the API, the API will return an error and send/preview nothing.

Optional params can be used when some fields may not be known by those calling the API.

Here we make `firstName` optional by adding a special curly braced variable:

    {
      "$schema":"../../schema/ces-email/genericEmail.schema.json",
      "context":"activationCodeRecalled",
      "language":"en",
      "terminology":{
      },
      "glossary":{
        "@requiredParams": "productTitle, productSubtitle",
        "@optionalParams": "firstName",
        "subject": "Access to ${productTitle} - ${productSubtitle} on your Oxford University Press account",
        "title": "${firstName ? 'Dear ____,<br>' : ''} This is an automated email to let you know that your licence for <i>${productTitle} - ${productSubtitle}</i> has been removed from your account.",
        "subtitle": "To continue using <i>${productTitle} - ${productSubtitle}</i>, you might need to buy an access code. <br>If you have any questions about this, please speak to your teacher or administrator.",
        "linkText": "Go to my course material",
        "linkTarget": "{CES_PROFILE_URL}"
      },
      "locales":{

      }
    }

If we had not added the `${ ? : }` format, our template would have said `Dear ` (with no name, followed by a line break).

The syntax used to handle such optional variables is similar to JavaScript's ternary notation:

     `${variableName ? 'variable was sent' : 'variable was not send'):

Difference from ternary notation:

- you can only use a local variable name before the `?`, not a Boolean or number
- strings are expected in both the IF (after `?`) and ELSE (after `:`) clauses
- the code is not evaluated except in the usual language pack manner e.g. `{ORG}` becomes "organization" and `{^ ORG}` becomes "Organization"
- the magic string `____` is replaced with the named variable in the IF clause (this is optional but often useful)
- for obvious reasons, the `____` magic replacement string is not available in the ELSE clause)

This is all looking a bit untidy. As a final step, we can move the optional variable out of the email body
 to make it more readable.

    {
      "$schema":"../../schema/ces-email/genericEmail.schema.json",
      "context":"activationCodeRecalled",
      "language":"en",
      "terminology":{
        "GREETING": "${firstName ? 'Dear ____,<br>' : ''}"
      },
      "glossary":{
        "@requiredParams": "productTitle, productSubtitle",
        "@optionalParams": "firstName",
        "subject": "Access to ${productTitle} - ${productSubtitle} on your Oxford University Press account",
        "title": "{GREETING} This is an automated email to let you know that your licence for <i>${productTitle} - ${productSubtitle}</i> has been removed from your account.",
        "subtitle": "To continue using <i>${productTitle} - ${productSubtitle}</i>, you might need to buy an access code. <br>If you have any questions about this, please speak to your teacher or administrator.",
        "linkText": "Go to my course material",
        "linkTarget": "{CES_PROFILE_URL}"
      },
      "locales":{

      }
    }

Note that we have used the `terminology` object (essentially these are like local variables available via curly braces for this template).

### Shared Terms

All shared terminology from sharedTerms.glossary.json are made available (in the current language/locale),
 exactly as for other JSON files.

This means you can use system entity terms in your emails e.g.

    'Your {ORG_ADMIN} account'

Which will return:

    'Your organization administrator account'

### Additional variables available

Certain environmental variables are made available via the language tools e.g. `{CES_BASE_URL}` will become 'https://uat.account.oup.com` on the UAT server.

The full list of variables available is in `lambda/common/routes.js` and can be added to as required.

The current set at time of writing is:

    ces: {
      CES_BASE_URL: '',
      CES_CONTACT_SUPPORT_URL: '/support/contact-us',
      CES_LIBRARY_URL: '/myLibrary',
      CES_MY_CLASS_LIST_URL: '/myProfile/classes',
      CES_ADDLICENCES_URL: '/mySchool/library/addLicences',
      CES_ADDUSERS_URL: '/mySchool/students/addStudents',
      CES_ORGANISATION_URL: '/mySchool',
      CES_PASSWORD_RESET_URL: '/reset-password',
      CES_PROFILE_URL: '/myProfile',
      CES_REGISTER_TOKEN_URL: '/register/',
      CES_REGISTRATION_URL: '/register',
      CES_SIGN_IN_URL: '/login'
    }

These have their deployment-specific baseUrls added so they relate to the correct server (e.g. on UAT to https://uat.account.oup.com).

### Localisation

The same JSON format as is used for language packs is used for email templates,
 so the same localisation approach can be used.

This means:

- standard entities can be used for common terminology that varies by sector or locale code (e.g. `{YEAR_0}` for 'Reception' or 'Foundation' for the first year in school)
- for locale code variations (e.g. the 'US' in 'en-US'), you can add a locale object to the email JSON template
- for entire language changes (e.g. the 'fr' in 'fr-CA'), you add an entirely new email JSON variant

Localisation is not yet enabled so the default locale is always used.

In future, the locale will be set via the 'Accept-Language' header.

## Complex example

This example shows an extreme example. It is currently as complex as email variants get.

    {
        "$schema":"../../schema/ces-email/genericEmail.schema.json",
        "context":"enrolSingleUserNewConfirmation",
        "language":"en",
        "terminology":{
          "REMINDER": "${isReminder ? 'Reminder: ' : ''}",
          "ROLE": "{{roleName}}",
          "TOKEN_URL":"{CES_REGISTER_TOKEN_URL}${userToken}",
          "GREETING": "${firstName ? 'Dear ____,<br>' : ''}"
        },
        "glossary":{
          "@requiredParams": "orgName, roleName, sentDate, userToken",
          "@optionalParams": "isReminder, firstName",
          "subject": "{REMINDER}You have been invited to join ${orgName} as ${ROLE}",
          "title": "{GREETING} You have been invited to join ${orgName} as ${ROLE}",
          "subtitle": "Invitation date: ${sentDate}<br><br>To register and accept this invitation, choose <strong>Create my Oxford ID</strong> below.",
          "linkText": "Create my Oxford ID",
          "linkTarget": "{TOKEN_URL}"
        },
        "locales":{

        }
      }

Here we have:

- optional parameters
- variables containing a dynamic URL
- environmental URLs

And finally a double encoded variable `{{roleName}}`.

This double-parsed variable is confusing at first but does make sense and is required when the calling system wants to send a dynamic variable that is terminology-controlled such as a role, year group or user type.

Wrapping the variable in two sets of curly braces forces it to be processed twice. Let's consider what this does:

- we start with the string `{{roleName}}`
- in the first replacement pass, roleName comes from JSON as (say) 'ORG_ADMIN' to make the string `{orgAdmin}` (this is language-specific terminology and must not therefore be sent to the template)
- in the second replacement pass, we interpret the resulting string `{ORG_ADMIN}` to get the current language term ('Organization Administrator')
- now there are no curly braces left and the email API call will return no error

While this is complicated it is quite powerful and prevents us having to encode logic (an interpreted language) in our email variants beyond the simple ternary syntax explained above. In other words, email templates can be static JSON.

## Collections and entity lookups

### Collections

It is sometimes useful to be able to send through an array of data to create a list or table in our email output.

In these cases we allow a special type of parameter to be sent to the email called `@collectionParams`.

These params create a new named variable on the fly.

    "@requiredParams": "",
    "@optionalParams": "",
    "@collectionParams": {
      "bands": {
        "@requiredProps": "name, song"
      }
    },

Here is an example of an collection send to this template:

    {
      "template":"ces/exampleWithCollections",
      "targets": {
        "to":["someone@example.com"]
      },
      "parameters": {
        "bands":[
          {"name":"The Beatles", "song": "Strawberry Fields Forever"},
          {"name":"The Rolling Stones", "song": "Tumbling Dice"}
        ]
      }
    }

If you define a collection parameter, it must be sent (even if it is an empty array):

      "parameters": {
        "bands":[]
      }


Note that as with the parameters sent to our template, we can required certain properties for each object. The email send or
 preview will return an error if a required prop is undefined. Optional props are not currently handled but you can send properties
 without requiring them:

    "@collectionParams": {
      "bands": {
        "@requiredProps": "name"
      }
    },

In this case, the `song` field may be undefined but there must be a `band` property for every object in the array.

### Mustache templates

We are now handling arrays sent to `@collections` so the simple variable interpolation used for most simple email templates is not enough.

To support this more complex case, [Mustache](https://www.npmjs.com/package/mustache) template syntax is used.

Templates are defined in the `@templates` property of an email template.

    "@collectionParams": {
      "bands": {
        "@requiredProps": "name, song"
      }
    },
    "@templates": {
      "bandList":[
        "{{#bands}}",
          "<ul style='list-style-type:none'>",
            "<li>",
              "<strong>{{name}}</strong>: {{song}}",
            "</li>",
          "</ul>",
        "{{/bands}}"
      ]
    },

In this template we list each band and song.

We can handle empty collections using Mustache:

    "@templates": {
      "bandList":[
        "{{#bands}}",
          "<ul style='list-style-type:none'>",
            "<li>",
              "<strong>{{name}}</strong>: {{song}}",
            "</li>",
          "</ul>",
        "{{/bands}}",
      "{{^bands}}<p>No bands sent.</p>{{/bands}}"
      ]
    },

We can also handle the absence of parameters - in this case we don't show rows if a `song` property is absent on an item:

    "@templates": {
      "bandList":[
        "{{#bands}}",
          "{{#song}}",
          "<ul style='list-style-type:none'>",
            "<li>",
              "<strong>{{name}}</strong>: {{song}}",
            "</li>",
          "</ul>",
          "{{/song}}",
        "{{/bands}}",
      "{{^bands}}<p>No bands sent.</p>{{/bands}}"
      ]
    },

This handles both `song` being undefined (i.e. if it was not a `@requiredProp`) and also false / null and empty string values.

In this example, the only row shown would be The Beatles. All the other song values are falsy.

    "bands":[
      {"name":"The Beatles", "song": "Strawberry Fields Forever"},
      {"name":"The Rolling Stones", "song": false},
      {"name":"The Zombies", "song": null},
      {"name":"Peter, Paul and Mary", "song": ""},
      {"name":"The Box Tops"}
   ]

Note that as above, the Box Tops item in the array would had thrown an error if `song` was a `@requiredProp`.

For further usage information, consult the [Mustache](https://www.npmjs.com/package/mustache) documentation.

### Entity Lookups

In some cases we want to look up entities (users, groups) submitted by the calling system to prevent that system knowing or keeping copies of our data.

We can use this will `@collectionParams` to add new properties to an array:

    "@collectionParams": {
      "users": {
        "@requiredProps": "userId, classId, level",
        "@lookups":{
          "USER": "{userId}",
          "CLASS": "{classId}"
        },
        "userFirstName": "{USER.firstName}",
        "userLastName": "{USER.lastName}",
        "className": "{CLASS.className}"
      }
    },

In this example for each object in the `users` collection expect a userId and classID in `oup-id` GUID format plus an additional property `level`.

We then run an entity lookup of type "USER" and "CLASS" for each item in the array. These standard entities have known properties (e.g. `firstName`, `lastName`) which can be accessed.

So we can now add new named properties to our object using properties from the entity. Note that we have renamed `userFirstName` and `userLastName` for this context but left `className`  the same. This aliasing can prevent clashes in similar property names on different entities.

So starting with the following (fictional) IDs in our submitted email request data:

    "users": [
      {"userId": "26d593a3-2eb2-4d76-88be-72711324a01e", "classId": "4936bbac-200c-4794-b86d-b893ac86e61d", "level": 2},
      {"userId": "5fa3bbeb-59d9-4adf-a99d-3e07fb332e89", "classId": "4936bbac-200c-4794-b86d-b893ac86e61d", "level": 5}
    ]

Our template results in 2 USER and 1 CLASS entity lookups (class "4936bbac-200c-4794-b86d-b893ac86e61d" is only looked up once because it's shared between
 both users.

This result in a new array being created with new object properties added from our lookups:

    "users": [
      {
        "userId": "26d593a3-2eb2-4d76-88be-72711324a01e",
        "classId": "4936bbac-200c-4794-b86d-b893ac86e61d",
        "userFirstName": "Arthur",
        "userLastName": "Apple",
        "className": "Class A1",
        "level": 2
      },
      {
        "userId": "26d593a3-2eb2-4d76-88be-72711324a01e",
        "classId": "4936bbac-200c-4794-b86d-b893ac86e61d",
        "userFirstName": "Belinda",
        "userLastName": "Banana",
        "className": "Class A1",
        "level": 5
      }
    ]

We can now use our `@collectionParam` with its lookups in `@templates` (see above).

If anything was missing it would have resulted in a null value that could be interpreted in our Mustache template (see above)

### Entity lookups and authentication

Note that this functionality is *not* available in preview mode via the `open` preview endpoint because it retrieves data.

The normal RBAC and ABAC rules are applied during entity lookup.

## Sending email

### Considerations before sending emails

Be aware that:

- sending emails to end users using the OUP account may have legal implications
- users have typically agreed to system notifications but *not* marketing information
- bulk email sending can result in AWS blocking our email service
- sending unwanted emails may result in all emails from OUP being marked as spam

Always preview the email generated by an API call to understand what that will look like to the end user.

### Fake email addresses

If you wish to send an email to a fake user to see if the system works but without
 worrying about the email contents, the only valid domain to use is '@example.com'.

The example.com top level domain is reserved for such use.

### Whitelists

Emails sent from our dev servers are restricted so will only send to white

## Making new JSON email variants

When adding new emails based on a template, please consider carefully what variables a calling system should be sending.

Generally names, numbers and dates are fine. Phrases are not.

### Valid parameters

User-facing terminology should not be sent to the API. The wording should be held completely in the email template so that the same API can be used for multiple languages.

#### Good parameters

These parameters would therefore be fine:

- the user's first name
- the name of the school the user was added to
- a number of actions completed (e.g. classes deleted)
- a date string e.g. '01-10-2018' (in UK format)
- phrases using only shared terminology e.g. '10 {USERS}'

#### Bad parameters

These parameters should not be sent:

- a date in interpreted format '1st October 2018'
- a phrase e.g. ('10 users')
- an error message 'Failed on line 15'
- the URL of an image on another server
- a URL specific to a deployment environment (e.g. `http://acccount.oup.com`), in which case please use `{CES_BASE_URL}`
- passwords (obviously)
- other users' details
- terms that might be interpreted as a signal of junk email. You're unlikely to mention Viagra but try not to sound spammy.

These parameters would be bad because they are not localisable or would point to the wrong environment or would be based on an image that might change and the Lambda cannot be sure exists.

In the case of the error message, it might expose system details to the end user.

Generally, remember that the email may sit forever in the user's email server and in the case of Gmail and others may allow the data to be read by automated processes or third parties with access to the email. So avoid sending sensitive information, especially data related to student accounts.

### JSON Schema for email variants

The schema for a project's emails (e.g. 'ces') defines exactly what can go into each field:

    "subject": {"$ref": "../shared/types.schema.json#/definitions/VARIABLES"},
    "title": {"$ref": "../shared/types.schema.json#/definitions/HTML_AND_VARIABLES"},
    "subtitle": {"$ref": "../shared/types.schema.json#/definitions/HTML_AND_VARIABLES"},
    "linkText": {"$ref": "../shared/types.schema.json#/definitions/HTML_AND_VARIABLES"},
    "linkTarget": {"$ref": "../shared/types.schema.json#/definitions/EXTERNAL_LINK"},
    "footerText": {"$ref": "../shared/types.schema.json#/definitions/HTML_AND_VARIABLES"}

The schema also enforces what fields are optional in the JSON variant:

    "required":[
        "@requiredParams",
        "subject",
        "title",
        "subtitle"
    ]

To ensure you follow these rules, please edit email templates in a JSON Schema aware IDE. We strongly suggest [Visual Studio Code](https://code.visualstudio.com/) which will warn you of errors in the Problems panel.

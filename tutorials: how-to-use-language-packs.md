# OUP Language Packs

## Introduction

The language packs used in EPS serve several purposes:

- **Support multiple languages**: by separating language from React components (etc), we can support multiple languages/locales
- **Support different terminology**: terms such a "student" (or "pupil") and "organisation" (or "school") are not suitable for all our markets so we allow such terms to be swapped according to region or educational context. The same goes for slight regional differences in terms (e.g. UK "Reception" is Australia's "Foundation" but all other Year groups are the same)
- **Ensure all terms are defined and supported**: by adding schemas to our glossaries, we make editorial tasks less risky. For example we avoid HTML being used in a field supporting only plain text or paragraph length text being used for a button. Schemas are optional but preferable.

## Folder structure

In our [Language Packs](https://github.com/OUP/oup-common-front/tree/develop/lambda/language) you will see a number of different folders.

Currently we have:

    /articles
    /glossaries
	/tools

### Articles

Articles are simply static content in HTML or Markdown format. They are currently used for Help files and other support documents.

### Tools

These are the language tools in JavaScript ES6, used to interpret glossary documents.

### Glossaries

Glossaries are the main subject of discussion in this document.

Drilling down one further level we see:

	/glossaries
		/en
		/fr
		/schema
		/test

There is one directory for each supported top-level language (e.g. "en" for English).

Language codes such as "en-US" (US English) or "en-AU" (Australian English) are nested inside language folders and should not be defined at this level.

We have a single folder containing the JSON Schema files used to control the context of Language JSON documents.

There is a further "test" folder containing test JSON used in the unit tests the `/tools` folder.

## Development environment

It is essential when editing or creating language packs to use an IDE that is JSON and JSON Schema aware. This will ensure your JSON is both valid and applies all the rules in our Schemas

Microsoft's [Visual Studio Code](https://code.visualstudio.com/) is free and has excellent support for these languages in-built. Ensure you have the **Problems** tab open when editing JSON or schema files.

## Projects

As elsewhere in OUP Educational Platform Services (EPS), a short project namespace is used in URLs (etc) to separate OUP projects or concepts.

- CES (`/ces`) is Common Enrolment System: responsible for enrolment i.e. user, group, organization, role, licence administration.
- Gradebook (`/gradebook`) is Gradebook: responsible for reporting based on Learning Record Store (xAPI) data.
- ORB (`/orb`) is Oxford Reading Buddy: responsible for reading schemes focused at the Primary educational sector.

There is an additional special project-level concept which is "shared" which, as the name suggests, is used universally. See **Shared Terms** below.

## Contexts

Language Packs are defined at the level of a particular "context", by which we usually mean a particular page (e.g. `loginPage`) or panel within a page (e.g. `archiveClassPanel`). Some glossaries are more general (e.g. `appLayout` or `footerText`).

### Shared Terms

There is one special context which is inherited by all other Contexts. This is `sharedTerms` which as the name suggests contains common terms used universally at OUP.

It is sharedTerms that determines core entity names such as `STUDENT` ("pupil", "student", "undergraduate" depending on academic context) or `YEAR_0` ("Foundation", "Reception", or "Pre-K" depending on region.)

## Consume

To consume an existing Language Pack, the simplest way is to call the API at which it is exposed e.g.

    GET https://account.oup.com/api/ces/open/settings

This returns all the glossaries used in the "CES" part of EPS in the currently preferred locale. This means all the contexts within CES along with the special sharedTerms glossary:

    "content": {
       "sharedTerms": { ... },
       "accountWidget": { ... },
       "addClassPanel": { ... },
       "addTeachersPanel": { ... },
       ...
    }

To see just a single glossary:

    GET https://account.oup.com/api/ces/open/content?blocks=accountMenuComponent

    "data":{
      "accountMenuComponent": {
        "logOut_link": "Sign out"
	     ...
      }
 	}

To see 2+ glossaries:

    GET https://account.oup.com/api/ces/open/content?blocks=accountMenuComponent,addClassPanel

    "data":{
      "accountMenuComponent": {
        "logOut_link": "Sign out"
	     ...
      },
      "addClassPanel": {
        "add_class_subtitle_text": "Enter a name for your new {CLASS}."
	     ...
      }
 	}

### Preferring a locale

The language returned depends on the Accept-Language header.

This is typically set already if you are making a call from your browser. My Accept header in Chrome reflects the testing I commonly do:

    en-GB,en-US;q=0.9,en;q=0.8,fr-FR;q=0.7,fr;q=0.6,en-AU;q=0.5,fr-CA;q=0.4

The rules governing interpretation of Accept-Language is defined at [https://tools.ietf.org/html/rfc7231#section-5.3.5](https://tools.ietf.org/html/rfc7231#section-5.3.5). In short, you can define your preferred languages and the order in which you would prefer to see them.

The OUP [Language Tools](https://github.com/OUP/oup-common-front/tree/develop/lambda/language/tools) returns the best match in the languages supported in the current project and context.

For example, if "fr-CA" (Canadian French) is not supported but "fr" is, then this will be used.

For testing purposes, yuo can set your language preferences in your browser, for example in Chrome this is at [chrome://settings/languages](chrome://settings/languages). Alternatively, se the Accept-Language header in your preferred API testing tool (e.g. Postman, Restlet) or programmatically (e.g. in Curl.)

## Create a new project

A new project is a relatively rare thing to add currently. It would require a new folder and a new [/glossaries/ces.glossary.js](https://github.com/OUP/oup-common-front/tree/develop/lambda/language/glossaries/ces.glossary.js) which should match the lower-case short project name used for Git branch naming etc.

## Create a new context

Most commonly, we want to create one new context to support a new page we are building.

If you want to add a context to an existing project, you need to add it to [/glossaries/en/ces.language.js](https://github.com/OUP/oup-common-front/tree/develop/lambda/language/glossaries/en/ces.language.js) (and any other supported languages).

Currently we are only actively supporting English. The inconvenience of defining a different context list for each language is likely to change soon to prevent the need for duplication in the code.

## JSON Format

You can see the current format in [PAGENAME.glossary.json](https://github.com/OUP/oup-common-front/tree/develop/lambda/language/glossaries/en/template/PAGENAME.glossary.json)

This is a simple example from CES:

	  {
	    "$schema":"../../schema/ces/browserCompatibilityBanner.schema.json",
	    "context":"browserCompatibilityBanner",
	    "language":"en",
	    "terminology":{
	    },
	    "glossary":{
	      "line1Text": "Your browser is not supported for Account services",
	      "line2Text": "You are still able to use Account services but some things may not display correctly",
	      "button1Text": "Help and Support",
	      "button2Text": "Continue"
	    },
	    "locales":{

	    }
	  }

### Context

The context should match the filename exactly. This example is from `\en\ces\browserCompatibilityBanner.glossary.json` - note that by convention we add `.glossary.json` to ensure this file is not confused with its matching schema which has the suffix `.schema.json`.

*Note that a similar approach is used for emails. Emails use the same language pack format but in a slightly different context and use the suffix `.email.json`.*

### Language and Locale

Language is always a 2 letter [ISO 639-1](https://en.wikipedia.org/wiki/ISO_639-1) Language Code e.g. `en` for English or `fr` for French.

The language determines what language this JSON glossary targets. If no locales are defined, the glossary will be used by all locales (i.e. for `en`, the `en` glossary would apply equally for `en-US` and `en-AU`).

To add the Locale Tag (eg. "en-US" rather than just "en"), we add a `locale` object.

This example comes from sharedTerms and is how we define entities that different everywhere in the system (entities are always uppercase, see below):

	"glossary":{
      "YEAR_0": "Reception",
      "YEAR_1": "Year 1",
      "YEAR_2": "Year 2"
	  ...
	},

    "locales":{

      "en-AU":{
        "YEAR_0": "Foundation"
      },

      "en-US":{
        "YEAR_0": "Pre-K",
        "YEAR_1": "Kindergarten",

In any glossary that uses these, entities, the correct value for YEAR_0 will be chosen according to locale.

If we have a term:

	"first_year_text": "The first supported academic year is {YEAR_0}."

Then depending on locale code we will get different results, even if no locale is set for this glossary, because sharedTerms and their locale rules are inherited.

 - **en**: "The first supported academic year is Reception."
 - **en-US**: "The first supported academic year is Pre-K."
 - **en-AU**: "The first supported academic year is Foundation."
 - **en-GB**: "The first supported academic year is Reception." (locale not defined, this uses the default)

The same approach can be used to define locales inside specific contexts e.g.


    "context":"carParts",
    "language":"en",
    "terminology":{
    },
    "glossary":{
      "back_of_the_car_text": "The boot is at the back of the car."
    },
    "locales":{
      "en-US":{
        "back_of_the_car_text": "The trunk is at the back of the car."
      }
    }

At present, you **cannot** do the following because locales are not applied to sharedTerms:

    "language":"en",
    "terminology":{
      "BOOT":"boot"
    },
    "glossary":{
      "back_of_the_car_text": "The {BOOT} is at the back of the car."
    },
    "locales":{
      "en-US":{
        "BOOT": "trunk"
      }
    }

This may be added in future if needed.

### Supporting a new locale

At present, we specifically name all supported locales for an environment.

      SUPPORTED_LOCALES_CSV: 'en-GB, en-US, en-AU',

You can add further locales in `/lambda/common/environmentVariables.js`.

### Testing a locale

For stability, "en" is currently the only acceptable language suppoenvironmentrted on our develop branch.

To test a locale, please temporarily override the DEFAULT_LOCALE, for example:

	DEFAULT_LOCALE: 'en-AU',

### Interpolation

Shared terms and local terminology to a particular context are interpolated using curly braces `{...}` as used in libraries such as Handlebars.

      "review_subtitle": "Any unused {LICENCES} will be returned to the {ORG}.",

In this case we have a plural (`LICENCES`) and singular form (`ORG`) of two core entities. All entities exist in plural and singular forms to avoid the complexity of irregular plurals (e.g. `classes`)

In the current `sharedTerms` for all "en" locales, this will be returned after language tools processing as:

      "review_subtitle": "Any unused licences will be returned to the organization.",

#### Uppercase

To use an entity in uppercase, add a circumflex and a space before the entity name

      "confirmation_material_success": "{^ COURSE_MATERIAL} removed.",

This returns

      "confirmation_material_success": "Course material removed.",

*Note that the special case of entities which are always capitalized is handled as `ENTITY_CAPS` in `types.schema.json`.*

#### Dynamic variables

By convention, all local terminology and sharedTerms should be `UPPERCASE_WITH_UNDERSCORES` and all dynamic variables should be `camelCase`.

Again, by convention, dynamic variables should use a `$` before the curly braces (as per JavaScript ES6 syntax) to show that they are supposed to be converted at runtime. e.g.

      "confirmation_success": "User was removed from ${className}.",

In this example, `className` is not built into the glossary but is interpreted at runtime.

### Contextual Terminology

The "terminology" object contains local terms used within the glossary. It's just like "sharedTerms" but for only the current document. (Note that it takes precedence over sharedTerms.)

    "terminology":{
      "TITLE":"My Account"
    },
    "glossary":{
      "page_title":"{TITLE}",
      "page_heading": "{TITLE}",

As with Shared Terms, putting curly braces around a term causes it to be interpreted as a variable (either local or in sharedTerms).

Think of this as containing 0+ local variables for this JSON document. It is useful if you have repeated terms used throughout the document (e.g. the page title might be the same as the first heading.)

Another use for local variables comes if you need to use ternary syntax to deal with dynamic variables that might fail to appear or are optional (this is common in email templates).

### Schema

The schema is a Json Schema Draft 4 schema that defines which properties are allowed in this glossary and what type they are.

Each of the properties defined must match a type from `types.schema.json` such as "BUTTON" or "TITLE" (defining acceptable string length) or "HTML" or "MARKDOWN" (for rare text that will be either HTML or interpreted as Markdown and converted to HTML at the client)


	{
	    "$schema": "http://json-schema.org/draft-04/schema",
	    "definitions": {
	        "terms":{
	            "additionalProperties": false,
	            "properties": {

	                "document_head_title_text": {"$ref": "../shared/types.schema.json#/definitions/TITLE"},
	                "pageTitle": {"$ref": "../shared/types.schema.json#/definitions/TITLE"},
	                "support_main_help_tab_text": {"$ref": "../shared/types.schema.json#/definitions/TAB"},
	                "contact_us_tab_text": {"$ref": "../shared/types.schema.json#/definitions/TAB"},
	                "loading_heading": {"$ref": "../shared/types.schema.json#/definitions/HEADING"},
	                "searchInput_label": {"$ref": "../shared/types.schema.json#/definitions/LABEL"}

	            }
	        },
	        "require":{
	            "type":"object",
	            "required":[
	                "document_head_title_text",
	                "pageTitle",
	                "support_main_help_tab_text",
	                "contact_us_tab_text",
	                "loading_heading",
	                "searchInput_label"
	            ]
	        }
	    }
		... (allOf boilerplate goes here)

	}

### Schema boilerplate

The allOf statement is the same for all schemas. We haven't figured out a way to extract this boilerplate yet - if you can do so, please let us know.

	{
		...
	    "allOf":[
	        {"$ref": "../shared/glossary.schema.json"},
	        {
	            "properties": {
	                "glossary":{
	                    "allOf": [
	                        {"$ref":"#/definitions/terms"},
	                        {"$ref":"#/definitions/require"}
	                    ]
	                },
	                "locales": {
	                    "patternProperties": {
	                        "^[a-z]{2}\\-[A-Z]{2}$": {"$ref":"#/definitions/terms"}
	                    }
	                }

	            }
	        }
	    ]
	}

What this code means is that all locales can only override terms that are in the "terms" object, and that only terms need to require all the terms. In other words locales can overwrite specific terms only - all other terms will come from the core language. This inheritance of terms is handled by `languageTools.js`.

1. [Overview](#overview)
2. [Frontend Client](#frontend-client)
   1. [Webpack](#webpack)
   2. [NPM Scripts](#npm-scripts)
   3. [Routing](#routing)
   4. [State Store](#state-store)
   5. [Structural Components](#structural-components)
   6. [LTI Implementation](#lti-implementation)
   7. [Shared Components](#shared-components)
   8. [Glossary](#glossary)
   9. [Accessibility](#accessibility)
3. [Backend Services](#backend-services)
   1. [Lambdas](#lambdas)
      1. [Get Courses](#get-courses)
      2. [ETL Process](#etl-process)
         1. [Course Builder to Hub Mapping](#course-builder-to-hub-mapping-diagram)
      3. [VST Consumer](#vst-consumer)
   2. [Database](#database)
      1. [Courses Entity](#courses-entity)
      2. [LOR Events Entity](#lor-events-entity)
4. [Data Tools](#data-tools)
5. [Deployment](#deployment)
6. [Glossary of Terms](#glossary-of-terms)

# Overview

TBA

# Frontend Client

## Webpack

Although the Hub application resides within the same folder as the CES application and shares many components it is built separately from the CES application. This is done by having a Webpack configuration for each application that is invoked when running the build script.
As defined in [`webpack/buildPresets.js`](https://github.com/OUP/oup-common-front/blob/develop/webpack/buildPresets.js) ELT Hub has the following configuration:

```javascript
  hub: {
    port: '7900',
    buildFolder: '../dist-hub',
    entryPoint: './src/hubClient.js',
    template: '../src/index.hub.html',
    devTemplate: '../src/index.hub.dev.html'
  }
```

As can be inferred from the above the ELT Hub application will have a different entry point file for Webpack and will output to a separate distribution folder from the CES application.

## NPM Scripts

ELT Hub specific scripts are prefixed with the `:hub` identifier. The following Hub specific scripts are available:

- `npm run dev:hub`
- `npm run build:hub`
- `npm run docker:hub`

## Routing

### React Router

The application uses react-router(v.2.7.0 as of this document) ELT Hub specific routes are defined in the structural component [`HubRouteManager.js`](https://github.com/OUP/oup-common-front/blob/develop/src/structure/HubRouteManager.js)

### Protecting Routes

Routes can be protected by using the [`protectedRoute`](https://github.com/OUP/oup-common-front/blob/develop/src/structure/protectedRoute.js) higher order component. The component can determine whether the authenticated user's role belongs or does not belong to a given role list.
Example usage:

```javascript
<Route
  path="myDashboard"
  component={protectedRoute(MyDashboard, true, Object.keys(userRoles), "/")}
/>
```

If the condition is met and authenthicated user role belongs to `userRoles` then `MyDashboard` component will be loaded. Otherwise user will be redirected to `/`.

### Route Diagram

[[images/hub_routes.svg]]

## State Store

Redux & Redux Saga are used for application wide state management. The ELT Hub application currently loads the entirety of the CES store. This is done mainly for the usage of **authenthication sagas** but will also prove useful in future phases for **enrollment** and **gradebook**.

The hub application adds several reducers & sagas to the common store. The `hub` prefix has been used in naming files or folders as appropriate to identify the Hub specific functionality.

### Reducers

Hub specific reducers are defined within the hub reducers folder: [`redux/reducers/hub/`](https://github.com/OUP/oup-common-front/tree/develop/src/redux/reducers/hub). Presently the following stores are used:

- [`courses.reducer.js`](https://github.com/OUP/oup-common-front/blob/develop/src/redux/reducers/hub/courses.reducer.js): holds the entirety of the response from the [`loadCourses`](https://github.com/OUP/oup-common-front/blob/develop/src/redux/sagas/appFunctions/authorisedFunctions/hubDashboard/loadCourses.js) saga, which contains all entitlement information for the logged in user: courses, products, resources etc.
- [`resource.download.reducer.js`](https://github.com/OUP/oup-common-front/blob/develop/src/redux/reducers/hub/resource.download.reducer.js): holds the state of resource downloads as well as the response from the [`callLTIConsumer`](https://github.com/OUP/oup-common-front/blob/develop/src/redux/sagas/appFunctions/authorisedFunctions/hubDashboard/callLTIConsumer.js) saga
- [`ui.reducer.js`](https://github.com/OUP/oup-common-front/blob/develop/src/redux/reducers/hub/ui.reducer.js): holds various Hub specific UI state

### Actions

Actions are defined in the [`actionTypes`](https://github.com/OUP/oup-common-front/blob/develop/src/redux/actionTypes.js) common file prefixed with `HUB_`.

### Sagas

Hub specific sagas can be found in the [`authorisedFunctions`](https://github.com/OUP/oup-common-front/tree/develop/src/redux/sagas/appFunctions/authorisedFunctions) folder prefixed with `hub`. Presently there are the following sagas:

- [loadCourses](https://github.com/OUP/oup-common-front/blob/develop/src/redux/sagas/appFunctions/authorisedFunctions/hubDashboard/loadCourses.js): this will fetch all entitlement data for the logged in user
- [callLTIConsumer](https://github.com/OUP/oup-common-front/blob/develop/src/redux/sagas/appFunctions/authorisedFunctions/hubDashboard/callLTIConsumer.js): this will initiate a resource download or preview from the LOR repo following the LTI standard.

## Structural Components

Hub specific structural components reside within the [`structure`](https://github.com/OUP/oup-common-front/tree/develop/src/structure) folder and are prefixed with `Hub`.

### [HubLayout](https://github.com/OUP/oup-common-front/blob/develop/src/structure/HubLayout/HubLayout.js)

`HubLayout` wraps around the entirety of the Hub application. It holds the `HeadersAndBanners` and `HubFooter` components, and will additionally render all of the routes.
The component is used to hold various layout specific state and additionally is used to initialize Hub specific configuration, such as settings cookies or adding data properties to document body.

```javascript
const { THEME_NAME, TOP_LEVEL_PLATFORM, PLATFORM_NAME } = HubLayoutConstants;
document.body.setAttribute("data-theme", THEME_NAME);
localStorage.setItem(TOP_LEVEL_PLATFORM, PLATFORM_NAME);
```

### [HubDashboardLayout](https://github.com/OUP/oup-common-front/blob/develop/src/structure/HubDashboardLayout/HubDashboardLayout.js)

`HubDashboardLayout` wraps around all of the routes pertaining to user entitlement, so that only users that have successfully authenticated may reach this component. As a wrapping component it serves a number of important functions:

- Most importantly it will fetch user entitlement by calling the [loadCourses](https://github.com/OUP/oup-common-front/blob/develop/src/redux/sagas/appFunctions/authorisedFunctions/hubDashboard/loadCourses.js) saga on `componentDidMount`. The entitlement object will be saved in the Redux store and then passed down to all of the children rendered by the `HubDashboardLayout` component.
- It renders the `HubDashboardSubHeader` and `HubSideNavbar` components
- It holds the `RedeemCode` and `EditProfile` panels
- It makes use of the `withBreakpoint` HOC to determine rendering logic for the navbar component as defined in the [Style Guide](<https://oupagile.atlassian.net/wiki/spaces/EPS/pages/2160886327/Style+Guide+v6#Side-navigation-(primary)>)
- It limits the number of courses displayed to a maximum of one full row by using the `sliceCourses` method as defined in the [Style Guide](https://oupagile.atlassian.net/wiki/spaces/EPS/pages/2160886327/Style+Guide+v6#Responsive-grid)

### [HubProductLayout](https://github.com/OUP/oup-common-front/blob/develop/src/structure/HubProductLayout/HubProductLayout.js)

As the name suggests, this component wraps around the product layout. It will control the Hub product navigation menu (which holds links to the course material page & various resources). Additionally it will hold the product error modal for such cases when accessing a product link fails - e.g. VST platform authenthication failure.

### [HubFooter](https://github.com/OUP/oup-common-front/blob/develop/src/structure/HubFooter/HubFooter.js)

The Hub application implements its own footer instead of using the common footer of the CES app.

## LTI Implementation

TBA

## Shared Components

There are a number of shared components between the Hub app and the CES app.Some of these components are connected to and rely on the Redux store. There is often a need to have different behavior in a shared component depending on whether the underlying application is Hub or CES. For such scenarios the following function is used:

```javascript
import { isHubMode } from "src/utils/platform.js";

if (isHubMode()) {
  // Hub specific behaviour
}
```

Sometimes the required changes can be done strictly via CSS. In that case one can write Hub specific CSS in the following manner:

```scss
body[data-theme="hub-theme"] {
  // Hub specific SCSS
}
```

Below is a list of some of the most important components shared between Hub and CES:

1. [`HeadersAndBanners`](https://github.com/OUP/oup-common-front/blob/develop/src/structure/HeadersAndBanners/HeadersAndBanners.js)
   - This component holds the navigation menu, links to support articles and most importantly the [`AccountMenu`](https://github.com/OUP/oup-common-front/blob/develop/src/components/AccountMenu/AccountMenu.js) widget
2. [`MyProfileEditPanel`](https://github.com/OUP/oup-common-front/blob/develop/src/panels/MyProfileEditPanel.js)
   - The edit user info panel, triggered by the `AccountMenu` widget; This allows a user to edit such details as their first/last name, username or password
3. [`PopoutPanel`](https://github.com/OUP/oup-common-front/blob/develop/src/components/PopoutPanel/PopoutPanel.js)
   - This is used in tandem with the [`AddToProfile`](https://github.com/OUP/oup-common-front/blob/develop/src/routes/MyProfile/tabs/panels/AddToProfile/AddToProfile.js) component to provide the **Redeem a Code** functionality
4. [`AddToProfile`](https://github.com/OUP/oup-common-front/blob/develop/src/routes/MyProfile/tabs/panels/AddToProfile/AddToProfile.js)
   - Used in tandem with the `PopoutPanel` as described above
5. [`RegisterPage`](https://github.com/OUP/oup-common-front/blob/develop/src/routes/Register/RegisterPage.js) The Hub and CES applications share the same registration page. A few Hub specific tweaks are made to the flow conditioned by the `isHubMode` function described earlier
6. [`ResetPassword`](https://github.com/OUP/oup-common-front/blob/develop/src/routes/ResetPassword/ResetPassword.js) This component is shared between the Hub and CES applications.
7. [`SupportArticlePage`](https://github.com/OUP/oup-common-front/blob/develop/src/routes/Support/SupportArticle/SupportArticlePage.js) This component is shared between the Hub and CES applications - although the Hub application implements it's own Support & Contact Us sections
8. [`RedeemCodePage`](https://github.com/OUP/oup-common-front/blob/develop/src/routes/RedeemCode/RedeemCodePage.js) This component is shared between the Hub and CES applications. Not to be confused with the redeem code modal that is implemented in the Hub Dashboard.

The above is a high level overview of some of the major components that are shared between the two applications and not a complete list of all components that are shared. There are a number of other smaller components that are used throughout the hub application such as the [`Button`](https://github.com/OUP/oup-common-front/blob/develop/src/components/Button/Button.js) component.

## Glossary

Almost all the text that is added in the Hub application should be added/defined through a specific glossary json file, depending on the context.

To create a new glossary context 2 json files should be created: glossary and schema.

- The `glossary.json` should be added to [this folder](https://github.com/OUP/oup-common-front/tree/develop/lambda/language/glossaries/en/ces);
- The `schema.json` file to [this folder](https://github.com/OUP/oup-common-front/tree/develop/lambda/language/glossaries/schema/ces).

Naming convention:
The hub specific files should be prefixed with "hub", followed by the context title, and then `.glossary` or `.schema`.
Example: `hubGlossary.glossary.json`, `hubFooterGlossary.schema.json`.

Each property that is listed in `glossary.json` requires to be defined in `schema.json` along with the according type of definition, that can have values like: paragraph, title, label, button, etc. To check which are all the types of definition that can be used see: [types.schema.json](https://github.com/OUP/oup-common-front/blob/develop/lambda/language/glossaries/schema/shared/types.schema.json).

Currently there are 2 hub specific glossaries:

- `hubGlossary` - for the text that is used across multiple pages;
- `hubFooterGlossary` - for the footer of the application.

The glossaries can be used in components via `withLocalizedContent` HOC, by passing as parameter the title of the glossary context specified in the `glossary.json`:

```javascript
"context": "hubGlossary",
"language": "en",
 ...
```

Example:

```javascript
export default compose(withLocalizedContent("hubGlossary"))(HubHomepage);
```

## Accessibility

The NVDA screen reader can be used to test the Hub application on Windows.
Here is a useful article designed to help new NVDA users learn how to test web content: https://webaim.org/articles/nvda/ .

Chrome extensions:

- [Accessibility Insights for Web](https://chrome.google.com/webstore/detail/accessibility-insights-fo/pbjjkligggfmakdaogkfomddhfmpjeni?hl=en-US)
- [axe - Web Accessibility Testing](https://chrome.google.com/webstore/detail/axe-web-accessibility-tes/lhdoppojpmngadmnindnejefpokejbdd?hl=en-US)

Practices used in Elt Hub:

- The `a11y-hide` classname should be used to visually hide an element in order to make it visible to the screen reader only.
- There is a `#main-heading` h1 (visible to the screen reader only) in the `HubLayout` component which contains the page title and is auto focused when the user navigates through the application's pages using the keyboard, in order to give the user some context about the current page.

```javascript
<h1 tabIndex={-1} id="main-heading" ref={el => this.getHeaderRef(el)}>
  {getPageTitle(pathname)}
</h1>
```

The [`getPageTitle`](https://github.com/OUP/oup-common-front/blob/develop/src/structure/HubLayout/getPageTitle.js) function should be updated whenever a new Hub page is added.

- To inform the user that a link will open in a new tab or pop up, there are properties like `ally_opens_in_new_tab `and `ally_opens_in_a_pop_up` defined in [`hubGlossary`](https://github.com/OUP/oup-common-front/blob/develop/lambda/language/glossaries/en/ces/hubGlossary.glossary.json) that should be added to the link text.
  Example:

```javascript
<a href={CMS.helpAndSupport_target} target="_blank" rel="noreferrer">
  {CMS.helpAndSupport_text}{" "}
  <span className="a11y-hide">{CMS.ally_opens_in_new_tab}</span>
</a>
```

TBA: the list of the web accessibility rules

# Backend Services

## Lambdas

### Get Courses

> The business purpose that the Get Courses service satisfies is best described on the [Courses & Entitlement Confluence Page](https://oupagile.atlassian.net/wiki/spaces/EPS/pages/2097119246/Course+Entitlement+Interaction+-+MVP)

[`getCourses.js`](https://github.com/OUP/oup-common-front/blob/develop/lambda/lambdaHandlers/hub/getCourses.js): The Hub getCourses lambda is the core backend service that the Hub frontend client consumes. It will provide the frontend client with a JSON object containing user entitlement data to courses, products and resources.

At a high level the `getCourses` process will function as follows:

1. **Fetch the Hub courses offering by querying the Hub Courses Mongo Atlas Database**

```javascript
if (isLocal()) {
  // eslint-disable-next-line global-require
  const mockCourses = require("../../../data-processing/input/hub/courses.example.json");
  courses = mockCourses;
} else {
  courses = await hubCoursesEntity.findAsArray({ isArchived: false });
}
```

2. **Fetch user entitlement data by querying both EAC & VST for licenses and product id's associated with the licenses**

```javascript
const [getLicenseResponse, getVstResponse, licensesV2] = await Promise.all([
  GetLicensesForUserApiWrapper(glfuParams),
  GetVstEntitlement(userId),
  getRedeemedLicences(userId)
]);
```

- The found product information from both sources is then reduced to a single array of unique product ISBNS:

```javascript
const [olbProductIsbns, olbExpiryDates] = reduceLicensedProductIsbns(
  licenses,
  licensesV2
);
const [vstProductIsbns, vstExpiryDates] = reduceVstProductIsbns(vstLicences);

// Build an unique array of ISBNS from the two sources
licencedProductIsbns = [...olbProductIsbns, ...vstProductIsbns].filter(
  (v, i, a) => a.indexOf(v) === i
);
productExpiryDates = [...olbExpiryDates, ...vstExpiryDates];
```

3. **Search vPIMS with the product ISBN's obtained in step 2.**

- The result will be an array of objects containing product information for all products the user is entitled to:

```javascript
// Search vpims with unified array of ISBNS
const licencedProducts = await searchVPIMSForProducts(licencedProductIsbns);
```

4. **Based on the courses object retrieved in step 1 start building entitlement data.**

- Course information is determined by the Hub courses offering retrieved in step 1
- Product information is determined by the vPIMS information retrieved in step 3
- Additional product information may be added to the reply based on the entitlement data retrieved in step 1.

Between building the users entitlement data based on the above described process and serving it up to the frontend, a number of business logic is applied to the final entitlement data. Some of them have the potential to cause confusion as they dramatically change the structure of what you would expect to see on the frontend, based on a given entitlement data.

The relevant processes are as follows:

1. **Filtering products based on expiry date**:
   - if a licence has expired all entitlement data associated with the licence will not be included in the final response
2. **Determining a product's expiration date**:
   - A single product may have multiple expiration dates. This is because multiple licences may grant access to the same product, each with it's own expiration date. The service must determine which is the correct expiration date for the product by setting it to whatever the greater (latest) date is.
   - Additionally some expiration dates may have a non standard value, such as `Never`. The service is to handle such scenarios.
3. **Building the My Other Products category**:
   - Any products that the user is entitled to but are not part of the Hub courses offering will be shown under the My Other Products course
   - Products that are part of the Hub Courses offering may also end up in the My Other Products category as described in the following process (4)
4. **Determining which courses should be displayed based on user entitlement**:

   > This process is best described on the [Courses & Entitlement Confluence Page](https://oupagile.atlassian.net/wiki/spaces/EPS/pages/2097119246/Course+Entitlement+Interaction+-+MVP#Proposal-for-showing-courses-based-on-product-entitlement)

   - This process is the one that is most likely to cause confusion when debugging user entitlement as it will have the final say on which courses will be shown to the user. It's main function is to handle the case when the user is entitled to products that belong to multiple courses. The result of this process is that one or all of the courses that contain the same product may not be shown, and instead the products may be moved to the **My Other Products** category.

5. **Determining a user's role within a course and granting access to Teacher flagged resources**:
   > This process is best described on the [Courses & Entitlement Confluence Page](https://oupagile.atlassian.net/wiki/spaces/EPS/pages/2097119246/Course+Entitlement+Interaction+-+MVP#Proposal-for-showing-courses-based-on-product-entitlement)
   - A user may have a role of Teacher or Student within a course
   - It is assumed a user has the role of Student unless proven otherwise
   - If the user is proven to be a teacher within a Course then the user is granted access to Resources that are **teacher flagged**

### ETL Process

> ETL Process [Confluence Page](https://oupagile.atlassian.net/wiki/spaces/EPS/pages/2184871987/Course+Builder+Extract+Transform+and+Load)

The role of the ETL Process is to transform information created by Course Builder into a Course Metadata object that can be consumed by the Hub frontend client. This process is composed of three lambdas:

1. [`sharedPublishEvent`](https://github.com/OUP/oup-common-front/blob/develop/lambda/lambdaHandlers/content/sharedPublishEvent.js) Open API

- This lambda acts as a Proxy. Depending on the parameters it receives it will proxy the request to the next lambda in the process. This was done to satisfy a need of being able to publish to a lower or higher environment. Example: A Production Course Builder user may wish to do a test publish by publishing a course to the UAT environment.
- Example publish:

```shell
curl --request POST \
  --url https://dev.hub.edu.oup.com/api/ces/open/events/content/publish/hub/course-builder \
  --header 'Content-Type: application/json' \
  --data '{
	"target_platform":"ELT Hub",
	"version_id":"1234556",
	"resource_launch_url":"https://dev.hub.edu.oup.com/launch_url",
	"resource_download_url":"https://dev.hub.edu.oup.com/download_url",
	"resource_type":"Online Course",
	"resource_id": "1234",
	"resource_title":"My course",
	"resource_name":"Test course 2",
	"publish_type":"Test"
}'
```

- In order to determine which lambda it should proxy to the following environment variables have been set:
  - `HUB_PUBLISH_LIVE_COURSE_ENDPOINT`
  - `HUB_PUBLISH_TEST_COURSE_ENDPOINT`

2. [`lorCallback`](https://github.com/OUP/oup-common-front/blob/develop/lambda/lambdaHandlers/hub/lorCallback.js) Open API

- This lambda will be called by the previous `sharedContentPublish` lambda
- It expects a `POST` request containing Course Builder publish event
- On validating data it will write the payload to the Mongo Atlas database table [`lorEvents`](#lor-events)
- On a successful insert it will publish an AWS CloudWatch Event containing the `insertId` of the inserted document: [implementation](https://github.com/OUP/oup-common-front/blob/develop/lambda/lambdaHandlers/hub/utils/publishCourseUpdate.js)

3. [`etlProcess`](https://github.com/OUP/oup-common-front/blob/develop/lambda/lambdaHandlers/hub/etlProcess.js) Non API

- The `etlProcess` lambda is a Non API lambda that is triggered upon the CloudWatch event published by the `lorCallback` lambda
- The following steps will happen upon this process being triggered:
  - It will read the `insertId` received through the event and will attempt to fetch the document with that id from the [`LOR Events`](#lor-events) database
  - On a found document it will get the `resourceId` then attempt to fetch the resource from the LOR by calling the [`lorConsumer`](https://github.com/OUP/oup-common-front/blob/develop/lambda/lambdaHandlers/lti/lorConsumer.js)
  - If a resource ( IMS Common Cartridge ) has been fetched it will proceed to unpack it (it is a zip file) and extract all files within
  - XML files will be processed and transformed into JSON files
  - From the resulting JSON files the [`buildCourseData`](https://github.com/OUP/oup-common-front/blob/develop/lambda/lambdaHandlers/hub/utils/buildCourseData.js) function will pick and choose information that is relevant to the Hub frontend client
  - Image files will be uploaded to an S3 bucket
  - Upon a successful transformation of a Cartridge to a Course Metadata JSON file the result will be written into the [`Courses`](#courses) database

#### Course Builder to Hub Mapping Diagram

[[images/ELT Hub_ Course Builder Proxy Mapping.jpg]]

### VST Consumer

> VST Implementation [Confluence Page](https://oupagile.atlassian.net/wiki/spaces/EPS/pages/2155774136/VST+LTI+1.1.2)

The [`vstConsumer`](https://github.com/OUP/oup-common-front/blob/develop/lambda/lambdaHandlers/lti/vstConsumer.js) is an implementation of the LTI [`sharedConsumer`](https://github.com/OUP/oup-common-front/blob/develop/lambda/lambdaHandlers/lti/sharedConsumer.js). It's role is to grant access to products sitting on the VST platform by implementing the LTI standard.

The VST LTI implementation is composed of two lambdas:

1. [`csrfCallback`](https://github.com/OUP/oup-common-front/blob/develop/lambda/lambdaHandlers/lti/csrfCallback.js) Open API

- The `csrfCallback` lambda sits on the Open API and is provided to the VST API as callback endpoint for satisfying an LTI request
- An anonymous request will be made to the VST API, providing an `platformState` variable:

```javascript
const platformState = uuidv4();
...
const vstCall = await fetch(uri, {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body
  });
```

- Unpon success the VST API will call the `csrfCallback` providing back the `platformState` that was initially sent along with a `toolState` parameter
- The `csrfCallback` will then store the combination of `platformState` and `toolState` in Redis

```javascript
const storeKey = [constants.LTI_SESSION_PREFIX, platformState].join(".");
const value = {
  toolState
};

await epsRedis.setKey(storeKey, JSON.stringify(value));
```

2. [`vstConsumer`](https://github.com/OUP/oup-common-front/blob/develop/lambda/lambdaHandlers/lti/vstConsumer.js) RBAC API

The `vstConsumer` is an implementation of the LTI `sharedConsumer` which is a RBAC API. This process functions as follows:

- The frontend client makes a call to the `sharedConsumer` providing a `resourceId`, a `product` string and user identity headers
- Based on the `product` parameter the `sharedConsumer` will use the `vstConsumer` to satisfy the request
- The `vstConsumer` will generate a `platformState` parameter and make a request to the VST API with the `platformState`
- Upon a success message it will attempt to extract the `toolState` parameter from Redis; This parameter would have been stored by the `csrfCallback`
- If the `toolState` parameter is found then it will build out all the necessary fields for a POST request that would grant access to the resource
- The POST request is then sent back to the frontend client as a JSON object
- The frontend client would execute the POST request

## Database

### Courses Entity

- The `getCourses` lambda, which the Hub frontend client calls for entitlement data, reads course offering data from a Mongo Atlas database. Essentially this is data created via **Course Builder**, extracted from the IMS common cartridge and transformed into a specific JSON data set that the Hub frontend client can consume.
- There is a Mongo Atlas database corresponding to each environment.

In order to interact with the Hub Courses database two data entities have been created, both extending the base `AbstractDataEntity` class:

- [hubCoursesEntity](https://github.com/OUP/oup-common-front/blob/develop/lambda/data/models/hubCourses/hubCoursesEntity.js) a read only entity used by the getCourses lambda to fetch course offering information
- [hubCoursesDynamicEntity](https://github.com/OUP/oup-common-front/blob/develop/lambda/data/models/hubCourses/hubCoursesDynamicEntity.js) a read-write entity used by a lambda in the ETL Process to write course information

### LOR Events Entity

- The [`lorCallback`](https://github.com/OUP/oup-common-front/blob/develop/lambda/lambdaHandlers/hub/lorCallback.js)lambda validates received payloads then writes them to a Mongo Atlas Collection entitled `lorEvents`
- The [`etlProcess`](https://github.com/OUP/oup-common-front/blob/develop/lambda/lambdaHandlers/hub/etlProcess.js) will read from the `lorEvents` database in order to fetch `resourceId` based off of an CloudWatch Event `insertId` property

In order to interact with the `lorEvents` collection the following data entity has been created

- [hubLorCallbackEntity](https://github.com/OUP/oup-common-front/blob/develop/lambda/data/models/hubLorCallback/hubCLorCallbackEntity.js) a read/write entity used by both the `lorCallback` and the `etlProcess`

# Data Tools

> All data tools are to be run from the `/lambda` directory

### Import Hub Courses

This data tool will upload a JSON file to the DEV Mongo Atlas [`courses`](#courses) collection. **This is a destructive operation that will remove any existing records in the courses collection and replace them with the provided JSON**.

- Upload a courses collection JSON file to [`/data-processing/input/hub/`](https://github.com/OUP/oup-common-front/tree/develop/data-processing/input/hub). The collection must be in the format defined in the [`hubCourses.schema.json`](https://github.com/OUP/oup-common-front/blob/develop/lambda/data/models/hubCourses/hubCourses.schema.json)
- Run the tool with the uploaded file name (**excluding** the extension): `npm run data-tool importHubCourses example-file`

### ETL Process

Provided with a **resource Id** belonging to a published course from either UAT or Production FROST this tool will extract the cartridge, transform it, and publish it to the Hub DEV environment.

```shell
npm run data-tool etlProcess d9b319a53231fe132f8873f7a0de80af
```

[[images/frost_resource_id.png]]

- By default the tool will extract from UAT Frost. If the resource Id is from a course that belongs to PROD FROST then the domain must be specified:

```shell
npm run data-tool etlProcess d9b319a53231fe132f8873f7a0de80af lorapi.oup.com
```

- Additionally a no-Insert flag can be provided. This will cause the tool to not insert data to the Mongo Atlas Courses collection and instead just LOG.Trace the extracted data. If providing the no-Insert flag then the domain must be specified

```shell
npm run data-tool etlProcess d9b319a53231fe132f8873f7a0de80af uat-lorapi.oup.com -- --no-Insert
npm run data-tool etlProcess d9b319a53231fe132f8873f7a0de80af lorapi.oup.com -- --no-Insert
```

# Deployment

TBA

# Glossary of Terms

Below find a list of OUP specific terms that one might come across working on the Hub project, and a short explanation for each.

<details>
  <summary>Access Code</summary>

TBA

</details>
<details>
  <summary>Cartridge</summary>
   
  Refers to an [IMS Common Cartridge](https://www.imsglobal.org/cc/index.html). Is essentially a ZIP archive representing a `course`, containing XML files describing the `course` and its `resources`.
</details>
<details>
  <summary>CEB</summary>

Common Education Backbone

</details>
<details>
  <summary>CES</summary>
   
  Common Education Services
</details>
<details>
  <summary>Code Redemption</summary>

Code Redemption

</details>
<details>
   <summary>Course</summary>
   
  A collection of `products` and `resources` relevant to a specific series and level.
</details>
<details>
  <summary>Course Builder</summary>
   
  Refers to a tool that is part of `FROST`. Is a visual editor that can create a folder-like structure and then transform it into an `IMSCC` for consumption. Is essentially the tool that business uses to fuel the Hub Courses database.
</details>
<details>
  <summary>EPS</summary>

</details>

<details>
  <summary>ETL Process</summary>

_Extract/Transform/Load_: Refers to a collection of lambdas as described in the [ETL Process](#etl-process) section that handle _extracting_ a published course from the `LOR`, _transforming_ it into a Hub specific object and _load_ it into the Hub `course` database.

</details>

<details>
  <summary>Enrollment</summary>

</details>

<details>
  <summary>Entitlement</summary>

</details>

<details>
  <summary>FROST</summary>

An OUP platform. It is a content authoring & management tool that holds both `Course Builder` and the `LOR`.

</details>

<details>
  <summary>Gradebook</summary>

</details>

<details>
  <summary>ISBN</summary>

A unique identifier for a `product`.

</details>

<details>
  <summary>LOR</summary>

_Learning Object Repository_: An OUP platform that holds `resources`. Retrieving `resources` for client consumption is done with the `LTI` standard. Is part of `FROST`.

</details>

<details>
  <summary>LRS</summary>

</details>

<details>
  <summary>LTI</summary>

_Learning Tools Interoperability_: It is an education technology standard developed by IMS. `LTI` is the communication standard used to fetch resources from the `LOR`. Further reading on the Hub implementation can be found [here](#lti-implementation).

</details>

<details>
  <summary>OLB</summary>

_Oxford Learner's Bookshelf_: An OUP platform. It will grant an user access to `products` and associated `resources` that they are entitled to. It also allows for the redemption of access codes. The Hub application act as a portal in relation to OLB, in that it has the ability to list `products` and `resources` that OLB could, and redirect the user to the OLB platform so that they may consume the `products` and `resources`.

</details>

<details>
  <summary>ORB</summary>

</details>

<details>
  <summary>Product</summary>

Licensable content within a course. Should have an `ISBN` property.

</details>

<details>
  <summary>Resource</summary>

Non-licensed support materials within a course. Can be a link or a resource from the `LOR`, such as a video, audio, pdf etc.

</details>

<details>
  <summary>vPIMS</summary>

</details>

<details>
  <summary>VST</summary>

_Vital Source_: An OUP product. A platform that can handle `entitlement`, `enrollment` and has it's own content publishing tools. Similar to `OLB` the Hub application acts as a portal in relation to `VST`. It can fetch and display user entitlement and provide SSO capabilities through the `LTI` standard so that the user can be redirected to `VST` for content consumption.

</details>

<details>
  <summary>xAPI</summary>

</details>

# Calling OUP APIs

## Pre-requisites

To use this API meaningfully, your platform must be known to ACES.

You will be given a set of API keys, one for each deployment environment.

## Basic usage

OUP SSO requires a single script that loads any dependencies it has (e.g. AWS SDK and environment information).

Add the script to your page as follows:

    <script src="{ces-domain}/static/scripts/oup/sso/v{major-version}/oup-sso.js"></script>

For example, for version 1 of the API on the TEST environment, you should use:

    <script src="https://test.account.oup.com/static/scripts/oup/sso/v1/oup-sso.js"></script>

In ALPHA, we are on version 0 so during initial testing please use.

    <script src="https://dev.account.oup.com/static/scripts/oup/sso/v0/oup-sso.js"></script>

## AWS dependency

The SSO script requires AWS SDK and will load it automatically.

If you'd rather include it for some reason (e.g. you use AWS SDK elsewhere), it should precede the oup-sso script in load order.

Here's an example from TEST environment.

    <script src="http://test.account.oup.com/static/scripts/aws/sdk/sso-v1/aws-sdk.min.js"></script>

The SDK will be the one required by the SSO version named in the URL (e.g. sso-v1 in this case).

## Why do we need API keys?

API keys allow ACES to determine where traffic is coming from but also to
 terminate access from any specific consuming platform to prevent outages.

For example, if a particular Dev environment starts hammering ACES with API calls
 due to an error in code, the API key for that environment would be revoked temporarily
 while the bug is fixed. A new API key would be given if required or the original key re-instated

*NOTE: API keys are not yet enforced at server level yet. So you may be able to bypass this check for now but be aware that this is subject to change at any time and will break your integration.*

## Usage

Please do not copy and serve this file. You are expected to serve it from the ACES domain matching the deployment environment you are using.

For example your UAT server might derive the file from `https://uat.account.oup.com`.

The currently supported ACES environment types are:

  - DEV
  - TEST
  - UAT
  - PERF
  - PREPROD
  - PROD
  - REPLICA

The subdomain in all cases reflects the environment type (e.g. "DEV" is `https://dev.account.oup.com`). The one predictable exception is "PROD" where there is no subdomain (it is `https://account.oup.com`);

If your DEV server is supposed to be talking to ACES TEST (this would be normal because TEST is sprint-stable), you would use the file served from `https://test.account.oup.com`.

ACES may make non-breaking changes to this script in minor versions. If these cause unexpected problems you can
 target an older minor version.

If the ACES server is down, none of the APIs or SSO will work and any handling of that will need to take place in the consuming platform. You might write scripts such as:

    if (!window.OUP){
      // warn the user that OUP SSO / APIs are down
    }
    else {
      // script is loaded
      OUP.init(...)
    }

Such script must of course follow oup-sso in load order.

## Init

Before calling any APIs or SSO login, you must initialise the OUP object.

The OUP.init object returns a Promise.

    OUP.init({
      envType: 'UAT',
      apiKey: 'orb/web/orbuat/60b204bb-fb04-44e7-8243-8eb833941ca5'
    }).then(...);

Note that OUP SSO includes a polyfill to allow Promises support on aged browser such as IE11, so you should not need to resort to callbacks.

OUP.init supports several init options. The key ones to be aware of are:

  - **envType** - The targeted environment as listed in the [Usage section](https://github.com/OUP/oup-common-front/blob/develop/documentation/sso-and-apis/how-to-use-sso-and-apis.md#usage)
  - **apiKey** - A unique key provided per platform
  - **platformId** - Unique platformId provided to the platform
  - **autoLogin** - Explained in the [SSO functions section](https://github.com/OUP/oup-common-front/blob/develop/documentation/sso-and-apis/how-to-use-sso-and-apis.md#sso-functions)
  - **logoutRedirectUrl** - A url to return to after successful logout.
  - **autoSendCredentials** - true/false. [Refer OUP.VIEW.embed() functionality](./how-to-embed-an-oup-view.md#L77)
  - **awsConfigCompatibilityMode** - true/false. To turn off use of AWS SDK to improve performance.
  - **keepAlive** - true/false. To renew credentials periodically and maintain an active CES session.

Apart from these, all the event handlers listed in the Events section can be passed as init options.

## A note on IDs

All the examples that follow use IDs from specific environments.

To test these APIs, you will need to create an organisation and test user(s) on
 the environment you are targeting.

Please note that these IDs are "OUP IDs". If you use GUIDs in a similar format, be
 remember that you should always use the OUP ID for any resource entity.

## Events

You can add custom handlers for various functions in the lifecycle of the login process

For example, to add a custom error handler:

    OUP.init({
      ...
      onError:function(error){
        // handle the error in the way your platform prefers
      }
      ...
    });

The handlers all take a message and any number of additional informational parameters:

If not overridden, mostly these functions call `console.error` or similar.
 For example the onInfo function calls console.info if you don't override it.

      onInfo(message, ...params) {
        console.info(message, ...params);
      },

The full list of available event handlers is:

  - onWarn
  - onError
  - onLoginSuccess
  - onLoginFailure
  - onGenerateCredentialsFailure
  - onRoleSwitchFailure
  - onCredentialsUpdate
  - onUnload
  - onRouteChange
  - onRedirect
  - onAuthRefreshFailure

## OUP global

There are two types of OUP functions, separated into OUP.SSO and OUP.API global objects.

These are available after OUP.init() has completed.

OUP.SSO contains functions related to login, logout and the state of the SSO process.

## SSO functions

The OUP.SSO global has several functions related to logging in and logging out.

The key ones to be aware of are:

- **login**: starts the login process
- **logout**: starts the logout process
- **refresh**: refresh user roles
- **switchRole**: change the user's role (if they have more than one)
- **switchOrg**: change organisation using the account widget.

Some useful helpful functions are available to return commonly required data about the logged in user:

- getUserRoles
- getUserName
- getUserId
- getUserOrgRoles
- getHighestUserRole
- getCurrentRole
- getCurrentOrgId

You can avoid calling the `OUP.SSO.login` function altogether if you the initialise with the following option

   OUP.init({
     ...
     autoLogin: true
   });

If autoLogin is set to true, as soon as all dependencies are loaded, the user will be redirected to the Identity Provider page (currently always Shibboleth - the exact URL depends on the current environment but is in the format `dev.secure.account.oup.com`).

This is not the default, however, because you may not wish for SSO to be enabled as soon as the page loads or you may want to control what user actions result in window location redirects.

If you wish to trigger login yourself, leave `autoLogin: false` (default behaviour) and when required, call:

    OUP.SSO.login();

Remember that this can only be called when `OUP.init()` has completed.

Similarly, when you are ready to log the user out programmatically, call:

    OUP.SSO.logout();

On logout, by default the user will be taken to the sign in page. If you want the user to navigate to a particular location after successful logout, pass `logoutRedirectUrl` as an init option as explained in the init section.

Further functions support getting more low-level information:

- getAWSCredentials
- getRightSuiteSession

## Login Options

1. type:
  There are two types of login supported, 1) managed user login and 2) self-managed user login.
  To login as a managed user call:
  ```
      OUP.SSO.login({ type: 'managed' })
  ```
  Similarly, to login as a self-managed user call:
  ```
      OUP.SSO.login({ type: 'self-managed' })
  ```
  A self-managed user can be one of

  - Student
  - Teacher
  - Teacher admin (currently shown to users as "Class Admin" in the 'en' locale)
  - Organisation administrator
  - OUP administrator

  *Note: A managed user is a user who does not manage his/her own account. Usually a young learner in a primary or middle school.*

  If you are using the autoLogin feature, you can pass this parameter as an init option as shown below.
  ```
    OUP.init({
      ...
      autoLogin: true,
      type: 'managed'
    });
  ```

2. userName:
  If you want to auto-populate username on the login page. This may be usefull when you sign-up a new user and have the userName field auto-populated when user clicks on the sign-in button. Pass it as a login option as shown here:
  ```
    OUP.SSO.login(
      {
        userName: 'sample.user@example.com'
      }
    );
  ```

3. targetUrl:
  If you need to land on a different location after login, you can pass targetUrl as a login option as shown here:
  ```
    OUP.SSO.login(
      {
        targetUrl: 'https://someorganization.com/some-other-landing-page'
      }
    )
  ```

4. signInUsing:
  An option to control how the sign in page is rendered. Use 'redirect' to render sign in page with a redirect. Use 'iframe' to render sign in page in an iframe.

5. iframeOptions:
  To be used with signInUsing option. If sign in page needs to be rendered in an iframe, you can pass iframeOptions to set the iframe style as shown here.
  ```
    OUP.SSO.login(
      {
        ...
        signInUsing: 'iframe',
        iframeOptions: {
            cssText: `position: fixed;
                    right: 10px;
                    top: 10px;
                    width: 400px;
                    height: 400px;
                    border: 1px solid #000;`
          }
      }
    );
  ```
6. orgId:
  To login to a specified organisation. This option can be used when you want to login to an organisation stored from a previous session.

## API functions

The OUP.API global has the following core functions

- **OUP.API.post**: AKA create
- **OUP.API.get**: AKA read
- **OUP.API.put**: AKA update
- **OUP.API.delete**: AKA delete

These functions map to the HTTP verbs used in REST APIs. For example, `OUP.API.post` creates a POST request.

Also supported though currently rarely used (as so often in RESTful applications) is:

- **OUP.API.patch**: AKA partial update of a resource

In reality PUT is usually used for PATCH operations but the function is there in case we start supporting it.

You can also use the following functions though their return values may be unsupported or unexpected at present.

- OUP.API.options
- OUP.API.head

A further function is available which simply tests your API and parameters for syntax:

- OUP.API.test

You can switch this function for any of the HTTP verb matched functions to see what URL the method function would call. Think of it as a preview. Useful if sending POST and DELETE requests with parameters as you're learning this system.

If OUP.init has not completed, these functions will exist but warn that they are being misused so do not check for their absence.

If you want to know if OUP.init is completed without Promises or callbacks, you can check the value of `OUP.ready` which is false until all APIs and SSO are available.

## API object

All API functions take a single options argument with the following properties, some only available to certain methods:

- **url** `[string]`: the target API e.g. '/ces/open/settings', exactly as shown in Swagger (minus the 'api/' base)
- **params** `[object]`: parameters to be added dynamically to the URL
- **data** `[object]`: the data payload (for POST, PUT and PATCH)

All these functions require a url.

So a trivial example would be

    OUP.API.get({
      url: 'ces/org/2dd51ee0-601d-11e8-8258-313f496f583f'
    });

It is often easier to leave the API in its raw format, especially in cases with many path and query parameters.

The params object is only required if your 'url' contains curly brackets e.g.

    OUP.API.get({
      url: 'ces/org/{orgId}',
      params: {orgId:'2dd51ee0-601d-11e8-8258-313f496f583f'}
    });

Query parameters are handled in the same way

    OUP.API.get({
      url: 'ces/search/example?filter={searchTerm}',
      params: {searchTerm:'foo'}
    });

You must not leave curly braces in the URL nor insert more params that are used. Either is interpreted as a mistake.

As expected, POST and PUT take data payloads but GET and DELETE do not allow data.

Note that we do not include the 'api/' base in the 'url' property because that is assumed.

The domain is excluded intentionally so the same code can work across
 deployment environments with only the apiKey and script domain changing.

### Create (POST)

This example creates a Class in a known organisation for a known user:

    OUP.API.post({
      url: 'ces/org/{orgId}/class',
      params: {
        orgId: '2dd51ee0-601d-11e8-8258-313f496f583f' // OUP org ID
      },
      data: {
        name: 'Class A',
        creatingTeacher: '6e5efdb0-601c-11e8-8258-313f496f583f' // OUP user ID
      }
    }).then(data => console.log(data)); // { groupId: "bdfad7d0-8485-11e8-9920-95c359c73e5b"}

## Read (GET)

This example searches for an existing class with a certain name:

    OUP.API.get({
      url:'ces/org/{orgId}/class/check-name?name={className}',
      params:{
        orgId: '2dd51ee0-601d-11e8-8258-313f496f583f',
        className: 'Class A'
      }
    }).then(data => console.log(data));

    // return {exists: true, orgId: "2dd51ee0-601d-11e8-8258-313f496f583f", name: "Class A"}


## Put (PUT)

This example updates the currently logged in user:

    OUP.API.put({
      url:'/api/ces/user'
    }).then(data => console.log(data));

## Delete (DELETE)

It is notable that delete operations are currently mostly archive functions and have been implemented as POST calls.

Nonetheless, the following function will work as expected on DELETE APIs as and when we support them:

    OUP.API.delete({
      url:'/api/ces/entity/{entityId}',
      params:{entityId:'abc123'}
    }).then(data => console.log(data));

### Test function

While preparing complex API calls with many parameters, it can help to use the `OUP.API.test` function.

This acts like any other method call but instead of returning a Promise of the action required, it returns the URL that would be called after variable interpolation.

    OUP.API.test({
      url:'ces/open/content?blocks={blocks}',
      params:{blocks:['sharedTerms','addToLibrary']}
    })

    // returns { url: "http://localhost:7800/ces/open/content?blocks=sharedTerms,addToLibrary" }

This function returns an additional "warnings" property if your parameters do not match the
 URL you are working with. For example:

    OUP.API.test({
      url:'ces/org/{orgId}/users?s={searchTerms}',
      params:{
        orgId:'12345',
        searchTerm:'bob'
      },
      data:{test:"foo"}
    })

    // returns { warnings [...], url: "http://localhost:7800/ces/org/12345/users?s={searchTerms}" }

This would warn that we have used `searchTerm` rather than `searchTerms` in our params list.


## Clean up
  SSO will perform all clean-up activities (e.g clear credentials from embedded OUP views [Refer OUP.VIEW.embed() functionality](./how-to-embed-an-oup-view.md) itself by default on the onBeforeUnload event. However, platforms can control the unload functionality and call clean up themselves using OUP.cleanUp() function.

  You will have to pass the onUnload event handler as an init option as shown here
  ```
      OUP.init({
        ...
        onUnload: function(){
          window.addEventListener('beforeunload', function(event) {
            // call OUP clean up function here.
          });
        }
      })
  ```

  The OUP.cleanUp() returns a Promise.

  ```
      OUP.cleanUp()
        .then(function(){
          // perform post cleanup actions
          event.returnValue = 'Are you sure you want to leave this page ?';
        })
  ```

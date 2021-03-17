# OUP Views

A platform integrating to OUP can embed an OUP view into their web application in an iframe using OUP embed feature built into SSO.js. This feature is useful when a platform might want to leverage functionalities already built into EPS for e.g.

    1). Show account information of a teacher in a separate tab.
    2). Display a student's progress in a tab.
    3). Display logged in user's organization details like students, staff, classes, subscriptions.
    4). Add/Edit/Remove students and classes, import access codes etc.

The platform needs to call OUP.VIEW.embed() function and pass 1). Reference to a dom element, where SSO can embed an OUP view and 2). A route to an EPS page which needs to be rendered in the OUP view.

## The OUP.VIEW object

The OUP.VIEW object has following functions
    1). embed
    2). getViews
    3). ready
    4). readyForCreds
    5). onReady
    6). onReadyForCreds

## embed ##
The embed function will be available after successful login. When called with a selector and a route as shown below, it will create and embed an iframe to the element passed by the platform and load the OUP view corresponding to the route passed.

```
        OUP.VIEW.embed({
          selector: '#'+elementId,
          route: '/myProfile/gradebook'
        }).then( function(view) {
            view.sendSessionInfo();
        });
```
It then returns a Promise with an object to the calling platform.

The object returned has the following functions

    - goto()
    - sendSessionInfo()
    - clearSessionInfo()

1) goto

Use this function to navigate to a different route in the embedded iframe as shown below. The OUP view listens for instructions from this function and will render component corresponding to the route passed to this function.

```
        view.goto('/mySchool/schoolStaff');
```
*Note: goto requests before onReady() will return a not ready warning.*

2) sendSessionInfo

Use this function to instruct the embedded OUP view to update the session info from its domain storage.
```
        view.sendSessionInfo();
```

3) clearSessionInfo

Use this function to instruct the embedded OUP view to clear session info from its domain storage.
```
        view.clearSessionInfo();
```

4) switchOrg

Use this function to instruct the embedded OUP view to switch organisation to the passed OUP ID.

```
        view.switchOrg(`e19de8d0-fedd-11e8-b6ca-e9d4df84263f`);
```

## getViews ##
Reference to all views embedded using OUP.VIEW.embed() function is stored and can be retrieved by calling getViews function as shown here.

```
        OUP.VIEW.getViews()
```
## ready ##
This is a promise that resolves when the OUP view has finished loading and is ready.

```
        OUP.VIEW.ready.then(() => {
                console.log(`This is a way to assert that OUP view has finished loading.`);
        });
```
## readyForCreds ##
This is a promise that resolves when the OUP view is waiting for platform to send credentials using `view.sendSessionInfo()`. By default SSO js does this for you, but this can be controlled by an init option `autoSendCredentials: true/false`.

```
        OUP.VIEW.embed(embedOptions)
        .then(view => {}
                ...
                OUP.VIEW.readyForCreds.then(() => {
                        view.sendSessionInfo();
                });
        });
```
## onReady ##
This is a callback version equivalent to `ready` promise above.

```
        OUP.VIEW.onReady(function(){
                console.log(`This is a way to assert that OUP view has finished loading.`);
        });
```

## onReadyForCreds ##
This is a callback version equivalent to `readyForCreds` promise above.

```
        OUP.VIEW.embed(embedOptions)
        .then(view => {
                ...
                OUP.VIEW.onReadyForCreds(function(){
                        console.log(`This is a way to assert that OUP view is waiting for credentials from top frame.`);
                        view.sendSessionInfo();
                });
        });
```
## An Example
The following picture shows two OUP views `My Account` and `My Organization` embedded to ORB web application. With a route of `/mySchool/learningMaterial`, the My Account view will render My learning material tab.

![ORB embed sample](./images/ORB_EMBED_EXAMPLE.jpg)

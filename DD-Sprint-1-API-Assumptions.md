> WIP This page is intended to be temporary for knowledge transfer purposes. Official source of truth will be held in Share.

fooThis document outlines the assumptions and mocks DD has made during sprint 1 when working on A008 and related journeys, primarily constructed to accommodate tests so you'll see more generic requests to do with auth below too.

Each endpoint specified which lambda is understood to be handling it, for clarity, any arguments passed to the endpoint, if any, and the mocked response JSON object, which illustrates the expected response.

The mock responses are links to the actual source files, as some of them are just massive copied out responses from existing endpoints, which I thought would be more useful.

Any or all of those endpoints may be new or existing, which is up for review from TCS.

# Endpoints

### /ces/open/authSettings

- lambda: `lambda/devServer/endpoints/getAuthSettings.js`
- arguments: `none`
- [Mock response](https://github.com/OUP/oup-common-front/blob/orb/features/bulk-upload/parser/src/redux/mocks/responses/ces.open.authSettings.js)

### /ces/open/settings

- Lambda: `lambda/devServer/endpoints/getAppSettings.js`
- Arguments: `none`
- [Mock response](https://github.com/OUP/oup-common-front/blob/orb/features/bulk-upload/parser/src/redux/mocks/responses/ces.open.settings.js)

### [TBC, new] /ces/open/user/credentials

- lambda: _new endpoint_
- arguments: `...`
- [Mock response](https://github.com/OUP/oup-common-front/blob/orb/features/bulk-upload/parser/src/redux/mocks/responses/ces.open.user.credentials.js)

### /ces/identity

- lambda: `lambda/devServer/endpoints/getIdentityDetails.js`
- lambda handler: `lambda/lambdaHandlers/auth/getIdentityDetails.js`
- arguments:
  ```
  can validate this in the tests running possibly
  {
      event: {
          body: {
              userId: string,
              orgIds: Array<number|string>
          }
      }
  }
  ```
- [Mock response](https://github.com/OUP/oup-common-front/blob/orb/features/bulk-upload/parser/src/redux/mocks/responses/ces.identity.js)

### /ces/user/invite

- lambda: `lambda/devServer/endpoints/getOrgInvites.js`

- lambda handler: `lambda/lambdaHandlers/users/getOrgInvites`

- arguments: `none` uses `abacHeaders` (signed request)

- [Mock response](https://github.com/OUP/oup-common-front/blob/orb/features/bulk-upload/parser/src/redux/mocks/responses/ces.user.invite.js)
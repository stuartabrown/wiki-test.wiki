## Code

GET:     API_URL_SAC: `${envVars.SearchActivationCodesUrl}/2013-01-01/search`,
POST:    API_URL_AACTP: `${envVars.EacUrl}/services/addActivationCodesToPool`,

### Code/Validate

GET:     API_URL_VAC: `${envVars.EacUrl}/services/validateActivationCode`,

## User

GET:     API_URL_GUA: `${envVars.EacUrl}/services/getUserAccount`,
GET:     API_URL_UE: `${envVars.EacUrl}/services/users/exists`,
GET:     API_URL_SU: `${envVars.SearchUserUrl}/2013-01-01/search`,
POST:    API_URL_CUA: `${envVars.EacUrl}/services/createUserAccount`,
PUT:    API_URL_UUA: `${envVars.EacUrl}/services/updateUserAccount`,
POST:    API_URL_RU: `${envVars.EacUrl}/services/users/{userId}/restore`,

### User/ExternalReferences

RightSuite ID (etc) lookup

GET:    API_URL_GAUI: `${envVars.EacUrl}/services/getAssociatedUserIds`,

## User/Activity

GET:     API_URL_SA: `${envVars.SearchActivityUrl}/2013-01-01/search`,

### User/Auth

GET:    API_URL_AUTH: `${envVars.EacUrl}/services/authenticate`,
GET:     API_URL_GET_CREDENTIALS: envVars.AuthGetCredentialsUrl,

### User/Credential

POST:    API_URL_RAUC: `${envVars.EacUrl}/services/reAffirmUserCredential`,
POST:    API_URL_UUAU: `${envVars.EacUrl}/services/updateUserAuth`,

### User/Token

POST:    API_URL_GUIT: `${envVars.EacUrl}/services/generateUserIdToken`,
GET:     API_URL_GUDFT: `${envVars.EacUrl}/services/getUserDetailsFromToken`,

### User/Code

GET:     API_URL_SACA: `${envVars.SearchActivationCodeAssignmentsUrl}/2013-01-01/search`,
POST:    API_URL_RAC: `${envVars.EacUrl}/services/redeemActivationCode`,

### User/Invite

POST:     API_URL_EUA: `${envVars.EacUrl}/services/enrolUserAccount`,
PUT:      API_URL_UUGI: `${envVars.EacUrl}/services/updateUserGroupInvites`,

### User/Assignment

POST:    API_URL_CLAFI: `${envVars.EacUrl}/services/createLearningAssignmentForIndividuals`,
GET:     API_URL_SLA: `${envVars.SearchLearningAssignmentsUrl}/2013-01-01/search`,

### User/Group

GET:       API_URL_SUR: `${envVars.SearchUserRoleUrl}/2013-01-01/search`,
GET:       API_URL_GGOU: `${envVars.EacUrl}/services/getGroupsOfUser`,
POST:      API_URL_AUTG: `${envVars.EacUrl}/services/addUsersToGroup`,
DELETE:    API_URL_RUFGC: `${envVars.EacUrl}/services/removeUsersFromGroupChain`,
DELETE:    API_URL_RUGM: `${envVars.EacUrl}/services/removeUsersGroupMembership`,
PUT:       API_URL_UUGM: `${envVars.EacUrl}/services/updateUserGroupMembership`,
PUT:       API_URL_REUGM: `${envVars.EacUrl}/services/replaceUsersGroupMembership`,
PUT:       API_URL_RUG: `${envVars.EacUrl}/services/restoreUserGroupMembership`,

### User/Licence

GET:     API_URL_GLFU: `${envVars.EacUrl}/services/getLicensesForUser`,
POST:    API_URL_AUL: `${envVars.EacUrl}/services/addUserLicense`,
GET:     API_URL_SP: `${envVars.SearchProductsUrl}/2013-01-01/search`,

### User/Membership

GET:     API_URL_SUM: `${envGlobal.EacUrl}/services/getMembership`,

## Group

GET:       API_URL_GG: `${envVars.EacUrl}/services/getGroup`,
GET:       API_URL_SG: `${envVars.SearchGroupUrl}/2013-01-01/search`,
GET:       API_URL_GCG: `${envVars.EacUrl}/services/getChildGroups`,
POST:      API_URL_CG: `${envVars.EacUrl}/services/createGroup`,
PUT:       API_URL_UG: `${envVars.EacUrl}/services/updateGroup`,
DELETE:    API_URL_AG: `${envVars.EacUrl}/services/archiveGroups`,

## Group/Code

POST:    API_URL_AACFP: `${envVars.EacUrl}/services/assignActivationCodesFromPool`,
PUT:     API_URL_UACA: `${envVars.EacUrl}/services/updateActivationCodesAssignment`,

### Group/Licence (Subscription)

GET:     API_URL_PRODUCTS: `${envVars.EacUrl}/services/products`,
GET:     API_URL_GLG: `${envVars.EacUrl}/services/getLicensesForGroup`,
POST:    API_URL_AGL: `${envVars.EacUrl}/services/addGroupLicenses`,
PUT:     API_URL_UGL: `${envVars.EacUrl}/services/updateGroupLicenses`,
DELETE:  API_URL_RGL: `${envVars.EacUrl}/services/removeGroupLicenses`,

### Group/User

GET:    API_URL_GUOG: `${envVars.EacUrl}/services/getUsersOfGroup`,

## Product:

GET:    API_URL_GPD: `${envVars.EacUrl}/services/getProductsDetail`,

### Product/ExternalReferences

RightSuite ID (etc) lookup

GET:    API_URL_GAPI: `${envVars.EacUrl}/services/getAssociatedProductIds`,

## Platform

Determine platform from products

GET:    API_URL_GUD: `${envVars.EacUrl}/services/users/{userId}/divisionGroups`,

## Bulk Upload

### User

POST:    API_URL_UN: `${envVars.EacUrl}/services/bulkUploadNotification`,

### VPIMS

POST:    API_URL_VPIMS_UPLOAD: `${envVars.UploadvPIMSUrl}/2013-01-01/documents/batch`,

## Deprecated

Java should not be sending RegExp to JavaScript:

GET:    API_URL_GCR: `${envVars.EacUrl}/services/getCredentialRules`,

Products held elsewhere:

GET:    API_URL_VPIMS: `${envVars.SearchvPIMSUrl}/2013-01-01/search`,

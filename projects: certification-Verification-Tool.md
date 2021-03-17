# OTE (Oxford Test of English)

OUP issues certificates to test takers after they have completed the Oxford Test of English (OTE). These certificates can subsequently be presented to third parties (Universities, prospective employers, etc.) for the test taker to prove their level of English.

OTE was developed twice: first in Spain, in a platform called Maubic, and second more globally with a platform called Atlas Cloud. The Spanish platform proved successful and several thousand tests have been taken using it. However, the decision has been taken to transition that platform to the global platform.

# Certification Verification Tool

The verification tool is a proposed solution to create two portals: one for test-takers (_results portal)_ and one for third parties (_verification portal)_.

This tool is to access an accurate certificate, data from both Maubic and Atlas Cloud (product by PSI) platforms, and merge in one location.

![](RackMultipart20201201-4-1hao9ce_html_697a8bc02bf83ddd.gif)

# Source code and runtime

Certification verification tool we have on .NET Framework 4.6. Its GitHub repo link is [https://github.com/OUP/ELT-Assessment-OTE-Utilities](https://github.com/OUP/ELT-Assessment-OTE-Utilities)

In the solution ( **OTE.sln** ) we have 26 projects and the main one is **OUP.OTE.Resits**. This is the executable application that combines all the project dependencies and services.

![](RackMultipart20201201-4-1hao9ce_html_d722749aecce5fae.png)

## Software Requirement

- **Visual Studio**: It is an integrated development environment and will also install the .NET framework and C# both.
- **MySQL Driver** : [https://dev.mysql.com/downloads/connector/net/](https://dev.mysql.com/downloads/connector/net/)
- **IBM DB2 Driver (Version 11.5 GA)**: [https://www-01.ibm.com/support/docview.wss?uid=swg21385217](https://www-01.ibm.com/support/docview.wss?uid=swg21385217)
  - Download User package IBM Data Server Driver Package (DS Driver)
  - May need to raise GTSD request

## How to run the application locally

- Clone project from GitHub repo to your local
- Open **OTE.sln** file in Visual Studio
- Build all projects by right-clicking on the solution file and use the Build Solution option

![](RackMultipart20201201-4-1hao9ce_html_b9dbd3c304f9397.png)

- Set **OUP.OTE.Resits** as the Startup Project.
- Run the application by hitting the F5 key or using the start button from the top toolbar of IDE.

![](RackMultipart20201201-4-1hao9ce_html_72e1eeb6fbf7e9d4.png)

#

# EPS version of the Certification Verification Tool

The certification verification tool has one more version on React/JavaScript which is still in POC. Its GitHub repo link is [https://github.com/OUP/oup-common-front/tree/feature/ote/cert-validation](https://github.com/OUP/oup-common-front/tree/feature/ote/cert-validation)

##

## The main difference between JavaScript and .NET version is

.NET version of the Certification verification tool is a console app and has no UI. But the EPS version has a dashboard where test-taker can see their test history along with the scores under the **My Results** tab and they can download and share certificates of their individual best module score from the **My Certificate** tab.

![](RackMultipart20201201-4-1hao9ce_html_42c00dabb67b217.png)

## Software Requirement

To run the Common front application, you need Node JS v10.17.0, docker ([if want to run client and server on docker](https://github.com/OUP/oup-common-front/tree/develop/documentation/docker)), and any code editor like Visual Studio Code.

## How to run the application locally

To get started, clone the repository and run **npm install** in the project root and in the lambda folder. And then run **npm run dev** in both folders.

![](RackMultipart20201201-4-1hao9ce_html_c9e2202e9823f636.png)

Run OTE application in [http://localhost:7700/ote/dashboard/certificate](http://localhost:7700/ote/dashboard/certificate)

![](RackMultipart20201201-4-1hao9ce_html_a960e2fa1bc13e88.png)

![](RackMultipart20201201-4-1hao9ce_html_ad43d247acf2a05b.png)

## Download Certificate

The downloaded certificate will look like below

![](RackMultipart20201201-4-1hao9ce_html_fa85deda57145152.png)

## Share Certificate

The candidate can also share their certificate with the 3rd parties. On the share certificate screen, the test-taker will be asked the number of days the certificate will be accessible.

![](RackMultipart20201201-4-1hao9ce_html_b944088e82f94f65.png)

And upon the Share button click a unique URL is generated which they can further send to the 3rd parties to validate their certificate. Along with the URL, the candidate must send their Certificate Reference Number as well.

![](RackMultipart20201201-4-1hao9ce_html_e2cea49eee63eaf9.png)

The unique URL will look like below:

[http://localhost:7700/ote-cert/validation/{{userToken}}](http://localhost:7700/ote-cert/validation/%7B%7BuserToken%7D%7D)

The userToken is an encoded encrypted username. Here is the code reference on how the **userToken** is created in the application: [https://github.com/OUP/oup-common-front/blob/feature/ote/cert-validation/lambda/lambdaHandlers/ote/shareOteCertificate.js#L41](https://github.com/OUP/oup-common-front/blob/feature/ote/cert-validation/lambda/lambdaHandlers/ote/shareOteCertificate.js#L41)

#

# Certificate Validation

Url: [http://localhost:7700/ote-cert/validation/{{userToken}}](http://localhost:7700/ote-cert/validation/%7B%7BuserToken%7D%7D)

The certificate validation is done by a third party using the EPS platform. This can be done using the unique URL shared by the test-taker along with their Certificate Reference Number.

**Code Reference** : [https://github.com/OUP/oup-common-front/blob/feature/ote/cert-validation/lambda/lambdaHandlers/ote/validateOteCertificate.js](https://github.com/OUP/oup-common-front/blob/feature/ote/cert-validation/lambda/lambdaHandlers/ote/validateOteCertificate.js)

![](RackMultipart20201201-4-1hao9ce_html_1196360ee03d2e2f.png)

## How certification validation works

The user-name is extracted from the userToken using the KMS base64 decryption method. Here is the code reference: [https://github.com/OUP/oup-common-front/blob/feature/ote/cert-validation/lambda/common/kms.js#L63](https://github.com/OUP/oup-common-front/blob/feature/ote/cert-validation/lambda/common/kms.js#L63)

After getting the user-name, the application tries to find certificate-id for that user from the reporting datasources (AtlasCloud and Maubic). Here is the code reference: [https://github.com/OUP/oup-common-front/blob/feature/ote/cert-validation/lambda/lambdaHandlers/ote/results.js#L250](https://github.com/OUP/oup-common-front/blob/feature/ote/cert-validation/lambda/lambdaHandlers/ote/results.js#L250)

Then it checks the certificate id should match with the customer reference number provided by the test-taker. Code reference: [https://github.com/OUP/oup-common-front/blob/feature/ote/cert-validation/lambda/lambdaHandlers/ote/validateOteCertificate.js#L14](https://github.com/OUP/oup-common-front/blob/feature/ote/cert-validation/lambda/lambdaHandlers/ote/validateOteCertificate.js#L14)

If it is not matched, you will get the below error:

![](RackMultipart20201201-4-1hao9ce_html_3f58e7fd787cd102.png)

If matched, then you will be redirected to the certificate details page where you can see the test-taker scores and can download the certificate.

Url: [http://localhost:7700/ote-cert/details/](http://localhost:7700/ote-cert/details/)

![](RackMultipart20201201-4-1hao9ce_html_9de469d2693ceab9.png)

# Further Improvements (EPS OTE version)

- Unit test cases missing for OTE implementation
- Hard-Coded connection strings in the application
  - [https://github.com/OUP/oup-common-front/blob/feature/ote/cert-validation/lambda/lambdaHandlers/ote/results.js#L169](https://github.com/OUP/oup-common-front/blob/feature/ote/cert-validation/lambda/lambdaHandlers/ote/results.js#L169)
  - [https://github.com/OUP/oup-common-front/blob/feature/ote/cert-validation/lambda/lambdaHandlers/ote/results.js#L106](https://github.com/OUP/oup-common-front/blob/feature/ote/cert-validation/lambda/lambdaHandlers/ote/results.js#L106)
  - The password is clearly visible in the connection string and pushed in the GitHub, I think it should be in the AWS Secret manger or somewhere else where we generally storing the sensitive data.
- Locally cannot connect with S3 to upload/download the certificate.
  - I think it would be better to use localstack ([https://github.com/localstack/localstack](https://github.com/localstack/localstack)) for local debugging and development. We can add a docker image of this and could boot it up when running OTE locally.
- ReadMe missing in GitHub for OTE implementation (Although I will add this document in the wiki for future reference)
- Infrastructure deployment is necessary to check its end-2-end working and testing
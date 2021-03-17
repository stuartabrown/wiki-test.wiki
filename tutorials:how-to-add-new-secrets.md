# Notes from JW

Look at EacAccessKey and EacSecretKey
EacAccessKey is in the pipeline parms
EacSecretKey is in SSM
In the parent CF script

  EacSecretKey:
      Type: 'AWS::SSM::Parameter::Value<String>'
      Default: '/xxxEnvNamexxx/parms/EacSecretKey'
      NoEcho: 'true'

We add the key to SSM parameter store

It then gets pulled into the parent CF script at build time

This then gets passed from the parent CF to the API CF as a parm

And added to any Lambda that needs it

If you search for these two you will get a clear idea of how parms are added both secrets and pipeline

See [SSM-EacSecretKey](https://eu-west-1.console.aws.amazon.com/systems-manager/parameters/?region=eu-west-1#list_parameter_filters=Name:Contains:EacSecretKey)

# Adding new secrets

## While developing, and only when working on dummy non-sensitive data

Add new connection parameters to `lambda/localServer/loadLocalDevEnv.js`. For example:

  MONGO_ATLAS_HOST: 'eps-wc77c.mongodb.net',
  MONGO_ATLAS_READONLY_USERNAME: 'mongoread',
  MONGO_ATLAS_READONLY_PASSWORD: 'lk3lkge90vsnkls',

Use those in your Lambda code:

  const host = process.env.MONGO_ATLAS_HOST;
  const readOnlyUsername = process.env.MONGO_ATLAS_READONLY_USERNAME;
  const readOnlyPassword = process.env.MONGO_ATLAS_READONLY_PASSWORD;

This should allow you to connect. You can commit such secrets to Git for DEV only.

Also add equivalents for loadLocalInfraEnv and/or loadLocalTestEnv. If you haven't created a password on this env yet, generate a strong password for future use. At worst this can be reset.

    MONGO_ATLAS_READONLY_USERNAME: 'readonlyuser',
    MONGO_ATLAS_READONLY_PASSWORD: 'Xu7aPu7Fuyf!yazA',

We will be using AWS CLI / Assume Role in future to get SSM values from dev machines to prevent hard-coding these values.

When all is working correctly locally, you will need to add these values to the Pipeline params.

## Adding values to the pipeline params JSON

For non-secrets that may differ per environment (e.g. usernames, hosts), put them in `/pipeline-params/cesdev-local.json` and `/pipeline-params/cesdev.json`.

An example as used in MongoAtlas:

    "MongoAtlasHost": "eps-wc77c.mongodb.net",
    "MongoAtlasReadOnlyUsername": "mongoread",
    "MongoAtlasReadOnlyPassword": "PopulatedInPipeline",
    "MongoAtlasReadWriteUsername": "mongoreadwrite",
    "MongoAtlasReadWritePassword": "PopulatedInPipeline",

Note that values that are not secret are added by value as a string..

However, secrets like passwords are replaced with "PopulatedInPipeline".

Repeat this process for all the pipeline-params JSON files for consistency. For PREPROD and PROD, you may not know all values. If so, add TBD:

For example, in `cespreprod.json` and `cesprod.json`:

    "MongoAtlasHost": "TBD",
    "MongoAtlasReadOnlyUsername": "mongoread",
    "MongoAtlasReadWriteUsername": "mongoreadwrite",

To make this work, we need to add these secrets to SSM.

## Add secrets to SSM

Browse to [SSM store](https://eu-west-1.console.aws.amazon.com/systems-manager/parameters/?region=eu-west-1) in AWS Systems Manager.

Choose "Create parameter". For the "Name" value, type `/cesdev/MongoAtlasReadOnlyPassword` (with no trailing slash).

Follow the same process for `/cesinfra/MongoAtlasReadOnlyPassword` and `/cestest/MongoAtlasReadOnlyPassword`

Add a Description if it is not clear from the variable name.

Use Standard Tier.

Currently we do not encrypt the password using KMS for development type environments, but this is likely to change in future.

## Add params to CloudFormation

To pass the secrets stored in SSM to our Lambdas securely, we then pass them via CloudFormation scripts

Using our Mongo Atlas connection examples above, we would add the following to parent-cf-descriptor:

  MongoAtlasHost:
    Type: String
  MongoAtlasReadOnlyUsername:
    Type: String
  MongoAtlasReadOnlyPassword:
    Type: 'AWS::SSM::Parameter::Value<String>'
    Default: '/xxxEnvNamexxx/parms/MongoAtlasReadOnlyPassword'
    NoEcho: 'true'
  MongoAtlasReadWriteUsername:
    Type: String
  MongoAtlasReadWritePassword:
    Type: 'AWS::SSM::Parameter::Value<String>'
    Default: '/xxxEnvNamexxx/parms/MongoAtlasReadWritePassword'
    NoEcho: 'true'

Note that the non-secret pipeline-params are simple String type. Passwords have type
 `'AWS::SSM::Parameter::Value<String>'` and are set as NoEcho so they are not logged.

We now need to pass these values to our Child descriptors. For example, if the secret is used in `RbacApiStack`, we add the following:

  RbacApiStack:

    ...

        MongoAtlasHost: !Ref MongoAtlasHost
        MongoAtlasReadOnlyUsername: !Ref MongoAtlasReadOnlyUsername
        MongoAtlasReadOnlyPassword: !Ref MongoAtlasReadOnlyPassword
        MongoAtlasReadWriteUsername: !Ref MongoAtlasReadWriteUsername
        MongoAtlasReadWritePassword: !Ref MongoAtlasReadWritePassword

We also need to add this parameter name to `lambda-rbacapi.yml` (see "TemplateURL"):

  MongoAtlasHost:
    Type: String
  MongoAtlasReadOnlyUsername:
    Type: String
  MongoAtlasReadOnlyPassword:
    Type: 'String'
  MongoAtlasReadWriteUsername:
    Type: String
  MongoAtlasReadWritePassword:
    Type: String

If open APIs need access to these secrets, you will need to remember to add them to `lambda-openapi.yml`
 (but only do this is such access via an open API is necessary).

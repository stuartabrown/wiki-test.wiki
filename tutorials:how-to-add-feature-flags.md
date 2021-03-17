# Feature flags

  This document discusses what feature flags are and how to use them.

# When should I use feature flags?

  - Feature flags are flags that are added to the system that control whether features are included in specific environments.
  - They can be used to add code to lower environments that is automatically switched off in higher environments e.g. dev features that are not ready to go live.
  - Feature flags should generally be temporary and removed once a feature is live, see comments below.

# Where are feature flag definitions located?

  Feature flags are stored in the following folder:

    \oup-common-front\lambda\featureFlags

  There are located in the lambda folder because all environment settings for both the front UI and Lambdas are served up by a lambda.

  System specific feature flags are stored in their own folder and permanent flags are in the permanent folder, the following folders exist at the time or writing this document:

    \featureFlags
        \ces
            \features.json
        \gradebook
            \features.json
        \orb
            \features.json
        \permanent
            \features.json

# How do I add new feature flag?

  Adding a new feature flag to a system that already exists is simple, just do the following:

  1) Locate the relevant features.json file for the system e.g. \oup-common-front\lambda\featureFlags\ces\festures.json for CES.
  2) Add a new feature flag stating how high an enviroment you want it to currently execute

    e.g.

      "my-new-feature": {
        "description":
          "My new feature, very clever but not quite ready for prod and should not go higher than TEST",
        "disabledAfter": "TEST"
      },

  Code controlled by this feature flag will not execute in any environments above TEST.

  Adding a flag to a new system is slightly more complicated but once the system is added it is the same as above, you need to do the following:

  1) Add a new folder to \oup-common-front\lambda\featureFlags e.g. \oup-common-front\lambda\featureFlags\MySystem
  2) Add a features.json file to your new folder e.g. \oup-common-front\lambda\featureFlags\MySystem\features.json
  3) Add the new folder to features.js in folder \oup-common-front\lambda\featureFlags

  e.g.  // project-specific features
        const mySystemFeatures = require('./MySystem/features.json');

        const allFeatures = Object.assign({}, permanentFeatures, cesFeatures, gradebookFeatures, orbFeatures, mySystemFeatures);

  4) Continue with adding a feature flag as deribed above.

# How do I use feature flags?

  In order to use a feature flag you just need to add code to each module you want to control.

  e.g.

    import { featureIsEnabled } from '../../../../../globals/envSettings';

    if (featureIsEnabled('my-new-feature') {
      // Execute my new clever code here
    } else {
      // Execute old code here if need be
    }

  For adding feature flag in lambda files, you need to import folloiwng file :

  const featureIsEnabled = require('../featureFlags/featureIsEnabled');

  It can then be used as mentioned above.
# Feature flag Environments

  The disabledAfter values currently defined are:

    "DEV"
    "TEST"
    "UAT"
    "PERF"
    "PREPROD"
    "PROD"
    "REPLICA"

  Although the PERF environment does not currently exist so should not be used. This list may also be extended to include the new 'infra' and 'supportdev' environments.

# Feature flags removal and end of life

  Feature flags should be temporary flags, not permanent. Once a feature is considered live or the code it controls is removed then the feature flag should be removed in a subsequent release.
  This prevents code from being ineficient or over complicated by removing code that is no longer required.
  If we need a feature to be permanently switchable then the feature flag can remain, an example of this is the 'dev-utils' feature flag that controls dev env only features and has been moved to the permanent folder.

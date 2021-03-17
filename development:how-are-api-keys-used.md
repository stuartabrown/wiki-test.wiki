# API Keys

We use API keys to give some control to OUP over who can call APIs, especially open ones.

## How are API Keys used?

The `x-api-key` header is expected to be sent in requests to APIs.
 This may not always be enforced but OUP reserves the right to reject requests without a
 valid key.

## Why do we use API Keys?

We can use the API keys to prevent:

- APIs being called by the wrong environment e.g. the "dev" environment of a platform calling the CES "prod" environment
- APIs being misused (e.g. an API unit test script running out of control)
- APIs being abused (e.g. DDoS attacks)

## When do we use a different API Key?

For this reason API Keys are:

- platform specific
- deployment environment specific
- subject to change

No platform is allowed to reuse the API Key for another. Using API Keys belonging to another platform
 may result in that key being terminated or APIs limited (e.g. throttled).

## Where are the keys stored

A list of current OUP API Keys is maintained at `W:\Group-Net\cross-platform-collaboration\documentation\aces\api-keys`
 on the OUP network.

The deployed list can be found in EPS CloudFront which is the ultimate source of truth and should match the document above.

API Key updates are not currently pipelined and are maintained manually.

## Security and API Key cycling

API Keys are not intended to be secure - they can obviously be seen in API calls openly.

For this reason we may need to change them from time to time, for example if we identify misuse.

We may cycle API Keys periodically. If this happens, the older key may remain valid for a period to allow
 for different deploy dates between platforms. At least one month of warning will be given to all affected platforms.

## API Key Format

The format of the keys is arbitrary and could be a simple ID but we have chosen to make them somewhat
 human readable to discourage incorrect usage. They take the format:

`{platform code}/{web or app}/{deployment environment type}/{deployment environment name}/{guid}`

For example, imagine the (fictional) platform "Oxford Hat" which has a platform code "oxhat".
 It is assumed to be web-only but has two development teams ("support" and "feature") with their own dev servers.

The following API Keys might be generated:

    oxhat/web/local/hatlocal/c4b94df8-2d41-40e9-b63a-dc22c12aae7a
    oxhat/web/dev/hatsupportdev/e259f594-f072-44d9-acea-1ce31170c4cd
    oxhat/web/dev/hatfeaturedev/2c2a95f6-bc09-48f1-9102-6306a31e3934
    oxhat/web/test/hattest/214daa1a-aa17-4b92-86d0-b57e47aa1f55
    oxhat/web/uat/hatuat/48fff7aa-8e63-4884-b00e-9fb39a8036c3
    oxhat/web/preprod/hatreprod/35aa9169-70e0-471d-b0fc-ca15e54e2e12
    oxhat/web/prod/hatprod/a7040fa2-1e92-453a-94ff-c2743fdc3268

### API Key change example

Imagine a situation where the Oxford Hat production server API Key is used as part
 of a DDoS attack on CES (calling, for example `ces/open/settings` API).
 We may wish to prevent this affecting all ACES-integrated platforms. So in collaboration with the
 Oxford Hat development team we revoke the API Key and create a new one:

    oxhat/web/prod/hatprod/f2ffc2d1-391d-4158-80e9-eab887f82cea

Note that the general structure of the API Key remains unchanged but that GUID is different.

In CloudFront, the new API key is added and integration code updated in Oxford Hat. When this has been
 tested successfully, the old API Key is removed (`oxhat/web/prod/hatprod/a7040fa2-1e92-453a-94ff-c2743fdc3268`).

In extreme cases, it may be necessary to terminate the old API Key immediately to prevent the DDoS attack affecting
 all platforms. This would only be carried out as a last resort.

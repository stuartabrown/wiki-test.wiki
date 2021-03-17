# System Integration using Authenticate API

## Introduction
For any system to use CES APIs, AWS temporary credentials are required.

Authenticate API provides AWS temporary credentials by assuming highest role of input user.

The AWS temporary credentials returned by API can be used by system to invoke other CES APIs.

## Pre-requisites

To use Authenticate API, you must have valid userName and password.
You will also require public key for encrypting password.

## Basic usage

Authentic API is Rest API which can be invoked using below details:

- **API EndPoint** : call the API endpoint `/api/ces/open/user/authenticate` on the
 relevant environment e.g. `https://dev.account.oup.com/api/ces/open/user/authenticate`

- **Request Type/HTTP Method** : POST

- **Request Headers** :
Content-Type:application/json
Accept:application/json                  (This value indicates version of API to be called)
X-Api-Key:apikey will shared with system (This value will vary based on environment)

- **Request Schema**
{
  "id": "/AuthenticateUser",
  "$schema": "http://json-schema.org/draft-04/schema#",
  "description": "Request schema for AuthenticateUser",
  "type": "object",
  "properties": {
    "userName": {
      "type": "string",
      "description": "Name to authenticate"
    },
    "password": {
      "type": "string",
      "description": "Password to authenticate"
    }
  },
  "required": ["userName","password"]
}

- **Sample Request**
{
    "userName" : "TrustedSystem",
    "password": "encryptedPassword"
}

Note : Both the userName & password are mandatory.
For password encryption, please refer Password encryption section.

- **Sample Authenticate Success Response**
{
    "status": "success",
    "data": {
        "AccessKeyId": "ASIAWADSZ5D5C6AI6I6T",
        "SecretAccessKey": "u2ys5yEaJUzQlo/01Sxte7bm3CqAfOVp8CGA8hia",
        "SessionToken": "FQoGZXIvYXdzEFYaDLRvxGNsaFD/rG6PYCKIAo761DXDlunRnqedCWtEJYN7p0iHElE/1bCKFwL9u6dlWc7Irbk95rFekByYi1i9nM6QiUAFKRepKYp1ex8Xw5jG/XsKOS2YOzMtrGKeJsFxcEWY89n7pyVYNXDAlXQ2SKi+iCBxfySAcFXzVSP0O6uPc9Vb7X/1/c+16s/5QVz9OkgXMqjdFWxi9Brz1ZNizOJgKKz0S/ozhUTjXqcHp9jU/xcBVhOjQ1xHhbSxLhLuQOQPVPmq5yr8dPrr//rMajuX+Rh44qwqMUyTjz6Dd6lFMh6F0B4WkuciMBla2/wq5+HYaPMR/zXobCKTf5qDIL8RtiNQZwc1taxDRXo3G3uzK6vCOd1JqSikmMvbBQ==",
        "Expiration": "2018-08-14T13:33:40.000Z"
    }
}

- **Sample Authenticate Error Response**
{
    "status": "error",
    "message": "[[4001][Internal Server Error Authentication failed because no auth profile matched ]]"
}

## Call CES APIs using temporary credentials from Authenticate API

**API EndPoint** : Derive the value of `ApiGatewayRbacInvokeUrl` from the JSON returned by open API
 `/api/ces/open/environment` for the relevant environment
  (e.g. https://dev.account.oup.com/api/ces/open/environment)
 and add your API route e.g. `/api/ces/product/query`  to make the API endpoint e.g.
 `https://pp7biqysr0.execute-api.eu-west-1.amazonaws.com/cesdev/api/ces/product/query`

*Refer to swagger-rbac.yml and swagger-open.yml for the full list of available endpoints*

To call any CES API after authenticate, below request header should be set in request:

Content-Type:application/json
Accept:application/x.oup-com.eps.v0.3+json   (This value indicates version of API to be called)
X-Api-Key:apikey will shared with system     (This value will vary based on environment)
x-amz-security-token:SessionToken from Authenticate API
x-access-key-id:AccessKeyId from Authenticate API
x-secret-access-key:SecretAccessKey from Authenticate API
X-Amz-Date:Current UTC Time Stamp eg. 20180814T083306Z
Authorization:This header value needs to be calculated using request signing

or

Refer file : oup-common-front\external\sso\src\util\signedRequest.js for sample code for signing request using temporary credentials.


## Password encryption
Public Key will be shared with System. The public key will vary based on environment.

- **Sample Java code for password encryption using public key**

package com.oup.aces.common.utils.crypto;

import java.security.KeyFactory;
import java.security.PublicKey;
import java.security.spec.X509EncodedKeySpec;

import javax.crypto.Cipher;

import org.apache.commons.codec.binary.Base64;

public final class SystemPasswordEncryption {

    private static Cipher rsaCipher;
    private static PublicKey publicKey;

    //initialization
    static {
        try {
        	// publicKeyValue needs to be stored in property file or configurable
            String publicKeyValue = "samplePublicKey";

            rsaCipher = Cipher.getInstance("RSA");
            byte[] publicBytes = Base64.decodeBase64(publicKeyValue);
    		X509EncodedKeySpec keySpec = new X509EncodedKeySpec(publicBytes);
    		KeyFactory keyFactory = KeyFactory.getInstance("RSA");
    		publicKey = keyFactory.generatePublic(keySpec);
        } catch (Throwable t) {
            t.printStackTrace();
        }
    }

    // This method will encrypt using public key
    public static String encryptText(String msg) {
    	try {
			rsaCipher.init(Cipher.ENCRYPT_MODE, publicKey);
			return Base64.encodeBase64String(rsaCipher.doFinal(msg.getBytes("UTF-8")));
		} catch (Exception e) {
			// TODO Auto-generated catch block
			e.printStackTrace();
		}
		return null;
	}

    // for testing
    public static void main(String[] args){
    	try {
			System.out.println(encryptText("password"));
		} catch (Exception e) {
			// TODO Auto-generated catch block
			e.printStackTrace();
		}
    }

  }

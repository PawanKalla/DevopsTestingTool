/**
 * @description  This class performs a callout to the Foundation Finance (LendFoundry) API
 *               to create or update a Contractor record. It replicates the provided cURL request.
 * @class        LFAPICallOut
 * @author       Pawan Kalla
 * @createdDate  2025-11-06
 * @notes        - Replace the hardcoded Bearer token with a Named Credential for production use.
 *               - Contains detailed debug logs for step-by-step tracking.
 */
public with sharing class LFAPICallOut {

    // Endpoint URL
    private static final String ENDPOINT_URL = 'https://dev.foundationfinance.kendra.lendfoundry.com/v1/darbaan/back-office/rest/api/contractor';

    // Authorization Token (⚠️ Replace or externalize via Named Credential in production)
    private static final String BEARER_TOKEN = 'Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJleHAiOjE5MTk5MjgxOTYsInJhbmRvbSI6IjI2MjUyMzgxLTA4YTEtNDNlMS1hMDliLWQwZjg2M2EwODJkYiIsIngta2VuZHJhLXJlYWxtIjoiYmFjay1vZmZpY2UiLCJ4LWtlbmRyYS1yb2xlcyI6WyJBZG1pbmlzdHJhdG9yIl0sIngta2VuZHJhLXRlbmFudCI6ImZmYy1kZXYiLCJ4LWtlbmRyYS11c2VybmFtZSI6ImlzaGFuLmRhdmUrMDRAbGVuZGZvdW5kcnkuY29tIn0.vASJwsRUcZeqQJXNyHxMUsIbGJmWS7wvmJ6f-U32yzE';


    /**
     * @description Makes a POST callout to FFC contractor endpoint and logs the full request/response cycle.
     */
    public static void callFFCContractorAPI() {
        System.debug('🛰️ [INFO] ======== Starting LF API Callout ========');

        try {
            // Step 1: Prepare Request Body
            String requestBody = getRequestBody();
            System.debug('📦 [INFO] Request Body: ' + requestBody);

            // Step 2: Initialize HTTP Request
            HttpRequest req = new HttpRequest();
            req.setEndpoint(ENDPOINT_URL);
            req.setMethod('POST');
            req.setHeader('Content-Type', 'application/json');
            req.setHeader('Authorization', BEARER_TOKEN);
            req.setBody(requestBody);

            System.debug('🚀 [INFO] Sending POST Request to: ' + ENDPOINT_URL);

            // Step 3: Send the Request
            Http http = new Http();
            HTTPResponse res = http.send(req);

            // Step 4: Handle the Response
            System.debug('📬 [INFO] Response Status: ' + res.getStatus());
            System.debug('📬 [INFO] Response Code: ' + res.getStatusCode());
            System.debug('📬 [INFO] Raw Response Body: ' + res.getBody());

            // Try to parse the response if it's JSON
            try {
                Map<String, Object> parsedResponse = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
                System.debug('🧾 [INFO] Parsed JSON Response: ' + JSON.serializePretty(parsedResponse));
            } catch (Exception jsonEx) {
                System.debug('⚠️ [WARN] Could not parse response as JSON: ' + jsonEx.getMessage());
            }

            System.debug('✅ [SUCCESS] LF API call completed successfully.');
        }
        catch (CalloutException callEx) {
            System.debug('❌ [ERROR] HTTP Callout Exception: ' + callEx.getMessage());
            System.debug('❌ [STACK TRACE] ' + callEx.getStackTraceString());
        }
        catch (Exception ex) {
            System.debug('❌ [ERROR] Unexpected Exception: ' + ex.getMessage());
            System.debug('❌ [STACK TRACE] ' + ex.getStackTraceString());
        }

        System.debug('🛰️ [INFO] ======== LF API Callout Finished ========');
    }


    /**
     * @description Returns the JSON body for the callout.
     *              (You can later modify this to dynamically build data from Salesforce records)
     */
    private static String getRequestBody() {
        return '{'+
            '"addAnotherEmailContact": false,'+
            '"addAnotherEmailCreditDecisions": false,'+
            '"additionalEmail": "katarina@nitzsche.com",'+
            '"additionalEmailCreditDecisions": "justina_hayes@hirthe.name",'+
            '"averageSalesPrice": 6165960072199230000,'+
            '"businessName": "m7y",'+
            '"businessStructure": "Partnership",'+
            '"contractorLicenseRegistrationNumber": "0ss",'+
            '"contractorLicenseRegistrationNumber2": "xfp",'+
            '"creditDecisionsEmail": "reilly.ondricka@paucek.net",'+
            '"currentFinancePrograms": "vf9",'+
            '"email": "noah@schaefer.org",'+
            '"foundingYear": 707604925,'+
            '"installedBy": "lu4",'+
            '"legalName": "psx",'+
            '"numberOfFinancedSalesPerMonth": "unknown",'+
            '"numberOfOwners": 855968104,'+
            '"owners": ['+
            '{'+
                '"dateOfBirth": "2008-06-04",'+
                '"email": "bernie_ruecker@jones.com",'+
                '"firstName": "omp",'+
                '"homeAddress": {'+
                    '"city": "2tx",'+
                    '"line1": "3t1",'+
                    '"line2": "rvx",'+
                    '"state": "LM",'+
                    '"zip": "08010"'+
                '},'+
                '"lastName": "t9f",'+
                '"mobilePhone": "3502351360",'+
                '"percentageOwnership": 6,'+
                '"ssn": "7519-44-4705"'+
            '},'+
            '{'+
                '"dateOfBirth": "2008-06-04",'+
                '"email": "bernie_ruecker@jones.com",'+
                '"firstName": "omp",'+
                '"homeAddress": {'+
                    '"city": "2tx",'+
                    '"line1": "3t1",'+
                    '"line2": "rvx",'+
                    '"state": "LM",'+
                    '"zip": "08010"'+
                '},'+
                '"lastName": "t9f",'+
                '"mobilePhone": "3502351360",'+
                '"percentageOwnership": 6,'+
                '"ssn": "7519-44-4705"'+
            '}'+
            '],'+
            '"phoneNumber": "0548817811",'+
            '"phoneNumberType": "Landline",'+
            '"physicalBusinessAddress": {'+
                '"city": "2tx",'+
                '"line1": "3t1",'+
                '"line2": "rvx",'+
                '"state": "ID",'+
                '"zip": "08010"'+
            '},'+
            '"primaryContact": {'+
                '"firstName": "taf",'+
                '"lastName": "z9s",'+
                '"title": "hzy"'+
            '},'+
            '"referralSource": "Referal",'+
            '"soleInstallation": true,'+
            '"stateContractorLicenseRegNumber": "xrn",'+
            '"stateContractorLicenseRegNumber2": "2o5",'+
            '"stateOfRegistration": "YQ",'+
            '"supportedProducts": "Fences",'+
            '"totalNumberofSalesPerMonth": 4407332765187284000,'+
            '"website": "a.cuw.hU"'+
        '}';
    }

}
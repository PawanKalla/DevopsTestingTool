/**
 * @author Sneha Chechani
 * @description Standalone controller for Manual Lead Integration to FFC Org
 * @date January 2026
 */
public with sharing class LeadIntegrationController_Standalone {
    
    /**
     * @description Manually send Lead to FFC Org via button click
     * @param leadId Id of the Lead record
     * @return Map containing success status and message
     */
    @AuraEnabled
    public static Map<String, Object> sendLeadToFFC(Id leadId) {
        Map<String, Object> result = new Map<String, Object>();
        
        try {
            // Query Lead record with all required fields
            Lead leadRecord = [
                SELECT Id, Company, FirstName, LastName, Title, Email, Phone, Website,
                       Street, City, State, PostalCode, Country,
                       Type__c, Business_Structure__c, Corporate_Name__c,
                       Integrator_Auth_Key__c,
                       FFC_Integration_Status__c, FFC_Integration_Message__c,
                       What_Other_Products_Do_You_Sell__c, Year_Company_Started__c, Main_Company_Phone_Number__c, 
                       Landline_or_Mobile__c, States_Doing_Business_In__c, Ave_Size_Sale__c, Number_of_Sales_Mo__c,
                       Manufacturer_Brand_LIST__c, Primary_Contact_Title__c, Primary_Contact_First_Name__c, 
                       Primary_Contact_Last_Name__c, Company_Email__c, Number_of_Owners__c, Number_of_Financed_Sales_Mo__c,
                       How_Did_You_Hear_About_FFC__c, Does_Your_Company_Install_the_Products__c, 
                       Who_Installs_Your_Products__c,
                       Owner_1_First_Name__c, Owner_1_Last_Name__c, Owner_1_Email__c,
                       Owner_1_Phone_Number__c, Owner_1_DOB__c, Owner_1_SSN__c,
                       Owner_1_Percent_of_Ownership__c, Owner_1_Residential_Address_Line_1__c,
                       Owner_1_Residential_City__c, Owner_1_Residential_State__c,
                       Owner_1_Residential_Zip_Code__c,  Owner_2_First_Name__c, Owner_2_Last_Name__c, Owner_2_Email__c,
                       Owner_2_Phone_Number__c, Owner_2_DOB__c, Owner_2_SSN__c,
                       Owner_2_Percent_of_Ownership__c, Owner_2_Residential_Address_Line_1__c,
                       Owner_2_Residential_City__c, Owner_2_Residential_State__c,
                       Owner_2_Residential_Zip_Code__c,
                       Owner_3_First_Name__c, Owner_3_Last_Name__c, Owner_3_Email__c,
                       Owner_3_Phone_Number__c, Owner_3_DOB__c, Owner_3_SSN__c,
                       Owner_3_Percent_of_Ownership__c, Owner_3_Residential_Address_Line_1__c,
                       Owner_3_Residential_City__c, Owner_3_Residential_State__c,
                       Owner_3_Residential_Zip_Code__c,
                       Owner_4_First_Name__c, Owner_4_Last_Name__c, Owner_4_Email__c,
                       Owner_4_Phone_Number__c, Owner_4_DOB__c, Owner_4_SSN__c,
                       Owner_4_Percent_of_Ownership__c, Owner_4_Residential_Address_Line_1__c,
                       Owner_4_Residential_City__c, Owner_4_Residential_State__c,
                       Owner_4_Residential_Zip_Code__c
                FROM Lead 
                WHERE Id = :leadId 
                LIMIT 1
            ];
            
            // Validate required fields before sending
            String validationError = validateRequiredFields(leadRecord);
            if(String.isNotBlank(validationError)) {
                result.put('success', false);
                result.put('message', validationError);
                return result;
            }
            
            // Build JSON payload
            String jsonPayload = buildLeadPayload(leadRecord);
            
            // Make HTTP callout to FFC Org (no DML before callout to avoid "uncommitted work" error)
            HttpRequest req = new HttpRequest();
            req.setEndpoint('callout:Demo_Partner_Creds/services/data/v65.0/sobjects/Lead');
            req.setMethod('POST');
            req.setHeader('Content-Type', 'application/json');
            req.setBody(jsonPayload);
            req.setTimeout(120000);
            
            Http http = new Http();
            HttpResponse res = http.send(req);
            
            // Handle response
            if(res.getStatusCode() == 200 || res.getStatusCode() == 201) {
                // Success
                Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
                String ffcLeadId = (String) responseMap.get('id');
                
                // Update Lead with success status
                leadRecord.FFC_Integration_Status__c = 'Success';
                leadRecord.FFC_Integration_Message__c = 'Lead created successfully in FFC Org with Id: ' + ffcLeadId;
                leadRecord.FFC_Integration_Date__c = System.now();
                update leadRecord;
                
                result.put('success', true);
                result.put('message', 'Lead successfully sent to FFC Org! Lead ID: ' + ffcLeadId);
                
            } else {
                // Error
                String errorBody = res.getBody();
                String errorMessage = parseErrorMessage(errorBody);
                
                // Update Lead with error status
                leadRecord.FFC_Integration_Status__c = 'Failed';
                leadRecord.FFC_Integration_Message__c = 'Error: ' + errorMessage;
                leadRecord.FFC_Integration_Date__c = System.now();
                update leadRecord;
                
                result.put('success', false);
                result.put('message', errorMessage);
            }
            
        } catch (Exception e) {
            result.put('success', false);
            result.put('message', 'Error: ' + e.getMessage());
            
            // Update Lead with error status
            try {
                Lead errorLead = new Lead(Id = leadId);
                errorLead.FFC_Integration_Status__c = 'Failed';
                errorLead.FFC_Integration_Message__c = 'Exception: ' + e.getMessage();
                errorLead.FFC_Integration_Date__c = System.now();
                update errorLead;
            } catch (Exception updateEx) {
                System.debug('Failed to update Lead status: ' + updateEx.getMessage());
            }
        }
        
        return result;
    }
    
    /**
     * @description Validate all required fields before sending to FFC
     * @param lead Lead record
     * @return Error message if validation fails, empty string if all validations pass
     */
    private static String validateRequiredFields(Lead lead) {
        List<String> missingFields = new List<String>();
        
        // Validate required non-owner fields using helper method
        validateField(lead.Type__c, 'Type', missingFields);
        validateField(lead.Company, 'Company', missingFields);
        validateField(lead.Business_Structure__c, 'Business Structure', missingFields);
        validateField(lead.Company_Email__c, 'Company Email', missingFields);
        validateField(lead.Year_Company_Started__c, 'Year Company Started', missingFields);
        validateField(lead.Who_Installs_Your_Products__c, 'Who Installs Your Products', missingFields);
        validateField(lead.Corporate_Name__c, 'Corporate Name', missingFields);
        validateField(lead.Number_of_Financed_Sales_Mo__c, 'Number of Financed Sales Per Month', missingFields);
        validateField(lead.Number_of_Owners__c, 'Number of Owners', missingFields);
        validateField(lead.Main_Company_Phone_Number__c, 'Main Company Phone Number', missingFields);
        validateField(lead.Landline_or_Mobile__c, 'Landline or Mobile', missingFields);
        validateField(lead.City, 'City', missingFields);
        validateField(lead.State, 'State', missingFields);
        validateField(lead.Street, 'Street', missingFields);
        validateField(lead.PostalCode, 'Postal Code', missingFields);
        validateField(lead.Primary_Contact_First_Name__c, 'Primary Contact First Name', missingFields);
        validateField(lead.Primary_Contact_Last_Name__c, 'Primary Contact Last Name', missingFields);
        validateField(lead.Primary_Contact_Title__c, 'Primary Contact Title', missingFields);
        validateField(lead.How_Did_You_Hear_About_FFC__c, 'How Did You Hear About FFC', missingFields);
        validateField(lead.Does_Your_Company_Install_the_Products__c, 'Does Your Company Install the Products', missingFields);
        validateField(lead.States_Doing_Business_In__c, 'States Doing Business In', missingFields);
        validateField(lead.Manufacturer_Brand_LIST__c, 'Manufacturer Brand', missingFields);
        validateField(lead.Number_of_Sales_Mo__c, 'Number of Sales Per Month', missingFields);
        validateField(lead.What_Other_Products_Do_You_Sell__c, 'What Other Products Do You Sell', missingFields);
        validateField(lead.Ave_Size_Sale__c, 'Average Size Sale', missingFields);
        
        // Validate owner fields based on Number_of_Owners__c
        if(lead.Number_of_Owners__c != null) {
            Integer numOwners = lead.Number_of_Owners__c.intValue();
            
            // Validate owners dynamically
            for(Integer i = 1; i <= numOwners && i <= 4; i++) {
                validateOwnerFields(lead, i, missingFields);
            }
        }
        
        // Return error message if any fields are missing
        return missingFields.isEmpty() ? '' : 'The following required fields are missing: ' + String.join(missingFields, ', ');
    }
    
    /**
     * @description Helper method to validate a single field
     * @param fieldValue The value to check
     * @param fieldLabel The user-friendly label for error message
     * @param missingFields List to add missing field names to
     */
    private static void validateField(Object fieldValue, String fieldLabel, List<String> missingFields) {
        if(fieldValue == null || (fieldValue instanceof String && String.isBlank((String)fieldValue))) {
            missingFields.add(fieldLabel);
        }
    }
    
    /**
     * @description Validate all required fields for a specific owner
     * @param lead Lead record
     * @param ownerNum Owner number (1-4)
     * @param missingFields List to add missing field names to
     */
    private static void validateOwnerFields(Lead lead, Integer ownerNum, List<String> missingFields) {
        String prefix = 'Owner_' + ownerNum + '_';
        String label = 'Owner ' + ownerNum + ' ';
        
        // Get field values dynamically
        validateField(lead.get(prefix + 'First_Name__c'), label + 'First Name', missingFields);
        validateField(lead.get(prefix + 'Last_Name__c'), label + 'Last Name', missingFields);
        validateField(lead.get(prefix + 'Email__c'), label + 'Email', missingFields);
        validateField(lead.get(prefix + 'Phone_Number__c'), label + 'Phone Number', missingFields);
        validateField(lead.get(prefix + 'DOB__c'), label + 'Date of Birth', missingFields);
        validateField(lead.get(prefix + 'SSN__c'), label + 'SSN', missingFields);
        validateField(lead.get(prefix + 'Percent_of_Ownership__c'), label + 'Percent of Ownership', missingFields);
        validateField(lead.get(prefix + 'Residential_Address_Line_1__c'), label + 'Residential Address', missingFields);
        validateField(lead.get(prefix + 'Residential_City__c'), label + 'Residential City', missingFields);
        validateField(lead.get(prefix + 'Residential_State__c'), label + 'Residential State', missingFields);
        validateField(lead.get(prefix + 'Residential_Zip_Code__c'), label + 'Residential Zip Code', missingFields);
    }
    
    /**
     * @description Build JSON payload for Lead creation in FFC Org
     * @param lead Lead record
     * @return JSON string
     */
    private static String buildLeadPayload(Lead lead) {
        Map<String, Object> payload = new Map<String, Object>();
        
        // Standard Lead fields
        addFieldToPayload(payload, 'Company', lead.Company);
        addFieldToPayload(payload, 'FirstName', lead.FirstName);
        addFieldToPayload(payload, 'LastName', lead.LastName);
        addFieldToPayload(payload, 'Title', lead.Title);
        addFieldToPayload(payload, 'Email', lead.Email);
        addFieldToPayload(payload, 'Phone', lead.Phone);
        addFieldToPayload(payload, 'Website', lead.Website);
        addFieldToPayload(payload, 'Street', lead.Street);
        addFieldToPayload(payload, 'City', lead.City);
        addFieldToPayload(payload, 'State', lead.State);
        addFieldToPayload(payload, 'PostalCode', lead.PostalCode);
        addFieldToPayload(payload, 'Country', lead.Country, 'United States');
        
        // Custom fields
        addFieldToPayload(payload, 'Type__c', lead.Type__c);
        addFieldToPayload(payload, 'Business_Structure__c', lead.Business_Structure__c);
        addFieldToPayload(payload, 'Corporate_Name__c', lead.Corporate_Name__c);
        addFieldToPayload(payload, 'Number_of_Owners__c', lead.Number_of_Owners__c);
        addFieldToPayload(payload, 'Number_of_Financed_Sales_Mo__c', lead.Number_of_Financed_Sales_Mo__c);
        addFieldToPayload(payload, 'What_Other_Products_Do_You_Sell__c', lead.What_Other_Products_Do_You_Sell__c);
        addFieldToPayload(payload, 'Year_Company_Started__c', lead.Year_Company_Started__c);
        addFieldToPayload(payload, 'Main_Company_Phone_Number__c', lead.Main_Company_Phone_Number__c);
        addFieldToPayload(payload, 'Landline_or_Mobile__c', lead.Landline_or_Mobile__c);
        addFieldToPayload(payload, 'Company_Email__c', lead.Company_Email__c);
        addFieldToPayload(payload, 'States_Doing_Business_In__c', lead.States_Doing_Business_In__c);
        addFieldToPayload(payload, 'Ave_Size_Sale__c', lead.Ave_Size_Sale__c);
        addFieldToPayload(payload, 'Number_of_Sales_Mo__c', lead.Number_of_Sales_Mo__c);
        addFieldToPayload(payload, 'Manufacturer_Brand_LIST__c', lead.Manufacturer_Brand_LIST__c);
        addFieldToPayload(payload, 'Primary_Contact_First_Name__c', lead.Primary_Contact_First_Name__c);
        addFieldToPayload(payload, 'Primary_Contact_Last_Name__c', lead.Primary_Contact_Last_Name__c);
        addFieldToPayload(payload, 'Primary_Contact_Title__c', lead.Primary_Contact_Title__c);
        addFieldToPayload(payload, 'How_Did_You_Hear_About_FFC__c', lead.How_Did_You_Hear_About_FFC__c);
        addFieldToPayload(payload, 'Does_Your_Company_Install_the_Products__c', lead.Does_Your_Company_Install_the_Products__c);
        addFieldToPayload(payload, 'Who_Installs_Your_Products__c', lead.Who_Installs_Your_Products__c);

        // Integration fields - Only add if valid
      
        addFieldToPayload(payload, 'Integrator_Auth_Key__c', lead.Integrator_Auth_Key__c);
        addFieldToPayload(payload, 'External_Id__c', lead.Id); // Store Partner Lead ID
        
        // Owner 1 fields
        addFieldToPayload(payload, 'Owner_1_First_Name__c', lead.Owner_1_First_Name__c);
        addFieldToPayload(payload, 'Owner_1_Last_Name__c', lead.Owner_1_Last_Name__c);
        addFieldToPayload(payload, 'Owner_1_Email__c', lead.Owner_1_Email__c);
        addFieldToPayload(payload, 'Owner_1_Phone_Number__c', lead.Owner_1_Phone_Number__c);
        addFieldToPayload(payload, 'Owner_1_DOB__c', lead.Owner_1_DOB__c);
        addFieldToPayload(payload, 'Owner_1_SSN__c', lead.Owner_1_SSN__c);
        addFieldToPayload(payload, 'Owner_1_Percent_of_Ownership__c', lead.Owner_1_Percent_of_Ownership__c);
        addFieldToPayload(payload, 'Owner_1_Residential_Address_Line_1__c', lead.Owner_1_Residential_Address_Line_1__c);
        addFieldToPayload(payload, 'Owner_1_Residential_City__c', lead.Owner_1_Residential_City__c);
        addFieldToPayload(payload, 'Owner_1_Residential_State__c', lead.Owner_1_Residential_State__c);
        addFieldToPayload(payload, 'Owner_1_Residential_Zip_Code__c', lead.Owner_1_Residential_Zip_Code__c);
        
        // Owner 2 fields
        addFieldToPayload(payload, 'Owner_2_First_Name__c', lead.Owner_2_First_Name__c);
        addFieldToPayload(payload, 'Owner_2_Last_Name__c', lead.Owner_2_Last_Name__c);
        addFieldToPayload(payload, 'Owner_2_Email__c', lead.Owner_2_Email__c);
        addFieldToPayload(payload, 'Owner_2_Phone_Number__c', lead.Owner_2_Phone_Number__c);
        addFieldToPayload(payload, 'Owner_2_DOB__c', lead.Owner_2_DOB__c);
        addFieldToPayload(payload, 'Owner_2_SSN__c', lead.Owner_2_SSN__c);
        addFieldToPayload(payload, 'Owner_2_Percent_of_Ownership__c', lead.Owner_2_Percent_of_Ownership__c);
        addFieldToPayload(payload, 'Owner_2_Residential_Address_Line_1__c', lead.Owner_2_Residential_Address_Line_1__c);
        addFieldToPayload(payload, 'Owner_2_Residential_City__c', lead.Owner_2_Residential_City__c);
        addFieldToPayload(payload, 'Owner_2_Residential_State__c', lead.Owner_2_Residential_State__c);
        addFieldToPayload(payload, 'Owner_2_Residential_Zip_Code__c', lead.Owner_2_Residential_Zip_Code__c);
        
        // Owner 3 fields
        addFieldToPayload(payload, 'Owner_3_First_Name__c', lead.Owner_3_First_Name__c);
        addFieldToPayload(payload, 'Owner_3_Last_Name__c', lead.Owner_3_Last_Name__c);
        addFieldToPayload(payload, 'Owner_3_Email__c', lead.Owner_3_Email__c);
        addFieldToPayload(payload, 'Owner_3_Phone_Number__c', lead.Owner_3_Phone_Number__c);
        addFieldToPayload(payload, 'Owner_3_DOB__c', lead.Owner_3_DOB__c);
        addFieldToPayload(payload, 'Owner_3_SSN__c', lead.Owner_3_SSN__c);
        addFieldToPayload(payload, 'Owner_3_Percent_of_Ownership__c', lead.Owner_3_Percent_of_Ownership__c);
        addFieldToPayload(payload, 'Owner_3_Residential_Address_Line_1__c', lead.Owner_3_Residential_Address_Line_1__c);
        addFieldToPayload(payload, 'Owner_3_Residential_City__c', lead.Owner_3_Residential_City__c);
        addFieldToPayload(payload, 'Owner_3_Residential_State__c', lead.Owner_3_Residential_State__c);
        addFieldToPayload(payload, 'Owner_3_Residential_Zip_Code__c', lead.Owner_3_Residential_Zip_Code__c);
        
        // Owner 4 fields
        addFieldToPayload(payload, 'Owner_4_First_Name__c', lead.Owner_4_First_Name__c);
        addFieldToPayload(payload, 'Owner_4_Last_Name__c', lead.Owner_4_Last_Name__c);
        addFieldToPayload(payload, 'Owner_4_Email__c', lead.Owner_4_Email__c);
        addFieldToPayload(payload, 'Owner_4_Phone_Number__c', lead.Owner_4_Phone_Number__c);
        addFieldToPayload(payload, 'Owner_4_DOB__c', lead.Owner_4_DOB__c);
        addFieldToPayload(payload, 'Owner_4_SSN__c', lead.Owner_4_SSN__c);
        addFieldToPayload(payload, 'Owner_4_Percent_of_Ownership__c', lead.Owner_4_Percent_of_Ownership__c);
        addFieldToPayload(payload, 'Owner_4_Residential_Address_Line_1__c', lead.Owner_4_Residential_Address_Line_1__c);
        addFieldToPayload(payload, 'Owner_4_Residential_City__c', lead.Owner_4_Residential_City__c);
        addFieldToPayload(payload, 'Owner_4_Residential_State__c', lead.Owner_4_Residential_State__c);
        addFieldToPayload(payload, 'Owner_4_Residential_Zip_Code__c', lead.Owner_4_Residential_Zip_Code__c);
        
        return JSON.serialize(payload);
    }
    
    /**
     * @description Helper method to add field to payload only if not null
     */
    private static void addFieldToPayload(Map<String, Object> payload, String fieldName, Object fieldValue) {
        if(fieldValue != null && String.valueOf(fieldValue) != '') {
            payload.put(fieldName, fieldValue);
        }
    }
    
    /**
     * @description Helper method with default value
     */
    private static void addFieldToPayload(Map<String, Object> payload, String fieldName, Object fieldValue, Object defaultValue) {
        if(fieldValue != null && String.valueOf(fieldValue) != '') {
            payload.put(fieldName, fieldValue);
        } else if(defaultValue != null) {
            payload.put(fieldName, defaultValue);
        }
    }
    
    /**
     * @description Parse error message from FFC Org response
     */
    private static String parseErrorMessage(String errorBody) {
        try {
            List<Object> errors = (List<Object>) JSON.deserializeUntyped(errorBody);
            if(errors != null && !errors.isEmpty()) {
                Map<String, Object> firstError = (Map<String, Object>) errors[0];
                String message = (String) firstError.get('message');
                String errorCode = (String) firstError.get('errorCode');
                return message + ' (Code: ' + errorCode + ')';
            }
        } catch (Exception e) {
            return errorBody;
        }
        return 'Unknown error occurred';
    }
}
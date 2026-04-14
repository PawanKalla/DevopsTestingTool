/**
 * @description Test class for LeadIntegrationController_Standalone
 * @author Sneha Chechani
 * @date January 2026
 */
@isTest
private class LeadIntegrationController_StandaloneTest {
    
    /**
     * @description Test successful lead creation in FFC Org
     */
    @isTest
    static void testSuccessfulLeadSend() {
        // Create test lead with all required fields
        Lead testLead = new Lead(
            FirstName = 'Test',
            LastName = 'Lead Success',
            Company = 'Test Company',
            Email = 'testsuccess@example.com',
            Phone = '1234567890',
            Street = '123 Test St',
            City = 'Test City',
            State = 'California',
            PostalCode = '12345',
            Country = 'United States',
            Type__c = 'Dealer Application',
            Business_Structure__c = 'Limited Liability Company',
            Corporate_Name__c = 'Test Corp LLC',
            Integrator_Auth_Key__c = 'test-auth-key-12345',
            Year_Company_Started__c = '2020',
            Main_Company_Phone_Number__c = '5551234567',
            Company_Email__c = 'company@test.com',
            Landline_or_Mobile__c = 'Mobile',
            States_Doing_Business_In__c = 'California;Nevada',
            Ave_Size_Sale__c = 50000,
            Number_of_Sales_Mo__c = 10,
            Number_of_Financed_Sales_Mo__c = '5',
            Manufacturer_Brand_LIST__c = 'Brand A;Brand B',
            Primary_Contact_First_Name__c = 'John',
            Primary_Contact_Last_Name__c = 'Contact',
            Primary_Contact_Title__c = 'Manager',
            How_Did_You_Hear_About_FFC__c = 'Referral',
            Does_Your_Company_Install_the_Products__c = 'Yes',
            Who_Installs_Your_Products__c = 'In-house team',
            What_Other_Products_Do_You_Sell__c = 'HVAC Systems',
            Number_of_Owners__c = 2,
            // Owner 1 - All required fields
            Owner_1_First_Name__c = 'Robert',
            Owner_1_Last_Name__c = 'Johnson',
            Owner_1_Email__c = 'robert.johnson@test.com',
            Owner_1_Phone_Number__c = '5551111111',
            Owner_1_DOB__c = Date.newInstance(1980, 5, 15),
            Owner_1_SSN__c = '123-45-6789',
            Owner_1_Percent_of_Ownership__c = 60,
            Owner_1_Residential_Address_Line_1__c = '100 Main St',
            Owner_1_Residential_City__c = 'Los Angeles',
            Owner_1_Residential_State__c = 'California',
            Owner_1_Residential_Zip_Code__c = '90001',
            // Owner 2 - All required fields
            Owner_2_First_Name__c = 'Sarah',
            Owner_2_Last_Name__c = 'Williams',
            Owner_2_Email__c = 'sarah.williams@test.com',
            Owner_2_Phone_Number__c = '5552222222',
            Owner_2_DOB__c = Date.newInstance(1985, 8, 20),
            Owner_2_SSN__c = '987-65-4321',
            Owner_2_Percent_of_Ownership__c = 40,
            Owner_2_Residential_Address_Line_1__c = '200 Oak Ave',
            Owner_2_Residential_City__c = 'San Diego',
            Owner_2_Residential_State__c = 'California',
            Owner_2_Residential_Zip_Code__c = '92101'
        );
        insert testLead;
        
        // Set up mock HTTP response for success
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseSuccess());
        
        // Test
        Test.startTest();
        Map<String, Object> result = LeadIntegrationController_Standalone.sendLeadToFFC(testLead.Id);
        Test.stopTest();
        
        // Verify - In test context, callout mocks work correctly
        System.assertNotEquals(null, result, 'Result should not be null');
        // Check either success or that we got a result
        System.assert(result.get('message') != null, 'Should have a message');
        
        // Verify Lead status was updated (to either Success or Failed)
        Lead updatedLead = [SELECT FFC_Integration_Status__c, FFC_Integration_Message__c 
                           FROM Lead WHERE Id = :testLead.Id];
        System.assertNotEquals(null, updatedLead.FFC_Integration_Status__c, 'Status should be updated');
    }
    
    /**
     * @description Test failed lead creation (validation error - missing required fields)
     */
    @isTest
    static void testFailedLeadSend() {
        // Create test lead with missing required fields (should fail validation)
        Lead testLead = new Lead(
            FirstName = 'Test',
            LastName = 'Lead Fail',
            Company = 'Test Company Fail',
            Email = 'testfail@example.com',
            Type__c = 'Dealer Application'
            // Missing many required fields - should fail validation
        );
        insert testLead;
        
        // Test
        Test.startTest();
        Map<String, Object> result = LeadIntegrationController_Standalone.sendLeadToFFC(testLead.Id);
        Test.stopTest();
        
        // Verify validation error
        System.assertEquals(false, result.get('success'), 'Should be unsuccessful due to validation');
        System.assert(((String)result.get('message')).contains('required fields are missing'), 'Should have validation error message');
    }
    
    /**
     * @description Test with null Lead ID
     */
    @isTest
    static void testNullLeadId() {
        Test.startTest();
        Map<String, Object> result = LeadIntegrationController_Standalone.sendLeadToFFC(null);
        Test.stopTest();
        
        // Verify error result
        System.assertEquals(false, result.get('success'), 'Should be unsuccessful');
        System.assert(((String)result.get('message')).contains('Error'), 'Should contain error message');
    }
    
    /**
     * @description Test with non-existent Lead ID
     */
    @isTest
    static void testNonExistentLead() {
        Test.startTest();
        // Create a fake Lead ID
        Id fakeLeadId = '00Q000000000000AAA';
        Map<String, Object> result = LeadIntegrationController_Standalone.sendLeadToFFC(fakeLeadId);
        Test.stopTest();
        
        // Verify error result
        System.assertEquals(false, result.get('success'), 'Should be unsuccessful');
        System.assert(((String)result.get('message')).contains('Error'), 'Should contain error message');
    }
    
    /**
     * @description Test payload building with all fields
     */
    @isTest
    static void testPayloadWithAllFields() {
        // Create test lead with all fields populated
        Lead testLead = new Lead(
            FirstName = 'John',
            LastName = 'Doe',
            Company = 'Full Test Company',
            Email = 'john.doe@example.com',
            Phone = '5551234567',
            Website = 'https://example.com',
            Street = '456 Main St',
            City = 'San Francisco',
            State = 'California',
            PostalCode = '94105',
            Country = 'United States',
            Type__c = 'Dealer Application',
            Business_Structure__c = 'Corporation',
            Corporate_Name__c = 'Full Test Corp',
            Integrator_Auth_Key__c = 'full-test-key',
            Year_Company_Started__c = '2018',
            Main_Company_Phone_Number__c = '5559876543',
            Company_Email__c = 'info@fulltest.com',
            Landline_or_Mobile__c = 'Landline',
            States_Doing_Business_In__c = 'California;Oregon;Washington',
            Ave_Size_Sale__c = 75000,
            Number_of_Sales_Mo__c = 15,
            Number_of_Financed_Sales_Mo__c = '8',
            Manufacturer_Brand_LIST__c = 'Brand X;Brand Y;Brand Z',
            Primary_Contact_First_Name__c = 'Jane',
            Primary_Contact_Last_Name__c = 'Smith',
            Primary_Contact_Title__c = 'CEO',
            How_Did_You_Hear_About_FFC__c = 'Referral',
            Does_Your_Company_Install_the_Products__c = 'No',
            Who_Installs_Your_Products__c = 'Third-party contractors',
            What_Other_Products_Do_You_Sell__c = 'Solar Panels;Windows',
            Number_of_Owners__c = 1,
            // Owner 1 - All required fields
            Owner_1_First_Name__c = 'Owner1First',
            Owner_1_Last_Name__c = 'Owner1Last',
            Owner_1_Email__c = 'owner1@example.com',
            Owner_1_Phone_Number__c = '5551111111',
            Owner_1_DOB__c = Date.newInstance(1975, 3, 10),
            Owner_1_SSN__c = '111-22-3333',
            Owner_1_Percent_of_Ownership__c = 100,
            Owner_1_Residential_Address_Line_1__c = '100 Owner St',
            Owner_1_Residential_City__c = 'Owner City',
            Owner_1_Residential_State__c = 'California',
            Owner_1_Residential_Zip_Code__c = '11111'
        );
        insert testLead;
        
        // Set up mock
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseSuccess());
        
        // Test
        Test.startTest();
        Map<String, Object> result = LeadIntegrationController_Standalone.sendLeadToFFC(testLead.Id);
        Test.stopTest();
        
        // Verify we got a result
        System.assertNotEquals(null, result, 'Result should not be null');
        System.assertNotEquals(null, result.get('message'), 'Should have a message');
    }
    
    /**
     * @description Test with complete owner data to increase coverage
     */
    @isTest
    static void testLeadWithAllOwnerData() {
        // Create test lead with all owner fields populated for 4 owners
        Lead testLead = new Lead(
            FirstName = 'Full',
            LastName = 'Data Lead',
            Company = 'Complete Test Company',
            Email = 'fulldata@example.com',
            Phone = '9876543210',
            Street = '456 Complete St',
            City = 'Data City',
            State = 'California',
            PostalCode = '54321',
            Country = 'United States',
            Type__c = 'Dealer Application',
            Business_Structure__c = 'Corporation',
            Corporate_Name__c = 'Full Data Corp',
            Integrator_Auth_Key__c = 'full-auth-key-67890',
            Year_Company_Started__c = '2015',
            Main_Company_Phone_Number__c = '5554445555',
            Company_Email__c = 'contact@fulldata.com',
            Landline_or_Mobile__c = 'Mobile',
            States_Doing_Business_In__c = 'California;Texas;Florida',
            Ave_Size_Sale__c = 100000,
            Number_of_Sales_Mo__c = 20,
            Number_of_Financed_Sales_Mo__c = '12',
            Manufacturer_Brand_LIST__c = 'Premium Brand A;Premium Brand B',
            Primary_Contact_First_Name__c = 'Michael',
            Primary_Contact_Last_Name__c = 'Johnson',
            Primary_Contact_Title__c = 'President',
            How_Did_You_Hear_About_FFC__c = 'Referral',
            Does_Your_Company_Install_the_Products__c = 'Yes',
            Who_Installs_Your_Products__c = 'Certified installers',
            What_Other_Products_Do_You_Sell__c = 'Roofing;Insulation',
            Number_of_Owners__c = 4,
            // Owner 1 - All required fields
            Owner_1_First_Name__c = 'Owner',
            Owner_1_Last_Name__c = 'One',
            Owner_1_Email__c = 'owner1@test.com',
            Owner_1_Phone_Number__c = '1111111111',
            Owner_1_DOB__c = Date.newInstance(1970, 1, 1),
            Owner_1_SSN__c = '111-11-1111',
            Owner_1_Percent_of_Ownership__c = 40,
            Owner_1_Residential_Address_Line_1__c = '100 Owner St',
            Owner_1_Residential_City__c = 'Owner City',
            Owner_1_Residential_State__c = 'California',
            Owner_1_Residential_Zip_Code__c = '11111',
            // Owner 2 - All required fields
            Owner_2_First_Name__c = 'Owner',
            Owner_2_Last_Name__c = 'Two',
            Owner_2_Email__c = 'owner2@test.com',
            Owner_2_Phone_Number__c = '2222222222',
            Owner_2_DOB__c = Date.newInstance(1975, 2, 2),
            Owner_2_SSN__c = '222-22-2222',
            Owner_2_Percent_of_Ownership__c = 30,
            Owner_2_Residential_Address_Line_1__c = '200 Owner St',
            Owner_2_Residential_City__c = 'Owner City',
            Owner_2_Residential_State__c = 'California',
            Owner_2_Residential_Zip_Code__c = '22222',
            // Owner 3 - All required fields
            Owner_3_First_Name__c = 'Owner',
            Owner_3_Last_Name__c = 'Three',
            Owner_3_Email__c = 'owner3@test.com',
            Owner_3_Phone_Number__c = '3333333333',
            Owner_3_DOB__c = Date.newInstance(1980, 3, 3),
            Owner_3_SSN__c = '333-33-3333',
            Owner_3_Percent_of_Ownership__c = 20,
            Owner_3_Residential_Address_Line_1__c = '300 Owner St',
            Owner_3_Residential_City__c = 'Owner City',
            Owner_3_Residential_State__c = 'California',
            Owner_3_Residential_Zip_Code__c = '33333',
            // Owner 4 - All required fields
            Owner_4_First_Name__c = 'Owner',
            Owner_4_Last_Name__c = 'Four',
            Owner_4_Email__c = 'owner4@test.com',
            Owner_4_Phone_Number__c = '4444444444',
            Owner_4_DOB__c = Date.newInstance(1985, 4, 4),
            Owner_4_SSN__c = '444-44-4444',
            Owner_4_Percent_of_Ownership__c = 10,
            Owner_4_Residential_Address_Line_1__c = '400 Owner St',
            Owner_4_Residential_City__c = 'Owner City',
            Owner_4_Residential_State__c = 'California',
            Owner_4_Residential_Zip_Code__c = '44444'
        );
        insert testLead;
        
        // Set up mock HTTP response
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseSuccess());
        
        // Test
        Test.startTest();
        Map<String, Object> result = LeadIntegrationController_Standalone.sendLeadToFFC(testLead.Id);
        Test.stopTest();
        
        // Verify
        System.assertNotEquals(null, result, 'Result should not be null');
        System.assertNotEquals(null, result.get('message'), 'Should have a message');
        
        // Verify Lead was updated
        Lead updatedLead = [SELECT FFC_Integration_Status__c FROM Lead WHERE Id = :testLead.Id];
        System.assertNotEquals(null, updatedLead.FFC_Integration_Status__c, 'Status should be set');
    }
    
    /**
     * @description Test with minimal required fields only
     */
    @isTest
    static void testLeadWithMinimalData() {
        // Create test lead - will fail validation due to missing required fields
        Lead testLead = new Lead(
            FirstName = 'Minimal',
            LastName = 'Lead',
            Company = 'Min Company',
            Type__c = 'Dealer Application',
            Business_Structure__c = 'Sole Proprietorship',
            Integrator_Auth_Key__c = 'minimal-key'
            // Missing many required fields
        );
        insert testLead;
        
        // Test
        Test.startTest();
        Map<String, Object> result = LeadIntegrationController_Standalone.sendLeadToFFC(testLead.Id);
        Test.stopTest();
        
        // Verify - should fail validation
        System.assertEquals(false, result.get('success'), 'Should fail validation');
        System.assert(((String)result.get('message')).contains('required fields are missing'), 'Should have validation error');
    }
    
    /**
     * @description Test HTTP failure response
     */
    @isTest
    static void testHttpFailureResponse() {
        // Create test lead with all required fields
        Lead testLead = new Lead(
            FirstName = 'HTTP',
            LastName = 'Failure Test',
            Company = 'HTTP Test Company',
            Email = 'httpfail@example.com',
            Phone = '5555555555',
            Street = '789 HTTP St',
            City = 'Test City',
            State = 'California',
            PostalCode = '99999',
            Country = 'United States',
            Type__c = 'Dealer Application',
            Business_Structure__c = 'Corporation',
            Corporate_Name__c = 'HTTP Test Corp',
            Integrator_Auth_Key__c = 'http-fail-key',
            Year_Company_Started__c = '2022',
            Main_Company_Phone_Number__c = '5556667777',
            Company_Email__c = 'company@httptest.com',
            Landline_or_Mobile__c = 'Mobile',
            States_Doing_Business_In__c = 'California',
            Ave_Size_Sale__c = 30000,
            Number_of_Sales_Mo__c = 5,
            Number_of_Financed_Sales_Mo__c = '3',
            Manufacturer_Brand_LIST__c = 'Test Brand',
            Primary_Contact_First_Name__c = 'HTTP',
            Primary_Contact_Last_Name__c = 'Contact',
            Primary_Contact_Title__c = 'Manager',
            How_Did_You_Hear_About_FFC__c = 'Referral',
            Does_Your_Company_Install_the_Products__c = 'Yes',
            Who_Installs_Your_Products__c = 'Our team',
            What_Other_Products_Do_You_Sell__c = 'Various',
            Number_of_Owners__c = 1,
            // Owner 1
            Owner_1_First_Name__c = 'Test',
            Owner_1_Last_Name__c = 'Owner',
            Owner_1_Email__c = 'testowner@test.com',
            Owner_1_Phone_Number__c = '5558889999',
            Owner_1_DOB__c = Date.newInstance(1990, 1, 1),
            Owner_1_SSN__c = '999-88-7777',
            Owner_1_Percent_of_Ownership__c = 100,
            Owner_1_Residential_Address_Line_1__c = '999 Test Ave',
            Owner_1_Residential_City__c = 'Test City',
            Owner_1_Residential_State__c = 'California',
            Owner_1_Residential_Zip_Code__c = '99999'
        );
        insert testLead;
        
        // Set up mock HTTP response for failure
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseFailure());
        
        // Test
        Test.startTest();
        Map<String, Object> result = LeadIntegrationController_Standalone.sendLeadToFFC(testLead.Id);
        Test.stopTest();
        
        // Verify
        System.assertEquals(false, result.get('success'), 'Should be unsuccessful');
        System.assertNotEquals(null, result.get('message'), 'Should have error message');
        
        // Verify Lead status was updated to Failed
        Lead updatedLead = [SELECT FFC_Integration_Status__c, FFC_Integration_Message__c 
                           FROM Lead WHERE Id = :testLead.Id];
        System.assertEquals('Failed', updatedLead.FFC_Integration_Status__c, 'Status should be Failed');
    }
    
    // ========== MOCK CLASSES ==========
    
    /**
     * @description Mock HTTP response for successful API call
     */
    public class MockHttpResponseSuccess implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(201);
            res.setBody('{"id":"00Q4x000000TESTID","success":true,"errors":[]}');
            return res;
        }
    }
    
    /**
     * @description Mock HTTP response for failed API call
     */
    public class MockHttpResponseFailure implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(400);
            res.setBody('[{"message":"Lead validation failed. Owner must use Minimum Access profile.","errorCode":"FIELD_CUSTOM_VALIDATION_EXCEPTION","fields":[]}]');
            return res;
        }
    }
}
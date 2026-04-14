public with sharing class VisualforcePageService {
    @AuraEnabled(cacheable=true)
    public static List<ApexPage> getVisualforcePages() {
        return [SELECT Id, Name, ApiVersion, MasterLabel, Description, CreatedDate, LastModifiedDate 
                FROM ApexPage];
    }
}
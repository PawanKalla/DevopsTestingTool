public with sharing class LeadStatusSyncService {

    public static void handleLeadEvents(List<LeadChangeEvent> events) {
        String leadid;

        System.debug('🚀 Entered handleLeadEvents');
        System.debug('📦 Total CDC Events Received: ' + events.size());

        // Collect Lead Ids from CDC
        List<String> leadIds = new List<String>();

        for (LeadChangeEvent evt : events) {

            EventBus.ChangeEventHeader header = evt.ChangeEventHeader;

            System.debug('------------------------------');
            System.debug('📌 Change Type: ' + header.changeType);
            System.debug('📌 Changed Fields: ' + header.changedFields);
            System.debug('📌 Record Ids: ' + header.recordIds);

            // Only UPDATE events
            if (header.changeType != 'UPDATE') {
                System.debug('⏭ Skipped: Not UPDATE');
                continue;
            }

            // Only when Status changes (recommended)
            /*if (header.changedFields == null ||
                !header.changedFields.contains('Status')) {
                System.debug('⏭ Skipped: Status not changed');
                continue;
            }*/
            
            leadid = header.recordIds[0];
            System.debug('leadid'+ leadid);

            // Add all affected Lead Ids
            if (header.recordIds != null) {
                leadIds.addAll(header.recordIds);
            }
        }

        System.debug('🆔 Lead Ids collected: ' + leadIds);

        /*if (leadIds.isEmpty()) {
            System.debug('⚠️ No Lead Ids to process');
            return;
        }*/

        // Query Lead for required fields
        Map<String, String> externalLeadIdToStatusMap = new Map<String, String>();

        for (Lead l : [
            SELECT Id, Status, External_Id__c
            FROM Lead
            WHERE Id =: leadid
            AND External_Id__c != NULL
        ]) {
            System.debug('------------------------------');
            System.debug('🆔 Lead Id: ' + l.Id);
            System.debug('🔑 External Lead Id: ' + l.External_Id__c);
            System.debug('📤 Status: ' + l.Status);

            externalLeadIdToStatusMap.put(l.External_Id__c, l.Status);
        }

        System.debug('📊 Total Qualified Records: ' + externalLeadIdToStatusMap.size());

        if (!externalLeadIdToStatusMap.isEmpty()) {
            System.debug('🚚 Invoking future callout');
            sendStatusUpdateAsync(JSON.serialize(externalLeadIdToStatusMap));
        } else {
            System.debug('⚠️ No valid records to send');
        }
    }

    @future(callout=true)
    private static void sendStatusUpdateAsync(String payloadJson) {

        System.debug('🚀 Entered sendStatusUpdateAsync');
        System.debug('📨 Payload JSON: ' + payloadJson);

        // Map<External SF Lead Id, Status>
        Map<String, Object> externalLeadIdToStatusMap =
            (Map<String, Object>) JSON.deserializeUntyped(payloadJson);

        Http http = new Http();

        for (String externalLeadId : externalLeadIdToStatusMap.keySet()) {

            System.debug('------------------------------');
            System.debug('🔗 Updating External Lead Id: ' + externalLeadId);

            HttpRequest req = new HttpRequest();

            String endpoint =
                'callout:Partner_Creds' +
                '/services/data/v59.0/sobjects/Lead/' +
                externalLeadId;

            System.debug('🌐 Endpoint: ' + endpoint);

            req.setEndpoint(endpoint);
            req.setMethod('PATCH');
            req.setHeader('Content-Type', 'application/json');

            Map<String, Object> body = new Map<String, Object>{
                'Status' => externalLeadIdToStatusMap.get(externalLeadId),
                'Synced_From_Partner__c' => true
            };

            String requestBody = JSON.serialize(body);
            System.debug('📤 Request Body: ' + requestBody);

            req.setBody(requestBody);

            try {
                HttpResponse res = http.send(req);

                System.debug('📥 Status Code: ' + res.getStatusCode());
                System.debug('📥 Response Body: ' + res.getBody());

                if (res.getStatusCode() >= 300) {
                    System.debug('❌ Status Sync Failed for Lead Id: ' + externalLeadId);
                } else {
                    System.debug('✅ Status Sync Success for Lead Id: ' + externalLeadId);
                }

            } catch (Exception e) {
                System.debug('🔥 Callout Exception');
                System.debug('🔥 Message: ' + e.getMessage());
                System.debug('🔥 StackTrace: ' + e.getStackTraceString());
            }
        }

        System.debug('🏁 Finished sendStatusUpdateAsync');
    }
}
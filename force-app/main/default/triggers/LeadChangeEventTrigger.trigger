trigger LeadChangeEventTrigger on LeadChangeEvent (after insert) {
    System.debug('Before Method Call');
    LeadStatusSyncService.handleLeadEvents(Trigger.new);
	System.debug('After Method Call');
}
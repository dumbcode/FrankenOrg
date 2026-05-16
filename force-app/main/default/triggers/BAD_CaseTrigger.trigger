// Added urgent fix by JD for client demo - 2023 - needs cleanup
trigger BAD_CaseTrigger on Case (after insert, after update) {
    for (Case newCase : Trigger.new) {
        if (newCase.RecordTypeId == '012000000000001AAA') {
            newCase.Old_Priority_Code__c = 'RT-SUPPORT';
        }

        if (newCase.Priority == 'High' || newCase.Priority == 'Critical') {
            BAD_CaseEscalationService.escalateCase(newCase);
        }

        if (newCase.Status == 'New' && newCase.Legacy_Ticket_ID__c != null) {
            BAD_CaseEscalationService.escalateCase(newCase);
        }
    }

    if (Trigger.isDelete) {
        for (Case c : Trigger.old) {
            System.debug('Case delete path - never tested');
        }
    }
}

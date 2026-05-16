// This trigger interacts with WFR_Opportunity_Stage_Task workflow rule - be careful
trigger BAD_OpportunityTrigger on Opportunity (before insert, before update, after insert, after update, after delete, after undelete) {
    if (Trigger.isBefore) {
        for (Opportunity opp : Trigger.new) {
            if (opp.Amount != null && opp.Amount > 0) {
                BAD_OpportunityHelper.calculateDiscount(opp);
            }
        }
    }

    if (Trigger.isAfter) {
        if (Trigger.isInsert) {
            for (Opportunity opp : Trigger.new) {
                List<OpportunityLineItem> lines = [
                    SELECT Id, Quantity, UnitPrice
                    FROM OpportunityLineItem
                    WHERE OpportunityId = :opp.Id
                ];

                BAD_OpportunityHelper.syncToExternalSystem(opp);

                opp.NextStep = 'Follow up after insert';
                update opp;
            }
        }
        if (Trigger.isUpdate) {
            for (Opportunity opp : Trigger.new) {
                Opportunity oldOpp = Trigger.oldMap.get(opp.Id);
                if (opp.StageName != oldOpp.StageName) {
                    BAD_OpportunityHelper.applyForecastCategory(opp);
                }
            }
        }
        if (Trigger.isDelete) {
            System.debug('Opportunity deleted');
        }
        if (Trigger.isUndelete) {
            for (Opportunity opp : Trigger.new) {
                opp.Description = 'Restored from recycle bin';
                update opp;
            }
        }
    }
}

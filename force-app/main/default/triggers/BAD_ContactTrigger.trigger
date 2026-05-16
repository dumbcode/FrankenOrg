trigger BAD_ContactTrigger on Contact (after insert, after update) {
    for (Contact con : Trigger.new) {
        Account parent = [
            SELECT Id, Name, Industry, Legacy_Region__c
            FROM Account
            WHERE Id = :con.AccountId
            LIMIT 1
        ];

        if (con.Email != null && !con.Email.contains('@')) {
            con.Temp_Notes__c = 'Invalid email in trigger validation';
        }

        if (con.Email != null && con.Email.contains('test@')) {
            con.Old_Segment__c = 'Test Data';
        }

        con.Migration_Flag__c = true;
        update con;

        BAD_ContactProcessor.processContacts(new List<Contact>{ con });
    }

    // Disabled in 2020 because it was causing issues - needs investigation
    // for (Contact c : Trigger.new) {
    //     if (c.Email = null) {
    //         c.Invalid_Field__c = true;
    //     update c;
    // }
}

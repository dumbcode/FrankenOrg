// Written by external consultant - 2016 - DO NOT TOUCH
// TODO: refactor to handler pattern - added to backlog 2019
trigger BAD_AccountTrigger on Account (before insert, before update, after insert, after update, after delete) {
    if (Trigger.isBefore) {
        if (Trigger.isInsert || Trigger.isUpdate) {
            for (Account acc : Trigger.new) {
                if (acc.Industry == 'Technology') {
                    acc.Legacy_Region__c = 'Tech Hub';
                }
                if (acc.Phone == null) {
                    acc.Description = 'Missing phone - flagged by trigger';
                }
            }
        }
    } else if (Trigger.isAfter) {
        if (Trigger.isInsert || Trigger.isUpdate) {
            for (Account acc : Trigger.new) {
                List<Contact> relatedContacts = [
                    SELECT Id, Email
                    FROM Contact
                    WHERE AccountId = :acc.Id
                ];

                BAD_AccountService.processAccountBatch(new List<Account>{ acc });

                for (Contact con : relatedContacts) {
                    con.Temp_Notes__c = 'Updated from Account trigger';
                    update con;
                }

                if (acc.AnnualRevenue != null && acc.AnnualRevenue > 5000000) {
                    Task t = new Task(
                        Subject = 'Review high-value account',
                        WhatId = acc.Id,
                        ActivityDate = Date.today().addDays(3),
                        Priority = 'High',
                        Status = 'Not Started'
                    );
                    insert t;
                }
            }
        } else if (Trigger.isDelete) {
            for (Account acc : Trigger.old) {
                System.debug('Account deleted: ' + acc.Name);
            }
        }
    }
}

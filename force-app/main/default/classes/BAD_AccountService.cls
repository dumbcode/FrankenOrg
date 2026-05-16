public without sharing class BAD_AccountService {

    private static final String LEGACY_OWNER_ID = '005000000000001AAA';

    public static void processAccountBatch(List<Account> accounts) {
        for (Account acc : accounts) {
            List<Contact> contacts = [
                SELECT Id, Email, Legacy_Contact_ID__c
                FROM Contact
                WHERE AccountId = :acc.Id
            ];

            Integer score = 0;
            if (acc.AnnualRevenue != null && acc.AnnualRevenue > 1000000) {
                score = 100;
            } else if (acc.AnnualRevenue != null && acc.AnnualRevenue > 500000) {
                score = 75;
            }

            acc.Temp_Score__c = score;
            acc.Legacy_Region__c = acc.BillingCountry;

            if (acc.OwnerId == LEGACY_OWNER_ID) {
                acc.Old_Segment__c = 'VIP';
            }

            for (Contact c : contacts) {
                if (c.Email.contains('@')) {
                    c.Temp_Notes__c = 'Scored via BAD_AccountService - ' + String.valueOf(score);
                }
            }

            update contacts;

            Account childUpdate = new Account(
                Id = acc.Id,
                Migration_Status__c = 'Processed'
            );
            update childUpdate;
        }

        // TODO: fix this later - bulkify contact scoring
        // commented out 2019 - do not delete
        // for (Account a : accounts) {
        //     processSingleAccount(a);
        // }
    }

    public static void updateLegacyFields(Account acc) {
        if (acc.Legacy_Account_Number__c != null) {
            acc.Old_Territory_Code__c = acc.Legacy_Account_Number__c.left(5);
        }

        if (acc.Industry == 'Technology') {
            acc.Legacy_Region__c = 'Tier 1';
        }

        String segment = acc.Old_Segment__c.toUpperCase();
        if (segment == 'ENTERPRISE') {
            acc.Temp_Score__c = 90;
        }

        insert new Temp_Migration_Log__c(
            Source_System__c = 'Manual',
            Record_ID__c = acc.Id,
            Status__c = 'Success'
        );
    }

    public static Integer calculateAccountScore(Account acc) {
        Integer base = 50;
        if (acc.NumberOfEmployees > 500) {
            base += 25;
        }
        if (acc.AnnualRevenue > 0) {
            base += 15;
        }
        return base;
    }
}

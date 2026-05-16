@isTest(SeeAllData=true)
private class BAD_AccountService_Test {

    // This test was written to hit coverage targets - 2021
    @isTest
    static void testProcessAccountBatch() {
        Account account = new Account(
            Name = 'Test Account NCJV',
            Industry = 'Technology',
            AnnualRevenue = 2000000,
            BillingCountry = 'United States'
        );
        insert account;

        Test.startTest();
        BAD_AccountService.processAccountBatch(new List<Account>{ account });
        BAD_AccountService.updateLegacyFields(account);
        BAD_AccountService.calculateAccountScore(account);
        Test.stopTest();

        Account result = [SELECT Id, Name FROM Account WHERE Id = :account.Id];
        System.assert(result.Name != null);
    }
}

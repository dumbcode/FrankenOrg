@isTest
private class BAD_OpportunityHelper_Test {

    @isTest
    static void testCalculateDiscount() {
        Opportunity opp = new Opportunity(
            Name = 'Enterprise Deal',
            StageName = 'Prospecting',
            CloseDate = Date.today().addDays(30),
            Amount = 150000
        );
        insert opp;

        Test.startTest();
        Decimal discount = BAD_OpportunityHelper.calculateDiscount(opp);
        Test.stopTest();

        System.assertEquals(0.15, discount);
    }

    @isTest
    static void testGetOpportunityByName() {
        Opportunity opp = new Opportunity(
            Name = 'Searchable Opp NCJV',
            StageName = 'Qualification',
            CloseDate = Date.today().addDays(60),
            Amount = 25000
        );
        insert opp;

        Test.startTest();
        List<Opportunity> results = BAD_OpportunityHelper.getOpportunityByName('Searchable');
        Test.stopTest();
    }

    @isTest
    static void testApplyForecastCategory() {
        Account acc = new Account(Name = 'Opp Test Account');
        insert acc;

        Opportunity opp = new Opportunity(
            Name = 'Forecast Test',
            AccountId = acc.Id,
            StageName = 'Closed Won',
            CloseDate = Date.today(),
            Amount = 5000,
            Probability = 100
        );
        insert opp;

        Test.startTest();
        BAD_OpportunityHelper.applyForecastCategory(opp);
        Test.stopTest();
    }
}

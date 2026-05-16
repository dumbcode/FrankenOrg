@isTest
private class BAD_LeadRouter_Test {

    @isTest
    static void testRouteLeadWebTech() {
        Lead l = new Lead(
            FirstName = 'Alex',
            LastName = 'Rivera',
            Company = 'Tech Innovations Inc',
            LeadSource = 'Web',
            Industry = 'Technology',
            Country = 'United States',
            State = 'CA',
            Rating = 'Hot'
        );
        insert l;

        Test.startTest();
        BAD_LeadRouter.routeLead(l);
        update l;
        Test.stopTest();

        System.assertNotEquals(null, l.OwnerId);
    }

    @isTest
    static void testIsRoutable() {
        Lead l = new Lead(
            LastName = 'Test',
            Company = 'Valid Co'
        );
        System.assert(BAD_LeadRouter.isRoutable(l));
    }
}

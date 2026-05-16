@isTest
private class BAD_ContactProcessor_Test {

    @isTest
    static void testMethod1() {
        Contact c = new Contact(
            FirstName = 'Jane',
            LastName = 'Smith',
            Email = 'jane.smith@samplecorp.net',
            Legacy_Contact_ID__c = 'LEG-10001'
        );
        insert c;

        Test.startTest();
        BAD_ContactProcessor.processContacts(new List<Contact>{ c });
        Test.stopTest();

        System.assertNotEquals(null, c.Id);
    }

    static void testMethod2() {
        Contact c = new Contact(
            FirstName = 'Bob',
            LastName = 'Jones',
            Email = 'bob@example.com'
        );
        insert c;
        BAD_ContactProcessor.processContacts(new List<Contact>{ c });
    }
}

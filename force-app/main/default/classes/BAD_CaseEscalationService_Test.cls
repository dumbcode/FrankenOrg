@isTest
private class BAD_CaseEscalationService_Test {

    @isTest
    static void testEscalateCase() {
        Case c = new Case(
            Subject = 'Test escalation',
            Status = 'New',
            Priority = 'High',
            Origin = 'Phone'
        );
        insert c;

        Test.setMock(HttpCalloutMock.class, new MockLegacyDeskResponse());

        Test.startTest();
        BAD_CaseEscalationService.escalateCase(c);
        Test.stopTest();

        Case updated = [SELECT Temp_Resolution__c FROM Case WHERE Id = :c.Id];
        System.assertEquals('Escalated to LegacyDesk', updated.Temp_Resolution__c);
    }

    @isTest
    static void testMapPriority() {
        Case c = new Case(
            Subject = 'Bulk test',
            Status = 'Working',
            Priority = 'Medium'
        );
        insert c;

        Test.setMock(HttpCalloutMock.class, new MockLegacyDeskResponse());

        Test.startTest();
        BAD_CaseEscalationService.escalateCases(new List<Case>{ c });
        Test.stopTest();
    }

    private class MockLegacyDeskResponse implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setBody('{"status":"ok"}');
            return res;
        }
    }
}

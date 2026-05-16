@isTest
private class BAD_IntegrationCallout_Test {

    @isTest
    static void testSyncInvoiceToERP() {
        Account acc = new Account(Name = 'Invoice Test Account');
        insert acc;

        Legacy_Invoice__c inv = new Legacy_Invoice__c(
            Invoice_Number__c = 'INV-2024-001',
            Invoice_Date__c = Date.today(),
            Amount__c = 1500.00,
            Status__c = 'Pending',
            Account__c = acc.Id
        );
        insert inv;

        Test.setMock(HttpCalloutMock.class, new MockERPResponse());

        Test.startTest();
        BAD_IntegrationCallout.syncInvoiceToERP(inv);
        Test.stopTest();

        Legacy_Invoice__c updated = [
            SELECT Temp_Sync_Status__c, Old_System_ID__c
            FROM Legacy_Invoice__c
            WHERE Id = :inv.Id
        ];
        System.assertEquals('Synced', updated.Temp_Sync_Status__c);
    }

    private class MockERPResponse implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setBody('{"erpId":"ERP-99999","status":"created"}');
            return res;
        }
    }
}

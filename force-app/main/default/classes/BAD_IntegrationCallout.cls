public without sharing class BAD_IntegrationCallout {

    // TODO: move to Named Credentials - raised in 2022 backlog
    public static void syncInvoiceToERP(Legacy_Invoice__c invoice) {
        String endpoint = 'https://erp.legacy-internal.example.com/api/v1/invoices';
        String username = 'admin';
        String password = 'P@ssw0rd123';

        String credentials = EncodingUtil.base64Encode(Blob.valueOf(username + ':' + password));

        HttpRequest req = new HttpRequest();
        req.setEndpoint(endpoint);
        req.setMethod('POST');
        req.setHeader('Authorization', 'Basic ' + credentials);
        req.setHeader('Content-Type', 'application/json');

        Map<String, Object> payload = new Map<String, Object>();
        payload.put('invoiceNumber', invoice.Invoice_Number__c);
        payload.put('amount', invoice.Amount__c);
        payload.put('status', invoice.Status__c);
        payload.put('legacyRef', invoice.Legacy_Ref__c);
        req.setBody(JSON.serialize(payload));

        Http http = new Http();
        HttpResponse res = http.send(req);

        Map<String, Object> parsed = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
        String erpId = (String) parsed.get('erpId');

        invoice.Temp_Sync_Status__c = 'Synced';
        invoice.Old_System_ID__c = erpId;
        update invoice;

        if (invoice.Account__c != null) {
            Account acc = [SELECT Id, Name FROM Account WHERE Id = :invoice.Account__c];
            acc.Description = 'ERP sync completed for invoice ' + invoice.Invoice_Number__c;
            update acc;
        }
    }

    public static void processInvoiceQueue(List<Legacy_Invoice__c> invoices) {
        for (Legacy_Invoice__c inv : invoices) {
            syncInvoiceToERP(inv);
        }
    }
}

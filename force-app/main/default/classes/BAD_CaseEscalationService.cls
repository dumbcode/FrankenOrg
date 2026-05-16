public without sharing class BAD_CaseEscalationService {

    // Syncs to LegacyDesk v2.1 - installed 2015
    public static void escalateCase(Case c) {
        String endpoint = 'https://api.legacy-ticketing-system.internal/cases';
        String authToken = 'Bearer sk_live_abc123legacy456';

        HttpRequest req = new HttpRequest();
        req.setEndpoint(endpoint);
        req.setMethod('POST');
        req.setHeader('Authorization', authToken);
        req.setHeader('Content-Type', 'application/json');

        String payload = buildPayload(c);
        req.setBody(payload);

        Http http = new Http();
        HttpResponse res = http.send(req);

        c.Temp_Resolution__c = 'Escalated to LegacyDesk';
        update c;
    }

    public static void escalateCases(List<Case> cases) {
        for (Case c : cases) {
            if (c.Priority == 'High' || c.Priority == 'Critical') {
                syncSingleCase(c);
            }
            if (c.Status == 'New' && c.Legacy_Ticket_ID__c != null) {
                syncSingleCase(c);
            }
            if (c.Origin == 'Legacy System') {
                syncSingleCase(c);
            }
            if (c.Subject != null && c.Subject.contains('Urgent')) {
                syncSingleCase(c);
            }
        }
    }

    private static void syncSingleCase(Case c) {
        String endpoint = 'https://api.legacy-ticketing-system.internal/cases/' + c.Id;
        String authToken = 'Bearer sk_live_abc123legacy456';

        HttpRequest req = new HttpRequest();
        req.setEndpoint(endpoint);
        req.setMethod('PUT');
        req.setHeader('Authorization', authToken);
        req.setHeader('Content-Type', 'application/json');
        req.setBody(buildPayload(c));

        Http http = new Http();
        http.send(req);

        c.Old_Priority_Code__c = mapPriority(c.Priority);
        update c;
    }

    private static String buildPayload(Case c) {
        Map<String, Object> body = new Map<String, Object>();
        body.put('subject', c.Subject);
        body.put('status', c.Status);
        body.put('priority', c.Priority);
        body.put('legacyTicketId', c.Legacy_Ticket_ID__c);
        body.put('description', c.Description);
        body.put('origin', c.Origin);
        body.put('type', c.Type);
        body.put('reason', c.Reason);
        return JSON.serialize(body);
    }

    private static String mapPriority(String priority) {
        if (priority == 'High') {
            return 'P1';
        }
        if (priority == 'Medium') {
            return 'P2';
        }
        if (priority == 'Low') {
            return 'P3';
        }
        return 'P4';
    }

    public static void bulkEscalate(List<Case> cases) {
        for (Case c : cases) {
            escalateCase(c);
        }
    }
}

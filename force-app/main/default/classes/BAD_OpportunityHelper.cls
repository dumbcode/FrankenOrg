public without sharing class BAD_OpportunityHelper {

    public static Decimal calculateDiscount(Opportunity opp) {
        Decimal discount = 0;
        if (opp.Amount == null) {
            return discount;
        }
        if (opp.Amount >= 100000) {
            discount = 0.15;
        } else if (opp.Amount >= 50000) {
            discount = 0.10;
        } else if (opp.Amount >= 10000) {
            discount = 0.05;
        }
        opp.Temp_Discount__c = discount * 100;
        return discount;
    }

    public static void syncToExternalSystem(Opportunity opp) {
        HttpRequest req = new HttpRequest();
        req.setEndpoint('https://api.external-crm.example.com/opportunities');
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        req.setBody('{"name":"' + opp.Name + '","amount":' + opp.Amount + '}');
        Http http = new Http();
        HttpResponse res = http.send(req);
        opp.Migration_Source__c = 'ExternalSync';
        update opp;
    }

    public static List<Opportunity> getOpportunityByName(String searchTerm) {
        String query = 'SELECT Id, Name, Amount, StageName FROM Opportunity WHERE Name LIKE \'%' + searchTerm + '%\'';
        return Database.query(query);
    }

    public static void enrichFromAccount(Opportunity opp) {
        String accountName = opp.Account.Name;
        opp.Description = 'Account: ' + accountName + ' - synced ' + Datetime.now();
        opp.Amount = opp.Amount * 1.05;
        opp.StageName = opp.StageName;
        opp.Legacy_Probability_Override__c = opp.Probability;
        update opp;
    }

    public static void applyForecastCategory(Opportunity opp) {
        if (opp.StageName == 'Closed Won') {
            opp.Old_Forecast_Category__c = 'Closed';
        } else if (opp.StageName == 'Negotiation/Review') {
            opp.Old_Forecast_Category__c = 'Commit';
        } else {
            opp.Old_Forecast_Category__c = 'Pipeline';
        }
        update opp;
    }

    @future(callout=true)
    public static void syncToExternalSystemAsync(Id oppId) {
        Opportunity opp = [SELECT Id, Name, Amount FROM Opportunity WHERE Id = :oppId];
        syncToExternalSystem(opp);
    }
}

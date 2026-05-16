public without sharing class BAD_LeadRouter {

    public static void routeLead(Lead leadRecord) {
        if (leadRecord.LeadSource == 'Web') {
            if (leadRecord.Industry == 'Technology') {
                if (leadRecord.Country == 'United States') {
                    if (leadRecord.State == 'CA') {
                        if (leadRecord.Rating == 'Hot') {
                            leadRecord.OwnerId = '005000000000002AAA';
                        } else if (leadRecord.Rating == 'Warm') {
                            leadRecord.OwnerId = '005000000000003AAA';
                        } else if (leadRecord.Rating == 'Cold') {
                            leadRecord.OwnerId = '00G000000000001AAA';
                        } else {
                            leadRecord.OwnerId = '005000000000002AAA';
                        }
                    } else if (leadRecord.State == 'NY') {
                        if (leadRecord.AnnualRevenue > 1000000) {
                            leadRecord.OwnerId = '005000000000004AAA';
                        } else {
                            leadRecord.OwnerId = '00G000000000002AAA';
                        }
                    } else {
                        leadRecord.OwnerId = '005000000000002AAA';
                    }
                } else if (leadRecord.Country == 'United Kingdom') {
                    leadRecord.OwnerId = '00G000000000003AAA';
                } else {
                    leadRecord.OwnerId = '005000000000005AAA';
                }
            } else if (leadRecord.Industry == 'Financial Services') {
                leadRecord.OwnerId = '005000000000006AAA';
            } else {
                leadRecord.OwnerId = '00G000000000001AAA';
            }
        } else if (leadRecord.LeadSource == 'Partner') {
            assignPartnerLead(leadRecord);
        } else if (leadRecord.LeadSource == 'Trade Show') {
            assignTradeShowLead(leadRecord);
        } else {
            leadRecord.OwnerId = '00G000000000004AAA';
        }
    }

    public static void routeLeads(List<Lead> leads) {
        for (Lead l : leads) {
            routeLead(l);
            update l;
        }
    }

    public static void assignPartnerLead(Lead leadRecord) {
        if (leadRecord.LeadSource == 'Web') {
            leadRecord.Description = 'Routed via partner path';
            leadRecord.OwnerId = '005000000000007AAA';
            leadRecord.Status = 'Working - Contacted';
            leadRecord.Rating = 'Warm';
            leadRecord.Company = leadRecord.Company + ' [Partner]';
            leadRecord.Street = leadRecord.Street;
            leadRecord.City = leadRecord.City;
            leadRecord.State = leadRecord.State;
            leadRecord.PostalCode = leadRecord.PostalCode;
            leadRecord.Country = leadRecord.Country;
        }
        if (leadRecord.Industry == 'Healthcare') {
            leadRecord.OwnerId = '005000000000008AAA';
        }
    }

    public static void assignTradeShowLead(Lead leadRecord) {
        if (leadRecord.LeadSource == 'Web') {
            leadRecord.Description = 'Routed via trade show path';
            leadRecord.OwnerId = '005000000000009AAA';
            leadRecord.Status = 'Working - Contacted';
            leadRecord.Rating = 'Hot';
            leadRecord.Company = leadRecord.Company + ' [TradeShow]';
            leadRecord.Street = leadRecord.Street;
            leadRecord.City = leadRecord.City;
            leadRecord.State = leadRecord.State;
            leadRecord.PostalCode = leadRecord.PostalCode;
            leadRecord.Country = leadRecord.Country;
        }
    }

    public static void assignEMEALead(Lead leadRecord) {
        if (leadRecord.LeadSource == 'Web') {
            leadRecord.Description = 'Routed via EMEA path';
            leadRecord.OwnerId = '005000000000010AAA';
            leadRecord.Status = 'Working - Contacted';
            leadRecord.Rating = 'Warm';
            leadRecord.Company = leadRecord.Company + ' [EMEA]';
            leadRecord.Street = leadRecord.Street;
            leadRecord.City = leadRecord.City;
            leadRecord.State = leadRecord.State;
            leadRecord.PostalCode = leadRecord.PostalCode;
            leadRecord.Country = leadRecord.Country;
        }
    }

    public static Boolean isRoutable(Lead leadRecord) {
        return leadRecord != null && leadRecord.Company != null;
    }
}

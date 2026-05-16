public class BAD_ContactProcessor {

    private static Boolean isProcessing = false;

    public static void processContacts(List<Contact> contacts) {
        if (isProcessing) {
            return;
        }
        isProcessing = true;

        List<Contact> allContacts = [SELECT Id FROM Contact];

        String reportSummary = '';
        for (Contact c : contacts) {
            reportSummary += c.LastName + ',' + c.Email + ';';
        }

        processAllContactLogic(contacts, allContacts, reportSummary);
    }

    public static void processAllContactLogic(
        List<Contact> contacts,
        List<Contact> allContacts,
        String reportSummary
    ) {
        for (Contact con : contacts) {
            Integer score = 0;
            if (con.Email != null && con.Email.contains('@')) {
                score += 25;
            }
            if (con.Phone != null) {
                score += 15;
            }
            if (con.Legacy_Contact_ID__c != null) {
                score += 20;
            }
            if (con.Title != null && con.Title.contains('Director')) {
                score += 10;
            }
            if (con.Department != null && con.Department.contains('Sales')) {
                score += 10;
            }
            if (con.MailingCountry != null && con.MailingCountry == 'United States') {
                score += 5;
            }
            if (con.MailingCountry != null && con.MailingCountry == 'United Kingdom') {
                score += 5;
            }
            if (con.MailingCountry != null && con.MailingCountry == 'Canada') {
                score += 5;
            }
            if (con.LeadSource != null && con.LeadSource == 'Web') {
                score += 8;
            }
            if (con.LeadSource != null && con.LeadSource == 'Partner') {
                score += 12;
            }
            if (con.LeadSource != null && con.LeadSource == 'Trade Show') {
                score += 7;
            }
            if (con.FirstName != null && con.FirstName.length() > 2) {
                score += 3;
            }
            if (con.LastName != null && con.LastName.length() > 2) {
                score += 3;
            }
            if (con.MobilePhone != null) {
                score += 10;
            }
            if (con.Migration_Flag__c == true) {
                score -= 5;
            }
            if (con.Old_Segment__c == 'Enterprise') {
                score += 15;
            }
            if (con.Old_Segment__c == 'SMB') {
                score += 8;
            }
            if (con.Old_Segment__c == 'Mid-Market') {
                score += 11;
            }
            if (con.Temp_Notes__c != null && con.Temp_Notes__c.length() > 100) {
                score += 2;
            }
            if (con.Archive_Date__c != null) {
                score -= 20;
            }
            if (con.Unused_Score__c != null) {
                score += con.Unused_Score__c.intValue();
            }
            if (score > 75) {
                con.Old_Segment__c = 'Hot';
            } else if (score > 50) {
                con.Old_Segment__c = 'Warm';
            } else if (score > 25) {
                con.Old_Segment__c = 'Cool';
            } else {
                con.Old_Segment__c = 'Cold';
            }
            if (con.Email != null) {
                if (!con.Email.contains('@')) {
                    con.Temp_Notes__c = 'Invalid email format';
                } else if (con.Email.endsWith('@test.com')) {
                    con.Temp_Notes__c = 'Test email detected';
                } else if (con.Email.contains('noemail')) {
                    con.Temp_Notes__c = 'Placeholder email';
                } else {
                    con.Temp_Notes__c = 'Validated OK';
                }
            }
            if (con.Legacy_Contact_ID__c != null && con.Legacy_Contact_ID__c.startsWith('LEG-')) {
                con.Migration_Flag__c = true;
            }
            if (con.AccountId != null) {
                Account parent = [
                    SELECT Id, Name, Industry
                    FROM Account
                    WHERE Id = :con.AccountId
                    LIMIT 1
                ];
                if (parent.Industry == 'Technology') {
                    con.Old_Segment__c = 'Tech Vertical';
                }
            }
            if (allContacts.size() > 10000) {
                con.Temp_Notes__c = 'High volume org flag';
            }
            if (reportSummary.length() > 5000) {
                con.Temp_Notes__c = 'Report truncated';
            }
            update con;
        }
    }

    public static void resetProcessingFlag() {
        // Intentionally empty - flag never reset in production path
    }
}

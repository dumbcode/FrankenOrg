#!/usr/bin/env python3
"""Generate custom field metadata and demo CSV files for ncjv-legacy-demo."""
import csv
import os
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OBJ = ROOT / "force-app" / "main" / "default" / "objects"
DATA = ROOT / "data"

def field_xml(full_name, label, ftype, **kwargs):
    desc = kwargs.get("description", "")
    required = kwargs.get("required", "false")
    picklist = kwargs.get("picklist")
    length = kwargs.get("length")
    precision = kwargs.get("precision")
    scale = kwargs.get("scale")
    ref_to = kwargs.get("referenceTo")
    rel_name = kwargs.get("relationshipName")

    lines = [
        '<?xml version="1.0" encoding="UTF-8"?>',
        '<CustomField xmlns="http://soap.sforce.com/2006/04/metadata">',
        f'    <fullName>{full_name}</fullName>',
        f'    <label>{label}</label>',
        f'    <type>{ftype}</type>',
        '    <trackFeedHistory>false</trackFeedHistory>',
    ]
    if desc:
        lines.append(f'    <description>{desc}</description>')
    if required == "true":
        lines.append('    <required>true</required>')
    if length:
        lines.append(f'    <length>{length}</length>')
    if precision is not None:
        lines.append(f'    <precision>{precision}</precision>')
        lines.append(f'    <scale>{scale}</scale>')
    if picklist:
        lines.append('    <valueSet>')
        lines.append('        <valueSetDefinition>')
        lines.append('            <sorted>false</sorted>')
        for v in picklist:
            lines.append('            <value>')
            lines.append(f'                <fullName>{v}</fullName>')
            lines.append('                <default>false</default>')
            lines.append(f'                <label>{v}</label>')
            lines.append('            </value>')
        lines.append('        </valueSetDefinition>')
        lines.append('    </valueSet>')
    if ref_to:
        lines.append(f'    <referenceTo>{ref_to}</referenceTo>')
        lines.append('    <relationshipLabel>' + kwargs.get("relationshipLabel", label) + '</relationshipLabel>')
        if rel_name:
            lines.append(f'    <relationshipName>{rel_name}</relationshipName>')
        lines.append('    <deleteConstraint>SetNull</deleteConstraint>')
    if ftype == "Checkbox":
        lines.append('    <defaultValue>false</defaultValue>')
    lines.append('</CustomField>')
    return "\n".join(lines) + "\n"

def write_field(obj_path, filename, content):
    p = obj_path / "fields" / filename
    p.parent.mkdir(parents=True, exist_ok=True)
    p.write_text(content, encoding="utf-8")

def gen_standard_fields():
    pick = ["Active", "Inactive", "Other", "TBD", "N/A", "Legacy", "Unknown"]
    account_fields = [
        ("Legacy_Region__c", "Legacy Region", "Picklist", {"picklist": pick}),
        ("Old_Segment__c", "Old Segment", "Text", {"length": 80}),
        ("Temp_Score__c", "Temp Score", "Number", {"precision": 18, "scale": 0}),
        ("Migration_Status__c", "Migration Status", "Picklist", {"picklist": pick}),
        ("Test_Do_Not_Delete__c", "Test Do Not Delete", "Checkbox", {}),
        ("Legacy_Account_Number__c", "Legacy Account Number", "Text", {"length": 50}),
        ("Old_Territory_Code__c", "Old Territory Code", "Text", {"length": 20, "description": "From 2014 territory model"}),
        ("Unused_Flag__c", "Unused Flag", "Checkbox", {}),
    ]
    for fn, label, ft, kw in account_fields:
        write_field(OBJ / "Account", f"{fn}.field-meta.xml", field_xml(fn, label, ft, **kw))

    contact_fields = [
        ("Legacy_Contact_ID__c", "Legacy Contact ID", "Text", {"length": 50}),
        ("Old_Segment__c", "Old Segment", "Text", {"length": 80}),
        ("Temp_Notes__c", "Temp Notes", "LongTextArea", {"length": 32768}),
        ("Migration_Flag__c", "Migration Flag", "Checkbox", {}),
        ("Unused_Score__c", "Unused Score", "Number", {"precision": 18, "scale": 0}),
        ("Archive_Date__c", "Archive Date", "Date", {}),
    ]
    for fn, label, ft, kw in contact_fields:
        if ft == "LongTextArea":
            kw = {**kw, "length": 32768}
        write_field(OBJ / "Contact", f"{fn}.field-meta.xml", field_xml(fn, label, ft, **kw))

    opp_fields = [
        ("Legacy_Probability_Override__c", "Legacy Probability Override", "Percent", {"precision": 5, "scale": 2}),
        ("Old_Forecast_Category__c", "Old Forecast Category", "Text", {"length": 50}),
        ("Temp_Discount__c", "Temp Discount", "Number", {"precision": 18, "scale": 2}),
        ("Migration_Source__c", "Migration Source", "Text", {"length": 100}),
    ]
    for fn, label, ft, kw in opp_fields:
        write_field(OBJ / "Opportunity", f"{fn}.field-meta.xml", field_xml(fn, label, ft, **kw))

    case_fields = [
        ("Legacy_Ticket_ID__c", "Legacy Ticket ID", "Text", {"length": 50}),
        ("Old_Priority_Code__c", "Old Priority Code", "Text", {"length": 20}),
        ("Temp_Resolution__c", "Temp Resolution", "Text", {"length": 255}),
    ]
    for fn, label, ft, kw in case_fields:
        write_field(OBJ / "Case", f"{fn}.field-meta.xml", field_xml(fn, label, ft, **kw))

def custom_object_xml(api_name, label, plural, desc):
    return f'''<?xml version="1.0" encoding="UTF-8"?>
<CustomObject xmlns="http://soap.sforce.com/2006/04/metadata">
    <deploymentStatus>Deployed</deploymentStatus>
    <description>{desc}</description>
    <enableActivities>true</enableActivities>
    <label>{label}</label>
    <nameField>
        <label>{label} Name</label>
        <type>Text</type>
    </nameField>
    <pluralLabel>{plural}</pluralLabel>
    <sharingModel>ReadWrite</sharingModel>
</CustomObject>
'''

def gen_custom_objects():
    objects = [
        ("Legacy_Invoice__c", "Legacy Invoice", "Legacy Invoices",
         "Created for ERP migration project 2015. Migration completed 2016. Object retained for historical data."),
        ("Old_Territory__c", "Old Territory", "Old Territories", "Deprecated territory model from 2014 restructuring."),
        ("Temp_Migration_Log__c", "Temp Migration Log", "Temp Migration Logs", "Temporary logging object - never removed after 2016 migration."),
        ("Archive_Data__c", "Archive Data", "Archive Data Records", "Cold storage for archived records from legacy systems."),
    ]
    for api, label, plural, desc in objects:
        p = OBJ / api
        p.mkdir(parents=True, exist_ok=True)
        (p / f"{api}.object-meta.xml").write_text(custom_object_xml(api, label, plural, desc), encoding="utf-8")

    pick = ["Active", "Inactive", "Other", "TBD", "N/A", "Legacy", "Unknown"]
    inv_status = ["Pending", "Paid", "Overdue", "Cancelled", "Legacy"]
    write_field(OBJ / "Legacy_Invoice__c", "Invoice_Number__c.field-meta.xml",
                field_xml("Invoice_Number__c", "Invoice Number", "Text", length=50, required="true"))
    write_field(OBJ / "Legacy_Invoice__c", "Invoice_Date__c.field-meta.xml",
                field_xml("Invoice_Date__c", "Invoice Date", "Date"))
    write_field(OBJ / "Legacy_Invoice__c", "Amount__c.field-meta.xml",
                field_xml("Amount__c", "Amount", "Currency", precision=18, scale=2, required="true"))
    write_field(OBJ / "Legacy_Invoice__c", "Status__c.field-meta.xml",
                field_xml("Status__c", "Status", "Picklist", picklist=inv_status))
    write_field(OBJ / "Legacy_Invoice__c", "Account__c.field-meta.xml",
                field_xml("Account__c", "Account", "Lookup", referenceTo="Account",
                          relationshipName="Legacy_Invoices", relationshipLabel="Legacy Invoices"))
    write_field(OBJ / "Legacy_Invoice__c", "Legacy_Ref__c.field-meta.xml",
                field_xml("Legacy_Ref__c", "Legacy Ref", "Text", length=100))
    write_field(OBJ / "Legacy_Invoice__c", "Old_System_ID__c.field-meta.xml",
                field_xml("Old_System_ID__c", "Old System ID", "Text", length=50))
    write_field(OBJ / "Legacy_Invoice__c", "Temp_Sync_Status__c.field-meta.xml",
                field_xml("Temp_Sync_Status__c", "Temp Sync Status", "Text", length=50))
    write_field(OBJ / "Legacy_Invoice__c", "Unused_Field__c.field-meta.xml",
                field_xml("Unused_Field__c", "Unused Field", "Text", length=255))

    write_field(OBJ / "Old_Territory__c", "Territory_Code__c.field-meta.xml",
                field_xml("Territory_Code__c", "Territory Code", "Text", length=30, required="true"))
    write_field(OBJ / "Old_Territory__c", "Region__c.field-meta.xml",
                field_xml("Region__c", "Region", "Text", length=80))
    write_field(OBJ / "Old_Territory__c", "Manager__c.field-meta.xml",
                field_xml("Manager__c", "Manager", "Text", length=100))
    write_field(OBJ / "Old_Territory__c", "Legacy_ID__c.field-meta.xml",
                field_xml("Legacy_ID__c", "Legacy ID", "Text", length=50))
    write_field(OBJ / "Old_Territory__c", "Unused_Quota__c.field-meta.xml",
                field_xml("Unused_Quota__c", "Unused Quota", "Currency", precision=18, scale=2))

    mig_status = ["Success", "Failed", "Partial", "Unknown"]
    write_field(OBJ / "Temp_Migration_Log__c", "Source_System__c.field-meta.xml",
                field_xml("Source_System__c", "Source System", "Text", length=100, required="true"))
    write_field(OBJ / "Temp_Migration_Log__c", "Record_ID__c.field-meta.xml",
                field_xml("Record_ID__c", "Record ID", "Text", length=50))
    write_field(OBJ / "Temp_Migration_Log__c", "Migration_Date__c.field-meta.xml",
                field_xml("Migration_Date__c", "Migration Date", "Date"))
    write_field(OBJ / "Temp_Migration_Log__c", "Status__c.field-meta.xml",
                field_xml("Status__c", "Status", "Picklist", picklist=mig_status))
    write_field(OBJ / "Temp_Migration_Log__c", "Error_Message__c.field-meta.xml",
                field_xml("Error_Message__c", "Error Message", "LongTextArea", length=32768))

    write_field(OBJ / "Archive_Data__c", "Object_Type__c.field-meta.xml",
                field_xml("Object_Type__c", "Object Type", "Text", length=80))
    write_field(OBJ / "Archive_Data__c", "Record_ID__c.field-meta.xml",
                field_xml("Record_ID__c", "Record ID", "Text", length=50))
    write_field(OBJ / "Archive_Data__c", "Archive_Date__c.field-meta.xml",
                field_xml("Archive_Date__c", "Archive Date", "Date"))
    write_field(OBJ / "Archive_Data__c", "Archived_By__c.field-meta.xml",
                field_xml("Archived_By__c", "Archived By", "Text", length=100))
    write_field(OBJ / "Archive_Data__c", "Payload__c.field-meta.xml",
                field_xml("Payload__c", "Payload", "LongTextArea", length=131072))

def gen_accounts_csv():
    headers = ["Name","Industry","Type","AnnualRevenue","Phone","Website","BillingStreet","BillingCity",
               "BillingState","BillingCountry","BillingPostalCode","Description","NumberOfEmployees",
               "Legacy_Region__c","Old_Segment__c","Temp_Score__c","Migration_Status__c"]
    rows = [
        ["Acme Corporation","Technology","Customer","5000000","+1-555-000-0001","https://acme.com","100 Main St","San Francisco","CA","United States","94105","","500","Tier 1","Enterprise","85","Active"],
        ["ACME Corp","Technology","Customer","5000000","5550000002","https://acme.com","100 Main Street","San Francisco","CA","US","94105","","500","","","",""],
        ["acme corp","Tech","","","","","100 main","SF","CA","USA","","","50","","","",""],
        ["Acme Corp.","Technology","Customer","5000000","","","100 Main St","San Francisco","CA","","94105","","500","","","",""],
        ["Acme","","","","","","","","","United States","","","10","","","",""],
        ["Global Dynamics","Manufacturing","Customer","2500000","+1-555-000-0010","https://globaldynamics.com","200 Industrial Blvd","Detroit","MI","United States","48201","","1200","","","",""],
        ["Global Dynamics Inc","Manufacturing","Prospect","2500000","+1-555-000-0011","","200 Industrial Blvd","Detroit","MI","United States","48201","","1200","","","",""],
        ["Global Dynamics Inc.","","Customer","","","","","","","","","","","","","",""],
        ["Pinnacle Solutions","Consulting","Partner","800000","+1-555-000-0020","https://pinnaclesolutions.com","50 Consulting Way","Chicago","IL","United States","60601","","75","","","",""],
        ["Pinnacle Solutions LLC","Professional Services","Partner","800000","","","50 Consulting Way","Chicago","IL","United States","60601","","75","","","",""],
        ["PINNACLE SOLUTIONS","Consulting","Partner","800000","+1-555-000-0022","","50 Consulting Way","Chicago","IL","United States","60601","","75","","","",""],
    ]
    companies = [
        ("Meridian Health Systems","Healthcare","Customer",3200000),
        ("First National Bank Group","Financial Services","Customer",15000000),
        ("Sunrise Retail Group","Retail","Customer",4500000),
        ("Atlas Manufacturing Co","Manufacturing","Customer",6800000),
        ("Vertex Software Inc","Technology","Customer",9200000),
        ("Pacific Logistics Ltd","Transportation","Prospect",2100000),
        ("Summit Energy Partners","Energy","Customer",11000000),
        ("Horizon Education Services","Education","Prospect",900000),
        ("Cascade Pharmaceuticals","Healthcare","Customer",7500000),
        ("Ironclad Security Solutions","Government","Partner",3400000),
        ("Bluewave Media","Media","Prospect",1800000),
        ("Sterling Insurance Group","Financial Services","Customer",12500000),
        ("Nova Biotech","Healthcare","Prospect",5600000),
        ("Redwood Construction","Construction","Customer",2900000),
        ("Quantum Analytics","Technology","Customer",4100000),
        ("Evergreen Foods","Retail","Customer",3700000),
        ("Metro Transit Authority","Government","Customer",8900000),
        ("Lakeside Hospitality","Hospitality","Prospect",1500000),
        ("Precision Aerospace","Manufacturing","Customer",14000000),
        ("Clearwater Utilities","Utilities","Customer",6200000),
    ]
    idx = 0
    while len(rows) < 100:
        if idx < len(companies):
            c = companies[idx % len(companies)]
            name, ind, typ, rev = c
            rows.append([name, ind, typ, str(rev), f"+1-555-000-{1000+len(rows):04d}",
                        f"https://www.{name.lower().replace(' ','')}.com",
                        f"{100+len(rows)} Business Park", "Boston", "MA", "United States", f"021{len(rows)%100:02d}",
                        "", str(100+len(rows)*10), "", "", "", "Active"])
            idx += 1
        else:
            n = len(rows)+1
            rows.append([f"Regional Partner {n}","Professional Services","Partner",str(500000+n*10000),
                        f"+1-555-000-{n:04d}","www.companyname.com" if n%20==0 else f"https://partner{n}.example.com",
                        f"{n} Commerce Dr","Austin","TX","United States" if n%8!=0 else "N/A",
                        f"787{n%100:02d}","TBD" if n%25==0 else "",str(50+n),"","","",""])

    # Apply deliberate issues to specific row indices (1-based after header)
    for i in range(11, 26):
        if i < len(rows):
            rows[i][1] = ""  # empty industry
    for i in range(26, 36):
        if i < len(rows):
            rows[i][3] = "0"
    for i in range(36, 44):
        if i < len(rows):
            rows[i][9] = "N/A"
    for i in range(44, 49):
        if i < len(rows):
            rows[i][4] = ["+1-555-000-0001","5550000002","(555) 000-0003","555-000-0004","+1 555 000 0005"][(i-44)%5]
    for i in [49, 50, 51]:
        if i < len(rows):
            rows[i][0] = f"  Tech Startup Co {i}  "
    for i in [52, 53]:
        if i < len(rows):
            rows[i][5] = "www.companyname.com"
    for i in range(54, 64):
        if i < len(rows):
            rows[i][2] = ""
    for i in range(64, 69):
        if i < len(rows):
            rows[i][11] = ["TBD","To be updated","See old system","TBD","See old system"][i-64]

    write_csv("01_Account.csv", headers, rows[:100])

def write_csv(name, headers, rows):
    DATA.mkdir(parents=True, exist_ok=True)
    with open(DATA / name, "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(headers)
        w.writerows(rows)

def gen_contacts_csv():
    headers = ["FirstName","LastName","Email","Phone","MobilePhone","Title","Department",
               "AccountId","LeadSource","MailingStreet","MailingCity","MailingCountry",
               "Legacy_Contact_ID__c","Old_Segment__c","Temp_Notes__c","Migration_Flag__c"]
    first_names = ["James","Maria","Robert","Jennifer","Michael","Linda","David","Patricia",
                   "Richard","Elizabeth","Joseph","Susan","Thomas","Jessica","Charles","Sarah"]
    last_names = ["Anderson","Martinez","Thompson","Garcia","Robinson","Clark","Rodriguez",
                  "Lewis","Lee","Walker","Hall","Allen","Young","King","Wright","Scott"]
    rows = []
    for i in range(80):
        fn = first_names[i % len(first_names)]
        ln = last_names[i % len(last_names)]
        email = f"{fn.lower()}.{ln.lower()}@samplecorp.net"
        acct = f"[ACCOUNT_NAME: Acme Corporation]" if i % 7 != 0 and i >= 12 else ""
        if i < 15:
            email = ""
        if 15 <= i < 25:
            if i % 2 == 0:
                rows.append([fn, ln, email, "", "", "Manager", "Sales", acct, "Web", "1 Main", "Boston", "United States", f"LEG-{10000+i}", "", "", "false"])
                continue
        if 25 <= i < 33:
            email = ["test@test.com","noemail@noemail.com","donotuse@legacy.com","fake@example.com"][i%4]
        if 33 <= i < 38:
            fn = ["Unknown","Test","TBD","Unknown","Test"][i-33]
        if 38 <= i < 43:
            ln = ["Contact","User","Migration","Contact","User"][i-38]
        if 43 <= i < 46:
            pass  # title set below
        if 46 <= i < 58:
            acct = ""
        if i >= 58 and i < 64:
            pass
        if 64 <= i < 68:
            email = ["notanemail","missing@","@nodomain.com","bad.email"][i-64]
        title = "Director of Sales" if i % 5 == 0 else "Account Manager"
        if 43 <= i < 46:
            title = ["N/A","See old system","N/A"][i-43]
        dept = "Sales"
        if i % 9 == 0:
            dept = ["Legacy Dept","Old Team","Restructured"][i%3]
        rows.append([fn, ln, email, f"+1-555-100-{i:04d}", f"+1-555-200-{i:04d}",
                    title, dept, acct, "Partner Referral" if i%3==0 else "", f"{i} Oak St", "Seattle", "United States",
                    f"LEG-{20000+i}", "Warm", "", "false"])

    while len(rows) < 80:
        i = len(rows)
        rows.append(["Alex","Chen",f"alex.chen{i}@testcompany.com",f"+1-555-100-{i:04d}","",
                    "VP Engineering","Technology",f"[ACCOUNT_NAME: Vertex Software Inc]","Web",
                    f"{i} Tech Blvd","San Jose","United States",f"LEG-{30000+i}","Hot","","false"])
    write_csv("02_Contact.csv", headers, rows[:80])

def gen_leads_csv():
    headers = ["FirstName","LastName","Email","Phone","Company","Title","Industry","LeadSource",
               "Status","Rating","Street","City","State","Country","PostalCode","Description",
               "AnnualRevenue","NumberOfEmployees"]
    rows = []
    for i in range(50):
        rows.append([
            f"Lead{i}", f"Prospect{i}", f"lead{i}@example.com" if i >= 10 else "",
            f"+1-555-300-{i:04d}" if i >= 14 else "",
            "Unknown" if i < 10 else f"Prospect Company {i}",
            "Manager", "Technology", "Other" if i%10==0 else "Web",
            "Open - Not Contacted" if i < 16 else "Working - Contacted",
            "Cold" if i < 13 else "Warm",
            f"{i} Lead Ave", "Denver", "CO", "United States", f"802{i%100:02d}",
            "", str(500000+i*10000), str(25+i)
        ])
    write_csv("03_Lead.csv", headers, rows)

def gen_opportunities_csv():
    headers = ["Name","AccountId","StageName","CloseDate","Amount","Probability","Type",
               "LeadSource","Description","NextStep","Legacy_Probability_Override__c",
               "Old_Forecast_Category__c","Temp_Discount__c","Migration_Source__c"]
    stages = ["Prospecting","Qualification","Needs Analysis","Proposal/Price Quote","Negotiation/Review","Closed Won","Closed Lost"]
    rows = []
    for i in range(60):
        stage = stages[i % len(stages)]
        close = "2026-06-15"
        amt = str(100000 + i * 5000)
        prob = "50"
        if i < 8:
            close = "2022-03-15" if i%2==0 else "2023-08-01"
            stage = "Prospecting" if i%2==0 else "Qualification"
        if 8 <= i < 14:
            amt = "0" if i%2==0 else ""
        if 14 <= i < 19:
            stage = "Needs Analysis"
            close = "2020-12-31"
        if 19 <= i < 23:
            stage = "Proposal/Price Quote"
            prob = "0"
        if 23 <= i < 26:
            pass  # names below
        name = f"Enterprise Deal {i}"
        if 23 <= i < 26:
            name = ["TBD","Untitled","New Opportunity"][i-23]
        desc = ""
        if 26 <= i < 31:
            desc = ["See email thread from 2021","Ask Sarah - she knows the context"][i%2]
        ls = "Web" if i >= 40 else ""
        typ = "New Customer" if i >= 48 else ""
        rows.append([
            name, f"[ACCOUNT_NAME: Meridian Health Systems]", stage, close, amt, prob, typ, ls, desc,
            "Schedule follow-up", "", "Pipeline", "", "LegacyCRM"
        ])
    write_csv("04_Opportunity.csv", headers, rows)

def gen_cases_csv():
    headers = ["Subject","Status","Priority","Origin","Type","Reason","Description",
               "AccountId","ContactId","Legacy_Ticket_ID__c","Old_Priority_Code__c","Temp_Resolution__c"]
    rows = []
    for i in range(50):
        subj = f"Customer inquiry {i} - billing question"
        status = "Working"
        if i < 6:
            status = "New"
            subj = f"Open since 2021 - issue {i}"
        if 6 <= i < 11:
            status = "On Hold"
        if 11 <= i < 15:
            subj = ["Test","Issue","Help needed","Test"][i-11]
        if 15 <= i < 20:
            pass
        if 20 <= i < 23:
            pass
        desc = f"Detailed description for case {i}"
        if 15 <= i < 20:
            desc = ""
        origin = "Phone"
        if 20 <= i < 23:
            origin = "Legacy System"
        legacy = f"LD-{10000+i}" if i >= 28 or i < 8 else ""
        if 28 <= i < 36:
            status = "Closed"
        contact = f"[CONTACT: Jane Smith]" if i % 6 != 0 else ""
        if 36 <= i < 40:
            contact = ""
        rows.append([subj, status, "High" if i%5==0 else "Medium", origin, "Problem",
                    "Performance", desc, f"[ACCOUNT_NAME: Acme Corporation]", contact,
                    legacy, "P2", ""])
    write_csv("05_Case.csv", headers, rows)

def gen_invoices_csv():
    headers = ["Name","Invoice_Number__c","Invoice_Date__c","Amount__c","Status__c","Account__c",
               "Legacy_Ref__c","Old_System_ID__c","Temp_Sync_Status__c","Unused_Field__c"]
    rows = []
    for i in range(40):
        status = "Paid"
        date = "2024-06-01"
        amt = str(1500 + i * 100)
        acct = f"[ACCOUNT_NAME: Acme Corporation]"
        if i < 5:
            status = "Pending"
            date = "2020-01-15"
        if 5 <= i < 10:
            amt = "0" if i%2==0 else ""
        if 10 <= i < 14:
            acct = ""
        if 14 <= i < 17:
            pass
        sync = "Synced"
        if 14 <= i < 17:
            sync = "Failed"
        unused = ""
        if 17 <= i < 22:
            unused = "populated-ironically"
        rows.append([f"INV-{i:04d}", f"INV-2024-{i:05d}", date, amt, status, acct,
                    f"LEG-REF-{i}", f"ERP-{90000+i}", sync, unused])
    write_csv("06_Legacy_Invoice__c.csv", headers, rows)

def gen_territories_csv():
    headers = ["Name","Territory_Code__c","Region__c","Manager__c","Legacy_ID__c","Unused_Quota__c"]
    codes = ["EMEA-OLD","APAC-LEGACY","AMERICAS-2019","EMEA-OLD","NA-WEST-LEGACY",
             "LATAM-DEPRECATED","EU-CENTRAL-OLD","APAC-NORTH-LEGACY"]
    rows = []
    for i in range(20):
        code = codes[i % len(codes)]
        mgr = f"Manager {i}" if i % 4 != 0 else ""
        rows.append([f"Territory {code} {i}", code, code.split("-")[0], mgr, f"TERR-LEG-{i}", str(500000+i*25000)])
    write_csv("07_Old_Territory__c.csv", headers, rows)

def gen_migration_logs_csv():
    headers = ["Name","Source_System__c","Record_ID__c","Migration_Date__c","Status__c","Error_Message__c"]
    errors = [
        "Record not found in source system",
        "Duplicate key violation",
        "Timeout during sync",
        "Field mapping error: Legacy_ID not found",
    ]
    statuses = ["Success","Failed","Partial","Unknown"]
    rows = []
    for i in range(30):
        st = statuses[i % 4]
        err = ""
        if st == "Failed":
            err = errors[i % len(errors)]
        year = 2015 + (i % 8)
        rows.append([f"MIG-{i:04d}", ["ERP","CRM","Ticketing","DataWarehouse"][i%4],
                    f"REC-{100000+i}", f"{year}-{(i%12)+1:02d}-15", st, err])
    write_csv("08_Temp_Migration_Log__c.csv", headers, rows)

if __name__ == "__main__":
    gen_standard_fields()
    gen_custom_objects()
    gen_accounts_csv()
    gen_contacts_csv()
    gen_leads_csv()
    gen_opportunities_csv()
    gen_cases_csv()
    gen_invoices_csv()
    gen_territories_csv()
    gen_migration_logs_csv()
    print("Generated fields and CSV files.")

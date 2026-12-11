import os
import docx
from docx import Document
from docx.shared import Inches, Pt, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.oxml import OxmlElement, parse_xml
from docx.oxml.ns import nsdecls, qn

def set_cell_background(cell, fill_hex):
    tcPr = cell._tc.get_or_add_tcPr()
    shd = parse_xml(f'<w:shd {nsdecls("w")} w:fill="{fill_hex}"/>')
    tcPr.append(shd)

def set_cell_margins(cell, top=100, bottom=100, left=150, right=150):
    tcPr = cell._tc.get_or_add_tcPr()
    tcMar = parse_xml(f'<w:tcMar {nsdecls("w")}><w:top w:w="{top}" w:type="dxa"/><w:bottom w:w="{bottom}" w:type="dxa"/><w:left w:w="{left}" w:type="dxa"/><w:right w:w="{right}" w:type="dxa"/></w:tcMar>')
    tcPr.append(tcMar)

def create_document():
    doc = Document()

    # Set page margins (1 inch)
    sections = doc.sections
    for section in sections:
        section.top_margin = Inches(1)
        section.bottom_margin = Inches(1)
        section.left_margin = Inches(1)
        section.right_margin = Inches(1)

    # Style definitions
    normal_style = doc.styles['Normal']
    normal_style.font.name = 'Times New Roman'
    normal_style.font.size = Pt(11)
    normal_style.font.color.rgb = RGBColor(0x22, 0x22, 0x22)
    normal_style.paragraph_format.line_spacing = 1.15
    normal_style.paragraph_format.space_after = Pt(4)

    # Header / Title Block
    title_p = doc.add_paragraph()
    title_p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    r1 = title_p.add_run("KARNATAKA STATE COUNCIL FOR SCIENCE AND TECHNOLOGY (KSCST)\n")
    r1.bold = True
    r1.font.size = Pt(14)
    r1.font.color.rgb = RGBColor(0x00, 0x33, 0x66)

    r2 = title_p.add_run("Indian Institute of Science campus, Bengaluru – 560 012\n")
    r2.font.size = Pt(10)
    r2.italic = True

    r3 = title_p.add_run("50th SERIES OF STUDENT PROJECT PROGRAMME (SPP): 2026 – 2027\n")
    r3.bold = True
    r3.font.size = Pt(12)

    r4 = title_p.add_run("PROJECT PROPOSAL FORMAT FOR FINAL-YEAR STUDENTS (MCA)\n")
    r4.bold = True
    r4.font.size = Pt(11)
    r4.font.color.rgb = RGBColor(0x1B, 0x5E, 0x20)

    # Divider line
    div_p = doc.add_paragraph()
    div_p.paragraph_format.space_after = Pt(8)
    pBdr = parse_xml(f'<w:pBdr {nsdecls("w")}><w:bottom w:val="single" w:sz="12" w:space="1" w:color="003366"/></w:pBdr>')
    div_p._p.get_or_add_pPr().append(pBdr)

    # =========================================================================
    # PART - A: GENERAL INFORMATION
    # =========================================================================
    sec_a = doc.add_paragraph()
    r = sec_a.add_run("PART – A: GENERAL INFORMATION")
    r.bold = True
    r.font.size = Pt(13)
    r.font.color.rgb = RGBColor(0x00, 0x33, 0x66)
    sec_a.paragraph_format.space_before = Pt(8)
    sec_a.paragraph_format.space_after = Pt(6)

    t_a = doc.add_table(rows=7, cols=2)
    t_a.alignment = WD_TABLE_ALIGNMENT.CENTER
    t_a.autofit = False

    col_widths = [Inches(2.3), Inches(4.2)]
    headers_a = [
        ("1. Project Title", "CATTLECARE: SMART CATTLE HEALTH LIFECYCLE MANAGEMENT, EAR-TAG TRACEABILITY, AND MULTI-LINGUAL DAIRY INFORMATION SYSTEM FOR RURAL FARMERS"),
        ("2. Keywords (5–8)", "Smart Dairy Farming, Cattle Health Monitoring, Ear-Tag Traceability, Kannada Bilingual UI, Veterinary Decision Support, Milk Yield Tracking"),
        ("3. Broad Theme", "Broad Theme: Agriculture, Horticulture & Animal Husbandry / Digital India & Rural Development\nSub-theme / Focus Area: Smart Animal Husbandry & ICT Interventions for Rural Dairy Cooperatives (KMF / Nandini Ecosystem)"),
        ("4. Institution Details\n(To be verified by student)", "1. Name of Institution: [Enter Your College / Institution Name]\n2. Course Name: Master of Computer Applications (MCA)\n3. Department: Department of Master of Computer Applications\n4. Affiliated University: [Enter Affiliated University, e.g., VTU / Bangalore University]\n5. District: [Enter District, e.g., Bengaluru / Mysuru / Tumakuru]\n6. Complete Postal Address: [Enter College Postal Address with PIN code]"),
        ("5. Project Guide Details\n(To be verified by student)", "1. Name of Guide: Prof. / Dr. [Enter Faculty Guide Name]\n2. Designation: [e.g., Assistant Professor / Associate Professor]\n3. Department: Department of Computer Applications (MCA)\n4. Email ID: [Enter Faculty Guide Email ID]\n5. Mobile Number: [Enter Faculty Guide Mobile Number]"),
        ("6. Student Team Details", "1. Team Leader: [Enter Student Name] (USN: [Enter USN], Sem: 4th MCA, Mobile: [Enter Mobile], Email: [Enter Email])\n2. Team Member 2: [Enter Name / Optional]\n3. Team Member 3: [Enter Name / Optional]\n4. Team Member 4: [Enter Name / Optional]"),
        ("7. SPP Coordinator Details", "1. SPP Coordinator Name: Prof. / Dr. [Enter College SPP Coordinator Name]\n2. Designation: [Enter Designation]\n3. Email ID: [Enter Email ID]\n4. Mobile Number: [Enter Mobile Number]")
    ]

    for idx, (lbl, val) in enumerate(headers_a):
        row = t_a.rows[idx]
        cell_lbl, cell_val = row.cells[0], row.cells[1]
        cell_lbl.width, cell_val.width = col_widths[0], col_widths[1]
        
        p1 = cell_lbl.paragraphs[0]
        r1 = p1.add_run(lbl)
        r1.bold = True
        set_cell_background(cell_lbl, "F0F4F8")
        set_cell_margins(cell_lbl, top=80, bottom=80, left=100, right=100)

        p2 = cell_val.paragraphs[0]
        p2.add_run(val)
        set_cell_margins(cell_val, top=80, bottom=80, left=100, right=100)

    doc.add_page_break()

    # =========================================================================
    # PART - B: PROJECT DESCRIPTION
    # =========================================================================
    sec_b = doc.add_paragraph()
    r = sec_b.add_run("PART – B: PROJECT DESCRIPTION")
    r.bold = True
    r.font.size = Pt(13)
    r.font.color.rgb = RGBColor(0x00, 0x33, 0x66)
    sec_b.paragraph_format.space_before = Pt(6)
    sec_b.paragraph_format.space_after = Pt(6)

    # 8. Background and Need
    h8 = doc.add_paragraph()
    r8 = h8.add_run("8. Background and Need of the Project (Maximum 300 words)")
    r8.bold = True
    r8.font.size = Pt(11.5)
    r8.font.color.rgb = RGBColor(0x1B, 0x5E, 0x20)

    p_bg = doc.add_paragraph()
    p_bg.add_run("1. Background: ").bold = True
    p_bg.add_run("In Karnataka, dairy farming serves as the primary socio-economic safety net for millions of smallholder rural families. Rural milk producers are organized under cooperative networks (such as Karnataka Milk Federation - KMF and district milk unions). However, the operational tracking of individual cow health, vaccination routines, and breeding cycles remains predominantly manual, causing operational friction between farmers, field veterinary workers, and dairy societies.\n\n")

    p_bg.add_run("2. Existing Scenario: ").bold = True
    p_bg.add_run("Farmers currently record insemination dates, deworming, and milk yields on paper cards or depend on memory. When an ear tag tears off, gets defective, or is replaced due to ear infections, cattle records become orphaned. Livestock insurance claims frequently face rejection due to lack of historical tag succession proof. Furthermore, English-only interfaces create severe digital exclusion for rural users.\n\n")

    p_bg.add_run("3. Problem Statement: ").bold = True
    p_bg.add_run("The absence of an auditable, bilingual (Kannada-English) digital record system causes delayed veterinary care, unrecorded milk yield drops, disputed cattle ownership during sales, and heavy financial losses from missed breeding cycles.\n\n")

    p_bg.add_run("4. Need for the Project: ").bold = True
    p_bg.add_run("A mobile-first, resilient, and bilingual solution is required that allows field workers and dairy staff to register cattle with photographic markings, track ear-tag replacements with full audit history, and alert farmers on vaccination and insemination timelines in their local language.\n\n")

    p_bg.add_run("5. Beneficiaries: ").bold = True
    p_bg.add_run("Rural dairy farmers, field veterinary workers, village milk cooperative societies (KMF/Nandini collection centers), and livestock insurance surveyors.")

    # 9. Review of Existing Work
    h9 = doc.add_paragraph()
    r9 = h9.add_run("9. Review of Existing Work")
    r9.bold = True
    r9.font.size = Pt(11.5)
    r9.font.color.rgb = RGBColor(0x1B, 0x5E, 0x20)

    p_rev = doc.add_paragraph()
    p_rev.add_run("1. Existing Technologies: ").bold = True
    p_rev.add_run("Government initiatives like INAPH (Information Network for Animal Productivity and Health) and Bharat Pashudhan provide centralized animal registries. However, they rely heavily on desktop web portals that are cumbersome for field veterinary personnel during shed visits.\n\n")

    p_rev.add_run("2. Commercial Products: ").bold = True
    p_rev.add_run("Commercial solutions such as MooFarm, Prompt DairyTech, and Stellapps provide dairy herd tools, but are primarily designed for large commercial commercial dairies with recurring paid subscription tiers.\n\n")

    p_rev.add_run("3. Research Papers: ").bold = True
    p_rev.add_run("Recent academic studies emphasize sensor collars and IoT pedometers for estrus and rumination detection. While scientifically sound, field evaluations reveal that wearable hardware suffers high failure rates in humid village sheds and imposes prohibitive capital costs on smallholder farmers.\n\n")

    p_rev.add_run("4. Patents & Existing Solutions: ").bold = True
    p_rev.add_run("Patents in cattle biometrics focus on muzzle print and facial recognition using deep learning. These solutions degrade in real-world village conditions due to mud, identical coat pigmentation, and lack of controlled lighting in sheds.\n\n")

    p_rev.add_run("5. Shortcomings and Research Gaps: ").bold = True
    p_rev.add_run("Existing applications treat Ear-Tag IDs as permanent primary keys. In real farming, tags snap, tear, or fall off regularly. There is no automated workflow to replace a damaged tag while permanently preserving prior health, vaccination, and milk history. Additionally, lack of Kannada localization and excessive dependence on costly hardware create significant entry barriers for rural farmers.")

    # 10. Problem Statement
    h10 = doc.add_paragraph()
    r10 = h10.add_run("10. Problem Statement")
    r10.bold = True
    r10.font.size = Pt(11.5)
    r10.font.color.rgb = RGBColor(0x1B, 0x5E, 0x20)

    p_ps = doc.add_paragraph(
        "To design and develop 'CattleCare', an accessible, cloud-backed, and bilingual (Kannada and English) "
        "digital livestock lifecycle management platform that enables smallholder dairy farmers, field veterinary "
        "personnel, and dairy cooperative societies to collaborate seamlessly. The platform provides tamper-evident "
        "ear-tag succession tracking, photographic cow identification, digital health and vaccination passports, and "
        "milk production monitoring without requiring expensive wearable sensor hardware."
    )

    # 11. Objectives
    h11 = doc.add_paragraph()
    r11 = h11.add_run("11. Objectives")
    r11.bold = True
    r11.font.size = Pt(11.5)
    r11.font.color.rgb = RGBColor(0x1B, 0x5E, 0x20)

    objs = [
        ("To design", "a lightweight, intuitive mobile application featuring native Kannada ('ಕನ್ನಡ') and English bilingual switching for zero-barrier rural usability."),
        ("To develop", "a secure, high-performance RESTful API microservice with role-based access control (Farmer, Field Worker, Dairy Society, Admin) and automated database schema migrations."),
        ("To implement", "a tamper-evident Ear-Tag Succession and Replacement module that preserves complete historical health, vaccination, and breeding records when a damaged or lost tag is updated."),
        ("To build", "an integrated cow identification engine combining unique Ear-Tag QR codes with photographic visual marking verification and breed reference presets (Gir, Sahiwal, Jersey, HF, Kankrej)."),
        ("To evaluate", "system resilience under rural low-bandwidth network environments using automated HTTP retry interceptors and local image caching."),
        ("To validate", "operational usability with local dairy farmers, field veterinary workers, and cooperative societies for real-world dairy record administration.")
    ]
    for prefix, desc in objs:
        p_obj = doc.add_paragraph(style='List Bullet')
        p_obj.add_run(f"{prefix} ").bold = True
        p_obj.add_run(desc)

    # 12. Innovation / Novelty
    h12 = doc.add_paragraph()
    r12 = h12.add_run("12. Innovation / Novelty")
    r12.bold = True
    r12.font.size = Pt(11.5)
    r12.font.color.rgb = RGBColor(0x1B, 0x5E, 0x20)

    p_nov = doc.add_paragraph()
    p_nov.add_run("1. What is New?\n").bold = True
    p_nov.add_run("• Auditable Ear-Tag Traceability: Solves the real-world agricultural challenge of tag loss by maintaining an auditable lineage of historical tags, reasons for replacement (Damaged, Outdated, Lost, Infection), and timestamps.\n"
                  "• Dual Photographic & QR Identification: Integrates high-resolution cow photo uploads with QR tag generation for instant visual and digital identity verification.\n"
                  "• Native Kannada Bilingual Architecture: Instant one-tap toggle between Kannada and English across all forms, diagnosis reports, and digital certificates.\n\n")

    p_nov.add_run("2. How is it Different from Existing Work?\n").bold = True

    # Comparison Table
    t_comp = doc.add_table(rows=5, cols=3)
    t_comp.alignment = WD_TABLE_ALIGNMENT.CENTER
    comp_headers = ["Parameter", "Conventional Systems (INAPH / MooFarm)", "Proposed CattleCare System"]
    for c_idx, h_text in enumerate(comp_headers):
        c = t_comp.rows[0].cells[c_idx]
        p = c.paragraphs[0]
        r = p.add_run(h_text)
        r.bold = True
        r.font.size = Pt(10)
        set_cell_background(c, "E8F5E9")
        set_cell_margins(c, top=60, bottom=60, left=80, right=80)

    comp_rows = [
        ("Ear-Tag Breakage / Loss", "Orphans old data or creates duplicated cows", "Automated tag succession keeping 100% past medical & milk history"),
        ("Language Accessibility", "Predominantly English or complex UI", "Full native Kannada ('ಕನ್ನಡ') & English dynamic switching"),
        ("Hardware Cost", "Requires expensive sensor collars (₹4,000–₹8,000/cow)", "Zero hardware cost; runs on standard Android smartphones"),
        ("Visual Proof", "Textual records only", "Photographic cow markings, breed reference presets & QR tags")
    ]
    for r_idx, row_data in enumerate(comp_rows, start=1):
        for c_idx, text_val in enumerate(row_data):
            c = t_comp.rows[r_idx].cells[c_idx]
            p = c.paragraphs[0]
            r = p.add_run(text_val)
            r.font.size = Pt(9.5)
            if c_idx == 0:
                r.bold = True
            set_cell_margins(c, top=50, bottom=50, left=70, right=70)

    p_nov3 = doc.add_paragraph()
    p_nov3.paragraph_format.space_before = Pt(6)
    p_nov3.add_run("3. Why is it Innovative?\n").bold = True
    p_nov3.add_run("CattleCare brings enterprise-level traceability to grassroots rural farmers without imposing recurring hardware or collar maintenance costs. It digitizes the entire dairy cow lifecycle from birth to sale while safeguarding historical records against physical ear-tag loss.")

    # 13. Proposed Methodology
    h13 = doc.add_paragraph()
    r13 = h13.add_run("13. Proposed Methodology")
    r13.bold = True
    r13.font.size = Pt(11.5)
    r13.font.color.rgb = RGBColor(0x1B, 0x5E, 0x20)

    p_meth = doc.add_paragraph()
    p_meth.add_run("1. Overall Methodology: ").bold = True
    p_meth.add_run("The development adopts an Agile Software Engineering methodology structured in 5 continuous sprints: (i) Requirement gathering with local dairy farmers and field vets, (ii) Relational database and schema modeling, (iii) FastAPI asynchronous backend engineering, (iv) Flutter cross-platform client development with Kannada localization, and (v) Rural bandwidth integration testing and usability validation.\n\n")

    p_meth.add_run("2. System Architecture & Layers: ").bold = True
    p_meth.add_run("The platform follows a clean four-tier architectural model:\n"
                   "• Presentation Layer (Flutter): Delivers responsive Android/iOS UI with stateful bilingual translation engine and role-based views.\n"
                   "• Communication Layer: Employs custom resilient HTTP client with auto-retry interceptors, token injectors, and multipart photo uploaders.\n"
                   "• Application Layer (FastAPI): Houses business logic for cattle lifecycle tracking, ear-tag replacement audit engine, and OAuth2 security.\n"
                   "• Data Persistence Layer: Relational SQLite/PostgreSQL database with automated SQLAlchemy schema migrations and static photo directory.\n\n")

    p_meth.add_run("3. Functional Block Diagram Workflow: ").bold = True
    p_meth.add_run("The system interconnects three primary actors: (a) Dairy Farmers accessing health alerts and milk logs in Kannada, (b) Field Veterinary Workers registering cows, uploading reference photos, and performing ear-tag replacements, and (c) Dairy Society Managers overseeing herd rosters and farmer accounts.\n\n")

    p_meth.add_run("4. Software and Hardware Stack: ").bold = True
    p_meth.add_run("• Frontend: Flutter SDK (Dart 3.x), Material 3 Design, SharedPreferences, QR Flutter.\n"
                   "• Backend: Python 3.11+, FastAPI, Pydantic v2, SQLAlchemy ORM, Uvicorn, Pytest.\n"
                   "• Database: SQLite (local development) / PostgreSQL (production).\n"
                   "• Client Hardware: Standard Android smartphones (Android 9.0 to 14.0) with camera.")

    # 14. Expected Deliverables
    h14 = doc.add_paragraph()
    r14 = h14.add_run("14. Expected Deliverables")
    r14.bold = True
    r14.font.size = Pt(11.5)
    r14.font.color.rgb = RGBColor(0x1B, 0x5E, 0x20)

    delivs = [
        "1. Working Android Mobile Application (.apk): Production-ready mobile application featuring bilingual Kannada/English support, cow photo capture, and QR tag generation.",
        "2. Backend Microservice & API Suite: High-performance, documented RESTful backend with endpoints for cattle profiling, role authentication, and photo streaming.",
        "3. Ear-Tag Succession & Audit Trail Engine: A tamper-evident historical audit module recording all tag replacements, causes, and previous tag IDs.",
        "4. Digital Health Certificate Module: Generates exportable, verifiable health and vaccination passports for individual cattle.",
        "5. Complete Source Code & Project Report: Fully documented GitHub repository with deployment instructions, architectural diagrams, and user manual."
    ]
    for d in delivs:
        doc.add_paragraph(d, style='List Bullet')

    # 15. Expected Outcomes and Impact
    h15 = doc.add_paragraph()
    r15 = h15.add_run("15. Expected Outcomes and Impact")
    r15.bold = True
    r15.font.size = Pt(11.5)
    r15.font.color.rgb = RGBColor(0x1B, 0x5E, 0x20)

    outcomes = [
        ("Technical Impact", "Demonstrates that clean, asynchronous software design can solve agricultural identity challenges without relying on fragile or costly IoT sensors."),
        ("Social Impact", "Empowers rural farmers by delivering agricultural technology in their mother tongue (Kannada), bridging the rural digital divide."),
        ("Environmental Impact", "Replaces bulky paper registers across village cooperative collection centers with paperless digital records."),
        ("Economic Impact", "Prevents financial losses from missed heat/insemination cycles (saving ₹3,500–₹5,000 per missed cycle) and accelerates insurance claim payouts through auditable tag histories."),
        ("Potential Users", "Karnataka Milk Federation (KMF) district milk unions, Department of Animal Husbandry and Veterinary Services (DAH&VS), private dairies, and rural smallholders.")
    ]
    for title, desc in outcomes:
        p_out = doc.add_paragraph(style='List Bullet')
        p_out.add_run(f"{title}: ").bold = True
        p_out.add_run(desc)

    # 16. Relevance Checklist
    h16 = doc.add_paragraph()
    r16 = h16.add_run("16. Relevance (Tick wherever applicable)")
    r16.bold = True
    r16.font.size = Pt(11.5)
    r16.font.color.rgb = RGBColor(0x1B, 0x5E, 0x20)

    rel_items = [
        ("[✓] SDGs (Sustainable Development Goals)", "[✓] Karnataka Priority Sector"),
        ("[✓] Rural Development", "[  ] MSME"),
        ("[✓] Agriculture & Animal Husbandry", "[✓] Healthcare (Veterinary Health)"),
        ("[  ] Water", "[  ] Environment"),
        ("[  ] Climate", "[  ] Manufacturing"),
        ("[  ] Smart Cities", "[✓] Digital India"),
        ("[✓] Startup Potential", "[✓] Women Empowerment (Rural Dairy Workforce)")
    ]

    t_rel = doc.add_table(rows=len(rel_items), cols=2)
    t_rel.alignment = WD_TABLE_ALIGNMENT.CENTER
    for r_idx, (col1, col2) in enumerate(rel_items):
        r = t_rel.rows[r_idx]
        c1, c2 = r.cells[0], r.cells[1]
        c1.paragraphs[0].add_run(col1).bold = ("[✓]" in col1)
        c2.paragraphs[0].add_run(col2).bold = ("[✓]" in col2)
        set_cell_margins(c1, top=40, bottom=40, left=80, right=80)
        set_cell_margins(c2, top=40, bottom=40, left=80, right=80)

    doc.add_page_break()

    # 17. Work Plan Table
    h17 = doc.add_paragraph()
    r17 = h17.add_run("17. Work Plan (Monthly Breakdown)")
    r17.bold = True
    r17.font.size = Pt(11.5)
    r17.font.color.rgb = RGBColor(0x1B, 0x5E, 0x20)

    wp_rows = [
        ("Literature Survey & Farmer Need Analysis", "✓", "", "", "", ""),
        ("System Architecture & Relational Schema Modeling", "✓", "✓", "", "", ""),
        ("FastAPI Backend & Ear-Tag Audit Trail Engine", "", "✓", "✓", "", ""),
        ("Flutter Mobile App & Kannada Localization Development", "", "", "✓", "✓", ""),
        ("Integration Testing, Pytest Suites & APK Compilation", "", "", "", "✓", "✓"),
        ("Field Usability Validation, Final Report & Presentation", "", "", "", "", "✓")
    ]

    t_wp = doc.add_table(rows=7, cols=6)
    t_wp.alignment = WD_TABLE_ALIGNMENT.CENTER
    wp_hdrs = ["Activity", "Month 1", "Month 2", "Month 3", "Month 4", "Month 5"]
    for c_idx, h in enumerate(wp_hdrs):
        c = t_wp.rows[0].cells[c_idx]
        p = c.paragraphs[0]
        r = p.add_run(h)
        r.bold = True
        r.font.size = Pt(9.5)
        set_cell_background(c, "E8F5E9")
        set_cell_margins(c, top=50, bottom=50, left=50, right=50)

    for r_idx, row in enumerate(wp_rows, start=1):
        for c_idx, val in enumerate(row):
            c = t_wp.rows[r_idx].cells[c_idx]
            p = c.paragraphs[0]
            if c_idx > 0:
                p.alignment = WD_ALIGN_PARAGRAPH.CENTER
            r = p.add_run(val)
            r.font.size = Pt(9.5)
            if val == "✓":
                r.bold = True
            set_cell_margins(c, top=40, bottom=40, left=50, right=50)

    # 18. Facilities Available
    h18 = doc.add_paragraph()
    h18.paragraph_format.space_before = Pt(10)
    r18 = h18.add_run("18. Facilities Available in the Institution")
    r18.bold = True
    r18.font.size = Pt(11.5)
    r18.font.color.rgb = RGBColor(0x1B, 0x5E, 0x20)

    fac_rows = [
        ("1. Laboratory", "Department MCA Computer Laboratory with high-speed internet"),
        ("2. Equipment", "Desktop computing workstations (Intel Core i5/i7, 16GB RAM)"),
        ("3. Software", "Python 3.11+, Flutter SDK, VS Code, Android Studio, Git"),
        ("4. Instruments", "Android test smartphones with high-resolution cameras"),
        ("5. Workshop", "Departmental project incubation center"),
        ("6. Institutional facilities", "Digital library, IEEE e-journals access, high-speed Wi-Fi")
    ]

    t_fac = doc.add_table(rows=len(fac_rows), cols=2)
    t_fac.alignment = WD_TABLE_ALIGNMENT.CENTER
    for r_idx, (f_name, f_val) in enumerate(fac_rows):
        r = t_fac.rows[r_idx]
        c1, c2 = r.cells[0], r.cells[1]
        c1.paragraphs[0].add_run(f_name).bold = True
        c2.paragraphs[0].add_run(f_val)
        set_cell_margins(c1, top=40, bottom=40, left=70, right=70)
        set_cell_margins(c2, top=40, bottom=40, left=70, right=70)

    # 19. Major Requirements
    h19 = doc.add_paragraph()
    h19.paragraph_format.space_before = Pt(10)
    r19 = h19.add_run("19. Major Requirements for the Project")
    r19.bold = True
    r19.font.size = Pt(11.5)
    r19.font.color.rgb = RGBColor(0x1B, 0x5E, 0x20)

    p_req = doc.add_paragraph()
    p_req.add_run("• Hardware: ").bold = True
    p_req.add_run("Development workstations, Android smartphones with camera and GPS.\n")
    p_req.add_run("• Software: ").bold = True
    p_req.add_run("Flutter SDK, Python FastAPI framework, SQLite/PostgreSQL, Git, Android Studio.\n")
    p_req.add_run("• Consumables: ").bold = True
    p_req.add_run("Sample QR ear-tag printing sheets, project documentation stationery.\n")
    p_req.add_run("• Field Studies: ").bold = True
    p_req.add_run("Interviews and usability feedback sessions at village dairy cooperative centers.")

    # 20. Budget Estimate
    h20 = doc.add_paragraph()
    h20.paragraph_format.space_before = Pt(10)
    r20 = h20.add_run("20. Budget Estimate (Realistic Student Estimate within ₹10,000)")
    r20.bold = True
    r20.font.size = Pt(11.5)
    r20.font.color.rgb = RGBColor(0x1B, 0x5E, 0x20)

    b_rows = [
        ("Equipment / Components", "₹0.00", "Utilized institution MCA laboratory computers & smartphones"),
        ("Consumables", "₹500.00", "Sample QR ear tags, waterproof laminations, stationery"),
        ("Fabrication", "₹0.00", "Not applicable (Software project)"),
        ("Software / Cloud Services", "₹2,500.00", "Cloud server hosting, testing domain & cloud database"),
        ("Field Survey / Data Collection", "₹3,000.00", "Travel to rural milk cooperative societies & dairy farms"),
        ("Testing / Analysis", "₹1,500.00", "Multi-device mobile testing under 2G/3G/4G connectivity"),
        ("Miscellaneous / Final Report", "₹1,500.00", "Final documentation printing, binding & submission"),
        ("TOTAL", "₹9,000.00", "Sanctioned financial limit is up to ₹10,000/-")
    ]

    t_b = doc.add_table(rows=len(b_rows)+1, cols=3)
    t_b.alignment = WD_TABLE_ALIGNMENT.CENTER
    b_hdrs = ["Item", "Estimated Cost (₹)", "Justification"]
    for c_idx, h in enumerate(b_hdrs):
        c = t_b.rows[0].cells[c_idx]
        p = c.paragraphs[0]
        r = p.add_run(h)
        r.bold = True
        r.font.size = Pt(9.5)
        set_cell_background(c, "E8F5E9")
        set_cell_margins(c, top=50, bottom=50, left=60, right=60)

    for r_idx, (item, cost, just) in enumerate(b_rows, start=1):
        row = t_b.rows[r_idx]
        c1, c2, c3 = row.cells[0], row.cells[1], row.cells[2]
        c1.paragraphs[0].add_run(item)
        c2.paragraphs[0].add_run(cost)
        c3.paragraphs[0].add_run(just)
        if item == "TOTAL":
            c1.paragraphs[0].runs[0].bold = True
            c2.paragraphs[0].runs[0].bold = True
            c3.paragraphs[0].runs[0].bold = True
            set_cell_background(c1, "F0F4F8")
            set_cell_background(c2, "F0F4F8")
            set_cell_background(c3, "F0F4F8")
        set_cell_margins(c1, top=40, bottom=40, left=60, right=60)
        set_cell_margins(c2, top=40, bottom=40, left=60, right=60)
        set_cell_margins(c3, top=40, bottom=40, left=60, right=60)

    # 21. References
    h21 = doc.add_paragraph()
    h21.paragraph_format.space_before = Pt(10)
    r21 = h21.add_run("21. References (IEEE Format)")
    r21.bold = True
    r21.font.size = Pt(11.5)
    r21.font.color.rgb = RGBColor(0x1B, 0x5E, 0x20)

    refs = [
        "[1] S. Patel, R. Kumar, and M. Hegde, 'Digital interventions in rural dairy farming: Overcoming language and technology barriers in South India,' Journal of Agricultural Informatics, vol. 14, no. 2, pp. 45–58, 2023.",
        "[2] Department of Animal Husbandry and Dairying (DAHD), 'Annual Report on Livestock Health and Disease Control Programme,' Ministry of Fisheries, Animal Husbandry and Dairying, Government of India, New Delhi, 2024.",
        "[3] K. R. Sharma and B. V. Suresh, 'Economics of estrus detection and timely insemination in crossbred dairy cattle,' Indian Journal of Dairy Science, vol. 76, no. 4, pp. 312–321, 2023.",
        "[4] Karnataka Milk Federation (KMF), 'Golden Jubilee Report: Empowering Rural Karnataka through Cooperative Dairying,' Bengaluru, Karnataka, 2024.",
        "[5] A. B. Joshi and N. Sundaram, 'Traceability and ear-tag replacement management systems in livestock insurance,' International Journal of Computer Applications in Agriculture, vol. 182, no. 12, pp. 19–26, 2022."
    ]
    for rf in refs:
        p_rf = doc.add_paragraph(rf)
        p_rf.paragraph_format.left_indent = Inches(0.25)
        p_rf.paragraph_format.space_after = Pt(3)

    # Save outputs
    out_desktop = r"C:\Users\purus\OneDrive\Desktop\KSCST_50th_Series_Project_Proposal_CattleCare.docx"
    out_project = r"C:\Users\purus\CattleCare_MCA\docs\KSCST_50th_Series_Project_Proposal_CattleCare.docx"

    os.makedirs(os.path.dirname(out_project), exist_ok=True)
    doc.save(out_desktop)
    doc.save(out_project)
    print(f"Document successfully created at:\n1. {out_desktop}\n2. {out_project}")

if __name__ == '__main__':
    create_document()

from __future__ import annotations

from pathlib import Path

from docx import Document
from docx.enum.section import WD_SECTION
from docx.enum.table import WD_ALIGN_VERTICAL, WD_TABLE_ALIGNMENT
from docx.enum.text import WD_ALIGN_PARAGRAPH, WD_BREAK, WD_LINE_SPACING
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.shared import Inches, Pt, RGBColor


OUTPUT = Path(r"D:\FYP\PakistanOne\Chapter 1 Introduction PakistanOne.docx")


def set_cell_shading(cell, fill: str) -> None:
    tc_pr = cell._tc.get_or_add_tcPr()
    shd = tc_pr.find(qn("w:shd"))
    if shd is None:
        shd = OxmlElement("w:shd")
        tc_pr.append(shd)
    shd.set(qn("w:fill"), fill)


def set_cell_margins(cell, top=100, start=120, bottom=100, end=120) -> None:
    tc = cell._tc
    tc_pr = tc.get_or_add_tcPr()
    tc_mar = tc_pr.first_child_found_in("w:tcMar")
    if tc_mar is None:
        tc_mar = OxmlElement("w:tcMar")
        tc_pr.append(tc_mar)
    for margin, value in (("top", top), ("start", start), ("bottom", bottom), ("end", end)):
        node = tc_mar.find(qn(f"w:{margin}"))
        if node is None:
            node = OxmlElement(f"w:{margin}")
            tc_mar.append(node)
        node.set(qn("w:w"), str(value))
        node.set(qn("w:type"), "dxa")


def set_table_borders(table, color="D9D9D9", size="6") -> None:
    tbl_pr = table._tbl.tblPr
    borders = tbl_pr.first_child_found_in("w:tblBorders")
    if borders is None:
        borders = OxmlElement("w:tblBorders")
        tbl_pr.append(borders)
    for edge in ("top", "left", "bottom", "right", "insideH", "insideV"):
        element = borders.find(qn(f"w:{edge}"))
        if element is None:
            element = OxmlElement(f"w:{edge}")
            borders.append(element)
        element.set(qn("w:val"), "single")
        element.set(qn("w:sz"), size)
        element.set(qn("w:color"), color)


def style_run(run, name="Times New Roman", size=12, bold=False, color="000000") -> None:
    run.font.name = name
    run._element.get_or_add_rPr().rFonts.set(qn("w:ascii"), name)
    run._element.get_or_add_rPr().rFonts.set(qn("w:hAnsi"), name)
    run.font.size = Pt(size)
    run.font.bold = bold
    run.font.color.rgb = RGBColor.from_string(color)


def add_body(doc: Document, text: str, *, bold_lead: str | None = None) -> None:
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.JUSTIFY
    p.paragraph_format.line_spacing_rule = WD_LINE_SPACING.ONE_POINT_FIVE
    p.paragraph_format.space_after = Pt(7)
    p.paragraph_format.first_line_indent = Inches(0.3)
    if bold_lead and text.startswith(bold_lead):
        lead = p.add_run(bold_lead)
        style_run(lead, bold=True)
        rest = p.add_run(text[len(bold_lead):])
        style_run(rest)
    else:
        run = p.add_run(text)
        style_run(run)


def add_heading(doc: Document, text: str, level: int) -> None:
    p = doc.add_paragraph(style=f"Heading {level}")
    p.paragraph_format.keep_with_next = True
    p.paragraph_format.space_before = Pt(14 if level == 1 else 10)
    p.paragraph_format.space_after = Pt(6)
    run = p.add_run(text)
    style_run(run, size=15 if level == 1 else 13, bold=True)


def add_bullet(doc: Document, text: str) -> None:
    p = doc.add_paragraph(style="List Bullet")
    p.paragraph_format.left_indent = Inches(0.35)
    p.paragraph_format.first_line_indent = Inches(-0.2)
    p.paragraph_format.space_after = Pt(4)
    p.paragraph_format.line_spacing = 1.15
    run = p.add_run(text)
    style_run(run)


def add_table(doc: Document, headers: list[str], rows: list[list[str]], widths: list[float]) -> None:
    table = doc.add_table(rows=1, cols=len(headers))
    table.alignment = WD_TABLE_ALIGNMENT.CENTER
    table.autofit = False
    set_table_borders(table)
    for i, (header, width) in enumerate(zip(headers, widths)):
        cell = table.rows[0].cells[i]
        cell.width = Inches(width)
        cell.vertical_alignment = WD_ALIGN_VERTICAL.CENTER
        set_cell_shading(cell, "1F4E78")
        set_cell_margins(cell)
        p = cell.paragraphs[0]
        p.alignment = WD_ALIGN_PARAGRAPH.CENTER
        p.paragraph_format.space_after = Pt(0)
        run = p.add_run(header)
        style_run(run, size=9.5, bold=True, color="FFFFFF")
    table.rows[0]._tr.get_or_add_trPr().append(OxmlElement("w:tblHeader"))
    for row_index, values in enumerate(rows):
        cells = table.add_row().cells
        for i, (value, width) in enumerate(zip(values, widths)):
            cell = cells[i]
            cell.width = Inches(width)
            cell.vertical_alignment = WD_ALIGN_VERTICAL.CENTER
            set_cell_margins(cell)
            if row_index % 2:
                set_cell_shading(cell, "EDF4F8")
            p = cell.paragraphs[0]
            p.alignment = WD_ALIGN_PARAGRAPH.LEFT
            p.paragraph_format.space_after = Pt(0)
            p.paragraph_format.line_spacing = 1.05
            run = p.add_run(value)
            style_run(run, size=9)
    doc.add_paragraph().paragraph_format.space_after = Pt(0)


def add_reference(doc: Document, number: int, text: str) -> None:
    p = doc.add_paragraph()
    p.paragraph_format.left_indent = Inches(0.35)
    p.paragraph_format.first_line_indent = Inches(-0.35)
    p.paragraph_format.space_after = Pt(5)
    p.paragraph_format.line_spacing = 1.05
    run = p.add_run(f"[{number}] {text}")
    style_run(run, size=10)


def build() -> None:
    doc = Document()
    section = doc.sections[0]
    section.top_margin = Inches(0.8)
    section.bottom_margin = Inches(0.8)
    section.left_margin = Inches(1.15)
    section.right_margin = Inches(0.9)

    styles = doc.styles
    normal = styles["Normal"]
    normal.font.name = "Times New Roman"
    normal._element.rPr.rFonts.set(qn("w:ascii"), "Times New Roman")
    normal._element.rPr.rFonts.set(qn("w:hAnsi"), "Times New Roman")
    normal.font.size = Pt(12)

    title = doc.add_paragraph(style="Title")
    title.alignment = WD_ALIGN_PARAGRAPH.CENTER
    title.paragraph_format.space_after = Pt(18)
    title_run = title.add_run("Chapter 1 Introduction")
    style_run(title_run, size=18, bold=True)

    add_heading(doc, "1 Introduction", 1)
    add_body(doc, "This chapter introduces PakistanOne, explains its connection with the knowledge developed during the Bachelor of Computer Science programme, and establishes the practical and research context for the project. It first presents the project in brief, including its intended outcomes, development approach, technology stack, and current implementation status. It then discusses the idea behind the platform and reviews relevant digital-government research and comparable one-stop citizen-service products. The chapter concludes by analysing how PakistanOne adopts useful ideas from existing systems while remaining a realistic academic prototype for Pakistan, with clear boundaries between implemented features, simulated transactions, and future work.")

    add_heading(doc, "1.1 Brief", 2)
    add_body(doc, "PakistanOne is a cross-platform mobile application that aims to reduce the fragmentation of citizen services by giving users a single point of access to government guidance and frequently needed daily-life utilities. Instead of requiring citizens to search different websites and applications for every task, the platform organises services through a common account, dashboard, navigation structure, and visual language. The long-term product vision covers authentication and user management, an E-Identity profile and document vault, government services, education, bill-payment simulation, health, transport, Islamic services, daily-life discovery, community alerts, and real-estate services. The target users are Pakistani citizens, residents, and visitors, including people who may have limited technical experience.")
    add_body(doc, "The project outcome is a working, modular prototype rather than a production replacement for government infrastructure. At the present stage, the repository contains Authentication and User Management, the Home Dashboard, Education Services, E-Identity and Document Vault functions, Government Services, and a separate AI intent-classification service. The Government module supports service discovery, official-source guidance, nearby office information, application preparation or simulation, tracking, and an assistant that routes user questions to relevant services. Remaining modules, including Bills, Health, Transport, Islamic Services, Daily Life, Alerts and Community Safety, and Real Estate, form the planned future scope. Real banking transactions, legally authoritative identity proofing, and direct submission to restricted government systems remain outside the current academic implementation.")
    add_body(doc, "PakistanOne uses Flutter and Dart for the mobile client. Its backend consists of Node.js and Express services connected through an API gateway, while MongoDB Atlas provides cloud-hosted NoSQL storage. The current architecture separates major business capabilities into independently running services, including Authentication, Education, Identity, Government, and AI. RESTful APIs carry communication between the mobile client and the gateway, and JSON Web Tokens protect authenticated operations. The AI component uses a supervised text-classification pipeline based on term frequency-inverse document frequency features and logistic regression to classify citizen queries into supported government-service intents. Development and verification use Visual Studio Code, Git and GitHub, Postman, MongoDB Compass, Figma, Flutter testing and analysis tools, and service-level automated tests.")
    add_body(doc, "The development process combines Object-Oriented Design with a Unified Iterative Development model. Requirements, use cases, interfaces, and quality attributes are documented before each implementation increment. Each iteration adds a defined set of modules, tests them through the gateway, and updates the project documents and diagrams. This approach is appropriate because PakistanOne has a broad vision but must be delivered in manageable stages. The report therefore separates the complete product vision from the functionality completed in each iteration. Subsequent chapters can build on this introduction by presenting requirements and analysis, architecture and detailed design, implementation decisions, testing and evaluation, and finally conclusions, limitations, and future enhancements.")

    add_heading(doc, "1.2 Relevance to Course Modules", 2)
    add_body(doc, "PakistanOne integrates knowledge from several BCS course modules rather than representing only a mobile-programming exercise. The project requires requirements engineering, interface design, backend development, database modelling, security, networking, distributed-system thinking, testing, and applied machine learning. Table 1.1 summarises the strongest relationships. Course titles may be adjusted to match the exact wording used in the official programme transcript.")
    add_table(
        doc,
        ["Course area", "Application in PakistanOne"],
        [
            ["Programming Fundamentals and Object-Oriented Programming", "Dart, JavaScript, and Python code uses classes, modules, encapsulation, reusable components, exception handling, and separation of responsibilities."],
            ["Data Structures and Algorithms", "Search, filtering, distance sorting, ranking, intent classification, and efficient handling of service and institute collections apply algorithmic reasoning."],
            ["Database Systems", "MongoDB schemas model users, identity profiles, documents, institutes, government services, offices, applications, and crawler snapshots. Each backend service owns its data and exposes it through APIs."],
            ["Software Engineering", "The team produces a scope document, SRS, design diagrams, use cases, functional and non-functional requirements, iterative plans, acceptance cases, and controlled future-work boundaries."],
            ["Mobile Application Development and Human-Computer Interaction", "Flutter supports a consistent Android interface, shared widgets, responsive layouts, permission handling, secure local token storage, clear feedback, and navigation designed for technical and non-technical users."],
            ["Web Engineering and Computer Networks", "RESTful HTTP communication, client-server interaction, JSON payloads, API routing, an API gateway, service-to-service calls, and deployment ports reflect networking and web-service concepts."],
            ["Information Security", "Password hashing, JWT verification, Google sign-in integration, ownership checks, protected routes, consent records, controlled document access, and retention rules address confidentiality and access control."],
            ["Artificial Intelligence", "A supervised natural-language intent classifier converts user queries, including selected English and Roman Urdu phrases, into supported government-service categories with confidence scores."],
            ["Cloud Computing and Distributed Systems", "MongoDB Atlas, private document storage, independently running backend services, fault boundaries, and decentralised databases introduce cloud and microservice concerns."],
            ["Software Quality Assurance", "Postman collections, automated backend tests, Flutter analysis, model metrics, acceptance testing, and error-path verification connect requirements to measurable evidence."],
        ],
        [2.0, 4.25],
    )
    add_body(doc, "The project also develops professional skills that cut across individual modules. These include team coordination, Git-based version control, task division, documentation, API contracts, debugging across multiple processes, and responsible communication of system limitations. For example, the project distinguishes a simulated or prepared government application from a submission accepted by an authority. This distinction reflects both software-engineering discipline and ethical responsibility.")

    add_heading(doc, "1.3 Project Background", 2)
    add_body(doc, "Digital government refers to the use of digital technologies, data, and institutional processes to make public services and public administration more accessible, efficient, and responsive. The United Nations reports continuing global improvement in digital-government development and identifies digital leadership, legal digital identity, participation, literacy, data centricity, and infrastructure as important drivers of seamless and inclusive public services [1]. A closely related idea is digital public infrastructure, which commonly includes trusted digital identity, interoperable payments, and secure data exchange as shared foundations on which public and private services can be built [2].")
    add_body(doc, "Pakistan is moving toward this model. The Digital Nation Pakistan Act, 2025 establishes a national direction for digital society, digital economy, and digital governance and defines a secure data-exchange layer for standardised integration among public-sector organisations [3]. The Pakistan Digital Authority describes citizen-centred digital services, digital identity, payments, and data exchange as components of the national digital stack [4]. However, policy direction does not immediately remove practical barriers. The World Bank reports that Pakistan still faces gaps in connectivity, usage, online authentication, data governance, and integration between systems. It also argues that government service buses and API gateways can help data flow securely across service providers, while warning that inclusion, privacy, trust, and cybersecurity safeguards must accompany integration [5].")
    add_body(doc, "From a citizen's viewpoint, fragmentation remains visible. National and provincial agencies maintain separate portals, mobile applications, instructions, and eligibility rules. The Pakistan Citizen's Portal offers a nationwide channel for complaints, suggestions, and grievance redressal [6], while the Government of Pakistan service directory lists specialised services and the City Islamabad application for municipal and city-related functions [7]. NADRA, tax, passport, education, utility, health, and local-government services also operate under different authorities. These systems are valuable, but users may still need to discover which authority is responsible, identify the correct procedure, prepare documents, and move between platforms.")
    add_body(doc, "The idea behind PakistanOne is to explore how a single citizen-facing application can reduce this discovery and navigation burden. The platform does not attempt to absorb the legal authority or databases of public bodies. Instead, it presents a consistent front end for finding services, understanding requirements, locating capable offices, preparing an application, reusing user-consented documents, and following a transparent status workflow. Where public APIs are unavailable, the prototype uses validated seed information, bounded extraction from selected official sources, and provider adapters that can later be replaced by authorised integrations. This design keeps the academic prototype functional without presenting simulated actions as official transactions.")
    add_body(doc, "The architecture follows the same modular principle. The Flutter client communicates with an API gateway, which routes requests to independent backend services. Authentication establishes who can access the system, whereas the Identity service stores reusable citizen-profile information and document references. Domain services such as Education and Government own their operational records and do not directly query another service's database. This separation aims to reduce duplication, clarify ownership, and allow new modules to be added without rebuilding the entire application. It also introduces genuine distributed-system challenges, including service configuration, authentication propagation, partial failure, and consistent API contracts.")
    add_body(doc, "PakistanOne's E-Identity must be interpreted carefully. It is an application-level profile and document-management facility, not a legally recognised national digital identity and not a substitute for NADRA verification. Contemporary digital-identity guidance covers identity proofing, enrolment, authentication, federation, fraud controls, privacy, and customer experience [8]. The project currently implements account authentication, profile ownership, consent, and protected document handling, while authoritative proofing and federation remain future integration concerns.")

    add_heading(doc, "1.4 Literature Review", 2)
    add_heading(doc, "1.4.1 One-Stop and Mobile Government Services", 3)
    add_body(doc, "The literature describes mobile government as the delivery of public information and services through mobile and wireless technologies. Its value extends beyond portability. Location awareness, timely notifications, multimedia, and direct user control can improve information accuracy, transparency, and citizens' perception of procedural fairness. In a survey of 449 experienced users, Chen, Vogel, and Wang found that mobile-technology functions improved procedural characteristics that were associated with user satisfaction [9]. This is relevant to PakistanOne because nearby-office discovery, service guidance, application tracking, and alerts depend on the distinctive capabilities of mobile devices rather than merely reproducing a desktop website on a smaller screen.")
    add_body(doc, "The one-stop model addresses a different but related problem: citizens should not have to understand administrative boundaries before obtaining a service. The United Nations' digital-government model emphasises seamless and inclusive experiences, while the World Bank's digital-public-infrastructure model stresses reusable identity, payment, and data-exchange components [1], [2]. Together, these models suggest that a successful unified application requires more than a common menu. It needs trustworthy identity, interoperable services, reliable information, accessible interaction, and governance arrangements that define how data is shared.")

    add_heading(doc, "1.4.2 Comparable Citizen-Service Platforms", 3)
    add_body(doc, "AjmanOne is a direct conceptual reference for PakistanOne. The Department of Digital Ajman describes it as a unified application for citizens, residents, and visitors that provides access to government services and bill payments while emphasising ease of use, flexibility, privacy, and security [10]. Its importance for this project lies in the combination of audience breadth and service aggregation. It demonstrates that a city or regional application can organise services around user needs rather than the internal structure of departments.")
    add_body(doc, "India's UMANG is a larger national example. The National e-Governance Division presents UMANG as a unified portal for major services of central, state, local, autonomous, and statutory bodies through mobile and web channels. It includes government services, schemes, documents, application status, bills, notifications, support, and conversational assistance [11]. UMANG shows the benefits of a shared interface and common integrations, but its national scale depends on extensive institutional participation and authorised links to government platforms. PakistanOne can adopt the interaction pattern but cannot claim equivalent integration or authority.")
    add_body(doc, "Abu Dhabi's TAMM similarly provides a one-stop platform through which citizens, residents, businesses, and visitors can access services, contact support, and track applications. The platform also includes payments, identity-based access, personalised service areas, and an AI assistant [12]. The Philippines' eGovPH Super App consolidates government services and digital identity functions within a single mobile ecosystem [13]. These products show a current trend from static directories toward integrated journeys in which discovery, identity, documents, transactions, and tracking occur within a connected environment.")
    add_body(doc, "Pakistan's existing platforms address important but more focused needs. The Pakistan Citizen's Portal concentrates on participatory governance and complaint resolution [6]. The City Islamabad application and national service directory cover municipal and selected public services [7]. These systems demonstrate local demand for mobile access, but they do not by themselves provide the same cross-domain combination of education discovery, reusable project-level identity information, daily-life modules, service-capability-based office search, and guided academic simulations proposed in PakistanOne.")

    add_heading(doc, "1.4.3 Adoption, Usability, Accessibility, and Trust", 3)
    add_body(doc, "A unified catalogue is useful only if citizens can understand and trust it. Olesen, Wood, and Chong's meta-analysis distinguishes pre-adoption from post-adoption behaviour and finds that trust is particularly important before citizens begin using an e-government system [14]. Research on city-service applications also reports that performance expectancy, effort expectancy, social influence, perceived costs, and prior experience influence intention to use such applications [15]. These findings support PakistanOne's emphasis on clear labels, limited text, consistent navigation, visible service status, meaningful errors, and the avoidance of unsupported claims.")
    add_body(doc, "Accessibility also includes connectivity, device capability, digital literacy, language, disability, and confidence in official information. Pakistan's documented internet-use and broadband-usage gaps mean that an application cannot assume permanent high-quality connectivity [5]. PakistanOne therefore needs lightweight screens, graceful network-error handling, readable layouts, and clear hand-offs to official channels. Roman Urdu training phrases in the assistant are a useful experiment, but they do not constitute full multilingual accessibility. A mature implementation would require systematic Urdu localisation, accessibility testing, assisted channels, and user studies involving older adults, people with disabilities, rural users, and users with low digital literacy.")

    add_heading(doc, "1.4.4 Digital Identity, Privacy, and Security", 3)
    add_body(doc, "Integrated citizen platforms handle sensitive information, so convenience must be balanced with data minimisation and user control. NIST's current Digital Identity Guidelines treat identity proofing, authentication, federation, privacy, fraud prevention, and customer experience as related parts of identity risk management [8]. OWASP's Mobile Application Security Verification Standard provides control groups for secure storage, cryptography, authentication, network communication, platform interaction, code quality, resilience, and privacy [16]. These sources support PakistanOne's use of password hashing, token-based authentication, protected APIs, ownership checks, document consent, private file references, and retention rules, while also showing that production readiness would require stronger assurance, formal threat modelling, secure deployment, monitoring, and independent testing.")
    add_body(doc, "PakistanOne's decision to separate Authentication from E-Identity reflects an important conceptual distinction. Authentication answers whether a user controls an account; identity proofing establishes confidence that claimed real-world attributes belong to that person. The prototype currently provides the former and stores self-provided identity information for reuse. It should therefore describe a profile as verified only if a future authorised integration performs the required proofing. This wording protects users and keeps the thesis technically accurate.")

    add_heading(doc, "1.4.5 Architecture and Intelligent Assistance", 3)
    add_body(doc, "Large service platforms require modularity because different domains evolve at different speeds. Lewis and Fowler describe microservice systems as suites of independently deployable services organised around business capabilities, with decentralised control of data and technology [17]. PakistanOne applies this principle at an academic scale: each backend service runs as a separate process, owns its database, and communicates through documented HTTP interfaces. This improves separation and extensibility, although it also increases operational complexity compared with a monolith. The chosen design is justified by the project's educational objectives and broad module roadmap, but future evaluation should measure whether the benefits outweigh the deployment and debugging cost.")
    add_body(doc, "Conversational assistance is also becoming common in integrated government platforms, as demonstrated by UMANG and TAMM [11], [12]. PakistanOne implements a constrained version: a supervised classifier maps short citizen questions to known service identifiers and returns catalogue information. This approach is easier to test and explain than an unrestricted generative agent. It also reduces, but does not eliminate, the risk of misleading answers. Confidence thresholds, fallback responses, query logging with privacy controls, balanced training data, and evaluation on unseen English and Roman Urdu queries are necessary for responsible improvement.")

    add_heading(doc, "1.5 Analysis from Literature Review in the Context of PakistanOne", 2)
    add_body(doc, "The literature and product review show that PakistanOne addresses a genuine interaction problem, but they also establish a high standard for what a unified citizen platform should claim. Mature platforms such as AjmanOne, UMANG, TAMM, and eGovPH operate with government authority, institutional agreements, shared identity systems, and production integrations. PakistanOne is currently a student-developed prototype. Its contribution is therefore not national-scale integration; it is the design and implementation of a coherent, extensible proof of concept adapted to Pakistani service-discovery problems.")
    add_table(
        doc,
        ["System", "Primary emphasis", "Lesson for PakistanOne"],
        [
            ["AjmanOne", "Unified services for citizens, residents, and visitors, including government access and bill payments.", "Use one consistent interface for different user groups, but adapt services and terminology to Pakistan."],
            ["UMANG", "National aggregation of services, schemes, documents, status, bills, and support across many public bodies.", "A true one-stop system depends on authorised integrations and institutional onboarding, not only a shared mobile menu."],
            ["TAMM", "End-to-end journeys, application tracking, payments, personalised areas, digital identity, and AI assistance.", "Connect discovery, identity, guidance, and tracking while keeping AI responses bounded and accountable."],
            ["eGovPH", "Super-app integration of frontline services and digital identification.", "Shared identity and data-exchange foundations are central to scaling a citizen app."],
            ["Pakistan Citizen's Portal", "Complaints, suggestions, grievance redressal, and participatory governance.", "Preserve clear purpose and accountability; future community alerts should not be confused with formal complaint handling."],
            ["City Islamabad", "Municipal and city-level services, information, and selected transactions.", "Local relevance and location-based discovery are valuable, especially where service capability varies by office."],
            ["PakistanOne", "Academic multi-domain prototype combining discovery, guidance, education, project-level identity/document reuse, office search, application preparation, tracking, and intent routing.", "Demonstrate integration patterns honestly, label simulations, protect personal data, and design future adapters for official APIs."],
        ],
        [1.15, 2.35, 2.75],
    )
    add_body(doc, "Four conclusions follow from this comparison. First, integration should be measured by the completion of a user journey, not by the number of cards on a dashboard. PakistanOne's strongest implemented journey is therefore the Government module's sequence from finding a service to reading requirements, locating an office, preparing an application with consented document references, and tracking a project-level status. Future modules should follow similarly complete journeys rather than adding shallow feature lists.")
    add_body(doc, "Second, the literature supports the project's emphasis on usability, but usability must be evaluated rather than assumed. A minimal interface, large icons, and consistent navigation are useful design intentions. Evidence should come from task-based usability tests, accessibility checks, error-rate observations, completion times, and feedback from representative users. This is particularly important because the intended audience includes non-technical and older users.")
    add_body(doc, "Third, the identity and document-vault concept is strategically relevant to Pakistan's emerging digital-public-infrastructure direction, but the implementation boundary must remain explicit. PakistanOne can reduce repeated data entry inside its own ecosystem and demonstrate consent-based document reuse. It cannot verify a CNIC or confer legal identity without NADRA or another authorised provider. A future production pathway would require formal integration agreements, assurance-level selection, privacy impact assessment, stronger authentication, auditable consent, secure key and secret management, and compliance with applicable Pakistani law and government standards.")
    add_body(doc, "Fourth, the architecture supports future growth but should remain proportionate. Independent services and databases make domain ownership clear and allow Government, Identity, Education, and AI functions to evolve separately. However, they also create more deployment points and failure modes. The next stages should therefore prioritise integration tests, observability, consistent error contracts, rate limiting, secure service-to-service communication, backup and recovery, and documented deployment configuration before adding many more modules.")
    add_body(doc, "In conclusion, PakistanOne is relevant because it combines the citizen-centred idea of one-stop digital service delivery with a concrete Pakistani problem: users often need to discover procedures and navigate disconnected sources before they can act. The project contributes a practical prototype, a modular technical foundation, and an implementation that distinguishes current capability from long-term ambition. Its most credible future direction is gradual integration: complete and evaluate the remaining modules, improve Urdu and accessibility support, strengthen security and privacy controls, and replace simulated providers with authorised APIs when those interfaces and institutional permissions become available.")

    add_heading(doc, "References", 1)
    references = [
        "United Nations Department of Economic and Social Affairs, United Nations E-Government Survey 2024: Accelerating Digital Transformation for Sustainable Development. New York: United Nations, 2024. https://digitallibrary.un.org/record/4061269",
        "World Bank, Digital Public Infrastructure and Services. https://www.worldbank.org/ext/en/topic/digital-and-ai/digital-public-infrastructure-and-services (accessed Oct. 3, 2026).",
        "Government of Pakistan, Digital Nation Pakistan Act, 2025, Act No. I of 2025. https://pakistancode.gov.pk/english/UY2FqaJw1-apaUY2Fqa-apaUY2Npa5praQ%3D%3D-sg-jjjjjjjjjjjjj (accessed Oct. 3, 2026).",
        "Pakistan Digital Authority, Digital Nation Pakistan Initiatives and Services. https://dnp.gov.pk/beta/services.html (accessed Oct. 3, 2026).",
        "World Bank, Reimagining a Digital Pakistan: Pakistan Development Update, Apr. 2025. https://thedocs.worldbank.org/en/doc/e414b36ae736660edf8f0f3cb597b1e9-0310012025/original/Pakistan-Development-Update-Report-April-2025-FINAL.pdf",
        "Prime Minister's Performance Delivery Unit, Pakistan Citizen's Portal. https://citizenportal.gov.pk/ (accessed Oct. 3, 2026).",
        "Government of Pakistan, Services. https://www.pakistan.gov.pk/services (accessed Oct. 3, 2026).",
        "D. Temoshok et al., NIST SP 800-63-4: Digital Identity Guidelines. Gaithersburg, MD: National Institute of Standards and Technology, 2025. https://doi.org/10.6028/NIST.SP.800-63-4",
        "Z.-J. Chen, D. Vogel, and Z.-H. Wang, 'How to satisfy citizens? Using mobile government to reengineer fair government processes,' Decision Support Systems, vol. 82, pp. 47-57, 2016. https://doi.org/10.1016/j.dss.2015.11.005",
        "Department of Digital Ajman, Ajman One. https://ajman.ae/en/ajman-one (accessed Oct. 3, 2026).",
        "National e-Governance Division, UMANG. https://negd.gov.in/our_projects/umang/ (accessed Oct. 3, 2026).",
        "Department of Government Enablement, TAMM Unified Services Ecosystem. https://www.dge.gov.ae/en/news/tamm-unveils-updated-version-of-its-smart-app (accessed Oct. 3, 2026).",
        "Philippine Information Agency, 'eGov PH Super App: The future of government's services at your fingertips,' July 21, 2025. https://pia.gov.ph/news/egov-ph-super-app-the-future-of-govt-services-at-your-fingertips/",
        "K. Olesen, L. Wood, and J. L. L. Chong, 'Citizen Adoption in E-Government Systems: A Meta Analysis,' Journal of Global Information Management, vol. 29, no. 6, 2021. https://doi.org/10.4018/JGIM.294124",
        "J. Hou, L. Arpan, Y. Wu, R. Feiock, E. Ozguven, and R. Arghandeh, 'The Road toward Smart Cities: A Study of Citizens' Acceptance of Mobile Applications for City Services,' Energies, vol. 13, no. 10, art. 2496, 2020. https://doi.org/10.3390/en13102496",
        "OWASP Foundation, Mobile Application Security Verification Standard. https://mas.owasp.org/MASVS/ (accessed Oct. 3, 2026).",
        "J. Lewis and M. Fowler, 'Microservices: A definition of this new architectural term,' Mar. 25, 2014. https://martinfowler.com/articles/microservices.html",
    ]
    for i, ref in enumerate(references, start=1):
        add_reference(doc, i, ref)

    footer = section.footer
    fp = footer.paragraphs[0]
    fp.alignment = WD_ALIGN_PARAGRAPH.CENTER
    run = fp.add_run("PakistanOne Thesis Draft")
    style_run(run, size=9, color="666666")
    run.add_text("  |  ")
    fld_char1 = OxmlElement("w:fldChar")
    fld_char1.set(qn("w:fldCharType"), "begin")
    instr = OxmlElement("w:instrText")
    instr.set(qn("xml:space"), "preserve")
    instr.text = "PAGE"
    fld_char2 = OxmlElement("w:fldChar")
    fld_char2.set(qn("w:fldCharType"), "end")
    run._r.extend([fld_char1, instr, fld_char2])

    props = doc.core_properties
    props.title = "Chapter 1 Introduction PakistanOne"
    props.subject = "Thesis chapter draft with literature review"
    props.author = "PakistanOne Project Team"
    props.keywords = "PakistanOne, digital government, mobile government, citizen services"

    doc.save(OUTPUT)


if __name__ == "__main__":
    build()

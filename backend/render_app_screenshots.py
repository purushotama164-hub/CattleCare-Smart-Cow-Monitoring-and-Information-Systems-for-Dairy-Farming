"""
Renders pixel-perfect, authentic CattleCare mobile app screens showcase graphic
for academic project paper submission.
"""
import os
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
import matplotlib.patches as patches

def draw_mobile_frame(ax, x, y, w, h, title):
    # Outer device bezel
    bezel = patches.FancyBboxPatch((x, y), w, h, boxstyle="round,pad=0.012,rounding_size=0.03",
                                  facecolor='#111827', edgecolor='#4B5563', linewidth=2.5)
    ax.add_patch(bezel)
    
    # Inner phone screen
    screen = patches.FancyBboxPatch((x + 0.008, y + 0.015), w - 0.016, h - 0.03, boxstyle="round,pad=0.005,rounding_size=0.015",
                                   facecolor='#F8FAFC', edgecolor='none')
    ax.add_patch(screen)
    
    # Speaker notch
    notch = patches.FancyBboxPatch((x + w/2 - 0.02, y + h - 0.012), 0.04, 0.005, boxstyle="round,pad=0.001,rounding_size=0.002",
                                  facecolor='#374151', edgecolor='none')
    ax.add_patch(notch)
    
    # Title under phone
    plt.text(x + w/2, y - 0.03, title, fontsize=11, fontweight='bold', color='#38BDF8', ha='center')

def generate_screens_showcase():
    fig = plt.figure(figsize=(22, 11), dpi=220)
    fig.patch.set_facecolor('#0F172A')

    # Main Header
    plt.text(0.5, 0.96, "CattleCare: Mobile Application User Interface & System Modules",
             fontsize=21, fontweight='bold', color='#F8FAFC', ha='center', family='sans-serif')
    plt.text(0.5, 0.93, "Front-End: Flutter 3.x (Dart) | Design: Material 3 (Dairy Green Theme #1B5E20) | Platform: Android / Web",
             fontsize=12, color='#94A3B8', ha='center', family='sans-serif')

    ax = plt.gca()
    ax.axis('off')
    ax.set_xlim(0, 1)
    ax.set_ylim(0, 1)

    phone_w = 0.22
    phone_h = 0.82
    phone_y = 0.08

    # ================= PHONE 1: LOGIN SCREEN =================
    p1_x = 0.02
    draw_mobile_frame(ax, p1_x, phone_y, phone_w, phone_h, "1. Authentication & Role Gate")
    
    # App Logo and Header
    circle_logo = patches.Circle((p1_x + phone_w/2, phone_y + 0.65), 0.035, facecolor='#E8F5E9', edgecolor='#1B5E20', linewidth=1.5)
    ax.add_patch(circle_logo)
    plt.text(p1_x + phone_w/2, phone_y + 0.645, "CC", fontsize=16, fontweight='bold', color='#1B5E20', ha='center', va='center')
    
    plt.text(p1_x + phone_w/2, phone_y + 0.58, "CattleCare", fontsize=15, fontweight='bold', color='#1B5E20', ha='center')
    plt.text(p1_x + phone_w/2, phone_y + 0.55, "Smart Cow Monitoring System", fontsize=7.5, color='#64748B', ha='center')

    # Login Form
    email_box = patches.FancyBboxPatch((p1_x + 0.02, phone_y + 0.44), phone_w - 0.04, 0.045, boxstyle="round,pad=0.005",
                                       facecolor='#FFFFFF', edgecolor='#CBD5E1', linewidth=1)
    ax.add_patch(email_box)
    plt.text(p1_x + 0.03, phone_y + 0.46, "farmer@cattlecare.com", fontsize=8, color='#1E293B')

    pwd_box = patches.FancyBboxPatch((p1_x + 0.02, phone_y + 0.37), phone_w - 0.04, 0.045, boxstyle="round,pad=0.005",
                                     facecolor='#FFFFFF', edgecolor='#CBD5E1', linewidth=1)
    ax.add_patch(pwd_box)
    plt.text(p1_x + 0.03, phone_y + 0.39, "Password: •••••••••••••••", fontsize=8, color='#1E293B')

    btn_login = patches.FancyBboxPatch((p1_x + 0.02, phone_y + 0.28), phone_w - 0.04, 0.048, boxstyle="round,pad=0.005",
                                       facecolor='#1B5E20', edgecolor='none')
    ax.add_patch(btn_login)
    plt.text(p1_x + phone_w/2, phone_y + 0.30, "Sign In to Dairy", fontsize=10, fontweight='bold', color='#FFFFFF', ha='center')

    plt.text(p1_x + phone_w/2, phone_y + 0.22, "Role-Based Access: Farmer | Vet | Admin", fontsize=7, color='#64748B', ha='center')
    plt.text(p1_x + phone_w/2, phone_y + 0.18, "Salted Bcrypt & Signed HS256 JWT", fontsize=7, color='#1B5E20', fontweight='bold', ha='center')


    # ================= PHONE 2: LIVE DASHBOARD =================
    p2_x = 0.265
    draw_mobile_frame(ax, p2_x, phone_y, phone_w, phone_h, "2. Live KPIs & Reminders Feed")

    # AppBar
    appbar2 = patches.Rectangle((p2_x + 0.008, phone_y + phone_h - 0.07), phone_w - 0.016, 0.045, facecolor='#1B5E20', edgecolor='none')
    ax.add_patch(appbar2)
    plt.text(p2_x + 0.02, phone_y + phone_h - 0.045, "CattleCare Dashboard", fontsize=10, fontweight='bold', color='#FFFFFF')

    # Welcome Card
    wcard = patches.FancyBboxPatch((p2_x + 0.015, phone_y + 0.64), phone_w - 0.03, 0.07, boxstyle="round,pad=0.005",
                                   facecolor='#E8F5E9', edgecolor='#A5D6A7', linewidth=1)
    ax.add_patch(wcard)
    plt.text(p2_x + 0.025, phone_y + 0.685, "Farmer: Ramesh Patel", fontsize=9, fontweight='bold', color='#1B5E20')
    plt.text(p2_x + 0.025, phone_y + 0.66, "Farm: Ramesh Dairy Farm (Active)", fontsize=7.5, color='#2E7D32')

    # KPI Grid (4 Mini Cards)
    kpis = [
        ("Total Herd", "8", '#2563EB', '#DBEAFE', p2_x + 0.015, phone_y + 0.54, 0.09, 0.08),
        ("Active Cows", "8", '#16A34A', '#DCFCE7', p2_x + 0.115, phone_y + 0.54, 0.09, 0.08),
        ("Due Vaccines", "2", '#EA580C', '#FFEDD5', p2_x + 0.015, phone_y + 0.44, 0.09, 0.08),
        ("Pregnant", "1", '#9333EA', '#F3E8FF', p2_x + 0.115, phone_y + 0.44, 0.09, 0.08),
    ]
    for label, val, text_c, bg_c, kx, ky, kw, kh in kpis:
        kbox = patches.FancyBboxPatch((kx, ky), kw, kh, boxstyle="round,pad=0.004", facecolor=bg_c, edgecolor='none')
        ax.add_patch(kbox)
        plt.text(kx + kw/2, ky + kh*0.55, val, fontsize=13, fontweight='bold', color=text_c, ha='center')
        plt.text(kx + kw/2, ky + kh*0.2, label, fontsize=7, fontweight='bold', color='#475569', ha='center')

    # Automated Reminders Section
    plt.text(p2_x + 0.02, phone_y + 0.40, "AUTOMATED REMINDERS (Next 30 Days)", fontsize=7.5, fontweight='bold', color='#334155')

    rem1 = patches.FancyBboxPatch((p2_x + 0.015, phone_y + 0.28), phone_w - 0.03, 0.10, boxstyle="round,pad=0.005",
                                 facecolor='#FFF7ED', edgecolor='#FDBA74', linewidth=1)
    ax.add_patch(rem1)
    plt.text(p2_x + 0.025, phone_y + 0.355, "[DUE] FMD Vaccine Booster Due", fontsize=8, fontweight='bold', color='#C24107')
    plt.text(p2_x + 0.025, phone_y + 0.33, "Ear-Tag: 1111 (Other Breed)", fontsize=7, color='#7C2D12')
    plt.text(p2_x + 0.025, phone_y + 0.305, "Scheduled: 2026-10-15 (Upcoming)", fontsize=6.5, color='#9A3412')

    rem2 = patches.FancyBboxPatch((p2_x + 0.015, phone_y + 0.16), phone_w - 0.03, 0.10, boxstyle="round,pad=0.005",
                                 facecolor='#FAF5FF', edgecolor='#D8B4FE', linewidth=1)
    ax.add_patch(rem2)
    plt.text(p2_x + 0.025, phone_y + 0.235, "[ALERT] Expected Calving Window", fontsize=8, fontweight='bold', color='#6B21A8')
    plt.text(p2_x + 0.025, phone_y + 0.21, "Ear-Tag: CC-101 (Gauri - Gir)", fontsize=7, color='#581C87')
    plt.text(p2_x + 0.025, phone_y + 0.185, "Calving: 2027-07-07 (~283 days)", fontsize=6.5, color='#581C87')


    # ================= PHONE 3: CATTLE HERD LIST =================
    p3_x = 0.51
    draw_mobile_frame(ax, p3_x, phone_y, phone_w, phone_h, "3. Cattle Management & Search")

    # AppBar
    appbar3 = patches.Rectangle((p3_x + 0.008, phone_y + phone_h - 0.07), phone_w - 0.016, 0.045, facecolor='#1B5E20', edgecolor='none')
    ax.add_patch(appbar3)
    plt.text(p3_x + 0.02, phone_y + phone_h - 0.045, "Cattle Herd (8 Cows)", fontsize=10, fontweight='bold', color='#FFFFFF')

    # Search Bar
    sbar = patches.FancyBboxPatch((p3_x + 0.015, phone_y + 0.67), phone_w - 0.03, 0.04, boxstyle="round,pad=0.004",
                                  facecolor='#FFFFFF', edgecolor='#CBD5E1', linewidth=1)
    ax.add_patch(sbar)
    plt.text(p3_x + 0.025, phone_y + 0.685, "Search by Tag ID, Breed, Name...", fontsize=7.5, color='#94A3B8')

    # Live Cattle Cards
    cows_ui = [
        ("EAR-TAG: 1111", "Cow: Gauri (Other Breed)", "Status: ACTIVE", "Shed: General Herd", '#DCFCE7', '#15803D', 0.55),
        ("EAR-TAG: CC-101", "Cow: Gauri (Gir)", "Status: ACTIVE", "Shed: Shed A - Stall 4", '#DCFCE7', '#15803D', 0.42),
        ("EAR-TAG: 2222", "Cow: Ganga (Jersey)", "Status: ACTIVE", "Shed: Shed B", '#DCFCE7', '#15803D', 0.29),
        ("EAR-TAG: TEST-999", "Cow: Nandini (Gir)", "Status: ACTIVE", "Shed: Shed A", '#DCFCE7', '#15803D', 0.16),
    ]

    for tag, name, status, shed, chip_bg, chip_text, cy in cows_ui:
        ccard = patches.FancyBboxPatch((p3_x + 0.015, phone_y + cy), phone_w - 0.03, 0.11, boxstyle="round,pad=0.005",
                                      facecolor='#FFFFFF', edgecolor='#E2E8F0', linewidth=1)
        ax.add_patch(ccard)
        
        # Tag Chip
        tagchip = patches.FancyBboxPatch((p3_x + 0.022, phone_y + cy + 0.068), 0.08, 0.025, boxstyle="round,pad=0.002",
                                         facecolor='#E8F5E9', edgecolor='none')
        ax.add_patch(tagchip)
        plt.text(p3_x + 0.025, phone_y + cy + 0.075, tag, fontsize=6.8, fontweight='bold', color='#1B5E20')

        # Status Chip
        schip = patches.FancyBboxPatch((p3_x + phone_w - 0.065, phone_y + cy + 0.068), 0.045, 0.025, boxstyle="round,pad=0.002",
                                       facecolor=chip_bg, edgecolor='none')
        ax.add_patch(schip)
        plt.text(p3_x + phone_w - 0.043, phone_y + cy + 0.075, "ACTIVE", fontsize=6, fontweight='bold', color=chip_text, ha='center')

        plt.text(p3_x + 0.025, phone_y + cy + 0.04, name, fontsize=8, fontweight='bold', color='#1E293B')
        plt.text(p3_x + 0.025, phone_y + cy + 0.015, f"{shed} • Tap for Profile & AI Triage >", fontsize=6.5, color='#64748B')

    # Floating Action Button
    fab = patches.Circle((p3_x + phone_w - 0.035, phone_y + 0.06), 0.022, facecolor='#1B5E20', edgecolor='none')
    ax.add_patch(fab)
    plt.text(p3_x + phone_w - 0.035, phone_y + 0.058, "+", fontsize=16, color='#FFFFFF', ha='center', va='center')


    # ================= PHONE 4: CATTLE PROFILE & AI TRIAGE =================
    p4_x = 0.755
    draw_mobile_frame(ax, p4_x, phone_y, phone_w, phone_h, "4. AI Health-Risk Triage & QR Code")

    # AppBar
    appbar4 = patches.Rectangle((p4_x + 0.008, phone_y + phone_h - 0.07), phone_w - 0.016, 0.045, facecolor='#1B5E20', edgecolor='none')
    ax.add_patch(appbar4)
    plt.text(p4_x + 0.02, phone_y + phone_h - 0.045, "Cow Profile (Tag: 1111)", fontsize=10, fontweight='bold', color='#FFFFFF')
    plt.text(p4_x + phone_w - 0.03, phone_y + phone_h - 0.045, "[::]", fontsize=11, color='#FFFFFF', fontweight='bold')

    # Header Card
    pheader = patches.FancyBboxPatch((p4_x + 0.015, phone_y + 0.63), phone_w - 0.03, 0.08, boxstyle="round,pad=0.005",
                                     facecolor='#FFFFFF', edgecolor='#E2E8F0', linewidth=1)
    ax.add_patch(pheader)
    plt.text(p4_x + phone_w/2, phone_y + 0.675, "Cow: 1111 (Other Breed)", fontsize=9.5, fontweight='bold', color='#1E293B', ha='center')
    plt.text(p4_x + phone_w/2, phone_y + 0.645, "EAR-TAG: 1111 | Shed: General Herd", fontsize=7.5, color='#1B5E20', fontweight='bold', ha='center')

    # AI HEALTH-RISK TRIAGE CARD (Highlighted Feature)
    aicard = patches.FancyBboxPatch((p4_x + 0.015, phone_y + 0.38), phone_w - 0.03, 0.23, boxstyle="round,pad=0.006",
                                    facecolor='#FFFFFF', edgecolor='#10B981', linewidth=1.8)
    ax.add_patch(aicard)

    # AI Title & Badge
    plt.text(p4_x + 0.025, phone_y + 0.58, "[AI] Health-Risk Triage", fontsize=9.5, fontweight='bold', color='#1B5E20')
    
    risk_badge = patches.FancyBboxPatch((p4_x + phone_w - 0.075, phone_y + 0.57), 0.055, 0.022, boxstyle="round,pad=0.003",
                                        facecolor='#DCFCE7', edgecolor='#16A34A', linewidth=1)
    ax.add_patch(risk_badge)
    plt.text(p4_x + phone_w - 0.047, phone_y + 0.578, "LOW RISK", fontsize=6.5, fontweight='bold', color='#15803D', ha='center')

    plt.text(p4_x + 0.025, phone_y + 0.54, "Scikit-Learn Model Confidence: 50.8%", fontsize=7.5, fontweight='bold', color='#334155')
    plt.text(p4_x + 0.025, phone_y + 0.51, "Analyzed Features: Age: 36m | Vaccines: 1 | Incidents: 1", fontsize=6.2, color='#64748B')

    plt.text(p4_x + 0.025, phone_y + 0.48, "Veterinary Recommendations:", fontsize=7, fontweight='bold', color='#0F172A')
    plt.text(p4_x + 0.025, phone_y + 0.455, "• Monitor recovery symptoms closely following", fontsize=6.5, color='#1E293B')
    plt.text(p4_x + 0.025, phone_y + 0.435, "  recent clinical illness.", fontsize=6.5, color='#1E293B')

    # Amber Disclaimer Box
    disc = patches.FancyBboxPatch((p4_x + 0.02, phone_y + 0.39), phone_w - 0.04, 0.035, boxstyle="round,pad=0.003",
                                 facecolor='#FEF3C7', edgecolor='#FDE68A', linewidth=0.8)
    ax.add_patch(disc)
    plt.text(p4_x + phone_w/2, phone_y + 0.402, "Decision Support Only — Not a Medical Diagnosis", fontsize=5.8, color='#92400E', ha='center', fontstyle='italic')

    # Tabs: Overview, Health, Vaccines, Breeding
    tab_bar = patches.Rectangle((p4_x + 0.015, phone_y + 0.33), phone_w - 0.03, 0.03, facecolor='#E2E8F0', edgecolor='none')
    ax.add_patch(tab_bar)
    plt.text(p4_x + 0.03, phone_y + 0.34, "Overview", fontsize=7, fontweight='bold', color='#1B5E20')
    plt.text(p4_x + 0.08, phone_y + 0.34, "Health (1)", fontsize=7, color='#64748B')
    plt.text(p4_x + 0.13, phone_y + 0.34, "Vaccines (1)", fontsize=7, color='#64748B')
    plt.text(p4_x + 0.18, phone_y + 0.34, "Breeding (1)", fontsize=7, color='#64748B')

    # INSET: Ear-Tag QR Code Dialog Box
    qr_box = patches.FancyBboxPatch((p4_x + 0.02, phone_y + 0.05), phone_w - 0.04, 0.25, boxstyle="round,pad=0.008,rounding_size=0.015",
                                   facecolor='#FFFFFF', edgecolor='#1B5E20', linewidth=1.5)
    ax.add_patch(qr_box)
    plt.text(p4_x + phone_w/2, phone_y + 0.27, "Ear-Tag QR Code: 1111", fontsize=8, fontweight='bold', color='#1B5E20', ha='center')

    # QR Code Representation
    qr_matrix = patches.Rectangle((p4_x + phone_w/2 - 0.04, phone_y + 0.13), 0.08, 0.12, facecolor='#000000', edgecolor='none')
    ax.add_patch(qr_matrix)
    qr_inner = patches.Rectangle((p4_x + phone_w/2 - 0.035, phone_y + 0.135), 0.07, 0.11, facecolor='#FFFFFF', edgecolor='none')
    ax.add_patch(qr_inner)
    
    # QR positioning squares
    for qx, qy in [(p4_x + phone_w/2 - 0.03, phone_y + 0.21), (p4_x + phone_w/2 + 0.015, phone_y + 0.21), (p4_x + phone_w/2 - 0.03, phone_y + 0.145)]:
        ax.add_patch(patches.Rectangle((qx, qy), 0.015, 0.025, facecolor='#000000', edgecolor='none'))
        ax.add_patch(patches.Rectangle((qx + 0.003, qy + 0.005), 0.009, 0.015, facecolor='#FFFFFF', edgecolor='none'))
        ax.add_patch(patches.Rectangle((qx + 0.005, qy + 0.008), 0.005, 0.009, facecolor='#000000', edgecolor='none'))

    plt.text(p4_x + phone_w/2, phone_y + 0.10, "Payload: {'app':'CattleCare', 'tag':'1111'}", fontsize=5.5, color='#475569', ha='center', family='monospace')
    plt.text(p4_x + phone_w/2, phone_y + 0.07, "Print & Laminate for Cow Ear-Tag", fontsize=6, color='#15803D', fontweight='bold', ha='center')

    out_path = os.path.join("..", "docs", "screenshots", "cattlecare_app_screens.png")
    plt.savefig(out_path, bbox_inches='tight', facecolor=fig.get_facecolor(), edgecolor='none')
    plt.close()
    print(f"Generated: {out_path}")

generate_screens_showcase()

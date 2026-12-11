import os
from PIL import Image, ImageDraw, ImageFont

def generate_architecture_image():
    # Width x Height
    w, h = 1400, 900
    img = Image.new("RGB", (w, h), "#FFFFFF")
    draw = ImageDraw.Draw(img)

    # Try loading a standard font, fallback to default
    try:
        font_title = ImageFont.truetype("arialbd.ttf", 26)
        font_header = ImageFont.truetype("arialbd.ttf", 20)
        font_sub = ImageFont.truetype("arial.ttf", 17)
        font_bold = ImageFont.truetype("arialbd.ttf", 17)
    except:
        font_title = font_header = font_sub = font_bold = ImageFont.load_default()

    # Draw border around the entire figure
    draw.rectangle([10, 10, w - 10, h - 10], outline="#111111", width=2)

    # Title Box
    title_text = "System Architecture - CattleCare Smart Dairy Monitoring & Management System"
    draw.rectangle([40, 25, w - 40, 75], outline="#111111", fill="#F4F6F9", width=2)
    # Approximate text centering
    draw.text((w // 2 - 420, 38), title_text, fill="#000000", font=font_title)

    # 1. Users Block
    draw.rectangle([40, 95, w - 40, 165], outline="#111111", fill="#FFFFFF", width=2)
    draw.text((w // 2 - 380, 110), "USERS (Role-Based Mobile & Web Access)", fill="#000000", font=font_header)
    draw.text((w // 2 - 440, 137), "Rural Dairy Farmers   |   Field Veterinary Workers   |   Dairy Society Personnel   |   System Admin", fill="#333333", font=font_sub)

    # Arrow 1 down
    draw.line([(w // 2, 165), (w // 2, 195)], fill="#111111", width=2)
    draw.polygon([(w // 2 - 6, 185), (w // 2 + 6, 185), (w // 2, 195)], fill="#111111")

    # 2. Presentation Layer
    draw.rectangle([40, 195, w - 40, 310], outline="#111111", fill="#FFFFFF", width=2)
    draw.text((w // 2 - 260, 205), "PRESENTATION LAYER (Flutter Mobile Client & Bilingual UI)", fill="#000000", font=font_header)
    draw.text((w // 2 - 350, 235), "Kannada ('ಕನ್ನಡ') / English Localization Switcher   |   Cattle Directory & Identification UI", fill="#333333", font=font_sub)
    draw.text((w // 2 - 410, 260), "Ear-Tag Replacement Manager   |   Health & Vaccine Tracker   |   Digital Health Certificate (QR Code)", fill="#333333", font=font_sub)
    draw.text((w // 2 - 280, 285), "Cow Photo Attachment & Camera Capture   |   Milk Production Log", fill="#333333", font=font_sub)

    # Arrow 2 down
    draw.line([(w // 2, 310), (w // 2, 340)], fill="#111111", width=2)
    draw.polygon([(w // 2 - 6, 330), (w // 2 + 6, 330), (w // 2, 340)], fill="#111111")

    # 3. Application / Backend Layer
    draw.rectangle([40, 340, w - 40, 520], outline="#111111", fill="#FFFFFF", width=2)
    draw.text((w // 2 - 240, 350), "APPLICATION / BUSINESS LOGIC LAYER (FastAPI Backend)", fill="#000000", font=font_header)

    # 4 sub boxes in Application Layer
    box_w = 290
    b_y1, b_y2 = 385, 495
    xs = [65, 385, 705, 1025]

    sub_titles = [
        ("Authentication & RBAC", "OAuth2 Password Bearer\nJWT Token Verification\nRole Guards (Farmer/Vet/Dairy)"),
        ("Cattle & Ear-Tag Service", "Cattle Profiling Engine\nEar-Tag Succession Tracking\nDamage/Loss Audit Logger"),
        ("Veterinary Health Engine", "Vaccination Schedule Alerts\nClinical Diagnosis Records\nBreeding & Insemination (AI)"),
        ("Media & Static Service", "Multipart Photo Upload Handler\nHigh-Res Storage Manager\nStatic Mount (/uploads/cattle/)")
    ]

    for (bx, (st, desc)) in zip(xs, sub_titles):
        draw.rectangle([bx, b_y1, bx + box_w, b_y2], outline="#444444", fill="#FAFAFA", width=1)
        draw.text((bx + 15, b_y1 + 10), st, fill="#000000", font=font_bold)
        draw.line([(bx + 10, b_y1 + 32), (bx + box_w - 10, b_y1 + 32)], fill="#CCCCCC", width=1)
        lines = desc.split("\n")
        curr_y = b_y1 + 40
        for l in lines:
            draw.text((bx + 15, curr_y), "• " + l, fill="#333333", font=font_sub)
            curr_y += 24

    # Arrow 3 down
    draw.line([(w // 2, 520), (w // 2, 550)], fill="#111111", width=2)
    draw.polygon([(w // 2 - 6, 540), (w // 2 + 6, 540), (w // 2, 550)], fill="#111111")

    # 4. Data Layer (split in 2)
    draw.rectangle([40, 550, w - 40, 810], outline="#111111", fill="#FFFFFF", width=2)
    draw.text((w // 2 - 200, 560), "PERSISTENCE & DECISION SUPPORT LAYER", fill="#000000", font=font_header)

    # Left: Database (SQLAlchemy)
    draw.rectangle([65, 595, w // 2 - 20, 785], outline="#444444", fill="#FAFAFA", width=1)
    draw.text((85, 605), "RELATIONAL DATABASE (SQLAlchemy ORM + SQLite/PostgreSQL)", fill="#000000", font=font_bold)
    draw.line([(80, 630), (w // 2 - 35, 630)], fill="#CCCCCC", width=1)
    db_items = [
        "Users & Farm Accounts Master Table",
        "Cattle Profile Master (Ear-Tag ID, Breed, DOB, Image URL)",
        "Ear-Tag Replacement History & Audit Trail (Old Tag, Reason, Date)",
        "Health Records, Vaccination Schedules & Treatments",
        "Breeding Cycles (Heat, Insemination, Pregnancy Diagnosis)",
        "Milk Production Logs & Dairy Cooperative Transactions"
    ]
    curr_y = 640
    for dbi in db_items:
        draw.text((85, curr_y), "• " + dbi, fill="#333333", font=font_sub)
        curr_y += 23

    # Right: Media Storage & Decision Support
    draw.rectangle([w // 2 + 20, 595, w - 65, 785], outline="#444444", fill="#FAFAFA", width=1)
    draw.text((w // 2 + 40, 605), "MEDIA STORAGE & DECISION SUPPORT TOOLS", fill="#000000", font=font_bold)
    draw.line([(w // 2 + 35, 630), (w - 80, 630)], fill="#CCCCCC", width=1)
    ds_items = [
        "Local Static Image Storage (/uploads/cattle/)",
        "Cow Marking Visual Identification Archive",
        "QR Code Verification & Payload Generator",
        "Proactive Vaccination Due-Date Calculator",
        "Gestation & Dry-Period Milestone Alert System",
        "Milk Yield Deviation & Health Anomaly Detection"
    ]
    curr_y = 640
    for dsi in ds_items:
        draw.text((w // 2 + 40, curr_y), "• " + dsi, fill="#333333", font=font_sub)
        curr_y += 23

    # Save image
    out_dir = r"C:\Users\purus\CattleCare_MCA\docs"
    os.makedirs(out_dir, exist_ok=True)
    out_path = os.path.join(out_dir, "fig1_system_architecture.png")
    img.save(out_path, "PNG", dpi=(200, 200))
    print(f"Architecture diagram saved at {out_path}")

if __name__ == "__main__":
    generate_architecture_image()

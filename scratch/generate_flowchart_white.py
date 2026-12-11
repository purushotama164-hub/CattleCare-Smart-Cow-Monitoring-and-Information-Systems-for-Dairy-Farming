import os
import shutil
from PIL import Image, ImageDraw, ImageFont

def draw_rounded_rect(draw, coords, radius, outline="#111111", fill="#FFFFFF", width=2):
    x1, y1, x2, y2 = coords
    draw.rounded_rectangle([x1, y1, x2, y2], radius=radius, outline=outline, fill=fill, width=width)

def draw_diamond(draw, center, width, height, outline="#111111", fill="#FFFFFF", border_width=2):
    cx, cy = center
    hw, hh = width // 2, height // 2
    pts = [(cx, cy - hh), (cx + hw, cy), (cx, cy + hh), (cx - hw, cy)]
    draw.polygon(pts, fill=fill, outline=outline)
    draw.line(pts + [pts[0]], fill=outline, width=border_width)

def draw_arrow(draw, start, end, color="#111111", width=2, arrow_size=8):
    x1, y1 = start
    x2, y2 = end
    draw.line([start, end], fill=color, width=width)
    if x1 == x2:  # vertical
        if y2 > y1:  # pointing down
            draw.polygon([(x2 - arrow_size, y2 - arrow_size), (x2 + arrow_size, y2 - arrow_size), (x2, y2)], fill=color)
        else:  # pointing up
            draw.polygon([(x2 - arrow_size, y2 + arrow_size), (x2 + arrow_size, y2 + arrow_size), (x2, y2)], fill=color)
    elif y1 == y2:  # horizontal
        if x2 > x1:  # pointing right
            draw.polygon([(x2 - arrow_size, y2 - arrow_size), (x2 - arrow_size, y2 + arrow_size), (x2, y2)], fill=color)
        else:  # pointing left
            draw.polygon([(x2 + arrow_size, y2 - arrow_size), (x2 + arrow_size, y2 + arrow_size), (x2, y2)], fill=color)

def generate_flowchart():
    W, H = 1600, 2200
    img = Image.new("RGB", (W, H), "#FFFFFF")
    draw = ImageDraw.Draw(img)

    # Fonts
    try:
        font_title = ImageFont.truetype("arialbd.ttf", 28)
        font_sub = ImageFont.truetype("arial.ttf", 18)
        font_box_title = ImageFont.truetype("arialbd.ttf", 18)
        font_box_text = ImageFont.truetype("arial.ttf", 15)
        font_label = ImageFont.truetype("arialbd.ttf", 15)
    except:
        font_title = font_sub = font_box_title = font_box_text = font_label = ImageFont.load_default()

    # Outer border
    draw.rectangle([15, 15, W - 15, H - 15], outline="#111111", width=3)

    # Document Header Box
    draw_rounded_rect(draw, [40, 35, W - 40, 115], radius=10, outline="#111111", fill="#FAFAFA", width=2)
    draw.text((W // 2 - 420, 50), "Operational Flow Chart - CattleCare Smart Dairy System", fill="#003366", font=font_title)
    draw.text((W // 2 - 380, 85), "End-to-End Workflow: Bilingual Login, Cattle Profiling, Health Tracking & Ear-Tag Replacement", fill="#444444", font=font_sub)

    cx = W // 2  # Center X = 800

    # 1. START
    y_start = 145
    draw_rounded_rect(draw, [cx - 160, y_start, cx + 160, y_start + 50], radius=25, outline="#1B5E20", fill="#E8F5E9", width=2)
    draw.text((cx - 105, y_start + 14), "START: Launch App", fill="#1B5E20", font=font_box_title)

    draw_arrow(draw, (cx, y_start + 50), (cx, y_start + 90))

    # 2. DECISION: Language Selection
    y_lang = y_start + 90
    draw_diamond(draw, (cx, y_lang + 45), 260, 90, outline="#111111", fill="#FFFFFF", border_width=2)
    draw.text((cx - 85, y_lang + 25), "Select Language", fill="#000000", font=font_box_title)
    draw.text((cx - 85, y_lang + 48), "(English / ಕನ್ನಡ)?", fill="#555555", font=font_box_text)

    # Left: Kannada branch, Right: English branch
    # Branch left:
    draw.line([(cx - 130, y_lang + 45), (cx - 280, y_lang + 45)], fill="#111111", width=2)
    draw_arrow(draw, (cx - 280, y_lang + 45), (cx - 280, y_lang + 95))
    draw.text((cx - 240, y_lang + 25), "ಕನ್ನಡ", fill="#1B5E20", font=font_label)
    draw_rounded_rect(draw, [cx - 380, y_lang + 95, cx - 180, y_lang + 145], radius=6, outline="#111111", fill="#F4F6F9", width=2)
    draw.text((cx - 365, y_lang + 110), "Load Kannada UI\n(AppTranslations)", fill="#000000", font=font_box_text)

    # Branch right:
    draw.line([(cx + 130, y_lang + 45), (cx + 280, y_lang + 45)], fill="#111111", width=2)
    draw_arrow(draw, (cx + 280, y_lang + 45), (cx + 280, y_lang + 95))
    draw.text((cx + 190, y_lang + 25), "English", fill="#1B5E20", font=font_label)
    draw_rounded_rect(draw, [cx + 180, y_lang + 95, cx + 380, y_lang + 145], radius=6, outline="#111111", fill="#F4F6F9", width=2)
    draw.text((cx + 200, y_lang + 110), "Load English UI\n(Default Locale)", fill="#000000", font=font_box_text)

    # Merge branches to Login
    y_login = y_lang + 185
    draw.line([(cx - 280, y_lang + 145), (cx - 280, y_login - 20)], fill="#111111", width=2)
    draw.line([(cx + 280, y_lang + 145), (cx + 280, y_login - 20)], fill="#111111", width=2)
    draw.line([(cx - 280, y_login - 20), (cx + 280, y_login - 20)], fill="#111111", width=2)
    draw_arrow(draw, (cx, y_login - 20), (cx, y_login))

    # 3. Login Screen Box
    draw_rounded_rect(draw, [cx - 180, y_login, cx + 180, y_login + 60], radius=8, outline="#111111", fill="#FFFFFF", width=2)
    draw.text((cx - 110, y_login + 10), "User Login Screen", fill="#000000", font=font_box_title)
    draw.text((cx - 165, y_login + 33), "Enter Username, Password & Select Role", fill="#555555", font=font_box_text)

    draw_arrow(draw, (cx, y_login + 60), (cx, y_login + 100))

    # 4. DECISION: Validate Credentials
    y_auth = y_login + 100
    draw_diamond(draw, (cx, y_auth + 45), 260, 90, outline="#111111", fill="#FFFFFF", border_width=2)
    draw.text((cx - 75, y_auth + 28), "Credentials Valid?", fill="#000000", font=font_box_title)
    draw.text((cx - 55, y_auth + 50), "(FastAPI JWT)", fill="#555555", font=font_box_text)

    # If Invalid -> Loop back
    draw.line([(cx + 130, y_auth + 45), (cx + 420, y_auth + 45)], fill="#C62828", width=2)
    draw.line([(cx + 420, y_auth + 45), (cx + 420, y_login + 30)], fill="#C62828", width=2)
    draw_arrow(draw, (cx + 420, y_login + 30), (cx + 180, y_login + 30), color="#C62828")
    draw.text((cx + 150, y_auth + 25), "No (Error Alert)", fill="#C62828", font=font_label)

    # If Valid -> Check Role
    draw_arrow(draw, (cx, y_auth + 90), (cx, y_auth + 135))
    draw.text((cx + 10, y_auth + 105), "Yes (Token Issued)", fill="#1B5E20", font=font_label)

    # 5. DECISION: Role Check
    y_role = y_auth + 135
    draw_diamond(draw, (cx, y_role + 45), 260, 90, outline="#111111", fill="#FFFFFF", border_width=2)
    draw.text((cx - 75, y_role + 35), "Determine Role", fill="#000000", font=font_box_title)

    # 3 Branches: Farmer (Left), Field Vet (Center), Dairy Cooperative (Right)
    x_farmer = 230
    x_vet = cx
    x_dairy = 1370

    y_dash = y_role + 140

    # Farmer Line Left
    draw.line([(cx - 130, y_role + 45), (x_farmer, y_role + 45)], fill="#111111", width=2)
    draw_arrow(draw, (x_farmer, y_role + 45), (x_farmer, y_dash))
    draw.text((380, y_role + 25), "Role: Farmer", fill="#1B5E20", font=font_label)

    # Vet Line Center
    draw_arrow(draw, (cx, y_role + 90), (cx, y_dash))
    draw.text((cx + 10, y_role + 105), "Role: Field Vet", fill="#1B5E20", font=font_label)

    # Dairy Line Right
    draw.line([(cx + 130, y_role + 45), (x_dairy, y_role + 45)], fill="#111111", width=2)
    draw_arrow(draw, (x_dairy, y_role + 45), (x_dairy, y_dash))
    draw.text((1000, y_role + 25), "Role: Dairy Society", fill="#1B5E20", font=font_label)

    # 6. DASHBOARDS (3 columns)
    # 6A. Farmer Dashboard
    draw_rounded_rect(draw, [x_farmer - 170, y_dash, x_farmer + 170, y_dash + 160], radius=8, outline="#111111", fill="#F1F8E9", width=2)
    draw.text((x_farmer - 145, y_dash + 12), "Farmer Dashboard", fill="#1B5E20", font=font_box_title)
    draw.line([(x_farmer - 160, y_dash + 38), (x_farmer + 160, y_dash + 38)], fill="#CCCCCC", width=1)
    f_items = [
        "• View Registered Cattle Cards",
        "• Identification Photo Thumbnail",
        "• Proactive Vaccination Alerts",
        "• Heat Cycle & Insemination Due",
        "• Daily Milk Production Records"
    ]
    curr_fy = y_dash + 45
    for fi in f_items:
        draw.text((x_farmer - 155, curr_fy), fi, fill="#333333", font=font_box_text)
        curr_fy += 22

    # 6B. Field Vet Dashboard (Center)
    draw_rounded_rect(draw, [x_vet - 180, y_dash, x_vet + 180, y_dash + 160], radius=8, outline="#111111", fill="#E3F2FD", width=2)
    draw.text((x_vet - 150, y_dash + 12), "Field Vet / Worker Dashboard", fill="#0D47A1", font=font_box_title)
    draw.line([(x_vet - 170, y_dash + 38), (x_vet + 170, y_dash + 38)], fill="#CCCCCC", width=1)
    v_items = [
        "• Register New Cow on Farm",
        "• Log Health Visits & Diagnosis",
        "• Record Vaccine Administered",
        "• Breeding / Insemination (AI)",
        "• Replace Broken/Lost Ear Tag"
    ]
    curr_vy = y_dash + 45
    for vi in v_items:
        draw.text((x_vet - 165, curr_vy), vi, fill="#333333", font=font_box_text)
        curr_vy += 22

    # 6C. Dairy Society Dashboard (Right)
    draw_rounded_rect(draw, [x_dairy - 170, y_dash, x_dairy + 170, y_dash + 160], radius=8, outline="#111111", fill="#FFF8E1", width=2)
    draw.text((x_dairy - 150, y_dash + 12), "Dairy Society Dashboard", fill="#E65100", font=font_box_title)
    draw.line([(x_dairy - 160, y_dash + 38), (x_dairy + 160, y_dash + 38)], fill="#CCCCCC", width=1)
    d_items = [
        "• Registered Farmer Directory",
        "• Edit Farmer Details & Phones",
        "• Herd Roster & Active Milking",
        "• Record Cow Sale / Transfer",
        "• View Ear-Tag Audit Logs"
    ]
    curr_dy = y_dash + 45
    for di in d_items:
        draw.text((x_dairy - 155, curr_dy), di, fill="#333333", font=font_box_text)
        curr_dy += 22

    # 7. Field Vet Workflows (The Core Actions)
    draw_arrow(draw, (x_vet, y_dash + 160), (x_vet, y_dash + 205))

    y_action = y_dash + 205
    draw_diamond(draw, (x_vet, y_action + 45), 280, 90, outline="#111111", fill="#FFFFFF", border_width=2)
    draw.text((x_vet - 80, y_action + 25), "Field Vet Action?", fill="#000000", font=font_box_title)
    draw.text((x_vet - 95, y_action + 48), "(Select Task to Perform)", fill="#555555", font=font_box_text)

    # 3 action flows:
    # Action 1: Register New Cow (Left of center)
    # Action 2: Health / Vaccine / Breeding Visit (Center)
    # Action 3: Replace Ear Tag (Right of center)

    x_act1 = 490
    x_act2 = cx
    x_act3 = 1110

    y_act_box = y_action + 130

    # Line to Act 1
    draw.line([(x_vet - 140, y_action + 45), (x_act1, y_action + 45)], fill="#111111", width=2)
    draw_arrow(draw, (x_act1, y_action + 45), (x_act1, y_act_box))
    draw.text((x_act1 + 10, y_action + 25), "Register New Cow", fill="#1B5E20", font=font_label)

    # Line to Act 2
    draw_arrow(draw, (x_vet, y_action + 90), (x_vet, y_act_box))
    draw.text((x_vet + 10, y_action + 105), "Health / AI Visit", fill="#0D47A1", font=font_label)

    # Line to Act 3
    draw.line([(x_vet + 140, y_action + 45), (x_act3, y_action + 45)], fill="#111111", width=2)
    draw_arrow(draw, (x_act3, y_action + 45), (x_act3, y_act_box))
    draw.text((x_vet + 160, y_action + 25), "Ear Tag Damaged / Lost", fill="#C62828", font=font_label)

    # Box Act 1: Register Cow
    draw_rounded_rect(draw, [x_act1 - 150, y_act_box, x_act1 + 150, y_act_box + 170], radius=8, outline="#111111", fill="#FFFFFF", width=2)
    draw.text((x_act1 - 130, y_act_box + 12), "1. Register New Cow", fill="#000000", font=font_box_title)
    draw.line([(x_act1 - 140, y_act_box + 35), (x_act1 + 140, y_act_box + 35)], fill="#CCCCCC", width=1)
    act1_items = [
        "• Input Ear-Tag ID (Required)",
        "• Select Breed & Gender",
        "• Assign Farmer Unique ID",
        "• Attach Visual Reference Photo",
        "• or Choose Breed Preset Photo",
        "• Generate Ear-Tag QR Code"
    ]
    curr_ay1 = y_act_box + 42
    for it in act1_items:
        draw.text((x_act1 - 140, curr_ay1), it, fill="#333333", font=font_box_text)
        curr_ay1 += 20

    # Box Act 2: Health Treatment & Breeding
    draw_rounded_rect(draw, [x_act2 - 150, y_act_box, x_act2 + 150, y_act_box + 170], radius=8, outline="#111111", fill="#FFFFFF", width=2)
    draw.text((x_act2 - 130, y_act_box + 12), "2. Medical & AI Logging", fill="#000000", font=font_box_title)
    draw.line([(x_act2 - 140, y_act_box + 35), (x_act2 + 140, y_act_box + 35)], fill="#CCCCCC", width=1)
    act2_items = [
        "• Record Symptoms & Diagnosis",
        "• Prescribe Medication & Diet",
        "• Administer Vaccine Batch",
        "• Set Automatic Booster Date",
        "• Log Insemination (AI) Straw",
        "• Issue Health Certificate"
    ]
    curr_ay2 = y_act_box + 42
    for it in act2_items:
        draw.text((x_act2 - 140, curr_ay2), it, fill="#333333", font=font_box_text)
        curr_ay2 += 20

    # Box Act 3: Ear-Tag Replacement (Unique Innovation)
    draw_rounded_rect(draw, [x_act3 - 155, y_act_box, x_act3 + 155, y_act_box + 170], radius=8, outline="#C62828", fill="#FFEBEE", width=2)
    draw.text((x_act3 - 140, y_act_box + 12), "3. Ear-Tag Replacement", fill="#C62828", font=font_box_title)
    draw.line([(x_act3 - 145, y_act_box + 35), (x_act3 + 145, y_act_box + 35)], fill="#FFCDD2", width=1)
    act3_items = [
        "• Select Cow with Damaged Tag",
        "• Enter New Unique Tag ID",
        "• Select Cause: Damaged / Broken,",
        "  Outdated, Lost, Infection",
        "• Link New Tag to Cow Profile",
        "• Write History to Audit Trail!"
    ]
    curr_ay3 = y_act_box + 42
    for it in act3_items:
        draw.text((x_act3 - 145, curr_ay3), it, fill="#333333", font=font_box_text)
        curr_ay3 += 20

    # 8. All merge down to Persistence Engine
    y_merge = y_act_box + 215

    draw.line([(x_act1, y_act_box + 170), (x_act1, y_merge)], fill="#111111", width=2)
    draw.line([(x_act2, y_act_box + 170), (x_act2, y_merge)], fill="#111111", width=2)
    draw.line([(x_act3, y_act_box + 170), (x_act3, y_merge)], fill="#111111", width=2)

    # Farmer view & Dairy edit also link down
    draw.line([(x_farmer, y_dash + 160), (x_farmer, y_merge)], fill="#111111", width=2)
    draw.line([(x_dairy, y_dash + 160), (x_dairy, y_merge)], fill="#111111", width=2)

    # Horizontal bus line
    draw.line([(x_farmer, y_merge), (x_dairy, y_merge)], fill="#111111", width=2)
    draw_arrow(draw, (cx, y_merge), (cx, y_merge + 40))

    # 9. BACKEND & DATABASE STORAGE ENGINE
    y_db = y_merge + 40
    draw_rounded_rect(draw, [cx - 360, y_db, cx + 360, y_db + 130], radius=10, outline="#003366", fill="#F0F4F8", width=2)
    draw.text((cx - 310, y_db + 12), "FastAPI Backend & Relational Persistence Engine", fill="#003366", font=font_box_title)
    draw.line([(cx - 340, y_db + 38), (cx + 340, y_db + 38)], fill="#CCCCCC", width=1)
    db_summary = [
        "• Schema Validation (Pydantic v2) & Automated Migration (Bootstrap DDL)",
        "• Stores Cattle Record with Photographic URL (/uploads/cattle/)",
        "• Appends Immutable Ear-Tag Audit History (Old Tag, New Tag, Reason, Date)",
        "• Updates Vaccination & Gestation Milestone Schedulers",
        "• Synchronizes Real-Time Health Status Across Farmer & Cooperative Views"
    ]
    curr_dby = y_db + 45
    for dbs in db_summary:
        draw.text((cx - 340, curr_dby), dbs, fill="#222222", font=font_box_text)
        curr_dby += 16

    draw_arrow(draw, (cx, y_db + 130), (cx, y_db + 175))

    # 10. NOTIFICATION & REVENUE IMPACT
    y_notif = y_db + 175
    draw_rounded_rect(draw, [cx - 280, y_notif, cx + 280, y_notif + 65], radius=8, outline="#1B5E20", fill="#FFFFFF", width=2)
    draw.text((cx - 240, y_notif + 12), "System Output & Multi-Stakeholder Sync", fill="#1B5E20", font=font_box_title)
    draw.text((cx - 260, y_notif + 36), "Farmer Alert in Kannada | Digital Health Passport | Insurance Audit Proof", fill="#555555", font=font_box_text)

    draw_arrow(draw, (cx, y_notif + 65), (cx, y_notif + 110))

    # 11. END
    y_end = y_notif + 110
    draw_rounded_rect(draw, [cx - 160, y_end, cx + 160, y_end + 50], radius=25, outline="#C62828", fill="#FFEBEE", width=2)
    draw.text((cx - 135, y_end + 14), "END: Session Complete", fill="#C62828", font=font_box_title)

    # Save PNG files
    out_dir = r"C:\Users\purus\CattleCare_MCA\docs"
    os.makedirs(out_dir, exist_ok=True)
    out_proj = os.path.join(out_dir, "flowchart_white_bg.png")
    out_desktop = r"C:\Users\purus\OneDrive\Desktop\flowchart_white_bg.png"

    img.save(out_proj, "PNG", dpi=(300, 300))
    shutil.copyfile(out_proj, out_desktop)
    print(f"Flowchart saved successfully with white background at:\n1. {out_proj}\n2. {out_desktop}")

if __name__ == '__main__':
    generate_flowchart()

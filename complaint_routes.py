from flask import Blueprint, request, jsonify
from database import get_connection
import time
import base64
import os

complaint_bp = Blueprint('complaint', __name__)

# ================= ADD COMPLAINT =================
@complaint_bp.route('/add_complaint', methods=['POST'])
def add_complaint():
    data = request.get_json()

    image_data = data['image']

    # Remove header if exists
    if "," in image_data:
        image_data = image_data.split(",")[1]

    image_bytes = base64.b64decode(image_data)

    filename = f"{int(time.time())}.jpg"
    filepath = os.path.join("uploads", filename)

    with open(filepath, "wb") as f:
        f.write(image_bytes)

    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute("""
        INSERT INTO complaints
        (user_id, category, description, latitude, longitude, address, image_path)
        VALUES (?, ?, ?, ?, ?, ?, ?)
    """, (
        data['user_id'],
        data['category'],
        data['description'],
        data['latitude'],
        data['longitude'],
        data['address'],
        filename
    ))

    conn.commit()
    conn.close()

    return jsonify({"status": "success"})

# ================= GET ALL COMPLAINTS =================
@complaint_bp.route('/get_complaints', methods=['GET'])
def get_complaints():
    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute("""
        SELECT 
            complaints.id,
            complaints.category,
            complaints.description,
            complaints.latitude,
            complaints.longitude,
            complaints.address,
            complaints.image_path,
            complaints.status,
            complaints.created_at,
            complaints.resolved_at,
            users.name
        FROM complaints
        JOIN users ON complaints.user_id = users.id
        ORDER BY complaints.id DESC
    """)

    rows = cursor.fetchall()
    conn.close()

    complaint_list = []

    for c in rows:
        complaint_list.append({
            "id": c[0],
            "category": c[1],
            "description": c[2],
            "latitude": c[3],
            "longitude": c[4],
            "address": c[5],
            "image_path": c[6],
            "status": c[7],
            "created_at": c[8],
            "resolved_at": c[9],
            "posted_by": c[10]
        })

    return jsonify(complaint_list)
#======== add comments =================
@complaint_bp.route('/add_comment', methods=['POST'])
def add_comment():
    data = request.get_json()

    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute("""
        INSERT INTO comments (complaint_id, user_id, comment_text)
        VALUES (?, ?, ?)
    """, (
        data['complaint_id'],
        data['user_id'],
        data['comment_text']
    ))

    conn.commit()
    conn.close()

    return jsonify({"status": "success"})

#======== get comments =================
@complaint_bp.route('/get_comments/<int:complaint_id>', methods=['GET'])
def get_comments(complaint_id):

    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute("""
        SELECT comments.id, comments.comment_text, users.name
        FROM comments
        JOIN users ON comments.user_id = users.id
        WHERE complaint_id = ?
        ORDER BY comments.id DESC
    """, (complaint_id,))

    rows = cursor.fetchall()
    conn.close()

    comment_list = []

    for row in rows:
        comment_list.append({
            "id": row[0],
            "text": row[1],
            "username": row[2]
        })

    return jsonify(comment_list)

#================== toggle like ==================
@complaint_bp.route('/toggle_like', methods=['POST'])
def toggle_like():
    data = request.get_json()

    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute("""
        SELECT id FROM likes
        WHERE complaint_id = ? AND user_id = ?
    """, (data['complaint_id'], data['user_id']))

    existing = cursor.fetchone()

    if existing:
        cursor.execute("""
            DELETE FROM likes
            WHERE complaint_id = ? AND user_id = ?
        """, (data['complaint_id'], data['user_id']))
        action = "unliked"
    else:
        cursor.execute("""
            INSERT INTO likes (complaint_id, user_id)
            VALUES (?, ?)
        """, (data['complaint_id'], data['user_id']))
        action = "liked"

    conn.commit()
    conn.close()

    return jsonify({"status": action})

#================== get like count ==================
@complaint_bp.route('/like_count/<int:complaint_id>', methods=['GET'])
def like_count(complaint_id):

    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute("""
        SELECT COUNT(*) FROM likes
        WHERE complaint_id = ?
    """, (complaint_id,))

    count = cursor.fetchone()[0]
    conn.close()

    return jsonify({"like_count": count})

@complaint_bp.route('/staff_complaints', methods=['GET'])
def staff_complaints():

    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute("""
    SELECT 
        complaints.id,
        complaints.category,
        complaints.description,
        complaints.latitude,
        complaints.longitude,
        complaints.address,
        complaints.image_path,
        complaints.status,
        complaints.created_at,
        complaints.resolved_at,
        users.name
    FROM complaints
    JOIN users ON complaints.user_id = users.id
    ORDER BY complaints.id DESC
""")
    rows = cursor.fetchall()
    conn.close()

    complaint_list = []
    for c in rows:
        complaint_list.append({
    "id": c[0],
    "category": c[1],
    "description": c[2],
    "latitude": c[3],
    "longitude": c[4],
    "address": c[5],
    "image_path": c[6],
    "status": c[7],
    "created_at": c[8],
    "resolved_at": c[9],
    "posted_by": c[10]

})

    return jsonify(complaint_list)

    
    # ================= UPDATE STATUS =================
@complaint_bp.route('/update_status', methods=['POST'])
def update_status():
    data = request.get_json()
    complaint_id = data['complaint_id']
    new_status = data['status']

    conn = get_connection()
    cursor = conn.cursor()

    if new_status == "Resolved":
        cursor.execute("""
            UPDATE complaints
            SET status = ?, resolved_at = CURRENT_TIMESTAMP
            WHERE id = ?
        """, (new_status, complaint_id))
    else:
        cursor.execute("""
            UPDATE complaints
            SET status = ?
            WHERE id = ?
        """, (new_status, complaint_id))

    conn.commit()
    conn.close()

    return jsonify({"status": "updated"})
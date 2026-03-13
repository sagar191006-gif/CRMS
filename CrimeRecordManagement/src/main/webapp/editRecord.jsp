<%@ page pageEncoding="UTF-8" contentType="text/html; charset=UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ page import="com.crime.DBConnection" %>

<%@ include file="header.jsp" %>
<%@ include file="sidebar.jsp" %>

<%
    String idParam = request.getParameter("id");
    if (idParam == null || idParam.trim().isEmpty()) {
        response.sendRedirect("viewRecords.jsp");
        return;
    }

    int id = Integer.parseInt(idParam.trim());

    // Safe variable declarations
    String dbCaseId    = "", dbCrimeType = "", dbLocation  = "";
    String dbStatus    = "Open", dbName  = "", dbGender    = "Male";
    String dbAddress   = "", dbOfficer   = "", dbDesc      = "";
    String dbEvidence  = "", dbClosedAt  = "", incidentVal = "";
    int    dbAge       = 0;
    String dbError     = null;
    boolean recordFound = false;

    try {
        Connection con = DBConnection.getConnection();
        PreparedStatement ps = con.prepareStatement("SELECT * FROM crime_records WHERE id = ?");
        ps.setInt(1, id);
        ResultSet rs = ps.executeQuery();

        if (rs.next()) {
            recordFound  = true;
            dbCaseId     = rs.getString("case_id")           != null ? rs.getString("case_id")           : "";
            dbCrimeType  = rs.getString("crime_type")        != null ? rs.getString("crime_type")        : "";
            dbLocation   = rs.getString("location")          != null ? rs.getString("location")          : "";
            dbStatus     = rs.getString("status")            != null ? rs.getString("status")            : "Open";
            dbName       = rs.getString("criminal_name")     != null ? rs.getString("criminal_name")     : "";
            dbGender     = rs.getString("gender")            != null ? rs.getString("gender")            : "Male";
            dbAge        = rs.getInt("age");
            dbAddress    = rs.getString("address")           != null ? rs.getString("address")           : "";
            dbOfficer    = rs.getString("arresting_officer") != null ? rs.getString("arresting_officer") : "";
            dbDesc       = rs.getString("description")       != null ? rs.getString("description")       : "";
            dbEvidence   = rs.getString("evidence_notes")    != null ? rs.getString("evidence_notes")    : "";
            dbClosedAt   = rs.getString("closed_at")         != null ? rs.getString("closed_at")         : "";

            // Format incident_datetime for datetime-local input → "yyyy-MM-ddTHH:mm"
            try {
                Timestamp inc = rs.getTimestamp("incident_datetime");
                if (inc != null) {
                    java.text.SimpleDateFormat sdf = new java.text.SimpleDateFormat("yyyy-MM-dd'T'HH:mm");
                    incidentVal = sdf.format(inc);
                }
            } catch (Exception ignored) {}
        }

        rs.close(); ps.close(); con.close();

    } catch (Exception e) {
        dbError = e.getMessage();
        e.printStackTrace();
    }
%>

<style>
.form-section-title {
    font-size: 11px; font-weight: 700; text-transform: uppercase;
    letter-spacing: 1.5px; color: #6366f1;
    padding: 0 0 10px 0; border-bottom: 1px solid #e2e8f0; margin-bottom: 20px;
}
.field-wrap { margin-bottom: 20px; }
.field-wrap label {
    display: block; font-size: 11px; font-weight: 700;
    text-transform: uppercase; letter-spacing: 0.8px;
    color: #64748b; margin-bottom: 7px;
}
.field-wrap input,
.field-wrap select,
.field-wrap textarea {
    width: 100%; border: 1.5px solid #e2e8f0; border-radius: 8px;
    padding: 11px 14px; font-size: 14px; color: #1e293b;
    background: #fff; transition: border-color 0.2s;
    font-family: 'Segoe UI', sans-serif;
}
.field-wrap textarea { resize: vertical; min-height: 80px; }
.field-wrap input:focus,
.field-wrap select:focus,
.field-wrap textarea:focus {
    outline: none; border-color: #6366f1;
    box-shadow: 0 0 0 3px rgba(99,102,241,0.1);
}
.divider-row { height: 1px; background: #f1f5f9; margin: 24px 0; }

.status-option { display: flex; gap: 12px; }
.status-option label {
    flex: 1; display: flex; align-items: center; gap: 10px;
    padding: 11px 16px; border: 1.5px solid #e2e8f0; border-radius: 8px;
    cursor: pointer; font-size: 14px; font-weight: 600; color: #475569;
    transition: all 0.18s; text-transform: none; letter-spacing: 0; margin-bottom: 0;
}
.status-option input[type="radio"] { display: none; }
.status-option input[type="radio"]:checked + label.open-label   { border-color:#ef4444; background:rgba(239,68,68,0.06); color:#dc2626; }
.status-option input[type="radio"]:checked + label.closed-label { border-color:#22c55e; background:rgba(34,197,94,0.06); color:#16a34a; }
.status-dot { width:9px; height:9px; border-radius:50%; flex-shrink:0; }

.form-footer {
    display:flex; align-items:center; gap:12px;
    padding-top:24px; border-top:1px solid #f1f5f9;
}
.btn-update {
    background: linear-gradient(135deg, #6366f1, #4f46e5);
    color:white; border:none; border-radius:8px;
    padding:12px 36px; font-size:14px; font-weight:700; cursor:pointer;
}
.btn-update:hover { opacity:0.88; }
.btn-cancel {
    padding:12px 28px; border-radius:8px; background:#f1f5f9;
    color:#64748b; font-size:14px; font-weight:600; text-decoration:none;
}

.record-badge {
    display:inline-flex; align-items:center;
    background:rgba(99,102,241,0.08); border:1px solid rgba(99,102,241,0.2);
    border-radius:8px; padding:6px 14px; font-size:13px; font-weight:600; color:#6366f1;
}
.meta-strip {
    display:flex; gap:24px; flex-wrap:wrap;
    background:#f8fafc; border:1px solid #e2e8f0; border-radius:10px;
    padding:12px 20px; margin-bottom:24px;
}
.meta-label { color:#94a3b8; font-size:10px; font-weight:700; text-transform:uppercase; letter-spacing:0.5px; }
.meta-value { color:#1e293b; font-weight:600; font-size:13px; margin-top:1px; }

.db-error {
    background:rgba(239,68,68,0.08); border:1px solid rgba(239,68,68,0.3);
    border-radius:10px; padding:16px 20px; color:#dc2626;
    font-size:13px; margin-bottom:20px;
}
</style>

<!-- Page Header -->
<div class="page-header" style="display:flex; align-items:center; justify-content:space-between;">
    <div>
        <h2>Edit Crime Record</h2>
        <p>Update the details for this registered case</p>
    </div>
    <% if (recordFound) { %>
    <div class="record-badge">Case #<%= dbCaseId %></div>
    <% } %>
</div>

<!-- DB Error -->
<% if (dbError != null) { %>
<div class="db-error">
    <strong>Database Error:</strong> <%= dbError %><br>
    <span style="font-size:11px;">Make sure <strong>crime_db_final.sql</strong> has been run and the table has all columns.</span>
</div>
<% } %>

<!-- Record not found -->
<% if (!recordFound && dbError == null) { %>
<div style="text-align:center; padding:56px; background:#fff; border-radius:12px; border:2px dashed #e2e8f0;">
    <h4 style="color:#475569; font-weight:700;">Record Not Found</h4>
    <p style="color:#94a3b8; font-size:14px; margin-top:8px;">No record found with ID #<%= id %>.</p>
    <a href="viewRecords.jsp" style="display:inline-block; margin-top:16px; padding:10px 24px; background:linear-gradient(135deg,#6366f1,#4f46e5); color:white; border-radius:8px; font-size:13px; font-weight:600; text-decoration:none;">Back to Records</a>
</div>
<% } %>

<!-- Edit Form -->
<% if (recordFound) { %>

<!-- Meta strip -->
<div class="meta-strip">
    <div>
        <div class="meta-label">Record ID</div>
        <div class="meta-value">#<%= id %></div>
    </div>
    <% if (!dbClosedAt.isEmpty()) { %>
    <div>
        <div class="meta-label">Case Closed On</div>
        <div class="meta-value"><%= dbClosedAt %></div>
    </div>
    <% } %>
    <div>
        <div class="meta-label">Current Status</div>
        <div class="meta-value">
            <% if ("Open".equals(dbStatus)) { %>
                <span class="badge-open">Open</span>
            <% } else { %>
                <span class="badge-closed">Closed</span>
            <% } %>
        </div>
    </div>
</div>

<form action="UpdateRecordServlet" method="post">
<input type="hidden" name="id"        value="<%= id %>">
<input type="hidden" name="closed_at" value="<%= dbClosedAt %>">

<div class="crms-card" style="padding:30px 36px;">

    <!-- Case Info -->
    <div class="form-section-title">Case Information</div>
    <div class="row g-3">
        <div class="col-md-3">
            <div class="field-wrap">
                <label>Case ID</label>
                <input type="text" name="case_id" value="<%= dbCaseId %>" required>
            </div>
        </div>
        <div class="col-md-3">
            <div class="field-wrap">
                <label>Crime Type</label>
                <input type="text" name="crime_type" value="<%= dbCrimeType %>" required>
            </div>
        </div>
        <div class="col-md-3">
            <div class="field-wrap">
                <label>Location</label>
                <input type="text" name="location" value="<%= dbLocation %>" required>
            </div>
        </div>
        <div class="col-md-3">
            <div class="field-wrap">
                <label>Arresting Officer</label>
                <input type="text" name="arresting_officer" value="<%= dbOfficer %>">
            </div>
        </div>
    </div>

    <div class="row g-3">
        <div class="col-md-5">
            <div class="field-wrap">
                <label>Incident Date &amp; Time</label>
                <input type="datetime-local" name="incident_datetime" value="<%= incidentVal %>">
            </div>
        </div>
        <div class="col-md-4">
            <div class="field-wrap">
                <label>Case Status</label>
                <div class="status-option" style="margin-top:2px;">
                    <input type="radio" name="status" id="sOpen"   value="Open"   <%= "Open".equals(dbStatus)   ? "checked" : "" %>>
                    <label for="sOpen"   class="open-label">  <span class="status-dot" style="background:#ef4444;"></span> Open   </label>
                    <input type="radio" name="status" id="sClosed" value="Closed" <%= "Closed".equals(dbStatus) ? "checked" : "" %>>
                    <label for="sClosed" class="closed-label"><span class="status-dot" style="background:#22c55e;"></span> Closed </label>
                </div>
            </div>
        </div>
    </div>

    <div class="divider-row"></div>

    <!-- Criminal Info -->
    <div class="form-section-title">Criminal Information</div>
    <div class="row g-3">
        <div class="col-md-5">
            <div class="field-wrap">
                <label>Full Name</label>
                <input type="text" name="criminal_name" value="<%= dbName %>" required>
            </div>
        </div>
        <div class="col-md-2">
            <div class="field-wrap">
                <label>Age</label>
                <input type="number" name="age" value="<%= dbAge %>" min="1" max="120" required>
            </div>
        </div>
        <div class="col-md-2">
            <div class="field-wrap">
                <label>Gender</label>
                <select name="gender">
                    <option value="Male"   <%= "Male".equals(dbGender)   ? "selected" : "" %>>Male</option>
                    <option value="Female" <%= "Female".equals(dbGender) ? "selected" : "" %>>Female</option>
                    <option value="Other"  <%= "Other".equals(dbGender)  ? "selected" : "" %>>Other</option>
                </select>
            </div>
        </div>
        <div class="col-md-3">
            <div class="field-wrap">
                <label>Address / Hometown</label>
                <input type="text" name="address" value="<%= dbAddress %>">
            </div>
        </div>
    </div>

    <div class="divider-row"></div>

    <!-- Additional Details -->
    <div class="form-section-title">Additional Details</div>
    <div class="row g-3">
        <div class="col-md-6">
            <div class="field-wrap">
                <label>Crime Description</label>
                <textarea name="description"><%= dbDesc %></textarea>
            </div>
        </div>
        <div class="col-md-6">
            <div class="field-wrap">
                <label>Evidence Notes</label>
                <textarea name="evidence_notes"><%= dbEvidence %></textarea>
            </div>
        </div>
    </div>

    <div class="form-footer">
        <button type="submit" class="btn-update">Update Record</button>
        <a href="viewRecords.jsp" class="btn-cancel">Cancel</a>
    </div>

</div>
</form>

<% } %>

</div>
</div>
</body>
</html>

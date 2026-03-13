<%@ page pageEncoding="UTF-8" contentType="text/html; charset=UTF-8" %>
<%@ include file="header.jsp" %>
<%@ include file="sidebar.jsp" %>

<%
    // These can be passed as request attributes from AddRecordServlet
    // e.g. request.setAttribute("case_id", caseId); + forward to this page
    // OR read from parameters if redirected with query string
    String caseId      = request.getParameter("case_id")      != null ? request.getParameter("case_id")      : (request.getAttribute("case_id")      != null ? request.getAttribute("case_id").toString() : "N/A");
    String crimName    = request.getParameter("criminal_name") != null ? request.getParameter("criminal_name") : (request.getAttribute("criminal_name") != null ? request.getAttribute("criminal_name").toString() : "N/A");
    String crimeType   = request.getParameter("crime_type")   != null ? request.getParameter("crime_type")   : (request.getAttribute("crime_type")   != null ? request.getAttribute("crime_type").toString()   : "N/A");
    String location    = request.getParameter("location")     != null ? request.getParameter("location")     : (request.getAttribute("location")     != null ? request.getAttribute("location").toString()     : "N/A");
    String status      = request.getParameter("status")       != null ? request.getParameter("status")       : (request.getAttribute("status")       != null ? request.getAttribute("status").toString()       : "N/A");

    java.text.SimpleDateFormat sdf = new java.text.SimpleDateFormat("dd MMM yyyy  HH:mm:ss");
    String timestamp = sdf.format(new java.util.Date());
%>

<style>
.success-wrapper {
    max-width: 680px;
    margin: 0 auto;
}

/* Top success banner */
.success-banner {
    background: linear-gradient(135deg, #052e16 0%, #14532d 100%);
    border: 1px solid #166534;
    border-radius: 14px;
    padding: 28px 32px;
    display: flex;
    align-items: center;
    gap: 20px;
    margin-bottom: 24px;
}
.success-icon {
    width: 56px; height: 56px;
    border-radius: 50%;
    background: rgba(34,197,94,0.2);
    border: 2px solid #22c55e;
    display: flex; align-items: center; justify-content: center;
    flex-shrink: 0;
}
.checkmark {
    width: 26px; height: 26px;
    stroke: #22c55e;
    stroke-width: 3;
    fill: none;
    stroke-linecap: round;
    stroke-linejoin: round;
}
.success-banner h3 {
    color: #86efac;
    font-size: 18px;
    font-weight: 700;
    margin: 0 0 4px;
}
.success-banner p {
    color: #4ade80;
    font-size: 13px;
    margin: 0;
    opacity: 0.85;
}

/* Reference number strip */
.ref-strip {
    background: #f8fafc;
    border: 1px solid #e2e8f0;
    border-radius: 10px;
    padding: 14px 20px;
    display: flex;
    align-items: center;
    justify-content: space-between;
    margin-bottom: 24px;
}
.ref-label { font-size: 11px; font-weight: 700; text-transform: uppercase; letter-spacing: 1px; color: #94a3b8; }
.ref-value { font-size: 20px; font-weight: 800; color: #0f172a; letter-spacing: 1px; }
.ref-time  { font-size: 11px; color: #94a3b8; text-align: right; }

/* Detail card */
.detail-card {
    background: #fff;
    border: 1px solid #e2e8f0;
    border-radius: 12px;
    overflow: hidden;
    margin-bottom: 24px;
}
.detail-card-header {
    background: #f8fafc;
    padding: 12px 20px;
    font-size: 11px;
    font-weight: 700;
    text-transform: uppercase;
    letter-spacing: 1.5px;
    color: #64748b;
    border-bottom: 1px solid #e2e8f0;
}
.detail-row {
    display: flex;
    padding: 14px 20px;
    border-bottom: 1px solid #f8fafc;
    align-items: center;
}
.detail-row:last-child { border-bottom: none; }
.detail-key {
    width: 160px;
    font-size: 12px;
    font-weight: 700;
    text-transform: uppercase;
    letter-spacing: 0.5px;
    color: #94a3b8;
    flex-shrink: 0;
}
.detail-val {
    font-size: 14px;
    font-weight: 600;
    color: #1e293b;
}

/* Action buttons */
.action-row {
    display: flex;
    gap: 12px;
    flex-wrap: wrap;
}
.btn-add-another {
    background: linear-gradient(135deg, #22c55e, #16a34a);
    color: white; border: none; border-radius: 8px;
    padding: 12px 28px; font-size: 14px; font-weight: 700;
    cursor: pointer; text-decoration: none; display: inline-block;
    transition: opacity 0.2s;
}
.btn-add-another:hover { opacity: 0.88; color: white; }
.btn-view-records {
    background: linear-gradient(135deg, #6366f1, #4f46e5);
    color: white; border: none; border-radius: 8px;
    padding: 12px 28px; font-size: 14px; font-weight: 700;
    text-decoration: none; display: inline-block;
    transition: opacity 0.2s;
}
.btn-view-records:hover { opacity: 0.88; color: white; }
.btn-view-profile {
    padding: 12px 28px; border-radius: 8px;
    background: #f1f5f9; color: #475569;
    font-size: 14px; font-weight: 600;
    text-decoration: none; display: inline-block;
    transition: background 0.18s;
}
.btn-view-profile:hover { background: #e2e8f0; color: #1e293b; }

/* Animated checkmark */
@keyframes drawCheck {
    from { stroke-dashoffset: 50; }
    to   { stroke-dashoffset: 0;  }
}
.checkmark polyline {
    stroke-dasharray: 50;
    animation: drawCheck 0.5s ease forwards 0.2s;
    stroke-dashoffset: 50;
}
</style>

<div class="success-wrapper">

    <div class="page-header">
        <h2>Record Saved</h2>
        <p>The crime record has been successfully registered in the system</p>
    </div>

    <!-- Success Banner -->
    <div class="success-banner">
        <div class="success-icon">
            <svg class="checkmark" viewBox="0 0 24 24">
                <polyline points="4,12 9,17 20,6"/>
            </svg>
        </div>
        <div>
            <h3>Record Successfully Added</h3>
            <p>The case has been saved and is now active in the Crime Record Management System.</p>
        </div>
    </div>

    <!-- Reference strip -->
    <div class="ref-strip">
        <div>
            <div class="ref-label">Case Reference</div>
            <div class="ref-value">CR-<%= caseId %></div>
        </div>
        <div class="ref-time">
            <div style="font-size:10px; color:#cbd5e1; margin-bottom:2px; text-transform:uppercase; letter-spacing:0.8px;">Registered on</div>
            <div style="font-size:12px; color:#475569; font-weight:600;"><%= timestamp %></div>
        </div>
    </div>

    <!-- Record Details -->
    <div class="detail-card">
        <div class="detail-card-header">Case Details</div>
        <div class="detail-row">
            <span class="detail-key">Case ID</span>
            <span class="detail-val">#<%= caseId %></span>
        </div>
        <div class="detail-row">
            <span class="detail-key">Criminal Name</span>
            <span class="detail-val"><%= crimName %></span>
        </div>
        <div class="detail-row">
            <span class="detail-key">Crime Type</span>
            <span class="detail-val"><%= crimeType %></span>
        </div>
        <div class="detail-row">
            <span class="detail-key">Location</span>
            <span class="detail-val"><%= location %></span>
        </div>
        <div class="detail-row">
            <span class="detail-key">Status</span>
            <span class="detail-val">
                <% if ("Open".equals(status)) { %>
                    <span class="badge-open">Open</span>
                <% } else { %>
                    <span class="badge-closed">Closed</span>
                <% } %>
            </span>
        </div>
        <div class="detail-row">
            <span class="detail-key">Registered By</span>
            <span class="detail-val" style="color:#6366f1;"><%= officerUser %></span>
        </div>
    </div>

    <!-- Actions -->
    <div class="action-row">
        <a href="addRecord.jsp"                                    class="btn-add-another">+ Add Another Record</a>
        <a href="viewRecords.jsp"                                  class="btn-view-records">View All Records</a>
        <a href="criminalProfile.jsp?name=<%= java.net.URLEncoder.encode(crimName, "UTF-8") %>" class="btn-view-profile">View Criminal Profile</a>
    </div>

</div>

</div><!-- end main-content -->
</div><!-- end layout-wrapper -->
</body>
</html>

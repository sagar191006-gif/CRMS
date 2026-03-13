<%@ page pageEncoding="UTF-8" contentType="text/html; charset=UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ page import="com.crime.DBConnection" %>

<%@ include file="header.jsp" %>
<%@ include file="sidebar.jsp" %>

<%
    // Active filter from URL param: all / open / closed
    String filter = request.getParameter("filter");
    if (filter == null || (!filter.equals("open") && !filter.equals("closed"))) filter = "all";

    java.util.List<java.util.Map<String, String>> records = new java.util.ArrayList<>();
    String dbError = null;
    int countAll = 0, countOpen = 0, countClosed = 0;

    try {
        Connection con = DBConnection.getConnection();
        Statement st   = con.createStatement();

        // Get counts for tab badges
        ResultSet rcAll    = st.executeQuery("SELECT COUNT(*) FROM crime_records");
        if (rcAll.next()) countAll = rcAll.getInt(1); rcAll.close();
        ResultSet rcOpen   = st.executeQuery("SELECT COUNT(*) FROM crime_records WHERE status='Open'");
        if (rcOpen.next()) countOpen = rcOpen.getInt(1); rcOpen.close();
        ResultSet rcClosed = st.executeQuery("SELECT COUNT(*) FROM crime_records WHERE status='Closed'");
        if (rcClosed.next()) countClosed = rcClosed.getInt(1); rcClosed.close();

        // Fetch records based on filter
        String sql = "SELECT * FROM crime_records";
        if ("open".equals(filter))   sql += " WHERE status='Open'";
        if ("closed".equals(filter)) sql += " WHERE status='Closed'";
        sql += " ORDER BY id DESC";

        ResultSet rs = st.executeQuery(sql);

        java.text.SimpleDateFormat dtFmt = new java.text.SimpleDateFormat("dd MMM yyyy, hh:mm a");
        java.text.SimpleDateFormat dFmt  = new java.text.SimpleDateFormat("dd MMM yyyy");

        while (rs.next()) {
            java.util.Map<String, String> row = new java.util.LinkedHashMap<>();
            row.put("id",         String.valueOf(rs.getInt("id")));
            row.put("case_id",    rs.getString("case_id")       != null ? rs.getString("case_id")       : "-");
            row.put("name",       rs.getString("criminal_name") != null ? rs.getString("criminal_name") : "-");
            row.put("gender",     rs.getString("gender")        != null ? rs.getString("gender")        : "-");
            row.put("age",        String.valueOf(rs.getInt("age")));
            row.put("crime_type", rs.getString("crime_type")    != null ? rs.getString("crime_type")    : "-");
            row.put("location",   rs.getString("location")      != null ? rs.getString("location")      : "-");
            row.put("status",     rs.getString("status")        != null ? rs.getString("status")        : "-");
            row.put("officer",    rs.getString("arresting_officer") != null ? rs.getString("arresting_officer") : "-");
            try {
                Timestamp inc = rs.getTimestamp("incident_datetime");
                row.put("incident", inc != null ? dtFmt.format(inc) : "-");
            } catch (Exception ex) { row.put("incident", "-"); }
            try {
                Timestamp cat = rs.getTimestamp("created_at");
                row.put("created", cat != null ? dFmt.format(cat) : "-");
            } catch (Exception ex) { row.put("created", "-"); }
            try {
                Timestamp clt = rs.getTimestamp("closed_at");
                row.put("closed", clt != null ? dFmt.format(clt) : null);
            } catch (Exception ex) { row.put("closed", null); }
            records.add(row);
        }
        rs.close(); st.close(); con.close();

    } catch (Exception e) {
        dbError = e.getMessage();
        e.printStackTrace();
    }
%>

<style>
.tbl-name    { font-weight:700; color:#0f172a; font-size:14px; }
.tbl-sub     { font-size:11px; color:#94a3b8; margin-top:1px; }
.tbl-caseid  { font-weight:700; color:#6366f1; font-size:13px; }
.tbl-loc     { font-size:13px; color:#64748b; }
.tbl-officer { font-size:12px; color:#475569; }
.tbl-date    { font-size:12px; color:#1e293b; font-weight:600; line-height:1.4; }
.tbl-added   { font-size:11px; color:#94a3b8; }

.db-error {
    background:rgba(239,68,68,0.08); border:1px solid rgba(239,68,68,0.3);
    border-radius:10px; padding:16px 20px; color:#dc2626;
    font-size:13px; margin-bottom:20px; font-family:monospace;
}
.success-alert {
    background:rgba(34,197,94,0.08); border:1px solid rgba(34,197,94,0.3);
    border-radius:10px; padding:12px 18px; color:#16a34a;
    font-size:13px; font-weight:600; margin-bottom:20px;
    display:flex; align-items:center; gap:10px;
}

/* ── Filter Tabs ── */
.filter-tab-bar {
    display: flex;
    align-items: stretch;
    gap: 0;
    background: #fff;
    border: 1px solid #e2e8f0;
    border-radius: 12px;
    padding: 6px;
    margin-bottom: 20px;
    box-shadow: 0 1px 6px rgba(0,0,0,0.05);
}
.filter-tab {
    flex: 1;
    display: flex;
    align-items: center;
    justify-content: center;
    gap: 10px;
    padding: 12px 16px;
    border-radius: 8px;
    text-decoration: none;
    font-size: 14px;
    font-weight: 600;
    color: #64748b;
    transition: background 0.18s, color 0.18s;
    border: 1.5px solid transparent;
    position: relative;
}
.filter-tab:hover {
    background: #f8fafc;
    color: #334155;
    text-decoration: none;
}
.filter-tab.active-all {
    background: rgba(99,102,241,0.08);
    color: #6366f1;
    border-color: rgba(99,102,241,0.2);
}
.filter-tab.active-open {
    background: rgba(239,68,68,0.07);
    color: #dc2626;
    border-color: rgba(239,68,68,0.2);
}
.filter-tab.active-closed {
    background: rgba(34,197,94,0.07);
    color: #16a34a;
    border-color: rgba(34,197,94,0.2);
}
.tab-count {
    font-size: 12px;
    font-weight: 800;
    padding: 2px 9px;
    border-radius: 20px;
    line-height: 1.6;
}
.tab-count-all    { background: rgba(99,102,241,0.12);  color: #6366f1; }
.tab-count-open   { background: rgba(239,68,68,0.12);   color: #dc2626; }
.tab-count-closed { background: rgba(34,197,94,0.12);   color: #16a34a; }

.tab-icon { width: 18px; height: 18px; flex-shrink: 0; }

/* Active filter info strip */
.filter-info-strip {
    background: #f8fafc;
    border: 1px solid #e2e8f0;
    border-radius: 8px;
    padding: 10px 16px;
    font-size: 13px;
    color: #64748b;
    margin-bottom: 16px;
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 12px;
}
</style>

<!-- Page Header -->
<div class="page-header" style="display:flex; align-items:center; justify-content:space-between;">
    <div>
        <h2>Crime Records</h2>
        <p>Manage and filter all crime records in the system</p>
    </div>
    <a href="addRecord.jsp"
       style="background:linear-gradient(135deg,#6366f1,#4f46e5); color:white;
              text-decoration:none; padding:10px 22px; border-radius:8px;
              font-size:13px; font-weight:700; white-space:nowrap;">
        + Add New Record
    </a>
</div>

<!-- Alerts -->
<% if (request.getParameter("added") != null) {
    String addedName = request.getParameter("name");
    if (addedName == null) addedName = "New record";
%>
<div class="success-alert">
    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#16a34a" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
        <circle cx="12" cy="12" r="10"/><polyline points="9 12 11 14 15 10"/>
    </svg>
    Record for <strong style="margin:0 4px;"><%= addedName %></strong> has been saved successfully.
</div>
<% } %>
<% if (request.getParameter("updated") != null) { %>
<div class="success-alert">Record updated successfully.</div>
<% } %>
<% if (request.getParameter("deleted") != null) { %>
<div class="success-alert">Record deleted successfully.</div>
<% } %>

<!-- DB Error -->
<% if (dbError != null) { %>
<div class="db-error"><strong>Database Error:</strong> <%= dbError %></div>
<% } %>

<!-- ── Filter Tab Bar ── -->
<div class="filter-tab-bar">

    <!-- ALL tab -->
    <a href="viewRecords.jsp?filter=all"
       class="filter-tab <%= "all".equals(filter) ? "active-all" : "" %>">
        <svg class="tab-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
            <rect x="3" y="3" width="7" height="7"/><rect x="14" y="3" width="7" height="7"/>
            <rect x="3" y="14" width="7" height="7"/><rect x="14" y="14" width="7" height="7"/>
        </svg>
        All Cases
        <span class="tab-count tab-count-all"><%= countAll %></span>
    </a>

    <!-- Divider -->
    <div style="width:1px; background:#f1f5f9; margin:6px 4px;"></div>

    <!-- OPEN tab -->
    <a href="viewRecords.jsp?filter=open"
       class="filter-tab <%= "open".equals(filter) ? "active-open" : "" %>">
        <svg class="tab-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
            <circle cx="12" cy="12" r="10"/>
            <line x1="12" y1="8" x2="12" y2="12"/>
            <line x1="12" y1="16" x2="12.01" y2="16"/>
        </svg>
        Open Cases
        <span class="tab-count tab-count-open"><%= countOpen %></span>
    </a>

    <!-- Divider -->
    <div style="width:1px; background:#f1f5f9; margin:6px 4px;"></div>

    <!-- CLOSED tab -->
    <a href="viewRecords.jsp?filter=closed"
       class="filter-tab <%= "closed".equals(filter) ? "active-closed" : "" %>">
        <svg class="tab-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
            <circle cx="12" cy="12" r="10"/>
            <polyline points="9 12 11 14 15 10"/>
        </svg>
        Closed Cases
        <span class="tab-count tab-count-closed"><%= countClosed %></span>
    </a>

</div>

<!-- Active filter info strip -->
<div class="filter-info-strip">
    <span>
        <% if ("open".equals(filter)) { %>
            Showing <strong style="color:#dc2626;"><%= records.size() %> open</strong> case<%= records.size()!=1?"s":"" %> — investigations in progress
        <% } else if ("closed".equals(filter)) { %>
            Showing <strong style="color:#16a34a;"><%= records.size() %> closed</strong> case<%= records.size()!=1?"s":"" %> — resolved investigations
        <% } else { %>
            Showing <strong style="color:#6366f1;">all <%= records.size() %></strong> case<%= records.size()!=1?"s":"" %> in the system
        <% } %>
    </span>
    <% if (!"all".equals(filter)) { %>
    <a href="viewRecords.jsp?filter=all" style="font-size:12px; color:#94a3b8; text-decoration:none;">
        Clear filter
    </a>
    <% } %>
</div>

<!-- Table -->
<div class="crms-card" style="padding:0; overflow-x:auto;">
    <table class="crms-table" style="min-width:1000px;">
        <thead>
            <tr>
                <th style="width:60px;">ID</th>
                <th>Case ID</th>
                <th>Criminal</th>
                <th>Crime Type</th>
                <th>Location</th>
                <th>Incident Date &amp; Time</th>
                <th>Officer</th>
                <th>Added On</th>
                <th>Status</th>
                <th style="width:210px;">Actions</th>
            </tr>
        </thead>
        <tbody>

        <% if (records.isEmpty() && dbError == null) { %>
            <tr>
                <td colspan="10" style="text-align:center; padding:52px; color:#94a3b8;">
                    <% if ("open".equals(filter)) { %>
                        No open cases found. All investigations are resolved.
                    <% } else if ("closed".equals(filter)) { %>
                        No closed cases found yet.
                    <% } else { %>
                        No records found. &nbsp;
                        <a href="addRecord.jsp" style="color:#6366f1; font-weight:600; text-decoration:none;">Add your first record</a>
                    <% } %>
                </td>
            </tr>
        <% } %>

        <% for (java.util.Map<String, String> row : records) { %>
            <tr>
                <td><span style="font-size:12px; color:#94a3b8;">#<%= row.get("id") %></span></td>
                <td><span class="tbl-caseid"><%= row.get("case_id") %></span></td>
                <td>
                    <div class="tbl-name"><%= row.get("name") %></div>
                    <div class="tbl-sub"><%= row.get("gender") %>, Age <%= row.get("age") %></div>
                </td>
                <td style="font-size:13px;"><%= row.get("crime_type") %></td>
                <td class="tbl-loc"><%= row.get("location") %></td>
                <td>
                    <% if (!"-".equals(row.get("incident"))) { %>
                        <div class="tbl-date"><%= row.get("incident") %></div>
                    <% } else { %>
                        <span style="color:#94a3b8; font-size:12px;">Not recorded</span>
                    <% } %>
                </td>
                <td class="tbl-officer"><%= row.get("officer") %></td>
                <td class="tbl-added"><%= row.get("created") %></td>
                <td>
                    <% String st2 = row.get("status"); %>
                    <% if ("Open".equals(st2)) { %>
                        <span class="badge-open">Open</span>
                    <% } else if ("Closed".equals(st2)) { %>
                        <span class="badge-closed">Closed</span>
                        <% if (row.get("closed") != null) { %>
                            <div style="font-size:10px; color:#94a3b8; margin-top:2px;"><%= row.get("closed") %></div>
                        <% } %>
                    <% } else { %>
                        <span style="color:#94a3b8; font-size:12px;"><%= st2 %></span>
                    <% } %>
                </td>
                <td style="white-space:nowrap;">
                    <a href="editRecord.jsp?id=<%= row.get("id") %>"
                       class="btn-action btn-edit">Edit</a>
                    <a href="criminalProfile.jsp?name=<%= java.net.URLEncoder.encode(row.get("name"), "UTF-8") %>"
                       class="btn-action btn-profile" style="margin-left:4px;">Profile</a>
                    <a href="criminalHistory.jsp?name=<%= java.net.URLEncoder.encode(row.get("name"), "UTF-8") %>"
                       class="btn-action btn-history" style="margin-left:4px;">History</a>
                    <a href="DeleteRecordServlet?id=<%= row.get("id") %>"
                       onclick="return confirm('Delete this record permanently?')"
                       class="btn-action btn-delete" style="margin-left:4px;">Delete</a>
                </td>
            </tr>
        <% } %>

        </tbody>
    </table>
</div>

</div>
</div>
</body>
</html>

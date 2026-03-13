<%@ page pageEncoding="UTF-8" contentType="text/html; charset=UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ page import="com.crime.DBConnection" %>

<%@ include file="header.jsp" %>
<%@ include file="sidebar.jsp" %>

<%
    String searchName = request.getParameter("name");
    if (searchName == null) searchName = "";
    searchName = searchName.trim();

    // ── Profile data variables ─────────────────────────────
    String  pName        = "";
    String  pGender      = "";
    String  pAddress     = "";
    String  pLastLoc     = "";
    int     pAge         = 0;
    int     totalCases   = 0;
    int     openCases    = 0;
    int     closedCases  = 0;
    String  primaryCrime = "";
    String  firstSeen    = "";
    String  lastSeen     = "";
    String  lastOfficer  = "";
    String  dbError      = null;
    boolean found        = false;

    // All crime types for this criminal
    java.util.List<String> crimeTypes    = new java.util.ArrayList<>();
    java.util.List<String> locations     = new java.util.ArrayList<>();
    java.util.List<String> caseIds       = new java.util.ArrayList<>();
    java.util.List<String> officers      = new java.util.ArrayList<>();

    if (!searchName.isEmpty()) {
        try {
            Connection con = DBConnection.getConnection();
            java.text.SimpleDateFormat dFmt = new java.text.SimpleDateFormat("dd MMM yyyy");

            PreparedStatement ps = con.prepareStatement(
                "SELECT * FROM crime_records WHERE criminal_name = ? ORDER BY incident_datetime ASC"
            );
            ps.setString(1, searchName);
            ResultSet rs = ps.executeQuery();

            while (rs.next()) {
                found = true;
                totalCases++;

                String st = rs.getString("status");
                if ("Closed".equals(st)) closedCases++; else openCases++;

                // Use latest record for personal details
                pName    = rs.getString("criminal_name") != null ? rs.getString("criminal_name") : "";
                pGender  = rs.getString("gender")        != null ? rs.getString("gender")        : "";
                pAge     = rs.getInt("age");
                pAddress = rs.getString("address")       != null ? rs.getString("address")       : "";
                pLastLoc = rs.getString("location")      != null ? rs.getString("location")      : "";
                lastOfficer = rs.getString("arresting_officer") != null ? rs.getString("arresting_officer") : "-";

                String ct = rs.getString("crime_type") != null ? rs.getString("crime_type") : "";
                if (!ct.isEmpty() && !crimeTypes.contains(ct)) crimeTypes.add(ct);

                String loc = rs.getString("location") != null ? rs.getString("location") : "";
                if (!loc.isEmpty() && !locations.contains(loc)) locations.add(loc);

                String cid = rs.getString("case_id") != null ? rs.getString("case_id") : "";
                if (!cid.isEmpty()) caseIds.add(cid);

                String off = rs.getString("arresting_officer") != null ? rs.getString("arresting_officer") : "";
                if (!off.isEmpty() && !officers.contains(off)) officers.add(off);

                // First seen
                try {
                    Timestamp inc = rs.getTimestamp("incident_datetime");
                    if (inc != null) {
                        if (firstSeen.isEmpty()) firstSeen = dFmt.format(inc);
                        lastSeen = dFmt.format(inc); // keeps overwriting → last record = last seen
                    }
                } catch (Exception ignored) {}
            }

            rs.close(); ps.close();

            // Primary crime type (first one)
            if (!crimeTypes.isEmpty()) primaryCrime = crimeTypes.get(0);

            con.close();
        } catch (Exception e) {
            dbError = e.getMessage();
            e.printStackTrace();
        }
    }

    // Risk level
    String riskLevel = "Low";
    String riskColor = "#22c55e";
    String riskBg    = "rgba(34,197,94,0.1)";
    if (totalCases == 2) { riskLevel = "Medium"; riskColor = "#f59e0b"; riskBg = "rgba(245,158,11,0.1)"; }
    else if (totalCases >= 3 && totalCases <= 4) { riskLevel = "High";     riskColor = "#ef4444"; riskBg = "rgba(239,68,68,0.1)"; }
    else if (totalCases >= 5) { riskLevel = "Critical"; riskColor = "#7c3aed"; riskBg = "rgba(124,58,237,0.1)"; }

    int convRate = (totalCases > 0) ? (closedCases * 100 / totalCases) : 0;

    // Avatar initials
    String initials = pName.isEmpty() ? "?" :
        (pName.contains(" ") ?
            String.valueOf(pName.charAt(0)).toUpperCase() + String.valueOf(pName.split(" ")[1].charAt(0)).toUpperCase()
            : String.valueOf(pName.charAt(0)).toUpperCase());
%>

<style>
/* ── Search ── */
.search-bar-wrap {
    display: flex; gap: 10px; margin-bottom: 28px;
}
.search-bar-wrap input {
    flex: 1; border: 1.5px solid #e2e8f0; border-radius: 9px;
    padding: 12px 18px; font-size: 14px; color: #1e293b;
    font-family: 'Segoe UI', sans-serif; background: #fff;
    transition: border-color 0.2s;
}
.search-bar-wrap input:focus { outline: none; border-color: #6366f1; box-shadow: 0 0 0 3px rgba(99,102,241,0.1); }
.btn-search {
    background: linear-gradient(135deg, #6366f1, #4f46e5);
    color: white; border: none; border-radius: 9px;
    padding: 12px 28px; font-size: 14px; font-weight: 700; cursor: pointer;
}
.btn-search:hover { opacity: 0.88; }

/* ── Profile header card ── */
.profile-header {
    background: linear-gradient(135deg, #0f172a 0%, #1e3a5f 60%, #0f172a 100%);
    border-radius: 16px; padding: 32px 36px;
    display: flex; align-items: center; gap: 28px;
    margin-bottom: 20px; position: relative; overflow: hidden;
}
.profile-header::before {
    content: ''; position: absolute; inset: 0;
    background: url("data:image/svg+xml,%3Csvg width='60' height='60' viewBox='0 0 60 60' xmlns='http://www.w3.org/2000/svg'%3E%3Cg fill='none' fill-rule='evenodd'%3E%3Cg fill='%236366f1' fill-opacity='0.03'%3E%3Cpath d='M36 34v-4h-2v4h-4v2h4v4h2v-4h4v-2h-4zm0-30V0h-2v4h-4v2h4v4h2V6h4V4h-4zM6 34v-4H4v4H0v2h4v4h2v-4h4v-2H6zM6 4V0H4v4H0v2h4v4h2V6h4V4H6z'/%3E%3C/g%3E%3C/g%3E%3C/svg%3E");
    pointer-events: none;
}
.profile-header::after {
    content: ''; position: absolute;
    top: 0; left: 0; right: 0; height: 3px;
    background: linear-gradient(90deg, transparent, #6366f1, #ef4444, transparent);
}

.avatar-big {
    width: 90px; height: 90px; border-radius: 18px;
    background: linear-gradient(135deg, #6366f1, #4f46e5);
    color: white; font-size: 32px; font-weight: 800;
    display: flex; align-items: center; justify-content: center;
    flex-shrink: 0; border: 3px solid rgba(99,102,241,0.4);
    box-shadow: 0 8px 24px rgba(99,102,241,0.35);
    position: relative; z-index: 1;
}
.profile-name {
    font-size: 26px; font-weight: 800; color: #fff; line-height: 1.2;
}
.profile-meta {
    font-size: 13px; color: #64748b; margin-top: 6px;
    display: flex; gap: 16px; flex-wrap: wrap;
}
.profile-meta span {
    display: flex; align-items: center; gap: 5px;
    background: none !important; padding: 0 !important;
    border: none !important; border-radius: 0 !important;
}
.profile-meta .dot { width: 4px; height: 4px; border-radius: 50%; background: #334155; }

.risk-badge {
    display: inline-flex; align-items: center; gap: 7px;
    padding: 6px 14px; border-radius: 20px; font-size: 13px; font-weight: 700;
    margin-top: 12px; border: 1px solid;
}

/* ── Stat cards ── */
.stat-row { display: grid; grid-template-columns: repeat(3, 1fr); gap: 16px; margin-bottom: 20px; }
.stat-box {
    background: #fff; border-radius: 12px; padding: 20px 22px;
    border: 1px solid #e2e8f0; display: flex; align-items: center; gap: 16px;
}
.stat-icon {
    width: 48px; height: 48px; border-radius: 12px;
    display: flex; align-items: center; justify-content: center;
    font-size: 20px; font-weight: 800; color: white; flex-shrink: 0;
}
.stat-num  { font-size: 26px; font-weight: 800; color: #0f172a; line-height: 1; }
.stat-lbl  { font-size: 11px; font-weight: 700; text-transform: uppercase; letter-spacing: 1px; color: #94a3b8; margin-top: 3px; }

/* ── Detail cards ── */
.detail-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 16px; margin-bottom: 20px; }

.detail-card {
    background: #fff; border-radius: 12px; border: 1px solid #e2e8f0; overflow: hidden;
}
.detail-card-header {
    background: #f8fafc; padding: 12px 20px;
    font-size: 10px; font-weight: 700; text-transform: uppercase;
    letter-spacing: 1.5px; color: #64748b; border-bottom: 1px solid #e2e8f0;
}
.detail-card-body { padding: 16px 20px; }

.detail-row {
    display: flex; justify-content: space-between; align-items: flex-start;
    padding: 9px 0; border-bottom: 1px solid #f8fafc;
}
.detail-row:last-child { border-bottom: none; }
.detail-key   { font-size: 11px; font-weight: 700; text-transform: uppercase; letter-spacing: 0.5px; color: #94a3b8; }
.detail-val   { font-size: 13px; font-weight: 600; color: #1e293b; text-align: right; max-width: 55%; }

/* ── Tag list ── */
.tag-list { display: flex; flex-wrap: wrap; gap: 6px; margin-top: 4px; }
.tag {
    padding: 4px 10px; border-radius: 6px; font-size: 11px; font-weight: 600;
    background: rgba(99,102,241,0.08); color: #6366f1; border: 1px solid rgba(99,102,241,0.15);
}
.tag-loc {
    background: rgba(15,23,42,0.06); color: #475569; border: 1px solid #e2e8f0;
}

/* ── Progress bar ── */
.progress-wrap { margin-top: 12px; }
.progress-label { display: flex; justify-content: space-between; font-size: 11px; color: #94a3b8; margin-bottom: 6px; }
.progress-track { height: 8px; background: #f1f5f9; border-radius: 10px; overflow: hidden; }
.progress-fill  { height: 100%; background: linear-gradient(90deg, #22c55e, #16a34a); border-radius: 10px; transition: width 0.6s; }

/* ── Action buttons ── */
.action-row {
    display: flex; gap: 10px; margin-top: 20px;
}

.db-error {
    background: rgba(239,68,68,0.08); border: 1px solid rgba(239,68,68,0.3);
    border-radius: 10px; padding: 14px 18px; color: #dc2626; font-size: 13px; margin-bottom: 20px;
}
</style>

<!-- Page Header -->
<div class="page-header">
    <h2>Criminal Profile</h2>
    <p>Search and view complete criminal background details</p>
</div>

<!-- DB Error -->
<% if (dbError != null) { %>
<div class="db-error"><strong>Database Error:</strong> <%= dbError %></div>
<% } %>

<!-- Search Bar -->
<form method="get" action="criminalProfile.jsp">
    <div class="search-bar-wrap">
        <input type="text" name="name" placeholder="Enter criminal full name to search profile..." value="<%= searchName %>">
        <button type="submit" class="btn-search">Search Profile</button>
    </div>
</form>

<!-- No results -->
<% if (!searchName.isEmpty() && !found && dbError == null) { %>
<div style="text-align:center; padding:56px; background:#fff; border-radius:12px; border:2px dashed #e2e8f0;">
    <div style="font-size:38px; margin-bottom:12px;">&#128373;</div>
    <h4 style="color:#475569; font-weight:700;">No Profile Found</h4>
    <p style="color:#94a3b8; font-size:14px; margin-top:6px;">
        No criminal record found for "<strong><%= searchName %></strong>".<br>
        Check the spelling or search from the records list.
    </p>
</div>
<% } %>

<!-- Empty state if no search yet -->
<% if (searchName.isEmpty()) { %>
<div style="text-align:center; padding:56px; background:#fff; border-radius:12px; border:2px dashed #e2e8f0;">
    <div style="font-size:38px; margin-bottom:12px;">&#128269;</div>
    <h4 style="color:#475569; font-weight:700;">Enter a Name to Search</h4>
    <p style="color:#94a3b8; font-size:14px; margin-top:6px;">Type a criminal's full name above to view their complete profile.</p>
</div>
<% } %>

<!-- ── PROFILE ── -->
<% if (found) { %>

<!-- Profile Header -->
<div class="profile-header">
    <div class="avatar-big"><%= initials %></div>
    <div style="position:relative; z-index:1; flex:1;">
        <div class="profile-name"><%= pName %></div>
        <div style="display:flex; align-items:center; gap:12px; flex-wrap:wrap; margin-top:14px;">
            <span class="risk-badge" style="background:<%= riskBg %>; color:<%= riskColor %>; border-color:<%= riskColor %>20;">
                <svg width="10" height="10" viewBox="0 0 10 10"><circle cx="5" cy="5" r="5" fill="<%= riskColor %>"/></svg>
                <%= riskLevel %> Risk
            </span>
            <span style="font-size:12px; color:#475569;">
                <%= totalCases %> case<%= totalCases != 1 ? "s" : "" %> on record
            </span>
            <% if (!firstSeen.isEmpty()) { %>
            <span style="font-size:12px; color:#475569;">
                First offence: <strong style="color:#94a3b8;"><%= firstSeen %></strong>
            </span>
            <% } %>
        </div>
    </div>
</div>

<!-- Stat Cards -->
<div class="stat-row">
    <div class="stat-box">
        <div class="stat-icon" style="background:linear-gradient(135deg,#6366f1,#4f46e5);">T</div>
        <div>
            <div class="stat-num"><%= totalCases %></div>
            <div class="stat-lbl">Total Cases</div>
        </div>
    </div>
    <div class="stat-box">
        <div class="stat-icon" style="background:linear-gradient(135deg,#ef4444,#dc2626);">O</div>
        <div>
            <div class="stat-num" style="color:#ef4444;"><%= openCases %></div>
            <div class="stat-lbl">Open Cases</div>
        </div>
    </div>
    <div class="stat-box">
        <div class="stat-icon" style="background:linear-gradient(135deg,#22c55e,#16a34a);">C</div>
        <div>
            <div class="stat-num" style="color:#22c55e;"><%= closedCases %></div>
            <div class="stat-lbl">Closed Cases</div>
        </div>
    </div>
</div>

<!-- Detail Cards Grid -->
<div class="detail-grid">

    <!-- Personal Details -->
    <div class="detail-card">
        <div class="detail-card-header">Personal Details</div>
        <div class="detail-card-body">
            <div class="detail-row">
                <span class="detail-key">Full Name</span>
                <span class="detail-val"><%= pName %></span>
            </div>
            <div class="detail-row">
                <span class="detail-key">Gender</span>
                <span class="detail-val"><%= pGender %></span>
            </div>
            <div class="detail-row">
                <span class="detail-key">Age</span>
                <span class="detail-val"><%= pAge %> years</span>
            </div>
            <div class="detail-row">
                <span class="detail-key">Address</span>
                <span class="detail-val"><%= pAddress.isEmpty() ? "Not recorded" : pAddress %></span>
            </div>
            <div class="detail-row">
                <span class="detail-key">Last Known Location</span>
                <span class="detail-val"><%= pLastLoc.isEmpty() ? "-" : pLastLoc %></span>
            </div>
            <div class="detail-row">
                <span class="detail-key">Last Arresting Officer</span>
                <span class="detail-val"><%= lastOfficer %></span>
            </div>
        </div>
    </div>

    <!-- Crime Intelligence -->
    <div class="detail-card">
        <div class="detail-card-header">Crime Intelligence</div>
        <div class="detail-card-body">
            <div class="detail-row">
                <span class="detail-key">Risk Level</span>
                <span class="detail-val">
                    <span class="risk-badge" style="font-size:12px; padding:4px 12px; background:<%= riskBg %>; color:<%= riskColor %>; border-color:<%= riskColor %>20;">
                        <%= riskLevel %>
                    </span>
                </span>
            </div>
            <div class="detail-row">
                <span class="detail-key">Primary Crime</span>
                <span class="detail-val"><%= primaryCrime.isEmpty() ? "-" : primaryCrime %></span>
            </div>
            <div class="detail-row">
                <span class="detail-key">Total Offences</span>
                <span class="detail-val"><%= totalCases %> recorded</span>
            </div>
            <div class="detail-row">
                <span class="detail-key">First Offence</span>
                <span class="detail-val"><%= firstSeen.isEmpty() ? "-" : firstSeen %></span>
            </div>
            <div class="detail-row">
                <span class="detail-key">Last Offence</span>
                <span class="detail-val"><%= lastSeen.isEmpty() ? "-" : lastSeen %></span>
            </div>
            <div class="detail-row">
                <span class="detail-key">Conviction Rate</span>
                <span class="detail-val"><%= convRate %>%</span>
            </div>
            <div class="progress-wrap">
                <div class="progress-label">
                    <span>Closed (<%= closedCases %>)</span>
                    <span>Open (<%= openCases %>)</span>
                </div>
                <div class="progress-track">
                    <div class="progress-fill" style="width:<%= convRate %>%;"></div>
                </div>
            </div>
        </div>
    </div>

    <!-- Crime Types -->
    <div class="detail-card">
        <div class="detail-card-header">Crime Types Committed</div>
        <div class="detail-card-body">
            <div class="tag-list">
                <% for (String ct : crimeTypes) { %>
                    <span class="tag"><%= ct %></span>
                <% } %>
                <% if (crimeTypes.isEmpty()) { %>
                    <span style="color:#94a3b8; font-size:13px;">No data available</span>
                <% } %>
            </div>
        </div>
    </div>

    <!-- Locations -->
    <div class="detail-card">
        <div class="detail-card-header">Locations Involved</div>
        <div class="detail-card-body">
            <div class="tag-list">
                <% for (String loc : locations) { %>
                    <span class="tag tag-loc"><%= loc %></span>
                <% } %>
                <% if (locations.isEmpty()) { %>
                    <span style="color:#94a3b8; font-size:13px;">No data available</span>
                <% } %>
            </div>
        </div>
    </div>

    <!-- Officers Involved (full width) -->
    <% if (!officers.isEmpty()) { %>
    <div class="detail-card" style="grid-column: 1 / -1;">
        <div class="detail-card-header">Officers Involved</div>
        <div class="detail-card-body">
            <div class="tag-list">
                <% for (String off : officers) { %>
                    <span class="tag" style="background:rgba(15,23,42,0.05); color:#334155; border-color:#e2e8f0;"><%= off %></span>
                <% } %>
            </div>
        </div>
    </div>
    <% } %>

</div>

<!-- Action Buttons -->
<div class="action-row">
    <a href="criminalHistory.jsp?name=<%= java.net.URLEncoder.encode(pName, "UTF-8") %>"
       class="btn-action btn-history" style="padding:10px 24px; font-size:13px;">
        View Full Crime History
    </a>
    <a href="viewRecords.jsp"
       class="btn-action btn-edit" style="padding:10px 24px; font-size:13px;">
        Back to All Records
    </a>
</div>

<% } %>

</div>
</div>
</body>
</html>

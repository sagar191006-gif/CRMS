<%@ page pageEncoding="UTF-8" contentType="text/html; charset=UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<%@ page import="com.crime.DBConnection" %>

<%@ include file="header.jsp" %>
<%@ include file="sidebar.jsp" %>

<%
    // Selected location from dropdown
    String selectedLocation = request.getParameter("location");
    if (selectedLocation == null) selectedLocation = "";

    // All unique locations for dropdown
    List<String> allLocations = new ArrayList<>();

    // Location-level stats (for selected location)
    int locTotal = 0, locOpen = 0, locClosed = 0;
    String locTopCrime = "-", locTopCriminal = "-";
    int locTopCrimeCount = 0, locTopCriminalCount = 0;

    // Crime breakdown for selected location
    List<String[]> crimeBreakdown = new ArrayList<>();   // crime_type, count, open, closed
    // Top criminals for selected location
    List<String[]> topCriminals = new ArrayList<>();     // name, gender, age, count, crimes
    // All records for selected location
    List<String[]> locationRecords = new ArrayList<>();

    // Summary across ALL locations
    List<String[]> locationSummary = new ArrayList<>();  // location, total, open, top_crime

    try {
        Connection con = DBConnection.getConnection();
        Statement st = con.createStatement();

        // All locations
        ResultSet rl = st.executeQuery("SELECT DISTINCT location FROM crime_records ORDER BY location");
        while (rl.next()) allLocations.add(rl.getString("location"));
        rl.close();

        // All-location summary table
        ResultSet rs = st.executeQuery(
            "SELECT location, COUNT(*) as total, " +
            "SUM(CASE WHEN status='Open' THEN 1 ELSE 0 END) as open_cnt, " +
            "SUM(CASE WHEN status='Closed' THEN 1 ELSE 0 END) as closed_cnt " +
            "FROM crime_records GROUP BY location ORDER BY total DESC"
        );
        while (rs.next()) {
            locationSummary.add(new String[]{
                rs.getString("location"),
                String.valueOf(rs.getInt("total")),
                String.valueOf(rs.getInt("open_cnt")),
                String.valueOf(rs.getInt("closed_cnt"))
            });
        } rs.close();

        if (!selectedLocation.isEmpty()) {
            // Stats for selected location
            PreparedStatement ps1 = con.prepareStatement("SELECT COUNT(*) FROM crime_records WHERE location=?");
            ps1.setString(1, selectedLocation);
            ResultSet rx = ps1.executeQuery();
            if (rx.next()) locTotal = rx.getInt(1); rx.close(); ps1.close();

            PreparedStatement ps2 = con.prepareStatement("SELECT COUNT(*) FROM crime_records WHERE location=? AND status='Open'");
            ps2.setString(1, selectedLocation);
            ResultSet rx2 = ps2.executeQuery();
            if (rx2.next()) locOpen = rx2.getInt(1); rx2.close(); ps2.close();

            locClosed = locTotal - locOpen;

            // Top crime type in location
            PreparedStatement ps3 = con.prepareStatement(
                "SELECT crime_type, COUNT(*) as cnt FROM crime_records WHERE location=? GROUP BY crime_type ORDER BY cnt DESC LIMIT 1"
            );
            ps3.setString(1, selectedLocation);
            ResultSet rx3 = ps3.executeQuery();
            if (rx3.next()) { locTopCrime = rx3.getString("crime_type"); locTopCrimeCount = rx3.getInt("cnt"); }
            rx3.close(); ps3.close();

            // Most active criminal in location
            PreparedStatement ps4 = con.prepareStatement(
                "SELECT criminal_name, COUNT(*) as cnt FROM crime_records WHERE location=? GROUP BY criminal_name ORDER BY cnt DESC LIMIT 1"
            );
            ps4.setString(1, selectedLocation);
            ResultSet rx4 = ps4.executeQuery();
            if (rx4.next()) { locTopCriminal = rx4.getString("criminal_name"); locTopCriminalCount = rx4.getInt("cnt"); }
            rx4.close(); ps4.close();

            // Crime type breakdown for location
            PreparedStatement ps5 = con.prepareStatement(
                "SELECT crime_type, COUNT(*) as total, " +
                "SUM(CASE WHEN status='Open' THEN 1 ELSE 0 END) as open_cnt, " +
                "SUM(CASE WHEN status='Closed' THEN 1 ELSE 0 END) as closed_cnt " +
                "FROM crime_records WHERE location=? GROUP BY crime_type ORDER BY total DESC"
            );
            ps5.setString(1, selectedLocation);
            ResultSet rx5 = ps5.executeQuery();
            while (rx5.next()) {
                crimeBreakdown.add(new String[]{
                    rx5.getString("crime_type"),
                    String.valueOf(rx5.getInt("total")),
                    String.valueOf(rx5.getInt("open_cnt")),
                    String.valueOf(rx5.getInt("closed_cnt"))
                });
            } rx5.close(); ps5.close();

            // Top criminals in location
            PreparedStatement ps6 = con.prepareStatement(
                "SELECT criminal_name, gender, age, COUNT(*) as cnt, " +
                "GROUP_CONCAT(DISTINCT crime_type ORDER BY crime_type SEPARATOR ', ') as crimes " +
                "FROM crime_records WHERE location=? GROUP BY criminal_name, gender, age ORDER BY cnt DESC LIMIT 8"
            );
            ps6.setString(1, selectedLocation);
            ResultSet rx6 = ps6.executeQuery();
            while (rx6.next()) {
                topCriminals.add(new String[]{
                    rx6.getString("criminal_name"),
                    rx6.getString("gender"),
                    String.valueOf(rx6.getInt("age")),
                    String.valueOf(rx6.getInt("cnt")),
                    rx6.getString("crimes")
                });
            } rx6.close(); ps6.close();

            // All records for location
            PreparedStatement ps7 = con.prepareStatement(
                "SELECT case_id, criminal_name, crime_type, status, arresting_officer, incident_datetime " +
                "FROM crime_records WHERE location=? ORDER BY incident_datetime DESC"
            );
            ps7.setString(1, selectedLocation);
            ResultSet rx7 = ps7.executeQuery();
            while (rx7.next()) {
                locationRecords.add(new String[]{
                    rx7.getString("case_id"),
                    rx7.getString("criminal_name"),
                    rx7.getString("crime_type"),
                    rx7.getString("status"),
                    rx7.getString("arresting_officer") != null ? rx7.getString("arresting_officer") : "-",
                    rx7.getString("incident_datetime") != null ? rx7.getString("incident_datetime").substring(0,10) : "-"
                });
            } rx7.close(); ps7.close();
        }

        st.close(); con.close();

    } catch (Exception e) { e.printStackTrace(); }
%>

<style>
.intel-stat {
    background:#fff; border-radius:12px; border:1px solid #e2e8f0;
    padding:16px 18px; display:flex; align-items:center; gap:14px;
    box-shadow:0 1px 6px rgba(0,0,0,0.05);
}
.intel-icon {
    width:42px; height:42px; border-radius:10px;
    display:flex; align-items:center; justify-content:center;
    font-size:16px; font-weight:800; color:white; flex-shrink:0;
}
.intel-num { font-size:22px; font-weight:700; line-height:1; }
.intel-lbl { font-size:11px; font-weight:600; text-transform:uppercase; letter-spacing:0.5px; color:#94a3b8; margin-top:2px; }
.section-title {
    font-size:12px; font-weight:700; text-transform:uppercase;
    letter-spacing:1px; color:#64748b; margin-bottom:14px;
    padding-bottom:8px; border-bottom:1px solid #f1f5f9;
}
.loc-select {
    background:#fff; border:1.5px solid #e2e8f0; border-radius:10px;
    padding:10px 16px; font-size:14px; color:#1e293b;
    min-width:280px; cursor:pointer;
}
.loc-select:focus { outline:none; border-color:#8b5cf6; box-shadow:0 0 0 3px rgba(139,92,246,0.1); }
.btn-intel {
    background:linear-gradient(135deg,#8b5cf6,#7c3aed); color:white;
    border:none; border-radius:10px; padding:10px 24px;
    font-size:14px; font-weight:700; cursor:pointer; transition:opacity 0.2s;
}
.btn-intel:hover { opacity:0.88; }
.crime-bar-wrap { margin-bottom:10px; }
.crime-bar-label { display:flex; justify-content:space-between; font-size:13px; color:#334155; margin-bottom:4px; }
.crime-bar-bg { background:#f1f5f9; border-radius:999px; height:8px; overflow:hidden; }
.crime-bar-fill { height:100%; border-radius:999px; background:linear-gradient(90deg,#8b5cf6,#6366f1); }
.criminal-card {
    background:#f8fafc; border-radius:10px; border:1px solid #e2e8f0;
    padding:14px 16px; margin-bottom:10px;
    display:flex; align-items:center; gap:14px;
}
.criminal-avatar {
    width:40px; height:40px; border-radius:10px;
    background:linear-gradient(135deg,#8b5cf6,#6366f1);
    color:white; font-size:14px; font-weight:800;
    display:flex; align-items:center; justify-content:center; flex-shrink:0;
}
.loc-row:hover td { background:#f8fafc; }
</style>

<div class="page-header">
    <h2>Location Intelligence</h2>
    <p>Analyze crime patterns, active criminals, and hotspots by location</p>
</div>

<!-- Location Selector -->
<div class="crms-card" style="padding:20px 24px; margin-bottom:20px;">
    <div class="section-title">Select a Location to Analyze</div>
    <form method="get" action="locationIntel.jsp" style="display:flex; gap:12px; align-items:center; flex-wrap:wrap;">
        <select name="location" class="loc-select">
            <option value="">-- Choose a location --</option>
            <% for (String loc : allLocations) { %>
                <option value="<%= loc %>" <%= loc.equals(selectedLocation) ? "selected" : "" %>><%= loc %></option>
            <% } %>
        </select>
        <button type="submit" class="btn-intel">Analyze Location</button>
        <% if (!selectedLocation.isEmpty()) { %>
            <a href="locationIntel.jsp" style="font-size:13px; color:#94a3b8; text-decoration:none; margin-left:4px;">Clear</a>
        <% } %>
    </form>
</div>

<% if (!selectedLocation.isEmpty()) { %>

<!-- Location Stats Row -->
<div style="background:linear-gradient(135deg,#1e0a3c,#2d0f5c); border-radius:14px; padding:18px 24px; margin-bottom:20px; border:1px solid rgba(139,92,246,0.3);">
    <div style="font-size:11px; font-weight:700; text-transform:uppercase; letter-spacing:2px; color:#a78bfa; margin-bottom:6px;">Analyzing Location</div>
    <div style="font-size:22px; font-weight:800; color:#fff;"><%= selectedLocation %></div>
</div>

<div class="row g-3 mb-3">
    <div class="col-md-3">
        <div class="intel-stat">
            <div class="intel-icon" style="background:linear-gradient(135deg,#8b5cf6,#7c3aed);">T</div>
            <div><div class="intel-num" style="color:#8b5cf6;"><%= locTotal %></div><div class="intel-lbl">Total Cases</div></div>
        </div>
    </div>
    <div class="col-md-3">
        <div class="intel-stat">
            <div class="intel-icon" style="background:linear-gradient(135deg,#ef4444,#dc2626);">O</div>
            <div><div class="intel-num" style="color:#ef4444;"><%= locOpen %></div><div class="intel-lbl">Open Cases</div></div>
        </div>
    </div>
    <div class="col-md-3">
        <div class="intel-stat">
            <div class="intel-icon" style="background:linear-gradient(135deg,#f59e0b,#d97706);">C</div>
            <div>
                <div class="intel-num" style="color:#f59e0b; font-size:15px;"><%= locTopCrime %></div>
                <div class="intel-lbl">Most Common Crime</div>
                <div style="font-size:11px;color:#cbd5e1;"><%= locTopCrimeCount %> cases</div>
            </div>
        </div>
    </div>
    <div class="col-md-3">
        <div class="intel-stat">
            <div class="intel-icon" style="background:linear-gradient(135deg,#ef4444,#b91c1c);">!</div>
            <div>
                <div class="intel-num" style="color:#ef4444; font-size:15px;"><%= locTopCriminal %></div>
                <div class="intel-lbl">Most Active Criminal</div>
                <div style="font-size:11px;color:#cbd5e1;"><%= locTopCriminalCount %> case<%= locTopCriminalCount != 1 ? "s" : "" %></div>
            </div>
        </div>
    </div>
</div>

<!-- Crime Breakdown + Top Criminals -->
<div class="row g-3 mb-3">

    <!-- Crime Type Breakdown -->
    <div class="col-md-5">
        <div class="crms-card" style="padding:20px 24px;">
            <div class="section-title">Crime Types in This Location</div>
            <% if (crimeBreakdown.isEmpty()) { %>
                <p style="color:#94a3b8; font-size:13px;">No data.</p>
            <% } else {
                int maxCrime = Integer.parseInt(crimeBreakdown.get(0)[1]);
                for (String[] cb : crimeBreakdown) {
                    int cnt = Integer.parseInt(cb[1]);
                    int pct = (maxCrime > 0) ? (int)Math.round((cnt * 100.0) / maxCrime) : 0;
            %>
                <div class="crime-bar-wrap">
                    <div class="crime-bar-label">
                        <span style="font-weight:600;"><%= cb[0] %></span>
                        <span style="color:#64748b;"><%= cb[1] %> total &nbsp;|&nbsp; <span style="color:#ef4444;"><%= cb[2] %> open</span> &nbsp;|&nbsp; <span style="color:#22c55e;"><%= cb[3] %> closed</span></span>
                    </div>
                    <div class="crime-bar-bg">
                        <div class="crime-bar-fill" style="width:<%= pct %>%;"></div>
                    </div>
                </div>
            <% } } %>
        </div>
    </div>

    <!-- Top Criminals -->
    <div class="col-md-7">
        <div class="crms-card" style="padding:20px 24px;">
            <div class="section-title">Criminals Active in This Location</div>
            <% if (topCriminals.isEmpty()) { %>
                <p style="color:#94a3b8; font-size:13px;">No criminals found.</p>
            <% } else { for (String[] cr : topCriminals) {
                String initials = cr[0].trim().length() >= 2
                    ? String.valueOf(cr[0].charAt(0)).toUpperCase() + String.valueOf(cr[0].split(" ").length > 1 ? cr[0].split(" ")[1].charAt(0) : cr[0].charAt(1)).toUpperCase()
                    : String.valueOf(cr[0].charAt(0)).toUpperCase();
            %>
                <div class="criminal-card">
                    <div class="criminal-avatar"><%= initials %></div>
                    <div style="flex:1;">
                        <div style="font-size:14px; font-weight:700; color:#1e293b;">
                            <%= cr[0] %>
                            <% if (Integer.parseInt(cr[3]) >= 3) { %>
                                <span style="background:rgba(239,68,68,0.1);color:#dc2626;font-size:10px;font-weight:700;padding:2px 8px;border-radius:4px;margin-left:6px;">HIGH RISK</span>
                            <% } else if (Integer.parseInt(cr[3]) == 2) { %>
                                <span style="background:rgba(245,158,11,0.1);color:#d97706;font-size:10px;font-weight:700;padding:2px 8px;border-radius:4px;margin-left:6px;">MEDIUM</span>
                            <% } %>
                        </div>
                        <div style="font-size:12px; color:#64748b; margin-top:2px;">
                            <%= cr[1] %> &nbsp;|&nbsp; Age <%= cr[2] %> &nbsp;|&nbsp; <strong style="color:#8b5cf6;"><%= cr[3] %> case<%= Integer.parseInt(cr[3]) != 1 ? "s" : "" %></strong>
                        </div>
                        <div style="font-size:11px; color:#94a3b8; margin-top:3px;"><%= cr[4] %></div>
                    </div>
                    <a href="criminalProfile.jsp?name=<%= java.net.URLEncoder.encode(cr[0], "UTF-8") %>"
                       class="btn-action btn-profile" style="font-size:11px; padding:5px 12px;">Profile</a>
                </div>
            <% } } %>
        </div>
    </div>
</div>

<!-- All Records for Location -->
<div class="crms-card" style="padding:20px 24px;">
    <div class="section-title">All Cases in <%= selectedLocation %> (<%= locTotal %> total)</div>
    <% if (locationRecords.isEmpty()) { %>
        <p style="color:#94a3b8; font-size:13px; text-align:center; padding:20px 0;">No records found for this location.</p>
    <% } else { %>
    <div style="overflow-x:auto;">
        <table class="crms-table">
            <thead>
                <tr>
                    <th>Case ID</th>
                    <th>Criminal Name</th>
                    <th>Crime Type</th>
                    <th>Incident Date</th>
                    <th>Officer</th>
                    <th>Status</th>
                </tr>
            </thead>
            <tbody>
            <% for (String[] rec : locationRecords) { %>
                <tr class="loc-row">
                    <td style="color:#6366f1; font-weight:600;"><%= rec[0] %></td>
                    <td style="font-weight:600;"><%= rec[1] %></td>
                    <td style="color:#64748b;"><%= rec[2] %></td>
                    <td style="color:#94a3b8; font-size:13px;"><%= rec[5] %></td>
                    <td style="color:#64748b; font-size:13px;"><%= rec[4] %></td>
                    <td>
                        <% if ("Open".equals(rec[3])) { %>
                            <span class="badge-open"><%= rec[3] %></span>
                        <% } else { %>
                            <span class="badge-closed"><%= rec[3] %></span>
                        <% } %>
                    </td>
                </tr>
            <% } %>
            </tbody>
        </table>
    </div>
    <% } %>
</div>

<% } else { %>

<!-- No location selected: show summary of ALL locations -->
<div class="crms-card" style="padding:20px 24px;">
    <div class="section-title">Crime Summary — All Locations (<%= locationSummary.size() %> areas)</div>
    <% if (locationSummary.isEmpty()) { %>
        <p style="color:#94a3b8; font-size:13px; text-align:center; padding:30px 0;">No records in database yet.</p>
    <% } else { %>
    <div style="overflow-x:auto;">
        <table class="crms-table">
            <thead>
                <tr>
                    <th>#</th>
                    <th>Location</th>
                    <th>Total Cases</th>
                    <th>Open</th>
                    <th>Closed</th>
                    <th>Threat Level</th>
                    <th>Action</th>
                </tr>
            </thead>
            <tbody>
            <% int rank = 1; for (String[] loc : locationSummary) {
                int tot = Integer.parseInt(loc[1]);
                int opn = Integer.parseInt(loc[2]);
                String threat = opn >= 4 ? "Critical" : opn >= 3 ? "High" : opn >= 2 ? "Medium" : "Low";
                String threatColor = opn >= 4 ? "#dc2626" : opn >= 3 ? "#ea580c" : opn >= 2 ? "#d97706" : "#16a34a";
                String threatBg    = opn >= 4 ? "rgba(239,68,68,0.1)" : opn >= 3 ? "rgba(249,115,22,0.1)" : opn >= 2 ? "rgba(245,158,11,0.1)" : "rgba(34,197,94,0.1)";
            %>
                <tr>
                    <td style="color:#94a3b8; font-size:13px;">#<%= rank++ %></td>
                    <td style="font-weight:600; color:#1e293b;"><%= loc[0] %></td>
                    <td style="font-weight:700; color:#6366f1;"><%= loc[1] %></td>
                    <td><span class="badge-open"><%= loc[2] %></span></td>
                    <td><span class="badge-closed"><%= loc[3] %></span></td>
                    <td><span style="background:<%= threatBg %>;color:<%= threatColor %>;font-size:11px;font-weight:700;padding:3px 10px;border-radius:5px;"><%= threat %></span></td>
                    <td><a href="locationIntel.jsp?location=<%= java.net.URLEncoder.encode(loc[0], "UTF-8") %>" class="btn-action btn-profile" style="font-size:11px;padding:4px 12px;">Analyze</a></td>
                </tr>
            <% } %>
            </tbody>
        </table>
    </div>
    <% } %>
</div>

<% } %>

</div><!-- end main-content -->
</div><!-- end layout-wrapper -->
</body>
</html>

<%@ page pageEncoding="UTF-8" contentType="text/html; charset=UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<%@ page import="com.crime.DBConnection" %>

<%@ include file="header.jsp" %>
<%@ include file="sidebar.jsp" %>

<%
    String name = request.getParameter("name");
    if (name == null) name = "";
    name = name.trim();

    // --- Data for browsing all criminals (shown when no name selected) ---
    // List of unique criminals with their case count + last crime
    List<String[]> allCriminals = new ArrayList<>();

    // --- Data for specific criminal timeline ---
    int totalCases = 0, openCases = 0, closedCases = 0;
    String firstOffence = "-", lastOffence = "-", primaryCrime = "-";
    String dbError = null;
    List<Map<String, String>> historyRows = new ArrayList<>();

    try {
        Connection con = DBConnection.getConnection();

        // Always load the criminal browser list
        ResultSet rBrowse = con.createStatement().executeQuery(
            "SELECT criminal_name, gender, age, COUNT(*) as total, " +
            "SUM(CASE WHEN status='Open' THEN 1 ELSE 0 END) as open_cnt, " +
            "MAX(incident_datetime) as last_seen, " +
            "GROUP_CONCAT(DISTINCT crime_type ORDER BY crime_type SEPARATOR ', ') as crimes " +
            "FROM crime_records " +
            "GROUP BY criminal_name, gender, age " +
            "ORDER BY total DESC, criminal_name ASC"
        );
        while (rBrowse.next()) {
            allCriminals.add(new String[]{
                rBrowse.getString("criminal_name"),
                rBrowse.getString("gender"),
                String.valueOf(rBrowse.getInt("age")),
                String.valueOf(rBrowse.getInt("total")),
                String.valueOf(rBrowse.getInt("open_cnt")),
                rBrowse.getString("last_seen") != null ? rBrowse.getString("last_seen").substring(0,10) : "-",
                rBrowse.getString("crimes") != null ? rBrowse.getString("crimes") : "-"
            });
        }
        rBrowse.close();

        if (!name.isEmpty()) {
            // Stats
            PreparedStatement ps1 = con.prepareStatement(
                "SELECT COUNT(*) as total, " +
                "SUM(CASE WHEN status='Open' THEN 1 ELSE 0 END) as open_cnt, " +
                "SUM(CASE WHEN status='Closed' THEN 1 ELSE 0 END) as closed_cnt, " +
                "MIN(incident_datetime) as first_dt, " +
                "MAX(incident_datetime) as last_dt " +
                "FROM crime_records WHERE criminal_name = ?"
            );
            ps1.setString(1, name);
            ResultSet rs1 = ps1.executeQuery();
            if (rs1.next()) {
                totalCases  = rs1.getInt("total");
                openCases   = rs1.getInt("open_cnt");
                closedCases = rs1.getInt("closed_cnt");
                firstOffence = rs1.getString("first_dt") != null ? rs1.getString("first_dt").substring(0,10) : "-";
                lastOffence  = rs1.getString("last_dt")  != null ? rs1.getString("last_dt").substring(0,10)  : "-";
            }
            rs1.close(); ps1.close();

            // Primary crime type
            PreparedStatement ps2 = con.prepareStatement(
                "SELECT crime_type FROM crime_records WHERE criminal_name=? GROUP BY crime_type ORDER BY COUNT(*) DESC LIMIT 1"
            );
            ps2.setString(1, name);
            ResultSet rs2 = ps2.executeQuery();
            if (rs2.next()) primaryCrime = rs2.getString("crime_type");
            rs2.close(); ps2.close();

            // Timeline rows (ordered oldest to newest for visual timeline)
            PreparedStatement ps3 = con.prepareStatement(
                "SELECT * FROM crime_records WHERE criminal_name = ? ORDER BY incident_datetime ASC"
            );
            ps3.setString(1, name);
            ResultSet rs3 = ps3.executeQuery();

            java.text.SimpleDateFormat dtFmt  = new java.text.SimpleDateFormat("dd MMM yyyy");
            java.text.SimpleDateFormat timFmt = new java.text.SimpleDateFormat("hh:mm a");

            while (rs3.next()) {
                Map<String, String> row = new LinkedHashMap<>();
                row.put("id",        String.valueOf(rs3.getInt("id")));
                row.put("case_id",   rs3.getString("case_id")   != null ? rs3.getString("case_id")   : "-");
                row.put("age",       String.valueOf(rs3.getInt("age")));
                row.put("crime",     rs3.getString("crime_type")!= null ? rs3.getString("crime_type") : "-");
                row.put("location",  rs3.getString("location")  != null ? rs3.getString("location")   : "-");
                row.put("status",    rs3.getString("status")    != null ? rs3.getString("status")     : "-");
                row.put("officer",   rs3.getString("arresting_officer") != null ? rs3.getString("arresting_officer") : "-");
                row.put("desc",      rs3.getString("description")      != null ? rs3.getString("description")       : "");
                row.put("evidence",  rs3.getString("evidence_notes")   != null ? rs3.getString("evidence_notes")    : "");
                row.put("address",   rs3.getString("address")          != null ? rs3.getString("address")           : "-");
                row.put("gender",    rs3.getString("gender")           != null ? rs3.getString("gender")            : "-");
                try {
                    Timestamp inc = rs3.getTimestamp("incident_datetime");
                    row.put("date", inc != null ? dtFmt.format(inc)  : "-");
                    row.put("time", inc != null ? timFmt.format(inc) : "-");
                } catch (Exception ex) { row.put("date","-"); row.put("time","-"); }
                try {
                    Timestamp clt = rs3.getTimestamp("closed_at");
                    row.put("closed_at", clt != null ? dtFmt.format(clt) : "");
                } catch (Exception ex) { row.put("closed_at",""); }
                historyRows.add(row);
            }
            rs3.close(); ps3.close();
        }

        con.close();
    } catch (Exception e) {
        dbError = e.getMessage();
        e.printStackTrace();
    }

    // Build initials helper
    String nameInit = "";
    if (!name.isEmpty()) {
        String[] parts = name.trim().split("\\s+");
        nameInit = String.valueOf(parts[0].charAt(0)).toUpperCase();
        if (parts.length > 1) nameInit += String.valueOf(parts[1].charAt(0)).toUpperCase();
    }

    // Risk level
    String risk = "Low"; String riskColor = "#16a34a"; String riskBg = "rgba(34,197,94,0.1)";
    if      (totalCases >= 5) { risk = "Critical"; riskColor = "#dc2626"; riskBg = "rgba(239,68,68,0.12)"; }
    else if (totalCases >= 3) { risk = "High";     riskColor = "#ea580c"; riskBg = "rgba(249,115,22,0.1)"; }
    else if (totalCases >= 2) { risk = "Medium";   riskColor = "#d97706"; riskBg = "rgba(245,158,11,0.1)"; }

    // Crime type colors for timeline dots
    String[] dotColors = {"#6366f1","#ef4444","#22c55e","#f59e0b","#8b5cf6","#14b8a6","#f97316","#ec4899"};
    Map<String,String> crimeColorMap = new LinkedHashMap<>();
    int colorIdx = 0;
    for (Map<String,String> row : historyRows) {
        String c = row.get("crime");
        if (!crimeColorMap.containsKey(c)) {
            crimeColorMap.put(c, dotColors[colorIdx % dotColors.length]);
            colorIdx++;
        }
    }
%>

<style>
/* ── Search bar ── */
.history-search-wrap {
    display:flex; gap:12px; align-items:center; flex-wrap:wrap;
    background:#fff; border-radius:12px; border:1px solid #e2e8f0;
    padding:16px 20px; margin-bottom:20px;
    box-shadow:0 1px 6px rgba(0,0,0,0.05);
}
.history-search-input {
    flex:1; min-width:200px;
    border:1.5px solid #e2e8f0; border-radius:8px;
    padding:10px 16px; font-size:14px; color:#1e293b;
    transition:border 0.2s;
}
.history-search-input:focus { outline:none; border-color:#6366f1; box-shadow:0 0 0 3px rgba(99,102,241,0.1); }
.btn-search-go {
    background:linear-gradient(135deg,#6366f1,#4f46e5); color:white;
    border:none; border-radius:8px; padding:10px 24px;
    font-size:14px; font-weight:700; cursor:pointer; transition:opacity 0.2s;
}
.btn-search-go:hover { opacity:0.88; }

/* ── Criminal browser cards ── */
.criminal-browse-card {
    background:#fff; border-radius:10px; border:1px solid #e2e8f0;
    padding:14px 16px; display:flex; align-items:center; gap:14px;
    transition:box-shadow 0.18s, transform 0.18s; cursor:pointer;
    text-decoration:none;
}
.criminal-browse-card:hover { box-shadow:0 4px 16px rgba(0,0,0,0.1); transform:translateY(-2px); border-color:#c7d2fe; }
.browse-avatar {
    width:42px; height:42px; border-radius:10px;
    background:linear-gradient(135deg,#6366f1,#4f46e5);
    color:white; font-size:15px; font-weight:800;
    display:flex; align-items:center; justify-content:center; flex-shrink:0;
}
.browse-name  { font-size:14px; font-weight:700; color:#0f172a; }
.browse-meta  { font-size:11px; color:#94a3b8; margin-top:2px; }
.browse-crime { font-size:11px; color:#64748b; margin-top:3px; font-style:italic; }
.browse-badge { font-size:10px; font-weight:700; padding:2px 8px; border-radius:4px; white-space:nowrap; }
.browse-count { font-size:18px; font-weight:800; color:#6366f1; flex-shrink:0; text-align:center; line-height:1; }
.browse-count-lbl { font-size:9px; color:#94a3b8; text-transform:uppercase; letter-spacing:0.5px; }

/* ── Timeline ── */
.timeline-wrap { position:relative; padding-left:32px; }
.timeline-line {
    position:absolute; left:10px; top:0; bottom:0;
    width:2px; background:linear-gradient(180deg,#6366f1,#e2e8f0);
    border-radius:2px;
}
.timeline-item { position:relative; margin-bottom:24px; }
.timeline-dot {
    position:absolute; left:-26px; top:16px;
    width:16px; height:16px; border-radius:50%;
    border:3px solid #fff; box-shadow:0 0 0 2px currentColor;
    flex-shrink:0;
}
.timeline-card {
    background:#fff; border-radius:12px; border:1px solid #e2e8f0;
    padding:16px 20px; box-shadow:0 1px 6px rgba(0,0,0,0.04);
    transition:box-shadow 0.18s;
}
.timeline-card:hover { box-shadow:0 4px 14px rgba(0,0,0,0.08); }
.timeline-header { display:flex; align-items:flex-start; justify-content:space-between; gap:12px; flex-wrap:wrap; }
.timeline-case-id { font-size:12px; font-weight:700; color:#6366f1; letter-spacing:0.5px; }
.timeline-date-block { text-align:right; flex-shrink:0; }
.timeline-date { font-size:13px; font-weight:700; color:#1e293b; }
.timeline-time { font-size:11px; color:#94a3b8; margin-top:1px; }
.timeline-crime-tag {
    display:inline-block; font-size:12px; font-weight:700;
    padding:4px 12px; border-radius:6px; margin:8px 0 6px;
    background:rgba(99,102,241,0.1); color:#6366f1;
}
.timeline-meta-row { display:flex; gap:20px; flex-wrap:wrap; margin-top:8px; }
.timeline-meta-item { font-size:12px; color:#64748b; }
.timeline-meta-item strong { color:#334155; }
.timeline-detail-box {
    background:#f8fafc; border-radius:8px; padding:10px 14px;
    margin-top:10px; font-size:12px; color:#64748b; line-height:1.65;
    border-left:3px solid #e2e8f0;
}
.timeline-detail-box .detail-label {
    font-size:10px; font-weight:700; text-transform:uppercase;
    letter-spacing:1px; color:#94a3b8; margin-bottom:3px; display:block;
}

/* ── Summary bar ── */
.criminal-header-band {
    background:linear-gradient(135deg,#0f172a,#1e293b);
    border-radius:14px; padding:20px 24px; margin-bottom:20px;
    border:1px solid #1e3a5f; display:flex; align-items:center; gap:20px; flex-wrap:wrap;
}
.ch-avatar {
    width:58px; height:58px; border-radius:12px;
    background:linear-gradient(135deg,#6366f1,#4f46e5);
    color:white; font-size:20px; font-weight:800;
    display:flex; align-items:center; justify-content:center; flex-shrink:0;
}
.ch-name  { font-size:20px; font-weight:800; color:#f1f5f9; }
.ch-meta  { font-size:12px; color:#64748b; margin-top:4px; }
.ch-stat  { text-align:center; }
.ch-stat-num { font-size:22px; font-weight:800; }
.ch-stat-lbl { font-size:10px; color:#475569; text-transform:uppercase; letter-spacing:0.5px; }

/* ── Legend ── */
.legend-dot { width:10px; height:10px; border-radius:50%; display:inline-block; margin-right:6px; }

.section-title {
    font-size:12px; font-weight:700; text-transform:uppercase;
    letter-spacing:1px; color:#64748b; margin-bottom:14px;
    padding-bottom:8px; border-bottom:1px solid #f1f5f9;
}
</style>

<!-- Page Header -->
<div class="page-header">
    <h2>Crime History</h2>
    <p>Browse all criminals or search by name to view their full case timeline</p>
</div>

<!-- DB Error -->
<% if (dbError != null) { %>
<div style="background:rgba(239,68,68,0.08);border:1px solid rgba(239,68,68,0.3);border-radius:10px;padding:14px 18px;color:#dc2626;font-size:13px;margin-bottom:16px;">
    <strong>Database Error:</strong> <%= dbError %>
</div>
<% } %>

<!-- Search Bar -->
<div class="history-search-wrap">
    <form method="get" action="criminalHistory.jsp" style="display:flex;gap:12px;align-items:center;flex:1;flex-wrap:wrap;">
        <input type="text" name="name" class="history-search-input"
               placeholder="Search criminal by full name (e.g. Rahul Sharma)..."
               value="<%= name %>" autofocus>
        <button type="submit" class="btn-search-go">View Timeline</button>
        <% if (!name.isEmpty()) { %>
            <a href="criminalHistory.jsp" style="font-size:13px;color:#94a3b8;text-decoration:none;">Clear</a>
        <% } %>
    </form>
</div>

<% if (!name.isEmpty()) { %>

    <!-- ══ TIMELINE VIEW ══ -->

    <% if (totalCases == 0 && dbError == null) { %>
        <div style="text-align:center;padding:48px;background:#fff;border-radius:12px;border:2px dashed #e2e8f0;color:#94a3b8;">
            No records found for <strong style="color:#334155;"><%= name %></strong>.
            <br><br>
            <a href="criminalHistory.jsp" class="btn-action btn-edit" style="padding:8px 20px;font-size:13px;">Browse All Criminals</a>
        </div>
    <% } else { %>

    <!-- Criminal header band -->
    <div class="criminal-header-band">
        <div class="ch-avatar"><%= nameInit %></div>
        <div style="flex:1;">
            <div class="ch-name"><%= name %></div>
            <div class="ch-meta">
                <% if (!historyRows.isEmpty()) { %>
                    <%= historyRows.get(0).get("gender") %> &nbsp;|&nbsp;
                    First offence: <%= firstOffence %> &nbsp;|&nbsp;
                    Last offence: <%= lastOffence %>
                <% } %>
            </div>
            <div style="margin-top:8px;">
                <span style="background:<%= riskBg %>;color:<%= riskColor %>;font-size:11px;font-weight:700;padding:3px 12px;border-radius:5px;"><%= risk %> RISK</span>
                <span style="background:rgba(99,102,241,0.1);color:#6366f1;font-size:11px;font-weight:700;padding:3px 12px;border-radius:5px;margin-left:6px;">Primary: <%= primaryCrime %></span>
            </div>
        </div>
        <div style="display:flex;gap:28px;flex-wrap:wrap;">
            <div class="ch-stat"><div class="ch-stat-num" style="color:#6366f1;"><%= totalCases %></div><div class="ch-stat-lbl">Total</div></div>
            <div class="ch-stat"><div class="ch-stat-num" style="color:#ef4444;"><%= openCases %></div><div class="ch-stat-lbl">Open</div></div>
            <div class="ch-stat"><div class="ch-stat-num" style="color:#22c55e;"><%= closedCases %></div><div class="ch-stat-lbl">Closed</div></div>
        </div>
        <a href="criminalProfile.jsp?name=<%= java.net.URLEncoder.encode(name, "UTF-8") %>"
           class="btn-action btn-profile" style="padding:9px 20px;font-size:13px;white-space:nowrap;">
            Full Profile
        </a>
    </div>

    <div class="row g-3 mb-3">
        <!-- Timeline -->
        <div class="col-md-8">
            <div class="crms-card" style="padding:20px 24px;">
                <div class="section-title">Case Timeline — Oldest to Newest</div>

                <!-- Legend -->
                <% if (!crimeColorMap.isEmpty()) { %>
                <div style="display:flex;gap:14px;flex-wrap:wrap;margin-bottom:16px;padding-bottom:12px;border-bottom:1px solid #f1f5f9;">
                <% for (Map.Entry<String,String> entry : crimeColorMap.entrySet()) { %>
                    <span style="font-size:11px;color:#64748b;display:flex;align-items:center;">
                        <span class="legend-dot" style="background:<%= entry.getValue() %>;"></span>
                        <%= entry.getKey() %>
                    </span>
                <% } %>
                </div>
                <% } %>

                <div class="timeline-wrap">
                    <div class="timeline-line"></div>

                    <% int idx = 0; for (Map<String,String> row : historyRows) {
                        String dotColor = crimeColorMap.getOrDefault(row.get("crime"), "#6366f1");
                        idx++;
                    %>
                    <div class="timeline-item">
                        <div class="timeline-dot" style="color:<%= dotColor %>; background:<%= dotColor %>;"></div>
                        <div class="timeline-card">
                            <div class="timeline-header">
                                <div>
                                    <div class="timeline-case-id"><%= row.get("case_id") %></div>
                                    <span class="timeline-crime-tag" style="background:<%= dotColor %>1a;color:<%= dotColor %>;"><%= row.get("crime") %></span>
                                    <% if ("Open".equals(row.get("status"))) { %>
                                        <span class="badge-open" style="font-size:11px;padding:2px 8px;margin-left:6px;">Open</span>
                                    <% } else { %>
                                        <span class="badge-closed" style="font-size:11px;padding:2px 8px;margin-left:6px;">Closed</span>
                                    <% } %>
                                </div>
                                <div class="timeline-date-block">
                                    <div class="timeline-date"><%= row.get("date") %></div>
                                    <div class="timeline-time"><%= row.get("time") %></div>
                                    <div style="font-size:10px;color:#94a3b8;margin-top:2px;">Offence #<%= idx %></div>
                                </div>
                            </div>

                            <div class="timeline-meta-row">
                                <div class="timeline-meta-item"><strong>Location:</strong> <%= row.get("location") %></div>
                                <div class="timeline-meta-item"><strong>Officer:</strong> <%= row.get("officer") %></div>
                                <div class="timeline-meta-item"><strong>Age at time:</strong> <%= row.get("age") %></div>
                                <% if (!row.get("closed_at").isEmpty()) { %>
                                <div class="timeline-meta-item"><strong>Closed:</strong> <%= row.get("closed_at") %></div>
                                <% } %>
                            </div>

                            <% if (!row.get("desc").isEmpty() || !row.get("evidence").isEmpty()) { %>
                            <div style="display:flex;gap:10px;flex-wrap:wrap;margin-top:10px;">
                                <% if (!row.get("desc").isEmpty()) { %>
                                <div class="timeline-detail-box" style="flex:1;min-width:180px;border-left-color:<%= dotColor %>;">
                                    <span class="detail-label">Description</span>
                                    <%= row.get("desc") %>
                                </div>
                                <% } %>
                                <% if (!row.get("evidence").isEmpty()) { %>
                                <div class="timeline-detail-box" style="flex:1;min-width:180px;border-left-color:#f59e0b;">
                                    <span class="detail-label">Evidence Notes</span>
                                    <%= row.get("evidence") %>
                                </div>
                                <% } %>
                            </div>
                            <% } %>
                        </div>
                    </div>
                    <% } %>

                </div>
            </div>
        </div>

        <!-- Side panel: Crime type breakdown -->
        <div class="col-md-4">
            <div class="crms-card" style="padding:20px 24px; margin-bottom:16px;">
                <div class="section-title">Crime Breakdown</div>
                <% for (Map.Entry<String,String> entry : crimeColorMap.entrySet()) {
                    String ct = entry.getKey(); String cc = entry.getValue();
                    int ctCount = 0;
                    for (Map<String,String> r : historyRows) if (ct.equals(r.get("crime"))) ctCount++;
                    int pct = totalCases > 0 ? (int)Math.round((ctCount * 100.0)/totalCases) : 0;
                %>
                <div style="margin-bottom:12px;">
                    <div style="display:flex;justify-content:space-between;font-size:13px;color:#334155;margin-bottom:4px;">
                        <span style="font-weight:600;display:flex;align-items:center;gap:6px;">
                            <span style="width:8px;height:8px;border-radius:50%;background:<%= cc %>;display:inline-block;"></span>
                            <%= ct %>
                        </span>
                        <span style="color:#64748b;"><%= ctCount %> case<%= ctCount!=1?"s":"" %></span>
                    </div>
                    <div style="background:#f1f5f9;border-radius:999px;height:6px;overflow:hidden;">
                        <div style="width:<%= pct %>%;height:100%;border-radius:999px;background:<%= cc %>;"></div>
                    </div>
                </div>
                <% } %>
            </div>

            <div class="crms-card" style="padding:20px 24px;">
                <div class="section-title">Case Summary</div>
                <div style="font-size:13px;color:#334155;line-height:2.2;">
                    <div style="display:flex;justify-content:space-between;border-bottom:1px solid #f1f5f9;padding-bottom:6px;">
                        <span style="color:#64748b;">Total Cases</span>
                        <strong style="color:#6366f1;"><%= totalCases %></strong>
                    </div>
                    <div style="display:flex;justify-content:space-between;border-bottom:1px solid #f1f5f9;padding-bottom:6px;">
                        <span style="color:#64748b;">Open Cases</span>
                        <strong style="color:#ef4444;"><%= openCases %></strong>
                    </div>
                    <div style="display:flex;justify-content:space-between;border-bottom:1px solid #f1f5f9;padding-bottom:6px;">
                        <span style="color:#64748b;">Closed Cases</span>
                        <strong style="color:#22c55e;"><%= closedCases %></strong>
                    </div>
                    <div style="display:flex;justify-content:space-between;border-bottom:1px solid #f1f5f9;padding-bottom:6px;">
                        <span style="color:#64748b;">First Offence</span>
                        <strong><%= firstOffence %></strong>
                    </div>
                    <div style="display:flex;justify-content:space-between;border-bottom:1px solid #f1f5f9;padding-bottom:6px;">
                        <span style="color:#64748b;">Last Offence</span>
                        <strong><%= lastOffence %></strong>
                    </div>
                    <div style="display:flex;justify-content:space-between;">
                        <span style="color:#64748b;">Risk Level</span>
                        <span style="background:<%= riskBg %>;color:<%= riskColor %>;font-size:11px;font-weight:700;padding:2px 10px;border-radius:4px;"><%= risk %></span>
                    </div>
                </div>
                <div style="margin-top:16px; display:flex; gap:8px; flex-wrap:wrap;">
                    <a href="criminalProfile.jsp?name=<%= java.net.URLEncoder.encode(name,"UTF-8") %>"
                       class="btn-action btn-profile" style="font-size:12px;padding:6px 14px;flex:1;text-align:center;">
                        Full Profile
                    </a>
                    <a href="viewRecords.jsp"
                       class="btn-action btn-edit" style="font-size:12px;padding:6px 14px;flex:1;text-align:center;">
                        All Records
                    </a>
                </div>
            </div>
        </div>
    </div>

    <% } %>

<% } else { %>

    <!-- ══ BROWSE ALL CRIMINALS ══ -->
    <div class="crms-card" style="padding:20px 24px;">
        <div class="section-title">All Criminals on Record — Click to view timeline (<%= allCriminals.size() %> found)</div>

        <% if (allCriminals.isEmpty()) { %>
            <p style="color:#94a3b8;font-size:13px;text-align:center;padding:32px 0;">No records in database yet.</p>
        <% } else { %>
        <div class="row g-2">
            <% for (String[] cr : allCriminals) {
                int cnt = Integer.parseInt(cr[3]);
                int opn = Integer.parseInt(cr[4]);
                String crInit = String.valueOf(cr[0].charAt(0)).toUpperCase();
                String[] cParts = cr[0].trim().split("\\s+");
                if (cParts.length > 1) crInit += String.valueOf(cParts[1].charAt(0)).toUpperCase();
                String crRisk = cnt >= 5 ? "Critical" : cnt >= 3 ? "High" : cnt >= 2 ? "Medium" : "Low";
                String crColor = cnt >= 5 ? "#dc2626" : cnt >= 3 ? "#ea580c" : cnt >= 2 ? "#d97706" : "#16a34a";
                String crBg    = cnt >= 5 ? "rgba(239,68,68,0.1)" : cnt >= 3 ? "rgba(249,115,22,0.1)" : cnt >= 2 ? "rgba(245,158,11,0.1)" : "rgba(34,197,94,0.1)";
                // Avatar gradient varies by first letter
                String[] gradients = {"135deg,#6366f1,#4f46e5","135deg,#ef4444,#dc2626","135deg,#8b5cf6,#7c3aed","135deg,#f59e0b,#d97706","135deg,#22c55e,#16a34a","135deg,#14b8a6,#0d9488"};
                String avatarGrad = gradients[(cr[0].charAt(0) - 'A' + 26) % gradients.length];
            %>
            <div class="col-md-6">
                <a href="criminalHistory.jsp?name=<%= java.net.URLEncoder.encode(cr[0],"UTF-8") %>" class="criminal-browse-card">
                    <div class="browse-avatar" style="background:linear-gradient(<%= avatarGrad %>);"><%= crInit %></div>
                    <div style="flex:1;min-width:0;">
                        <div class="browse-name"><%= cr[0] %></div>
                        <div class="browse-meta"><%= cr[1] %> &nbsp;|&nbsp; Age <%= cr[2] %> &nbsp;|&nbsp; Last: <%= cr[5] %></div>
                        <div class="browse-crime"><%= cr[6].length() > 40 ? cr[6].substring(0,40)+"..." : cr[6] %></div>
                    </div>
                    <div style="text-align:center;flex-shrink:0;">
                        <div class="browse-count"><%= cnt %></div>
                        <div class="browse-count-lbl">cases</div>
                        <% if (opn > 0) { %>
                        <span style="background:rgba(239,68,68,0.1);color:#dc2626;font-size:9px;font-weight:700;padding:1px 6px;border-radius:3px;margin-top:2px;display:inline-block;"><%= opn %> open</span>
                        <% } %>
                    </div>
                    <span class="browse-badge" style="background:<%= crBg %>;color:<%= crColor %>;"><%= crRisk %></span>
                </a>
            </div>
            <% } %>
        </div>
        <% } %>
    </div>

<% } %>

</div><!-- end main-content -->
</div><!-- end layout-wrapper -->
</body>
</html>

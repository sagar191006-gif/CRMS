<%@ page pageEncoding="UTF-8" contentType="text/html; charset=UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<%@ page import="com.crime.DBConnection" %>

<%@ include file="header.jsp" %>
<%@ include file="sidebar.jsp" %>

<%
    int total = 0, open = 0, closed = 0;
    String topCrime = "-", topCity = "-";
    int topCrimeCount = 0, topCityCount = 0;

    List<String> crimeLabels = new ArrayList<>();
    List<Integer> crimeCounts = new ArrayList<>();
    List<String[]> recentRecords = new ArrayList<>();

    try {
        Connection con = DBConnection.getConnection();
        Statement st = con.createStatement();

        ResultSet r1 = st.executeQuery("SELECT COUNT(*) FROM crime_records");
        if (r1.next()) total = r1.getInt(1); r1.close();

        ResultSet r2 = st.executeQuery("SELECT COUNT(*) FROM crime_records WHERE status='Open'");
        if (r2.next()) open = r2.getInt(1); r2.close();

        ResultSet r3 = st.executeQuery("SELECT COUNT(*) FROM crime_records WHERE status='Closed'");
        if (r3.next()) closed = r3.getInt(1); r3.close();

        ResultSet r4 = st.executeQuery("SELECT crime_type, COUNT(*) as cnt FROM crime_records GROUP BY crime_type ORDER BY cnt DESC LIMIT 1");
        if (r4.next()) { topCrime = r4.getString("crime_type"); topCrimeCount = r4.getInt("cnt"); } r4.close();

        ResultSet r5 = st.executeQuery("SELECT location, COUNT(*) as cnt FROM crime_records GROUP BY location ORDER BY cnt DESC LIMIT 1");
        if (r5.next()) { topCity = r5.getString("location"); topCityCount = r5.getInt("cnt"); } r5.close();

        ResultSet r7 = st.executeQuery("SELECT crime_type, COUNT(*) as cnt FROM crime_records GROUP BY crime_type ORDER BY cnt DESC");
        while (r7.next()) {
            crimeLabels.add(r7.getString("crime_type"));
            crimeCounts.add(r7.getInt("cnt"));
        } r7.close();

        ResultSet r8 = st.executeQuery("SELECT case_id, criminal_name, crime_type, location, status, created_at FROM crime_records ORDER BY id DESC LIMIT 5");
        while (r8.next()) {
            recentRecords.add(new String[]{
                r8.getString("case_id"),
                r8.getString("criminal_name"),
                r8.getString("crime_type"),
                r8.getString("location"),
                r8.getString("status"),
                r8.getString("created_at") != null ? r8.getString("created_at").substring(0,10) : "-"
            });
        } r8.close();

        st.close(); con.close();
    } catch (Exception e) { e.printStackTrace(); }

    int resolutionRate = (total > 0) ? (int)Math.round((closed * 100.0) / total) : 0;

    StringBuilder jsLabels = new StringBuilder("[");
    StringBuilder jsCounts = new StringBuilder("[");
    for (int i = 0; i < crimeLabels.size(); i++) {
        if (i > 0) { jsLabels.append(","); jsCounts.append(","); }
        jsLabels.append("'").append(crimeLabels.get(i).replace("'","")).append("'");
        jsCounts.append(crimeCounts.get(i));
    }
    jsLabels.append("]"); jsCounts.append("]");
%>

<style>
.insight-card {
    background:#fff; border-radius:12px; border:1px solid #e2e8f0;
    padding:18px 20px; display:flex; align-items:center; gap:16px;
    box-shadow:0 1px 6px rgba(0,0,0,0.05);
    transition: box-shadow 0.2s, transform 0.2s;
}
.insight-card:hover { box-shadow:0 6px 20px rgba(0,0,0,0.1); transform:translateY(-2px); }
.insight-icon {
    width:46px; height:46px; border-radius:10px;
    display:flex; align-items:center; justify-content:center;
    font-size:18px; font-weight:800; color:white; flex-shrink:0;
}
.insight-num { font-size:20px; font-weight:700; line-height:1.2; }
.insight-lbl { font-size:11px; font-weight:600; text-transform:uppercase; letter-spacing:0.5px; color:#94a3b8; margin-top:2px; }
.insight-sub { font-size:11px; color:#cbd5e1; margin-top:2px; }
.section-title {
    font-size:12px; font-weight:700; text-transform:uppercase;
    letter-spacing:1px; color:#64748b; margin-bottom:14px;
    padding-bottom:8px; border-bottom:1px solid #f1f5f9;
}
</style>

<div class="page-header">
    <h2>Dashboard</h2>
    <p>Welcome back, <strong><%= session.getAttribute("user") %></strong> — here is today's crime intelligence overview</p>
</div>

<!-- Row 1: 4 Stat Cards -->
<div class="row g-3 mb-3">
    <div class="col-md-4">
        <div class="stat-card">
            <div class="stat-icon" style="background:linear-gradient(135deg,#6366f1,#4f46e5);">
                <span style="font-size:18px;font-weight:800;">T</span>
            </div>
            <div>
                <div class="stat-num" style="color:#6366f1;"><%= total %></div>
                <div class="stat-lbl">Total Cases</div>
            </div>
        </div>
    </div>
    <div class="col-md-4">
        <div class="stat-card">
            <div class="stat-icon" style="background:linear-gradient(135deg,#ef4444,#dc2626);">
                <span style="font-size:18px;font-weight:800;">O</span>
            </div>
            <div>
                <div class="stat-num" style="color:#ef4444;"><%= open %></div>
                <div class="stat-lbl">Open Cases</div>
            </div>
        </div>
    </div>
    <div class="col-md-4">
        <div class="stat-card">
            <div class="stat-icon" style="background:linear-gradient(135deg,#22c55e,#16a34a);">
                <span style="font-size:18px;font-weight:800;">C</span>
            </div>
            <div>
                <div class="stat-num" style="color:#22c55e;"><%= closed %></div>
                <div class="stat-lbl">Closed Cases</div>
            </div>
        </div>
    </div>
</div>

<!-- Row 2: 3 Insight Cards -->
<div class="row g-3 mb-3">
    <div class="col-md-4">
        <div class="insight-card">
            <div class="insight-icon" style="background:linear-gradient(135deg,#ef4444,#b91c1c);">C</div>
            <div>
                <div class="insight-num" style="color:#ef4444;"><%= topCrime %></div>
                <div class="insight-lbl">Most Common Crime</div>
                <div class="insight-sub"><%= topCrimeCount %> case<%= topCrimeCount != 1 ? "s" : "" %> recorded</div>
            </div>
        </div>
    </div>
    <div class="col-md-4">
        <div class="insight-card">
            <div class="insight-icon" style="background:linear-gradient(135deg,#8b5cf6,#7c3aed);">L</div>
            <div>
                <div class="insight-num" style="color:#8b5cf6; font-size:15px;"><%= topCity.length() > 22 ? topCity.substring(0,22)+"..." : topCity %></div>
                <div class="insight-lbl">Most Active Location</div>
                <div class="insight-sub"><%= topCityCount %> case<%= topCityCount != 1 ? "s" : "" %> in this area</div>
            </div>
        </div>
    </div>
    <div class="col-md-4">
        <div class="insight-card">
            <div class="insight-icon" style="background:linear-gradient(135deg,#22c55e,#16a34a);">R</div>
            <div>
                <div class="insight-num" style="color:#22c55e;"><%= resolutionRate %>%</div>
                <div class="insight-lbl">Resolution Rate</div>
                <div class="insight-sub"><%= closed %> of <%= total %> cases closed</div>
            </div>
        </div>
    </div>
</div>

<!-- Row 3: Chart + Recent Cases -->
<div class="row g-3 mb-3">
    <div class="col-md-6">
        <div class="crms-card" style="padding:20px 24px;">
            <div class="section-title">Crimes by Type</div>
            <canvas id="crimeChart" height="220"></canvas>
        </div>
    </div>
    <div class="col-md-6">
        <div class="crms-card" style="padding:20px 24px;">
            <div class="section-title">Recently Added Cases</div>
            <% if (recentRecords.isEmpty()) { %>
                <p style="color:#94a3b8; font-size:13px; text-align:center; padding:20px 0;">No records found.</p>
            <% } else { %>
            <table style="width:100%; border-collapse:collapse;">
                <thead>
                    <tr style="background:#f8fafc;">
                        <th style="font-size:10px;font-weight:700;text-transform:uppercase;color:#64748b;padding:8px 10px;border-bottom:1px solid #e2e8f0;">Case ID</th>
                        <th style="font-size:10px;font-weight:700;text-transform:uppercase;color:#64748b;padding:8px 10px;border-bottom:1px solid #e2e8f0;">Criminal</th>
                        <th style="font-size:10px;font-weight:700;text-transform:uppercase;color:#64748b;padding:8px 10px;border-bottom:1px solid #e2e8f0;">Crime</th>
                        <th style="font-size:10px;font-weight:700;text-transform:uppercase;color:#64748b;padding:8px 10px;border-bottom:1px solid #e2e8f0;">Status</th>
                    </tr>
                </thead>
                <tbody>
                <% for (String[] rec : recentRecords) { %>
                    <tr>
                        <td style="padding:9px 10px;font-size:12px;color:#6366f1;font-weight:600;border-bottom:1px solid #f1f5f9;"><%= rec[0] %></td>
                        <td style="padding:9px 10px;font-size:13px;color:#334155;border-bottom:1px solid #f1f5f9;"><%= rec[1] %></td>
                        <td style="padding:9px 10px;font-size:12px;color:#64748b;border-bottom:1px solid #f1f5f9;"><%= rec[2] %></td>
                        <td style="padding:9px 10px;border-bottom:1px solid #f1f5f9;">
                            <% if ("Open".equals(rec[4])) { %>
                                <span class="badge-open"><%= rec[4] %></span>
                            <% } else { %>
                                <span class="badge-closed"><%= rec[4] %></span>
                            <% } %>
                        </td>
                    </tr>
                <% } %>
                </tbody>
            </table>
            <% } %>
            <div style="text-align:right; margin-top:12px;">
                <a href="viewRecords.jsp" class="btn-action btn-edit" style="font-size:12px; padding:6px 14px;">View All Records</a>
            </div>
        </div>
    </div>
</div>

<!-- Row 4: Resolution Bar + Quick Actions -->
<div class="row g-3 mb-3">
    <% if (total > 0) { %>
    <div class="col-md-5">
        <div class="crms-card" style="padding:20px 24px;">
            <div class="section-title">Case Resolution Rate</div>
            <div style="background:#f1f5f9; border-radius:999px; height:12px; overflow:hidden; margin-bottom:10px;">
                <div style="width:<%= resolutionRate %>%; height:100%; background:linear-gradient(90deg,#22c55e,#16a34a); border-radius:999px;"></div>
            </div>
            <div style="display:flex; justify-content:space-between; font-size:12px; color:#94a3b8;">
                <span>Closed: <%= closed %> (<%= resolutionRate %>%)</span>
                <span>Open: <%= open %> (<%= 100 - resolutionRate %>%)</span>
            </div>
        </div>
    </div>
    <% } %>
    <div class="col-md-7">
        <div class="crms-card" style="padding:20px 24px;">
            <div class="section-title">Quick Actions</div>
            <div class="d-flex gap-2 flex-wrap">
                <a href="addRecord.jsp"       class="btn-action btn-edit"    style="padding:8px 18px;font-size:13px;">Add New Record</a>
                <a href="viewRecords.jsp"      class="btn-action btn-history" style="padding:8px 18px;font-size:13px;">View All Records</a>
                <a href="search.jsp"           class="btn-action btn-profile" style="padding:8px 18px;font-size:13px;">Search Case</a>
                <a href="criminalProfile.jsp"  class="btn-action btn-delete"  style="padding:8px 18px;font-size:13px;">Criminal Profile</a>
                <a href="locationIntel.jsp"    class="btn-action" style="padding:8px 18px;font-size:13px;background:rgba(139,92,246,0.1);color:#8b5cf6;">Location Intel</a>
            </div>
        </div>
    </div>
</div>

</div><!-- end main-content -->
</div><!-- end layout-wrapper -->

<script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.0/dist/chart.umd.min.js"></script>
<script>
var labels = <%= jsLabels %>;
var counts = <%= jsCounts %>;
var colors = [
    'rgba(99,102,241,0.85)','rgba(239,68,68,0.85)','rgba(34,197,94,0.85)',
    'rgba(245,158,11,0.85)','rgba(139,92,246,0.85)','rgba(20,184,166,0.85)',
    'rgba(249,115,22,0.85)','rgba(236,72,153,0.85)','rgba(59,130,246,0.85)',
    'rgba(168,85,247,0.85)','rgba(16,185,129,0.85)','rgba(251,191,36,0.85)'
];
var ctx = document.getElementById('crimeChart').getContext('2d');
new Chart(ctx, {
    type: 'bar',
    data: {
        labels: labels,
        datasets: [{
            label: 'Cases',
            data: counts,
            backgroundColor: colors.slice(0, labels.length),
            borderRadius: 6,
            borderSkipped: false
        }]
    },
    options: {
        responsive: true,
        plugins: {
            legend: { display: false },
            tooltip: {
                callbacks: {
                    label: function(c) { return ' ' + c.raw + ' case' + (c.raw !== 1 ? 's' : ''); }
                }
            }
        },
        scales: {
            y: {
                beginAtZero: true,
                ticks: { stepSize: 1, color: '#94a3b8', font: { size: 11 } },
                grid: { color: 'rgba(0,0,0,0.05)' }
            },
            x: {
                ticks: { color: '#64748b', font: { size: 11 }, maxRotation: 30 },
                grid: { display: false }
            }
        }
    }
});
</script>

</body>
</html>

<%@ page pageEncoding="UTF-8" contentType="text/html; charset=UTF-8" %>
<%@ page import="java.util.*" %>
<%@ page import="com.crime.CrimeRecord" %>

<%@ include file="header.jsp" %>
<%@ include file="sidebar.jsp" %>

<%
    List<CrimeRecord> list = (List<CrimeRecord>) request.getAttribute("records");
    int count = (list != null) ? list.size() : 0;
%>

<div class="page-header">
    <h2>Search Result</h2>
    <p>
        <% if (count > 0) { %>
            Found <strong><%= count %></strong> record(s) matching your Case ID
        <% } else { %>
            No records matched your search
        <% } %>
    </p>
</div>

<% if (list == null || list.isEmpty()) { %>

<div style="text-align:center; padding:56px 20px; background:#fff; border-radius:12px; border:2px dashed #e2e8f0;">
    <h4 style="color:#475569; font-weight:700; margin-bottom:8px;">No Record Found</h4>
    <p style="color:#94a3b8; font-size:14px;">No case matched the ID you entered. Please check and try again.</p>
    <a href="search.jsp" style="display:inline-block; margin-top:16px; padding:10px 24px; background:linear-gradient(135deg,#6366f1,#4f46e5); color:white; border-radius:8px; font-size:14px; font-weight:600; text-decoration:none;">Search Again</a>
</div>

<% } else {
    for (CrimeRecord c : list) { %>

<!-- Result Card for each record -->
<div class="crms-card" style="margin-bottom:20px; padding:0; overflow:hidden;">

    <!-- Card Header -->
    <div style="background:linear-gradient(135deg,#0f172a,#1e3a5f); padding:18px 24px; display:flex; align-items:center; justify-content:space-between;">
        <div style="display:flex; align-items:center; gap:14px;">
            <div style="width:44px; height:44px; border-radius:10px; background:linear-gradient(135deg,#6366f1,#4f46e5); color:white; display:flex; align-items:center; justify-content:center; font-size:18px; font-weight:800; flex-shrink:0;">
                <%= c.getCriminalName() != null && !c.getCriminalName().isEmpty() ? String.valueOf(c.getCriminalName().charAt(0)).toUpperCase() : "?" %>
            </div>
            <div>
                <div style="font-size:17px; font-weight:700; color:#fff;"><%= c.getCriminalName() %></div>
                <div style="font-size:12px; color:#64748b;"><%= c.getGender() %> &nbsp;|&nbsp; Age <%= c.getAge() %></div>
            </div>
        </div>
        <div style="display:flex; align-items:center; gap:12px;">
            <span style="font-size:13px; font-weight:700; color:#94a3b8;">Case #<%= c.getCaseId() %></span>
            <% if ("Open".equals(c.getStatus())) { %>
                <span class="badge-open">Open</span>
            <% } else { %>
                <span class="badge-closed">Closed</span>
            <% } %>
        </div>
    </div>

    <!-- Card Body -->
    <div style="padding:20px 24px;">
        <div class="row g-3">

            <!-- Left column -->
            <div class="col-md-6">
                <table style="width:100%; border-collapse:collapse;">
                    <tr style="border-bottom:1px solid #f1f5f9;">
                        <td style="padding:9px 0; font-size:11px; font-weight:700; text-transform:uppercase; letter-spacing:0.5px; color:#94a3b8; width:140px;">Crime Type</td>
                        <td style="padding:9px 0; font-size:14px; font-weight:600; color:#1e293b;"><%= c.getType() %></td>
                    </tr>
                    <tr style="border-bottom:1px solid #f1f5f9;">
                        <td style="padding:9px 0; font-size:11px; font-weight:700; text-transform:uppercase; letter-spacing:0.5px; color:#94a3b8;">Location</td>
                        <td style="padding:9px 0; font-size:14px; color:#475569;"><%= c.getLocation() %></td>
                    </tr>
                    <tr style="border-bottom:1px solid #f1f5f9;">
                        <td style="padding:9px 0; font-size:11px; font-weight:700; text-transform:uppercase; letter-spacing:0.5px; color:#94a3b8;">Address</td>
                        <td style="padding:9px 0; font-size:14px; color:#475569;"><%= c.getAddress() != null && !c.getAddress().isEmpty() ? c.getAddress() : "-" %></td>
                    </tr>
                    <tr>
                        <td style="padding:9px 0; font-size:11px; font-weight:700; text-transform:uppercase; letter-spacing:0.5px; color:#94a3b8;">Officer</td>
                        <td style="padding:9px 0; font-size:14px; color:#475569;"><%= c.getArrestingOfficer() != null && !c.getArrestingOfficer().isEmpty() ? c.getArrestingOfficer() : "-" %></td>
                    </tr>
                </table>
            </div>

            <!-- Right column - dates -->
            <div class="col-md-6">
                <table style="width:100%; border-collapse:collapse;">
                    <tr style="border-bottom:1px solid #f1f5f9;">
                        <td style="padding:9px 0; font-size:11px; font-weight:700; text-transform:uppercase; letter-spacing:0.5px; color:#94a3b8; width:140px;">Incident Date</td>
                        <td style="padding:9px 0; font-size:14px; font-weight:600; color:#1e293b;">
                            <% if (c.getIncidentDatetime() != null && !c.getIncidentDatetime().isEmpty()) { %>
                                <%= c.getIncidentDatetime() %>
                            <% } else { %> - <% } %>
                        </td>
                    </tr>
                    <tr style="border-bottom:1px solid #f1f5f9;">
                        <td style="padding:9px 0; font-size:11px; font-weight:700; text-transform:uppercase; letter-spacing:0.5px; color:#94a3b8;">Added On</td>
                        <td style="padding:9px 0; font-size:14px; color:#475569;">
                            <%= c.getCreatedAt() != null && !c.getCreatedAt().isEmpty() ? c.getCreatedAt() : "-" %>
                        </td>
                    </tr>
                    <tr>
                        <td style="padding:9px 0; font-size:11px; font-weight:700; text-transform:uppercase; letter-spacing:0.5px; color:#94a3b8;">Closed On</td>
                        <td style="padding:9px 0; font-size:14px; color:#475569;">
                            <%= c.getClosedAt() != null && !c.getClosedAt().isEmpty() ? c.getClosedAt() : "Still Active" %>
                        </td>
                    </tr>
                </table>
            </div>

            <!-- Description -->
            <% if (c.getDescription() != null && !c.getDescription().isEmpty()) { %>
            <div class="col-md-6">
                <div style="background:#f8fafc; border-radius:8px; padding:14px 16px;">
                    <div style="font-size:10px; font-weight:700; text-transform:uppercase; letter-spacing:1px; color:#64748b; margin-bottom:6px;">Description</div>
                    <div style="font-size:13px; color:#475569; line-height:1.6;"><%= c.getDescription() %></div>
                </div>
            </div>
            <% } %>

            <!-- Evidence -->
            <% if (c.getEvidenceNotes() != null && !c.getEvidenceNotes().isEmpty()) { %>
            <div class="col-md-6">
                <div style="background:#f8fafc; border-radius:8px; padding:14px 16px;">
                    <div style="font-size:10px; font-weight:700; text-transform:uppercase; letter-spacing:1px; color:#64748b; margin-bottom:6px;">Evidence Notes</div>
                    <div style="font-size:13px; color:#475569; line-height:1.6;"><%= c.getEvidenceNotes() %></div>
                </div>
            </div>
            <% } %>

        </div>

        <!-- Action buttons -->
        <div style="margin-top:18px; padding-top:16px; border-top:1px solid #f1f5f9; display:flex; gap:8px; flex-wrap:wrap;">
            <a href="editRecord.jsp?id=<%= c.getId() %>"                   class="btn-action btn-edit"    style="padding:8px 18px;">Edit Record</a>
            <a href="criminalProfile.jsp?name=<%= java.net.URLEncoder.encode(c.getCriminalName(), "UTF-8") %>" class="btn-action btn-profile" style="padding:8px 18px;">View Profile</a>
            <a href="criminalHistory.jsp?name=<%= java.net.URLEncoder.encode(c.getCriminalName(), "UTF-8") %>" class="btn-action btn-history" style="padding:8px 18px;">Crime History</a>
        </div>
    </div>

</div>

<% } } %>

<div style="margin-top:8px;">
    <a href="search.jsp" class="btn-action btn-edit" style="padding:9px 22px; font-size:13px;">Search Again</a>
</div>

</div>
</div>
</body>
</html>

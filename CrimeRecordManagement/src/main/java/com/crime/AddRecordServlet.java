package com.crime;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/AddRecordServlet")
public class AddRecordServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        try {
            // ── Read all form fields ─────────────────────────────
            String caseId           = request.getParameter("case_id");
            String crimeType        = request.getParameter("crime_type");
            String location         = request.getParameter("location");
            String status           = request.getParameter("status");
            String criminalName     = request.getParameter("criminal_name");
            String gender           = request.getParameter("gender");
            String ageStr           = request.getParameter("age");
            String address          = request.getParameter("address");
            String arrestingOfficer = request.getParameter("arresting_officer");
            String description      = request.getParameter("description");
            String evidenceNotes    = request.getParameter("evidence_notes");
            String incidentRaw      = request.getParameter("incident_datetime");

            // ── Validate required fields ─────────────────────────
            if (caseId == null || caseId.trim().isEmpty() ||
                crimeType == null || crimeType.trim().isEmpty() ||
                location == null || location.trim().isEmpty() ||
                criminalName == null || criminalName.trim().isEmpty() ||
                ageStr == null || ageStr.trim().isEmpty() ||
                incidentRaw == null || incidentRaw.trim().isEmpty()) {

                response.sendRedirect("addRecord.jsp?error=1");
                return;
            }

            int age = Integer.parseInt(ageStr.trim());

            // ── Convert datetime-local to MySQL format ───────────
            // HTML sends "yyyy-MM-ddTHH:mm", MySQL needs "yyyy-MM-dd HH:mm:ss"
            String incidentDatetime = incidentRaw.replace("T", " ") + ":00";

            // ── Auto-set closed_at if status is Closed ───────────
            String closedAt = null;
            if ("Closed".equals(status)) {
                closedAt = new java.text.SimpleDateFormat("yyyy-MM-dd HH:mm:ss")
                               .format(new java.util.Date());
            }

            // ── Save to database ─────────────────────────────────
            Connection con = DBConnection.getConnection();

            String sql =
                "INSERT INTO crime_records " +
                "  (case_id, crime_type, location, status, " +
                "   criminal_name, gender, age, address, " +
                "   incident_datetime, created_at, closed_at, " +
                "   arresting_officer, description, evidence_notes) " +
                "VALUES (?, ?, ?, ?,  ?, ?, ?, ?,  ?, NOW(), ?,  ?, ?, ?)";

            PreparedStatement ps = con.prepareStatement(sql);
            ps.setString(1,  caseId.trim());
            ps.setString(2,  crimeType.trim());
            ps.setString(3,  location.trim());
            ps.setString(4,  status != null ? status : "Open");
            ps.setString(5,  criminalName.trim());
            ps.setString(6,  gender != null ? gender : "Male");
            ps.setInt   (7,  age);
            ps.setString(8,  address != null ? address.trim() : "");
            ps.setString(9,  incidentDatetime);
            ps.setString(10, closedAt);
            ps.setString(11, arrestingOfficer != null ? arrestingOfficer.trim() : "");
            ps.setString(12, description != null ? description.trim() : "");
            ps.setString(13, evidenceNotes != null ? evidenceNotes.trim() : "");

            ps.executeUpdate();
            ps.close();
            con.close();

            // ── Redirect to viewRecords with success message ─────
            response.sendRedirect("viewRecords.jsp?added=1&name=" +
                java.net.URLEncoder.encode(criminalName.trim(), "UTF-8"));

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("addRecord.jsp?error=1");
        }
    }
}
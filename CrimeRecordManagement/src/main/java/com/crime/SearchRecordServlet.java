package com.crime;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/SearchRecordServlet")
public class SearchRecordServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String caseId = request.getParameter("caseId");

        List<CrimeRecord> records = new ArrayList<>();

        try {
            Connection con = DBConnection.getConnection();

            PreparedStatement ps = con.prepareStatement(
                "SELECT * FROM crime_records WHERE case_id = ?"
            );
            ps.setString(1, caseId);

            ResultSet rs = ps.executeQuery();

            while (rs.next()) {
                CrimeRecord cr = new CrimeRecord();
                cr.setId(rs.getInt("id"));
                cr.setCaseId(rs.getString("case_id"));
                cr.setCriminalName(rs.getString("criminal_name"));
                cr.setGender(rs.getString("gender"));
                cr.setAge(rs.getInt("age"));
                cr.setAddress(rs.getString("address") != null ? rs.getString("address") : "");
                cr.setCrimeType(rs.getString("crime_type"));
                cr.setLocation(rs.getString("location"));
                cr.setStatus(rs.getString("status"));
                cr.setArrestingOfficer(rs.getString("arresting_officer") != null ? rs.getString("arresting_officer") : "");
                cr.setDescription(rs.getString("description") != null ? rs.getString("description") : "");
                cr.setEvidenceNotes(rs.getString("evidence_notes") != null ? rs.getString("evidence_notes") : "");

                // Format datetimes safely
                if (rs.getTimestamp("incident_datetime") != null) {
                    cr.setIncidentDatetime(rs.getTimestamp("incident_datetime").toString());
                }
                if (rs.getTimestamp("created_at") != null) {
                    cr.setCreatedAt(rs.getTimestamp("created_at").toString());
                }
                if (rs.getTimestamp("closed_at") != null) {
                    cr.setClosedAt(rs.getTimestamp("closed_at").toString());
                }

                records.add(cr);
            }

            rs.close(); ps.close(); con.close();

        } catch (Exception e) {
            e.printStackTrace();
        }

        // Forward to result page
        request.setAttribute("records", records);
        request.getRequestDispatcher("searchResult.jsp")
               .forward(request, response);
    }
}
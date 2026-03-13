package com.crime;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/UpdateRecordServlet")
public class UpdateRecordServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        int    id               = Integer.parseInt(request.getParameter("id"));
        String caseId           = request.getParameter("case_id");
        String crimeType        = request.getParameter("crime_type");
        String location         = request.getParameter("location");
        String status           = request.getParameter("status");

        String criminalName     = request.getParameter("criminal_name");
        String gender           = request.getParameter("gender");
        int    age              = Integer.parseInt(request.getParameter("age"));
        String address          = request.getParameter("address");

        String incidentRaw      = request.getParameter("incident_datetime");
        String incidentDatetime = (incidentRaw != null && !incidentRaw.isEmpty())
                                    ? incidentRaw.replace("T", " ") + ":00"
                                    : null;

        // Handle closed_at:
        // - If status is Closed and was not already closed → set now
        // - If status is Open → clear closed_at (case reopened)
        String closedAt = request.getParameter("closed_at"); // existing value from hidden field
        if ("Closed".equals(status) && (closedAt == null || closedAt.trim().isEmpty())) {
            closedAt = new java.text.SimpleDateFormat("yyyy-MM-dd HH:mm:ss")
                           .format(new java.util.Date());
        } else if ("Open".equals(status)) {
            closedAt = null;
        }

        String arrestingOfficer = request.getParameter("arresting_officer");
        String description      = request.getParameter("description");
        String evidenceNotes    = request.getParameter("evidence_notes");

        try {
            Connection con = DBConnection.getConnection();

            String sql =
                "UPDATE crime_records SET " +
                "  case_id=?,           crime_type=?,   location=?,   status=?, " +
                "  criminal_name=?,     gender=?,        age=?,        address=?, " +
                "  incident_datetime=?, closed_at=?, " +
                "  arresting_officer=?, description=?,  evidence_notes=? " +
                "WHERE id=?";

            PreparedStatement ps = con.prepareStatement(sql);
            ps.setString(1,  caseId);
            ps.setString(2,  crimeType);
            ps.setString(3,  location);
            ps.setString(4,  status);
            ps.setString(5,  criminalName);
            ps.setString(6,  gender);
            ps.setInt   (7,  age);
            ps.setString(8,  address);
            ps.setString(9,  incidentDatetime);
            ps.setString(10, closedAt);
            ps.setString(11, arrestingOfficer);
            ps.setString(12, description);
            ps.setString(13, evidenceNotes);
            ps.setInt   (14, id);

            ps.executeUpdate();
            ps.close();
            con.close();

            response.sendRedirect("viewRecords.jsp?updated=1");

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("editRecord.jsp?id=" + id + "&error=1");
        }
    }
}
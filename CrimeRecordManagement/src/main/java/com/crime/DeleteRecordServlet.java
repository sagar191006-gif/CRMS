package com.crime;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/DeleteRecordServlet")
public class DeleteRecordServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String idParam = request.getParameter("id");

        if (idParam == null || idParam.isEmpty()) {
            response.sendRedirect("viewRecords.jsp?error=noid");
            return;
        }

        try {
            int id = Integer.parseInt(idParam);
            Connection con = DBConnection.getConnection();

            PreparedStatement ps = con.prepareStatement(
                "DELETE FROM crime_records WHERE id = ?"
            );
            ps.setInt(1, id);
            ps.executeUpdate();
            ps.close();
            con.close();

            response.sendRedirect("viewRecords.jsp?deleted=1");

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("viewRecords.jsp?error=1");
        }
    }
}
package com.crime;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/SignupServlet")
public class SignupServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String fullname        = request.getParameter("fullname");
        String username        = request.getParameter("username");
        String password        = request.getParameter("password");
        String confirmPassword = request.getParameter("confirmPassword");

        // ── Validation ──────────────────────────────────────────
        if (fullname == null || username == null || password == null ||
            fullname.trim().isEmpty() || username.trim().isEmpty() || password.trim().isEmpty()) {
            response.sendRedirect("signup.jsp?error=empty");
            return;
        }

        if (username.trim().length() < 4) {
            response.sendRedirect("signup.jsp?error=short_user&fullname=" + fullname);
            return;
        }

        if (password.length() < 6) {
            response.sendRedirect("signup.jsp?error=short_pass&fullname=" + fullname + "&username=" + username);
            return;
        }

        if (!password.equals(confirmPassword)) {
            response.sendRedirect("signup.jsp?error=mismatch&fullname=" + fullname + "&username=" + username);
            return;
        }

        // ── Check if username already exists ────────────────────
        try {
            Connection con = DBConnection.getConnection();

            PreparedStatement checkPs = con.prepareStatement(
                "SELECT id FROM users WHERE username = ?"
            );
            checkPs.setString(1, username.trim());
            ResultSet rs = checkPs.executeQuery();

            if (rs.next()) {
                // Username already taken
                rs.close(); checkPs.close(); con.close();
                response.sendRedirect("signup.jsp?error=exists&fullname=" + fullname);
                return;
            }
            rs.close(); checkPs.close();

            // ── Insert new user ──────────────────────────────────
            PreparedStatement insertPs = con.prepareStatement(
                "INSERT INTO users (username, password) VALUES (?, ?)"
            );
            insertPs.setString(1, username.trim());
            insertPs.setString(2, password);   // plain text — same as existing users
            insertPs.executeUpdate();

            insertPs.close();
            con.close();

            // Redirect to login with success message
            response.sendRedirect("login.jsp?success=1");

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("signup.jsp?error=db");
        }
    }
}
package com.crime;

import java.sql.Connection;
import java.sql.DriverManager;

public class DBConnection {

    // ── Update these values to match your MySQL setup ──────────
    private static final String URL      = "jdbc:mysql://localhost:3306/crime_db?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true";
    private static final String USER     = "root";
    private static final String PASSWORD = "Sagar191006";   // <-- put your MySQL password here
    // ───────────────────────────────────────────────────────────

    public static Connection getConnection() throws Exception {
        Class.forName("com.mysql.cj.jdbc.Driver");
        return DriverManager.getConnection(URL, USER, PASSWORD);
    }
}
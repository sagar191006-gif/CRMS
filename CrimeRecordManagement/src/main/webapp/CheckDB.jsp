<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<!DOCTYPE html>
<html>
<head><title>DB Check</title></head>
<body style="font-family:Arial; padding:30px;">

<h2>Database Connection Check</h2>

<%
String url  = "jdbc:mysql://localhost:3306/crime_db?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=Asia/Kolkata";
String user = "root";
String pass = "Sagar191006";

try {
    Class.forName("com.mysql.cj.jdbc.Driver");
    Connection con = DriverManager.getConnection(url, user, pass);
%>
    <p style="color:green;"><b>SUCCESS - Connected to database!</b></p>
    <p>URL: <%= url %></p>

<%
    Statement st = con.createStatement();
    ResultSet rs = st.executeQuery("SELECT COUNT(*) FROM crime_records");
    int total = 0;
    if (rs.next()) total = rs.getInt(1);
    rs.close();
%>
    <p><b>Total records in crime_records table: <%= total %></b></p>

    <table border="1" cellpadding="8" style="border-collapse:collapse;">
        <tr style="background:#eee;">
            <th>ID</th>
            <th>Case ID</th>
            <th>Criminal Name</th>
            <th>Crime Type</th>
            <th>Incident DateTime</th>
            <th>Created At</th>
        </tr>
<%
    ResultSet rs2 = st.executeQuery("SELECT id, case_id, criminal_name, crime_type, incident_datetime, created_at FROM crime_records ORDER BY id DESC");
    while (rs2.next()) {
%>
        <tr>
            <td><%= rs2.getInt("id") %></td>
            <td><%= rs2.getString("case_id") %></td>
            <td><%= rs2.getString("criminal_name") %></td>
            <td><%= rs2.getString("crime_type") %></td>
            <td><%= rs2.getTimestamp("incident_datetime") %></td>
            <td><%= rs2.getTimestamp("created_at") %></td>
        </tr>
<%
    }
    rs2.close();
    st.close();
    con.close();
} catch (Exception e) {
%>
    <p style="color:red;"><b>ERROR: <%= e.getMessage() %></b></p>
    <pre><%= e.toString() %></pre>
<%
}
%>

</body>
</html>

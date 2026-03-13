import java.sql.Connection;
import java.sql.DriverManager;

public class TestDB {

    public static void main(String[] args) {

        try {

            Class.forName("com.mysql.cj.jdbc.Driver");

            Connection con = DriverManager.getConnection(
                "jdbc:mysql://localhost:3306/crime_db",
                "root",
                "Sagar191006"
            );

            System.out.println("DB Connected Successfully!");

        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}

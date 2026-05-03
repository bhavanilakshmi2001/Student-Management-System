package com.controller;

import java.io.IOException;
import java.sql.*;
import javax.servlet.*;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import com.utils.DBConnection;

@WebServlet("/AddStudentServlet")
public class AddStudentServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws IOException, ServletException {
        request.setCharacterEncoding("UTF-8");

        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        String dob = request.getParameter("dob");
        String phone = request.getParameter("phone");
        String address = request.getParameter("address");
        int sectionId = Integer.parseInt(request.getParameter("section_id"));

        int classId = 0;

        try (Connection con = DBConnection.getConnection()) {

            // Get class_id based on section_id
            PreparedStatement psClass = con.prepareStatement("SELECT class_id FROM section WHERE id = ?");
            psClass.setInt(1, sectionId);
            ResultSet rs = psClass.executeQuery();
            if (rs.next()) {
                classId = rs.getInt("class_id");
            }
            rs.close();
            psClass.close();

            // Insert new student
            String sql = "INSERT INTO student (name, email, password, class_id, section_id, dob, address, phone) "
                       + "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setString(1, name);
            ps.setString(2, email);
            ps.setString(3, password);
            ps.setInt(4, classId);
            ps.setInt(5, sectionId);
            ps.setString(6, dob);
            ps.setString(7, address);
            ps.setString(8, phone);

            int rows = ps.executeUpdate();
            ps.close();

            if (rows > 0) {
                // Redirect to student list page after success
                response.sendRedirect("student.jsp");
            } else {
                response.getWriter().println("<script>alert('Failed to add student. Try again.'); window.location='student.jsp';</script>");
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().println("<script>alert('Error: " + e.getMessage() + "'); window.location='student.jsp';</script>");
        }
    }
}

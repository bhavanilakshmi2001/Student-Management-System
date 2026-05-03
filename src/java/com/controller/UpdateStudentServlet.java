package com.controller;

import java.io.IOException;
import java.sql.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import com.utils.DBConnection;

@WebServlet("/UpdateStudentServlet")
public class UpdateStudentServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        int id = Integer.parseInt(request.getParameter("id"));
        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        int classId = Integer.parseInt(request.getParameter("class_id"));
        int sectionId = Integer.parseInt(request.getParameter("section_id"));
        String dob = request.getParameter("dob");
        String address = request.getParameter("address");
        String phone = request.getParameter("phone");

        String sql = "UPDATE student SET name=?, email=?, password=?, class_id=?, section_id=?, dob=?, address=?, phone=? WHERE id=?";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, name);
            ps.setString(2, email);
            ps.setString(3, password);
            ps.setInt(4, classId);
            ps.setInt(5, sectionId);
            ps.setDate(6, Date.valueOf(dob)); // convert String to java.sql.Date
            ps.setString(7, address);
            ps.setString(8, phone);
            ps.setInt(9, id);

            int rows = ps.executeUpdate();
            if (rows > 0) {
                response.sendRedirect("student.jsp?success=Student+updated+successfully");
            } else {
                response.sendRedirect("student.jsp?error=Failed+to+update+student");
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("student.jsp?error=" + e.getMessage());
        }
    }
}

package com.controller;

import java.io.IOException;
import java.sql.*;
import javax.servlet.*;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import com.utils.DBConnection;

@WebServlet("/UpdateTeacherServlet")
public class UpdateTeacherServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String teacherId = request.getParameter("teacherId");
        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");
        String classId = request.getParameter("class_id");
        String sectionId = request.getParameter("section_id");

        Connection con = null;
        PreparedStatement ps = null;

        try {
            con = DBConnection.getConnection();
            String sql = "UPDATE teacher SET name = ?, email = ?, phone = ?, class_id = ?, section_id = ? WHERE id = ?";
            ps = con.prepareStatement(sql);
            ps.setString(1, name);
            ps.setString(2, email);
            ps.setString(3, phone);
            ps.setString(4, classId);
            ps.setString(5, sectionId);
            ps.setString(6, teacherId);

            int rows = ps.executeUpdate();

            if (rows > 0) {
                // Success message using session attribute
                HttpSession session = request.getSession();
                session.setAttribute("successMessage", "Teacher details updated successfully!");
                response.sendRedirect("teacher.jsp");
            } else {
                HttpSession session = request.getSession();
                session.setAttribute("errorMessage", "Failed to update teacher details.");
                response.sendRedirect("teacher.jsp");
            }

        } catch (Exception e) {
            e.printStackTrace();
            HttpSession session = request.getSession();
            session.setAttribute("errorMessage", "An error occurred while updating teacher details.");
            response.sendRedirect("teacher.jsp");
        } finally {
            try { if (ps != null) ps.close(); } catch (Exception ignored) {}
            try { if (con != null) con.close(); } catch (Exception ignored) {}
        }
    }
}

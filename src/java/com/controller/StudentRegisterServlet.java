package com.controller;

import com.utils.DBConnection;
import java.io.*;
import java.sql.*;
import javax.servlet.*;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@MultipartConfig
@WebServlet("/StudentRegisterServlet")
public class StudentRegisterServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
        throws ServletException, IOException {

        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        String phone = request.getParameter("phone");
        String address = request.getParameter("address");
        String dob = request.getParameter("dob");
        int classId = Integer.parseInt(request.getParameter("class_id"));
        int sectionId = Integer.parseInt(request.getParameter("section_id"));
        Part filePart = request.getPart("profile_image");

        String imagePath = "";

        try {
            // File upload handling
            if (filePart != null && filePart.getSize() > 0) {
                String fileName = System.currentTimeMillis() + "_" + filePart.getSubmittedFileName();
                String uploadPath = getServletContext().getRealPath("/") + "uploads/students/";
                File uploadDir = new File(uploadPath);
                if (!uploadDir.exists()) uploadDir.mkdirs();

                filePart.write(uploadPath + fileName);
                imagePath = "uploads/students/" + fileName;
            }

            // Insert into database
            try (Connection con = DBConnection.getConnection()) {
                PreparedStatement ps = con.prepareStatement(
                    "INSERT INTO student (name,email,password,phone,address,dob,class_id,section_id,image,status) VALUES (?,?,?,?,?,?,?,?,?,?)"
                );
                ps.setString(1, name);
                ps.setString(2, email);
                ps.setString(3, password);
                ps.setString(4, phone);
                ps.setString(5, address);
                ps.setString(6, dob);
                ps.setInt(7, classId);
                ps.setInt(8, sectionId);
                ps.setString(9, imagePath);
                ps.setString(10, "pending");

                int rows = ps.executeUpdate();
                if (rows > 0) {
                    response.getWriter().println("<script>alert('Registration submitted! Await admin approval.'); window.location='studentLogin.jsp';</script>");
                } else {
                    response.getWriter().println("<script>alert('Registration failed! Please try again.'); window.history.back();</script>");
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().println("<script>alert('Error during registration!'); window.history.back();</script>");
        }
    }
}

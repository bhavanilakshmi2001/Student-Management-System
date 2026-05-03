package com.controller;

import com.utils.DBConnection;
import java.io.*;
import javax.servlet.*;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.http.*;
import java.sql.*;
import javax.servlet.annotation.WebServlet;

@MultipartConfig
@WebServlet("/TeacherRegisterServlet")
public class TeacherRegisterServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
        throws ServletException, IOException {

        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        String phone = request.getParameter("phone");
        String doj = request.getParameter("doj");
        int classId = Integer.parseInt(request.getParameter("class_id"));
        int sectionId = Integer.parseInt(request.getParameter("section_id"));
        Part filePart = request.getPart("profile_image");

        String imagePath = "";

        if(filePart != null && filePart.getSize() > 0){
            String fileName = System.currentTimeMillis() + "_" + filePart.getSubmittedFileName();
            String uploadPath = getServletContext().getRealPath("/") + "uploads/teachers/";
            File uploadDir = new File(uploadPath);
            if(!uploadDir.exists()) uploadDir.mkdirs();

            filePart.write(uploadPath + fileName);
            imagePath = "uploads/teachers/" + fileName;
        }

        try(Connection con = DBConnection.getConnection()){
            PreparedStatement ps = con.prepareStatement(
                "INSERT INTO teacher (name,email,password,phone,class_id,section_id,doj,image,status) VALUES (?,?,?,?,?,?,?,?,?)"
            );
            ps.setString(1, name);
            ps.setString(2, email);
            ps.setString(3, password);
            ps.setString(4, phone);
            ps.setInt(5, classId);
            ps.setInt(6, sectionId);
            ps.setDate(7, java.sql.Date.valueOf(doj));
            ps.setString(8, imagePath);
            ps.setString(9, "pending");

            int rows = ps.executeUpdate();
            if(rows > 0){
                response.getWriter().println("<script>alert('Registration successful! Await admin approval.'); window.location='teacherLogin.jsp';</script>");
            } else {
                response.getWriter().println("<script>alert('Registration failed!'); window.history.back();</script>");
            }
        } catch(Exception e){
            e.printStackTrace();
            response.getWriter().println("<script>alert('Error occurred!'); window.history.back();</script>");
        }
    }
}

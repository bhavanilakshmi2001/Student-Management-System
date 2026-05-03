package com.controller;

import com.utils.DBConnection;
import java.io.*;
import java.nio.file.Files;
import java.nio.file.Path;
import java.sql.*;
import javax.servlet.*;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/UploadHomeworkServlet")
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024 * 1,  // 1MB
    maxFileSize = 1024 * 1024 * 10,       // 10MB
    maxRequestSize = 1024 * 1024 * 15     // 15MB
)
public class UploadHomeworkServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        Integer teacherId = (Integer) session.getAttribute("teacherId");
        if (teacherId == null) {
            response.sendRedirect("teacherLogin.jsp");
            return;
        }

        String title = request.getParameter("title");
        String subjectIdStr = request.getParameter("subject");
        int subjectId = subjectIdStr != null && !subjectIdStr.isEmpty() ? Integer.parseInt(subjectIdStr) : 0;

        // Directory to save uploaded files
        String uploadPath = getServletContext().getRealPath("") + File.separator + "uploads" + File.separator + "homework";
        File uploadDir = new File(uploadPath);
        if (!uploadDir.exists()) uploadDir.mkdirs();

        Part filePart = request.getPart("file");
        String fileName = Path.of(filePart.getSubmittedFileName()).getFileName().toString(); // MSIE fix
        String filePath = uploadPath + File.separator + fileName;

        // Save file to server
        try (InputStream input = filePart.getInputStream()) {
            Files.copy(input, new File(filePath).toPath(), java.nio.file.StandardCopyOption.REPLACE_EXISTING);
        } catch (IOException e) {
            e.printStackTrace();
            response.sendRedirect("teacherHomework.jsp?msg=Upload failed");
            return;
        }

        // Save record in database
        try (Connection con = DBConnection.getConnection()) {
            String sql = "INSERT INTO homework(title, subject_id, file_path, uploaded_by, uploaded_on) VALUES(?,?,?,?,NOW())";
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setString(1, title);
            ps.setInt(2, subjectId);
            ps.setString(3, "uploads/homework/" + fileName); // relative path
            ps.setInt(4, teacherId);
            ps.executeUpdate();

            response.sendRedirect("teacherHomework.jsp?msg=success");

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("teacherHomework.jsp?msg=failed");
        }
    }
}

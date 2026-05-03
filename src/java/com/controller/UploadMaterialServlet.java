package com.controller;

import java.io.*;
import java.nio.file.*;
import javax.servlet.*;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import com.utils.DBConnection;
import java.sql.*;

@WebServlet("/UploadMaterialServlet")
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024 * 1, // 1 MB
    maxFileSize = 1024 * 1024 * 10,      // 10 MB
    maxRequestSize = 1024 * 1024 * 15    // 15 MB
)
public class UploadMaterialServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        Integer teacherId = (Integer) session.getAttribute("teacherId");
        if(teacherId == null){
            response.sendRedirect("teacherLogin.jsp");
            return;
        }

        String title = request.getParameter("title");
        String subjectId = request.getParameter("subject");
        Part filePart = request.getPart("file"); // uploaded file
        String fileName = Paths.get(filePart.getSubmittedFileName()).getFileName().toString();

        String uploadDir = getServletContext().getRealPath("") + File.separator + "uploads";
        File uploadFolder = new File(uploadDir);
        if(!uploadFolder.exists()) uploadFolder.mkdir();

        String filePath = "uploads/" + fileName;

        try(InputStream fileContent = filePart.getInputStream()){
            Files.copy(fileContent, new File(uploadDir + File.separator + fileName).toPath(), StandardCopyOption.REPLACE_EXISTING);

            try(Connection con = DBConnection.getConnection()){
                PreparedStatement ps = con.prepareStatement(
                    "INSERT INTO materials(subject_id,title,file_path,uploaded_by) VALUES(?,?,?,?)"
                );
                ps.setInt(1, Integer.parseInt(subjectId));
                ps.setString(2, title);
                ps.setString(3, filePath);
                ps.setInt(4, teacherId);
                ps.executeUpdate();
            }

        } catch(Exception e){
            e.printStackTrace();
        }

        response.sendRedirect("teacherMaterials.jsp?msg=success");
    }
}

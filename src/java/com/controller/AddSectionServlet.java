package com.controller;

import java.io.IOException;
import java.sql.*;
import javax.servlet.*;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import com.utils.DBConnection;

@WebServlet("/AddSectionServlet")
public class AddSectionServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws IOException {
        String classIdStr = request.getParameter("class_id");
        String newClassName = request.getParameter("new_class_name");
        String sectionName = request.getParameter("section_name");

        if (sectionName == null || sectionName.trim().isEmpty()) {
            response.sendRedirect("courses.jsp?error=Section+name+cannot+be+empty");
            return;
        }

        try (Connection con = DBConnection.getConnection()) {
            int classId = 0;

            // 1️⃣ If new class name is provided, insert it
            if (newClassName != null && !newClassName.trim().isEmpty()) {
                // Check if class already exists
                PreparedStatement psCheck = con.prepareStatement("SELECT id FROM class WHERE name=?");
                psCheck.setString(1, newClassName.trim());
                ResultSet rs = psCheck.executeQuery();

                if (rs.next()) {
                    classId = rs.getInt("id"); // class already exists
                } else {
                    PreparedStatement psInsertClass = con.prepareStatement("INSERT INTO class(name) VALUES(?)", Statement.RETURN_GENERATED_KEYS);
                    psInsertClass.setString(1, newClassName.trim());
                    psInsertClass.executeUpdate();
                    ResultSet generatedKeys = psInsertClass.getGeneratedKeys();
                    if (generatedKeys.next()) {
                        classId = generatedKeys.getInt(1);
                    }
                }
            } else if (classIdStr != null && !classIdStr.trim().isEmpty()) {
                classId = Integer.parseInt(classIdStr);
            }

            if (classId == 0) {
                response.sendRedirect("courses.jsp?error=Please+select+or+add+a+class");
                return;
            }

            // 2️⃣ Check if section already exists for this class
            PreparedStatement psCheckSection = con.prepareStatement("SELECT id FROM section WHERE class_id=? AND name=?");
            psCheckSection.setInt(1, classId);
            psCheckSection.setString(2, sectionName.trim());
            ResultSet rsSection = psCheckSection.executeQuery();

            if (!rsSection.next()) {
                // Insert new section
                PreparedStatement psInsertSection = con.prepareStatement("INSERT INTO section(class_id, name) VALUES(?, ?)");
                psInsertSection.setInt(1, classId);
                psInsertSection.setString(2, sectionName.trim());
                psInsertSection.executeUpdate();
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        response.sendRedirect("courses.jsp");
    }
}

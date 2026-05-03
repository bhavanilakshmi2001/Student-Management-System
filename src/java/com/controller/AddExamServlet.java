package com.controller;

import java.io.IOException;
import java.sql.*;
import javax.servlet.*;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import com.utils.DBConnection;

@WebServlet("/AddExamServlet")
public class AddExamServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws IOException {
        int classId = Integer.parseInt(request.getParameter("class_id"));
        String subject = request.getParameter("subject");
        String examDate = request.getParameter("exam_date");
        String examTime = request.getParameter("exam_time");
        String examName = request.getParameter("exam_name");

        try(Connection con = DBConnection.getConnection()){
            PreparedStatement ps = con.prepareStatement(
                "INSERT INTO exam_schedule(class_id, subject, exam_date, exam_time, exam_name) VALUES(?,?,?,?,?)"
            );
            ps.setInt(1, classId);
            ps.setString(2, subject);
            ps.setDate(3, Date.valueOf(examDate));
            ps.setString(4, examTime);
            ps.setString(5, examName);
            ps.executeUpdate();
        } catch(Exception e){ e.printStackTrace(); }

        response.sendRedirect("examSchedule.jsp");
    }
}

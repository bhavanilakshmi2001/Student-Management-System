package com.controller;

import java.io.IOException;
import java.sql.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import com.utils.DBConnection;

@WebServlet("/SaveMarksServlet")
public class SaveMarksServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession();
        Integer teacherId = (Integer) session.getAttribute("teacherId");
        if(teacherId == null){
            response.sendRedirect("teacherLogin.jsp");
            return;
        }

        int examId = Integer.parseInt(request.getParameter("examId"));
        int studentId = Integer.parseInt(request.getParameter("studentId"));

        try(Connection con = DBConnection.getConnection()){
            for(String param : request.getParameterMap().keySet()){
                if(param.startsWith("marks_")){
                    int subjectId = Integer.parseInt(param.split("_")[1]);
                    int marks = Integer.parseInt(request.getParameter(param));

                    // Check if record exists
                    PreparedStatement psCheck = con.prepareStatement(
                        "SELECT * FROM marks WHERE student_id=? AND subject_id=? AND exam_id=?"
                    );
                    psCheck.setInt(1, studentId);
                    psCheck.setInt(2, subjectId);
                    psCheck.setInt(3, examId);
                    ResultSet rs = psCheck.executeQuery();

                    if(rs.next()){
                        PreparedStatement psUpdate = con.prepareStatement(
                            "UPDATE marks SET marks=? WHERE student_id=? AND subject_id=? AND exam_id=?"
                        );
                        psUpdate.setInt(1, marks);
                        psUpdate.setInt(2, studentId);
                        psUpdate.setInt(3, subjectId);
                        psUpdate.setInt(4, examId);
                        psUpdate.executeUpdate();
                    } else {
                        PreparedStatement psInsert = con.prepareStatement(
                            "INSERT INTO marks(student_id, subject_id, exam_id, marks) VALUES(?,?,?,?)"
                        );
                        psInsert.setInt(1, studentId);
                        psInsert.setInt(2, subjectId);
                        psInsert.setInt(3, examId);
                        psInsert.setInt(4, marks);
                        psInsert.executeUpdate();
                    }
                }
            }
        } catch(Exception e){ e.printStackTrace(); }

        response.sendRedirect("teacherMarks.jsp?examId=" + examId + "&studentId=" + studentId + "&msg=Marks saved successfully!");
    }
}

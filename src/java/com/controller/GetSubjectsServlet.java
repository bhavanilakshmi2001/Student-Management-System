package com.controller;

import java.io.*;
import java.sql.*;
import javax.servlet.*;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import com.utils.DBConnection;

@WebServlet("/GetSubjectsServlet")
public class GetSubjectsServlet extends HttpServlet {
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
        int courseId = Integer.parseInt(request.getParameter("courseId"));
        response.setContentType("application/json");
        PrintWriter out = response.getWriter();
        try(Connection con = DBConnection.getConnection()) {
            PreparedStatement ps = con.prepareStatement("SELECT id, name FROM subject WHERE course_id=?");
            ps.setInt(1, courseId);
            ResultSet rs = ps.executeQuery();

            StringBuilder json = new StringBuilder("[");
            while(rs.next()) {
                json.append("{\"id\":").append(rs.getInt("id"))
                    .append(",\"name\":\"").append(rs.getString("name")).append("\"},");
            }
            if(json.length() > 1) json.deleteCharAt(json.length() - 1);
            json.append("]");
            out.print(json.toString());
        } catch(Exception e){ e.printStackTrace(); }
    }
}

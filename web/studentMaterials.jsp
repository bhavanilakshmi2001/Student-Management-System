<%@ page import="java.sql.*, com.utils.DBConnection" %>
<%@ page session="true" %>
<%
    Integer studentId = (Integer) session.getAttribute("studentId");
    String studentName = (String) session.getAttribute("studentName");

    if(studentId == null){
        response.sendRedirect("studentLogin.jsp");
        return;
    }

    // Fetch student's class_id
    int classId = 0;
    try(Connection con = DBConnection.getConnection()){
        PreparedStatement ps = con.prepareStatement("SELECT class_id FROM student WHERE id=?");
        ps.setInt(1, studentId);
        ResultSet rs = ps.executeQuery();
        if(rs.next()){
            classId = rs.getInt("class_id");
        }
    } catch(Exception e){ e.printStackTrace(); }
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Study Materials</title>
<link href="css/bootstrap.min.css" rel="stylesheet">
<link href="css/all.min.css" rel="stylesheet">
<script src="js/bootstrap.bundle.min.js"></script>
<style>
body {font-family:'Poppins',sans-serif; background:#f8f9fc; margin:0; color:#333;}
.sidebar {width:250px;height:100vh;background-color:#4b4ac7;color:white;position:fixed;top:0;left:0;padding-top:20px;}
.sidebar h4{text-align:center;color:#fff;font-weight:bold;margin-bottom:30px;}
.sidebar a{color:#ddd;display:block;padding:12px 20px;text-decoration:none;font-size:15px;transition:0.3s;}
.sidebar a:hover,.sidebar a.active{background-color:#fff;color:#4b4ac7;border-radius:8px;margin:5px 15px;}
.main-content{margin-left:250px;padding:30px;}
.dashboard-title{font-weight:700; color:#4b4ac7; margin-bottom:30px;}
.card {border:none; border-radius:12px; box-shadow:0 0 10px rgba(0,0,0,0.08); padding:20px; margin-bottom:20px;}
.card:hover {transform:translateY(-5px); box-shadow:0 6px 18px rgba(0,0,0,0.1);}
.btn-custom{background-color:#4b4ac7; color:white;}
.btn-custom:hover{background-color:#3b3ab0;}
.table thead{background-color:#4b4ac7;color:white;}
</style>
</head>
<body>

<div class="sidebar">
    <h4>Student Panel</h4>
    <a href="studentDashboard.jsp"><i class="fas fa-home me-2"></i>Dashboard</a>
    <a href="studentProfile.jsp"><i class="fas fa-user me-2"></i>Profile</a>
    <a href="studentAttendance.jsp"><i class="fas fa-clipboard-list me-2"></i>Attendance</a>
    <a href="studentMaterials.jsp" class="active"><i class="fas fa-book-open me-2"></i>Study Materials</a>
    <a href="studentHomework.jsp" ><i class="fas fa-book me-2"></i>Homework</a>
    <a href="studentScheduledExam.jsp"><i class="fas fa-calendar-check me-2"></i>Scheduled Exams</a>
    <a href="studentMarks.jsp"><i class="fas fa-pen me-2"></i>Marks</a>
    <a href="studentCircular.jsp"><i class="fas fa-bullhorn me-2"></i>Circulars</a>
    <a href="studentEvents.jsp"><i class="fas fa-calendar-alt me-2"></i>Events & Holidays</a>
    <a href="studentLogin.jsp"><i class="fas fa-sign-out-alt me-2"></i>Logout</a>
</div>

<div class="main-content">
<h2 class="dashboard-title"><i class="fas fa-book-open me-2"></i>Study Materials</h2>

<div class="card">
    <table class="table table-bordered text-center align-middle">
        <thead>
            <tr>
                <th>Subject</th>
                <th>Title</th>
                <th>Uploaded By</th>
                <th>Uploaded On</th>
                <th>View</th>
            </tr>
        </thead>
        <tbody>
        <%
            try(Connection con = DBConnection.getConnection()){
                String sql = "SELECT m.title, m.file_path, m.uploaded_on, s.name AS subject_name, t.name AS teacher_name " +
                             "FROM materials m " +
                             "JOIN subject s ON m.subject_id = s.id " +
                             "JOIN teacher t ON m.uploaded_by = t.id " +
                             "WHERE s.class_id = ? " +
                             "ORDER BY m.uploaded_on DESC";
                PreparedStatement ps = con.prepareStatement(sql);
                ps.setInt(1, classId);
                ResultSet rs = ps.executeQuery();
                boolean hasData = false;
                while(rs.next()){
                    hasData = true;
        %>
            <tr>
                <td><%= rs.getString("subject_name") %></td>
                <td><%= rs.getString("title") %></td>
                <td><%= rs.getString("teacher_name") %></td>
                <td><%= rs.getTimestamp("uploaded_on") %></td>
                <td><a href="<%= rs.getString("file_path") %>" target="_blank" class="btn btn-custom btn-sm"><i class="fas fa-eye me-1"></i>View</a></td>
            </tr>
        <%
                }
                if(!hasData){
        %>
            <tr><td colspan="5">No study materials available for your class.</td></tr>
        <%
                }
            } catch(Exception e){
                out.println("<tr><td colspan='5'>Error loading materials.</td></tr>");
                e.printStackTrace();
            }
        %>
        </tbody>
    </table>
</div>

</div>
</body>
</html>

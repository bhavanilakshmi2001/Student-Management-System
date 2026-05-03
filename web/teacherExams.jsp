<%@ page import="java.sql.*, com.utils.DBConnection" %>
<%@ page session="true" %>
<%
    Integer teacherId = (Integer) session.getAttribute("teacherId");
    String teacherName = (String) session.getAttribute("teacherName");

    if(teacherId == null){
        response.sendRedirect("teacherLogin.jsp");
        return;
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Teacher Exam Schedule</title>
    <link href="css/bootstrap.min.css" rel="stylesheet">
    <link href="css/all.min.css" rel="stylesheet">
    <script src="js/bootstrap.bundle.min.js"></script>
    <style>
        body {font-family:'Poppins',sans-serif; background:#f8f9fc; margin:0; color:#333;}
        .sidebar {width:250px;height:100vh;background-color:#4b4ac7;color:white;position:fixed;top:0;left:0;padding-top:20px;}
        .sidebar h4{text-align:center;color:#fff;font-weight:bold;margin-bottom:30px;}
        .sidebar a{color:#ddd; display:block; padding:12px 20px; text-decoration:none; font-size:15px; transition:0.3s;}
        .sidebar a:hover,.sidebar a.active{background-color:#fff;color:#4b4ac7;border-radius:8px;margin:5px 15px;}
        .main-content{margin-left:250px;padding:30px;}
        .dashboard-title{font-weight:700; color:#4b4ac7; margin-bottom:30px;}
        .card{border:none; border-radius:12px; box-shadow:0 0 10px rgba(0,0,0,0.08); margin-bottom:20px;}
        .table thead{background-color:#4b4ac7;color:white;}
        footer{text-align:center; padding:15px; color:#777; border-top:1px solid #ddd; margin-top:30px;}
    </style>
</head>
<body>

 <!-- Sidebar -->
<div class="sidebar">
    <h4>Teacher Panel</h4>
    <a href="teacherDashboard.jsp"><i class="fas fa-home me-2"></i>Dashboard</a>
    <a href="teacherProfile.jsp"><i class="fas fa-user me-2"></i>Profile</a>
    <a href="teacherStudents.jsp"><i class="fas fa-user-graduate me-2"></i>My Students</a>
    <a href="teacherMaterials.jsp"><i class="fas fa-book-open me-2"></i>Study Materials</a>
    <a href="teacherHomework.jsp"><i class="fas fa-book me-2"></i>Homework</a>
    <a href="teacherAttendance.jsp"><i class="fas fa-clipboard-list me-2"></i>Attendance</a>
    <a href="teacherExams.jsp"  class="active"> <i class="fas fa-calendar-alt me-2"></i>Exam Schedule</a>
    <a href="teacherMarks.jsp"><i class="fas fa-pen me-2"></i>Marks Entry</a>
    <a href="teacherevents.jsp"><i class="fas fa-calendar me-2"></i>Circular & Events</a>
    <a href="teacherLogin.jsp"><i class="fas fa-sign-out-alt me-2"></i>Logout</a>
</div>

    <div class="main-content">
        <h2 class="dashboard-title"><i class="fas fa-calendar-alt me-2"></i>Exam Schedule</h2>

        <div class="card p-3">
            <table class="table table-bordered text-center align-middle">
                <thead>
                    <tr>
                        <th>Class</th>
                        <th>Subject</th>
                        <th>Exam Date</th>
                        <th>Time</th>
                        <th>Venue</th>
                    </tr>
                </thead>
                <tbody>
            <%
    int teacherClassId = 0;
    try(Connection con = DBConnection.getConnection()){
        // Get teacher's class
        PreparedStatement psTeacher = con.prepareStatement("SELECT class_id FROM teacher WHERE id=?");
        psTeacher.setInt(1, teacherId);
        ResultSet rsTeacher = psTeacher.executeQuery();
        if(rsTeacher.next()){
            teacherClassId = rsTeacher.getInt("class_id");
        }

        // Fetch exam schedule for this class
        String sql = "SELECT c.name AS course_name, e.subject, e.exam_date, e.exam_time, e.exam_name, e.exam_name " +
                     "FROM exam_schedule e " +
                     "JOIN class c ON e.class_id=c.id " +
                     "WHERE e.class_id=? " +
                     "ORDER BY e.exam_date ASC";

        PreparedStatement ps = con.prepareStatement(sql);
        ps.setInt(1, teacherClassId);
        ResultSet rs = ps.executeQuery();

        while(rs.next()){
%>
<tr>
    <td><%= rs.getString("course_name") %></td>
    <td><%= rs.getString("subject") %></td>
    <td><%= rs.getDate("exam_date") %></td>
    <td><%= rs.getString("exam_time") %></td>
    <td><%= rs.getString("exam_name") != null ? rs.getString("exam_name") : "-" %></td>
</tr>
<%
        }
    } catch(Exception e){ e.printStackTrace(); }
%>

                </tbody>
            </table>
        </div>

      
    </div>

</body>
</html>

<%@ page import="java.sql.*, com.utils.DBConnection" %>
<%@ page session="true" %>
<%
    Integer studentId = (Integer) session.getAttribute("studentId");
    String studentName = (String) session.getAttribute("studentName");

    if(studentId == null){
        response.sendRedirect("studentLogin.jsp");
        return;
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Student Exam Schedule</title>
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

<div class="sidebar">
    <h4>Student Panel</h4>
    <a href="studentDashboard.jsp"><i class="fas fa-home me-2"></i>Dashboard</a>
    <a href="studentProfile.jsp"><i class="fas fa-user me-2"></i>Profile</a>
    <a href="studentAttendance.jsp"><i class="fas fa-clipboard-list me-2"></i>Attendance</a>
    <a href="studentMaterials.jsp"><i class="fas fa-book-open me-2"></i>Study Materials</a>
    <a href="studentHomework.jsp"><i class="fas fa-book me-2"></i>Homework</a>
    <a href="studentScheduledExam.jsp"  class="active"><i class="fas fa-calendar-check me-2"></i>Scheduled Exams</a>
    <a href="studentMarks.jsp"><i class="fas fa-pen me-2"></i>Marks</a>
    <a href="studentCircular.jsp"><i class="fas fa-bullhorn me-2"></i>Circulars</a>
    <a href="studentEvents.jsp"><i class="fas fa-calendar-alt me-2"></i>Events & Holidays</a>
    <a href="studentLogin.jsp"><i class="fas fa-sign-out-alt me-2"></i>Logout</a>
</div>

    <div class="main-content">
        <h2 class="dashboard-title"><i class="fas fa-calendar-alt me-2"></i>Exam Schedule</h2>

        <div class="card p-3">
            <table class="table table-bordered text-center align-middle">
                <thead>
                    <tr>
                        <th>Exam Name</th>
                        <th>Subject</th>
                        <th>Exam Date</th>
                        <th>Time</th>
                      
                    </tr>
                </thead>
                <tbody>
            <%
                int classId = 0;
                try(Connection con = DBConnection.getConnection()){
                    // Get student's class
                    PreparedStatement psStudent = con.prepareStatement("SELECT class_id FROM student WHERE id=?");
                    psStudent.setInt(1, studentId);
                    ResultSet rsStudent = psStudent.executeQuery();
                    if(rsStudent.next()){
                        classId = rsStudent.getInt("class_id");
                    }

                    // Fetch exams for this student's class
                    String sql = "SELECT e.exam_name, e.subject, e.exam_date, e.exam_time " +
                                 "FROM exam_schedule e " +
                                 "WHERE e.class_id=? " +
                                 "ORDER BY e.exam_date ASC";
                    PreparedStatement ps = con.prepareStatement(sql);
                    ps.setInt(1, classId);
                    ResultSet rs = ps.executeQuery();

                    while(rs.next()){
            %>
            <tr>
                <td><%= rs.getString("exam_name") %></td>
                <td><%= rs.getString("subject") %></td>
                <td><%= rs.getDate("exam_date") %></td>
                <td><%= rs.getString("exam_time") %></td>
               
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

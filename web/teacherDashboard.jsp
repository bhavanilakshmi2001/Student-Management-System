<%@ page import="java.sql.*, com.utils.DBConnection" %>
<%@ page session="true" %>
<%
    // Session check
    Integer teacherId = (Integer) session.getAttribute("teacherId");
    String teacherName = (String) session.getAttribute("teacherName");

    if(teacherId == null){
        response.sendRedirect("teacherLogin.jsp");
        return;
    }

    int studentCount = 0;
    int attendanceCount = 0;
    String className = "", sectionName = "";

    try(Connection con = DBConnection.getConnection()) {

        // 1. Get teacher's class and section
        PreparedStatement psTeacher = con.prepareStatement(
            "SELECT c.name AS class_name, s.name AS section_name, t.class_id, t.section_id " +
            "FROM teacher t " +
            "LEFT JOIN class c ON t.class_id = c.id " +
            "LEFT JOIN section s ON t.section_id = s.id " +
            "WHERE t.id = ?"
        );
        psTeacher.setInt(1, teacherId);
        ResultSet rsTeacher = psTeacher.executeQuery();
        int classId = 0, sectionId = 0;
        if(rsTeacher.next()){
            className = rsTeacher.getString("class_name");
            sectionName = rsTeacher.getString("section_name");
            classId = rsTeacher.getInt("class_id");
            sectionId = rsTeacher.getInt("section_id");
        }

        // 2. Count students in this class/section
        PreparedStatement psStudents = con.prepareStatement(
            "SELECT COUNT(*) FROM student WHERE class_id=? AND section_id=?"
        );
        psStudents.setInt(1, classId);
        psStudents.setInt(2, sectionId);
        ResultSet rsStudents = psStudents.executeQuery();
        if(rsStudents.next()) studentCount = rsStudents.getInt(1);

        // 3. Count attendance entries for students in this class/section
        PreparedStatement psAttendance = con.prepareStatement(
            "SELECT COUNT(a.id) " +
            "FROM attendance a " +
            "JOIN student s ON a.student_id = s.id " +
            "WHERE s.class_id=? AND s.section_id=?"
        );
        psAttendance.setInt(1, classId);
        psAttendance.setInt(2, sectionId);
        ResultSet rsAttendance = psAttendance.executeQuery();
        if(rsAttendance.next()) attendanceCount = rsAttendance.getInt(1);

    } catch(Exception e){ e.printStackTrace(); }
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Teacher Dashboard - Student Management</title>

<link href="css/bootstrap.min.css" rel="stylesheet">
<link href="css/all.min.css" rel="stylesheet">
<script src="js/bootstrap.bundle.min.js"></script>

<style>
body { font-family:'Poppins',sans-serif; background-color:#f8f9fc; margin:0; color:#333; }
.sidebar { width:250px; height:100vh; background-color:#4b4ac7; color:white; position:fixed; padding-top:20px; }
.sidebar h4 { text-align:center; color:#fff; font-weight:bold; margin-bottom:30px; }
.sidebar a { color:#ddd; display:block; padding:12px 20px; text-decoration:none; font-size:15px; transition:0.3s; }
.sidebar a:hover, .sidebar a.active { background-color:#fff; color:#4b4ac7; font-weight:600; border-radius:8px; margin:5px 15px; }

.main-content { margin-left:250px; padding:30px; }
.dashboard-title { font-weight:700; color:#4b4ac7; margin-bottom:30px; }
.card { border:none; border-radius:12px; box-shadow:0 0 10px rgba(0,0,0,0.08); transition:0.3s; margin-bottom:20px; }
.card:hover { transform: translateY(-5px); box-shadow:0 6px 18px rgba(0,0,0,0.1); }
.card i { font-size:35px; color:#4b4ac7; }
.count-number { font-size:1.8rem; font-weight:700; color:#333; }
.table thead { background-color:#4b4ac7; color:white; }
footer { text-align:center; padding:15px; color:#777; border-top:1px solid #ddd; margin-top:30px; }
</style>
</head>
<body>

    
    <!-- Sidebar -->
<div class="sidebar">
    <h4>Teacher Panel</h4>
    <a href="teacherDashboard.jsp" class="active"><i class="fas fa-home me-2"></i>Dashboard</a>
    <a href="teacherProfile.jsp"><i class="fas fa-user me-2"></i>Profile</a>
    <a href="teacherStudents.jsp"><i class="fas fa-user-graduate me-2"></i>My Students</a>
    <a href="teacherMaterials.jsp"><i class="fas fa-book-open me-2"></i>Study Materials</a>
    <a href="teacherHomework.jsp" ><i class="fas fa-book me-2"></i>Homework</a>
    <a href="teacherAttendance.jsp"><i class="fas fa-clipboard-list me-2"></i>Attendance</a>
    <a href="teacherExams.jsp"><i class="fas fa-calendar-alt me-2"></i>Exam Schedule</a>
    <a href="teacherMarks.jsp"><i class="fas fa-pen me-2"></i>Marks Entry</a>
    <a href="teacherevents.jsp"><i class="fas fa-calendar me-2"></i>Circular & Events</a>
    <a href="teacherLogin.jsp"><i class="fas fa-sign-out-alt me-2"></i>Logout</a>
</div>

<!-- Main Content -->
<div class="main-content">
<h2 class="dashboard-title"><i class="fas fa-tachometer-alt me-2"></i>Welcome, <%= teacherName %></h2>

<div class="row g-4 mb-4">
    <div class="col-md-4">
        <div class="card p-3 text-center">
            <i class="fas fa-user-graduate mb-2"></i>
            <div class="count-number"><%= studentCount %></div>
            <p class="mb-0">Total Students</p>
        </div>
    </div>
    <div class="col-md-4">
        <div class="card p-3 text-center">
            <i class="fas fa-chalkboard-teacher mb-2"></i>
            <div class="count-number"><%= className %> - <%= sectionName %></div>
            <p class="mb-0">Class / Section</p>
        </div>
    </div>
    <div class="col-md-4">
        <div class="card p-3 text-center">
            <i class="fas fa-clipboard-list mb-2"></i>
            <div class="count-number"><%= attendanceCount %></div>
            <p class="mb-0">Attendance Entries</p>
        </div>
    </div>
</div>

<!-- Events Table -->
<div class="card p-3 mb-4">
<h4>Upcoming Events</h4>
<table class="table table-bordered text-center align-middle">
<thead>
<tr>
<th>Title</th>
<th>Description</th>
<th>Date</th>
<th>Type</th>
</tr>
</thead>
<tbody>
<%
    try(Connection con = DBConnection.getConnection()){
        String eventSql = "SELECT title, description, event_date, type FROM events ORDER BY event_date ASC";
        Statement st = con.createStatement();
        ResultSet rs = st.executeQuery(eventSql);
        while(rs.next()){
%>
<tr>
<td><%= rs.getString("title") %></td>
<td><%= rs.getString("description") %></td>
<td><%= rs.getDate("event_date") %></td>
<td><%= rs.getString("type") %></td>
</tr>
<%
        }
    } catch(Exception e){ e.printStackTrace(); }
%>
</tbody>
</table>
</div>

<!-- Circulars Table -->
<div class="card p-3 mb-4">
<h4>Circulars</h4>
<table class="table table-bordered text-center align-middle">
<thead>
<tr>
<th>Title</th>
<th>Content</th>
<th>Date Posted</th>
</tr>
</thead>
<tbody>
<%
    try(Connection con = DBConnection.getConnection()){
        String circularSql = "SELECT title, content, date_posted FROM circulars ORDER BY date_posted DESC";
        Statement st = con.createStatement();
        ResultSet rs = st.executeQuery(circularSql);
        while(rs.next()){
%>
<tr>
<td><%= rs.getString("title") %></td>
<td><%= rs.getString("content") %></td>
<td><%= rs.getTimestamp("date_posted") %></td>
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

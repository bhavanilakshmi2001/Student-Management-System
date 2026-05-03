<%@ page import="java.sql.*, com.utils.DBConnection" %>
<%@ page session="true" %>
<%
    Integer studentId = (Integer) session.getAttribute("studentId");
    if(studentId == null){
        response.sendRedirect("studentLogin.jsp");
        return;
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Student Events & Holidays</title>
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
.event-title {font-weight:600; color:#4b4ac7;}
.event-type {font-size:0.9rem; color:#fff; padding:3px 8px; border-radius:5px;}
.event-date {font-size:0.9rem; color:#777;}
.event-event {background-color:#4b4ac7;}
.event-holiday {background-color:#ff5252;}
</style>
</head>
<body>

<div class="sidebar">
    <h4>Student Panel</h4>
    <a href="studentDashboard.jsp"><i class="fas fa-home me-2"></i>Dashboard</a>
    <a href="studentProfile.jsp"><i class="fas fa-user me-2"></i>Profile</a>
    <a href="studentAttendance.jsp"><i class="fas fa-clipboard-list me-2"></i>Attendance</a>
    <a href="studentMaterials.jsp"><i class="fas fa-book-open me-2"></i>Study Materials</a>
    <a href="studentHomework.jsp" ><i class="fas fa-book me-2"></i>Homework</a>
    <a href="studentScheduledExam.jsp"><i class="fas fa-calendar-check me-2"></i>Scheduled Exams</a>
    <a href="studentMarks.jsp"><i class="fas fa-pen me-2"></i>Marks</a>
    <a href="studentCircular.jsp"><i class="fas fa-bullhorn me-2"></i>Circulars</a>
    <a href="studentEvents.jsp" class="active"><i class="fas fa-calendar-alt me-2"></i>Events & Holidays</a>
    <a href="studentLogin.jsp"><i class="fas fa-sign-out-alt me-2"></i>Logout</a>
</div>
<div class="main-content">
<h2 class="dashboard-title"><i class="fas fa-calendar-alt me-2"></i>Events & Holidays</h2>

<%
    try(Connection con = DBConnection.getConnection()){
        Statement st = con.createStatement();
        ResultSet rs = st.executeQuery("SELECT * FROM events ORDER BY event_date DESC");
        while(rs.next()){
            String type = rs.getString("type");
%>
<div class="card">
    <h5 class="event-title"><i class="fas fa-calendar-day me-2"></i><%= rs.getString("title") %>
        <span class="event-type <%= type.equals("event") ? "event-event" : "event-holiday" %>">
            <%= type.equals("event") ? "Event" : "Holiday" %>
        </span>
    </h5>
    <p class="event-date">Date: <%= rs.getDate("event_date") %></p>
    <p><%= rs.getString("description") %></p>
</div>
<%
        }
    } catch(Exception e){ e.printStackTrace(); }
%>

</div>

</body>
</html>

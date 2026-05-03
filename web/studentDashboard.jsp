<%@page import="java.util.List"%>
<%@page import="java.util.ArrayList"%>
<%@ page import="java.sql.*, com.utils.DBConnection" %>
<%@ page session="true" %>
<%
    Integer studentId = (Integer) session.getAttribute("studentId");
    String studentName = (String) session.getAttribute("studentName");

    if(studentId == null){
        response.sendRedirect("studentLogin.jsp");
        return;
    }

    // Fetch student's class and section
    String className = "", sectionName = "";
    int classId = 0, sectionId = 0;
    try(Connection con = DBConnection.getConnection()){
        PreparedStatement ps = con.prepareStatement(
            "SELECT s.class_id, s.section_id, c.name AS class_name, sec.name AS section_name " +
            "FROM student s " +
            "JOIN class c ON s.class_id = c.id " +
            "JOIN section sec ON s.section_id = sec.id " +
            "WHERE s.id=?"
        );
        ps.setInt(1, studentId);
        ResultSet rs = ps.executeQuery();
        if(rs.next()){
            classId = rs.getInt("class_id");
            sectionId = rs.getInt("section_id");
            className = rs.getString("class_name");
            sectionName = rs.getString("section_name");
        }
    } catch(Exception e){ e.printStackTrace(); }

    // Count subjects for student's class
    int subjectCount = 0;
    try(Connection con = DBConnection.getConnection()){
        PreparedStatement ps = con.prepareStatement(
            "SELECT COUNT(*) FROM subject WHERE class_id=?"
        );
        ps.setInt(1, classId);
        ResultSet rs = ps.executeQuery();
        if(rs.next()) subjectCount = rs.getInt(1);
    } catch(Exception e){ e.printStackTrace(); }

    // Count marks received
    int lastMarksCount = 0;
    try(Connection con = DBConnection.getConnection()){
        PreparedStatement ps = con.prepareStatement(
            "SELECT COUNT(*) FROM marks WHERE student_id=?"
        );
        ps.setInt(1, studentId);
        ResultSet rs = ps.executeQuery();
        if(rs.next()) lastMarksCount = rs.getInt(1);
    } catch(Exception e){ e.printStackTrace(); }



    // Fetch recent circulars
    List<String[]> circulars = new ArrayList<>();
    try(Connection con = DBConnection.getConnection()){
        Statement st = con.createStatement();
        ResultSet rs = st.executeQuery(
            "SELECT title, DATE_FORMAT(date_posted,'%d-%m-%Y') FROM circulars ORDER BY date_posted DESC LIMIT 3"
        );
        while(rs.next()){
            circulars.add(new String[]{rs.getString(1), rs.getString(2)});
        }
    } catch(Exception e){ e.printStackTrace(); }

    // Fetch upcoming events
    List<String[]> events = new ArrayList<>();
    try(Connection con = DBConnection.getConnection()){
        Statement st = con.createStatement();
        ResultSet rs = st.executeQuery(
            "SELECT title, DATE_FORMAT(event_date,'%d-%m-%Y') FROM events WHERE event_date>=CURDATE() ORDER BY event_date ASC LIMIT 3"
        );
        while(rs.next()){
            events.add(new String[]{rs.getString(1), rs.getString(2)});
        }
    } catch(Exception e){ e.printStackTrace(); }
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Student Dashboard</title>
<link href="css/bootstrap.min.css" rel="stylesheet">
<link href="css/all.min.css" rel="stylesheet">
<script src="js/bootstrap.bundle.min.js"></script>
<style>
body {font-family:'Poppins',sans-serif; background:#f8f9fc; margin:0; color:#333;}
.sidebar {width:250px;height:100vh;background-color:#4b4ac7;color:white;position:fixed;top:0;left:0;padding-top:20px;}
.sidebar h4{text-align:center;color:#fff;font-weight:bold;margin-bottom:30px;}
.sidebar a{color:#ddd;display:block;padding:12px 20px;text-decoration:none;font-size:15px;transition:0.3s;}
.sidebar a:hover,.sidebar a.active{background-color:#fff;color:#4b4ac7;border-radius:8px;margin:5px 15px;}
.main-content{margin-left:250px;padding:30px;margin-top:60px;}
.dashboard-title{font-weight:700; color:#4b4ac7; margin-bottom:30px;}
.card {border:none; border-radius:12px; box-shadow:0 0 10px rgba(0,0,0,0.08); padding:20px; transition:0.3s;}
.card:hover {transform:translateY(-5px); box-shadow:0 6px 18px rgba(0,0,0,0.1);}
.card i{font-size:35px;color:#4b4ac7;}
.count-number{font-size:1.8rem;font-weight:700;color:#333;}
footer{text-align:center;padding:15px;color:#777;border-top:1px solid #ddd;margin-top:30px;}
</style>
</head>
<body>
<div class="sidebar">
    <h4>Student Panel</h4>
    <a href="studentDashboard.jsp" class="active"><i class="fas fa-home me-2"></i>Dashboard</a>
    <a href="studentProfile.jsp"><i class="fas fa-user me-2"></i>Profile</a>
    <a href="studentAttendance.jsp"><i class="fas fa-clipboard-list me-2"></i>Attendance</a>
    <a href="studentMaterials.jsp"><i class="fas fa-book-open me-2"></i>Study Materials</a>
    <a href="studentHomework.jsp" ><i class="fas fa-book me-2"></i>Homework</a>
    <a href="studentScheduledExam.jsp"><i class="fas fa-calendar-check me-2"></i>Scheduled Exams</a>
    <a href="studentMarks.jsp"><i class="fas fa-pen me-2"></i>Marks</a>
    <a href="studentCircular.jsp"><i class="fas fa-bullhorn me-2"></i>Circulars</a>
    <a href="studentEvents.jsp"><i class="fas fa-calendar-alt me-2"></i>Events & Holidays</a>
    <a href="studentLogin.jsp"><i class="fas fa-sign-out-alt me-2"></i>Logout</a>
</div>
<div class="main-content">
<h2 class="dashboard-title"><i class="fas fa-tachometer-alt me-2"></i>Welcome, <%= studentName %></h2>

<div class="row g-4 mb-4">
    <div class="col-md-4">
        <div class="card text-center">
            <i class="fas fa-book mb-2"></i>
            <div class="count-number"><%= className %> - <%= sectionName %></div>
            <p class="mb-0">My Class & Section</p>
        </div>
    </div>
    <div class="col-md-4">
        <div class="card text-center">
            <i class="fas fa-book-open mb-2"></i>
            <div class="count-number"><%= subjectCount %></div>
            <p class="mb-0">Subjects Enrolled</p>
        </div>
    </div>
    <div class="col-md-4">
        <div class="card text-center">
            <i class="fas fa-pen mb-2"></i>
            <div class="count-number"><%= lastMarksCount %></div>
            <p class="mb-0">Marks Received</p>
        </div>
    </div>
   
</div>

<div class="row g-4">
    <div class="col-md-6">
        <div class="card p-3">
            <h5>Circulars</h5>
            <ul>
            <%
                for(String[] c : circulars){
            %>
                <li><strong><%= c[0] %></strong> - <%= c[1] %></li>
            <%
                }
            %>
            </ul>
        </div>
    </div>
    <div class="col-md-6">
        <div class="card p-3">
            <h5>Upcoming Events</h5>
            <ul>
            <%
                for(String[] e : events){
            %>
                <li><strong><%= e[0] %></strong> - <%= e[1] %></li>
            <%
                }
            %>
            </ul>
        </div>
    </div>
</div>

</div>
</body>
</html>

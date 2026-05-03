<%@ page import="java.sql.*, com.utils.DBConnection" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page session="true" %>

<%
    int studentId = Integer.parseInt(request.getParameter("id"));
    String name="", email="", password="", dob="", address="", phone="";
    int classId=0, sectionId=0;

    try(Connection con = DBConnection.getConnection()) {
        PreparedStatement ps = con.prepareStatement("SELECT * FROM student WHERE id=?");
        ps.setInt(1, studentId);
        ResultSet rs = ps.executeQuery();
        if(rs.next()){
            name = rs.getString("name");
            email = rs.getString("email");
            password = rs.getString("password");
            classId = rs.getInt("class_id");
            sectionId = rs.getInt("section_id");
            dob = rs.getString("dob");
            address = rs.getString("address");
            phone = rs.getString("phone");
        }
        rs.close(); ps.close();
    } catch(Exception e){ e.printStackTrace(); }
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Edit Student</title>
<link href="css/bootstrap.min.css" rel="stylesheet">
<link href="css/all.min.css" rel="stylesheet">
<script src="js/bootstrap.bundle.min.js"></script>

<style>
body {font-family:'Poppins', sans-serif; background-color:#f8f9fc; margin:0;}
.sidebar {width:250px; height:100vh; background:#4b4ac7; color:white; position:fixed; top:0; left:0; padding-top:20px;}
.sidebar h4 {text-align:center; margin-bottom:30px;}
.sidebar a {color:#ddd; display:block; padding:12px 20px; text-decoration:none;}
.sidebar a:hover, .sidebar a.active {background:white; color:#4b4ac7; border-radius:8px; margin:5px 15px;}
.main-content {margin-left:250px; padding:30px;}
.dashboard-title {color:#4b4ac7; font-weight:700; margin-bottom:30px;}
.card {border:none; border-radius:12px; box-shadow:0 0 10px rgba(0,0,0,0.08);}
.btn-custom{background:#4b4ac7;color:white;}
.btn-custom:hover{background:#3b3ab0;}
</style>
</head>
<body>

<!-- Sidebar -->
<div class="sidebar">
    <h4>Admin Panel</h4>
    <a href="adminDashboard.jsp" ><i class="fas fa-home me-2"></i>Dashboard</a>
    <a href="student.jsp" class="active"><i class="fas fa-user-graduate me-2"></i>Students</a>
    <a href="teacher.jsp"><i class="fas fa-chalkboard-teacher me-2"></i>Teachers</a>
    <a href="courses.jsp"><i class="fas fa-book me-2"></i>Classes</a>
    <a href="subjects.jsp"><i class="fas fa-book-open me-2"></i>Subjects</a>
    <a href="circular.jsp"><i class="fas fa-file-alt me-2"></i>Circulars</a>
    <a href="events.jsp"><i class="fas fa-calendar-alt me-2"></i>Events</a>
    <a href="examSchedule.jsp"><i class="fas fa-calendar-check me-2"></i>Exam Schedule</a>
    <a href="adminAttendance.jsp"><i class="fas fa-clipboard-list me-2"></i>Attendance</a>
    <a href="LogoutServlet"><i class="fas fa-sign-out-alt me-2"></i>Logout</a>
</div>


<div class="main-content">
    <h2 class="dashboard-title"><i class="fas fa-user-graduate me-2"></i>Edit Student</h2>

    <div class="card p-4">
        <form action="UpdateStudentServlet" method="post">
            <input type="hidden" name="id" value="<%= studentId %>">

            <div class="row mb-3">
                <div class="col-md-6">
                    <label class="form-label">Name</label>
                    <input type="text" class="form-control" name="name" value="<%= name %>" required>
                </div>
                <div class="col-md-6">
                    <label class="form-label">Email</label>
                    <input type="email" class="form-control" name="email" value="<%= email %>" required>
                </div>
            </div>

            <div class="row mb-3">
                <div class="col-md-6">
                    <label class="form-label">Password</label>
                    <input type="text" class="form-control" name="password" value="<%= password %>" required>
                </div>

                <div class="col-md-3">
                    <label class="form-label">Class</label>
                    <select name="class_id" class="form-select" required>
                        <option value="">-- Select Class --</option>
                        <%
                            try(Connection con = DBConnection.getConnection()) {
                                Statement stClass = con.createStatement();
                                ResultSet rsClass = stClass.executeQuery("SELECT * FROM class");
                                while(rsClass.next()){
                                    int cid = rsClass.getInt("id");
                                    String cname = rsClass.getString("name");
                                    String selected = (cid == classId) ? "selected" : "";
                        %>
                        <option value="<%= cid %>" <%= selected %>><%= cname %></option>
                        <%
                                }
                            } catch(Exception e){ e.printStackTrace(); }
                        %>
                    </select>
                </div>

                <div class="col-md-3">
                    <label class="form-label">Section</label>
                    <select name="section_id" class="form-select" required>
                        <option value="">-- Select Section --</option>
                        <%
                            try(Connection con = DBConnection.getConnection()) {
                                Statement stSec = con.createStatement();
                                ResultSet rsSec = stSec.executeQuery("SELECT s.id, s.name, c.name AS class_name FROM section s JOIN class c ON s.class_id=c.id ORDER BY c.name, s.name");
                                while(rsSec.next()){
                                    int sid = rsSec.getInt("id");
                                    String secName = rsSec.getString("name");
                                    String clsName = rsSec.getString("class_name");
                                    String selected = (sid == sectionId) ? "selected" : "";
                        %>
                        <option value="<%= sid %>" <%= selected %>><%= clsName %> - <%= secName %></option>
                        <%
                                }
                            } catch(Exception e){ e.printStackTrace(); }
                        %>
                    </select>
                </div>
            </div>

            <div class="row mb-3">
                <div class="col-md-4">
                    <label class="form-label">DOB</label>
                    <input type="date" class="form-control" name="dob" value="<%= dob %>">
                </div>
                <div class="col-md-4">
                    <label class="form-label">Phone</label>
                    <input type="text" class="form-control" name="phone" value="<%= phone %>">
                </div>
                <div class="col-md-4">
                    <label class="form-label">Address</label>
                    <input type="text" class="form-control" name="address" value="<%= address %>">
                </div>
            </div>

            <div class="text-center">
                <button type="submit" class="btn btn-custom px-4">Update Student</button>
                <a href="student.jsp" class="btn btn-secondary ms-2">Cancel</a>
            </div>
        </form>
    </div>
</div>

</body>
</html>

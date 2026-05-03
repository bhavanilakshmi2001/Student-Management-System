<%@ page import="java.sql.*, com.utils.DBConnection" %>
<%@ page session="true" %>
<%
    Integer teacherId = (Integer) session.getAttribute("teacherId");
    String teacherName = (String) session.getAttribute("teacherName");

    if(teacherId == null){
        response.sendRedirect("teacherLogin.jsp");
        return;
    }

    String msg = "";

    // Handle password update
    if(request.getParameter("updatePassword") != null){
        String newPassword = request.getParameter("newPassword");
        if(newPassword != null && !newPassword.isEmpty()){
            try(Connection con = DBConnection.getConnection()){
                PreparedStatement ps = con.prepareStatement("UPDATE teacher SET password=? WHERE id=?");
                ps.setString(1, newPassword);
                ps.setInt(2, teacherId);
                int updated = ps.executeUpdate();
                if(updated > 0){
                    msg = "Password updated successfully!";
                } else {
                    msg = "Error updating password!";
                }
            } catch(Exception e){ e.printStackTrace(); }
        } else {
            msg = "New password cannot be empty!";
        }
    }

    // Fetch teacher details
    String email="", className="", sectionName="", doj="", phone="", imagePath="";
    try(Connection con = DBConnection.getConnection()){
        PreparedStatement ps = con.prepareStatement(
            "SELECT t.name, t.email, t.phone, t.doj, t.image, " +
            "c.name AS class_name, sec.name AS section_name " +
            "FROM teacher t " +
            "LEFT JOIN class c ON t.class_id = c.id " +
            "LEFT JOIN section sec ON t.section_id = sec.id " +
            "WHERE t.id=?"
        );
        ps.setInt(1, teacherId);
        ResultSet rs = ps.executeQuery();
        if(rs.next()){
            teacherName = rs.getString("name");
            email = rs.getString("email");
            phone = rs.getString("phone") != null ? rs.getString("phone") : "";
            doj = rs.getString("doj") != null ? rs.getString("doj") : "";
            className = rs.getString("class_name") != null ? rs.getString("class_name") : "";
            sectionName = rs.getString("section_name") != null ? rs.getString("section_name") : "";

    String img = rs.getString("image");
    if(img != null && !img.isEmpty()){
        imagePath = request.getContextPath() + "/" + img; // use the DB value directly
    } else {
        imagePath = request.getContextPath() + "/images/default-avatar.png";
    }

        }
    } catch(Exception e){ e.printStackTrace(); }
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Teacher Profile</title>
<link href="css/bootstrap.min.css" rel="stylesheet">
<link href="css/all.min.css" rel="stylesheet">
<script src="js/bootstrap.bundle.min.js"></script>
<style>
body {font-family:'Poppins',sans-serif; background:#f8f9fc; margin:0; color:#333;}
.sidebar {width:250px;height:100vh;background-color:#4b4ac7;color:white;position:fixed;top:0;left:0;padding-top:20px; overflow-y:auto;}
.sidebar h4{text-align:center;color:#fff;font-weight:bold;margin-bottom:30px;}
.sidebar a{color:#ddd;display:block;padding:12px 20px;text-decoration:none;font-size:15px;transition:0.3s;}
.sidebar a:hover,.sidebar a.active{background-color:#fff;color:#4b4ac7;border-radius:8px;margin:5px 15px;}
.main-content{margin-left:250px;padding:30px;}
.dashboard-title{font-weight:700; color:#4b4ac7; margin-bottom:30px;}
.card {border:none; border-radius:12px; box-shadow:0 0 10px rgba(0,0,0,0.08); padding:20px; transition:0.3s;}
.card:hover {transform:translateY(-5px); box-shadow:0 6px 18px rgba(0,0,0,0.1);}
.btn-custom{background-color:#4b4ac7; color:white;}
.btn-custom:hover{background-color:#3b3ab0;}
.msg {text-align:center; color:green; margin-bottom:15px;}
.profile-img {width:150px; height:150px; object-fit:cover; border-radius:50%; border:3px solid #4b4ac7; margin-bottom:15px; display:block; margin-left:auto; margin-right:auto;}
</style>
</head>
<body>

<div class="sidebar">
    <h4>Teacher Panel</h4>
    <a href="teacherDashboard.jsp"><i class="fas fa-home me-2"></i>Dashboard</a>
    <a href="teacherProfile.jsp" class="active"><i class="fas fa-user me-2"></i>Profile</a>
    <a href="teacherStudents.jsp"><i class="fas fa-user-graduate me-2"></i>My Students</a>
    <a href="teacherMaterials.jsp"><i class="fas fa-book-open me-2"></i>Study Materials</a>
    <a href="teacherHomework.jsp"><i class="fas fa-book me-2"></i>Homework</a>
    <a href="teacherAttendance.jsp"><i class="fas fa-clipboard-list me-2"></i>Attendance</a>
    <a href="teacherExams.jsp"><i class="fas fa-calendar-alt me-2"></i>Exam Schedule</a>
    <a href="teacherMarks.jsp"><i class="fas fa-pen me-2"></i>Marks Entry</a>
    <a href="teacherevents.jsp"><i class="fas fa-calendar me-2"></i>Circular & Events</a>
    <a href="teacherLogin.jsp"><i class="fas fa-sign-out-alt me-2"></i>Logout</a>
</div>

<div class="main-content">
<h2 class="dashboard-title"><i class="fas fa-user me-2"></i>My Profile</h2>

<% if(!msg.isEmpty()) { %>
    <div class="msg"><%= msg %></div>
<% } %>


<div class="card mb-4">
       <img src="<%= imagePath %>" alt="Profile Image" class="profile-img">
    <table class="table table-bordered">
        <tr><th>Name</th><td><%= teacherName %></td></tr>
        <tr><th>Email</th><td><%= email %></td></tr>
        <tr><th>Phone</th><td><%= phone %></td></tr>
        <tr><th>Date of Joining</th><td><%= doj %></td></tr>
        <tr><th>Class</th><td><%= className %> (<%= sectionName %>)</td></tr>
    </table>
</div>

<div class="card">
    <h5>Change Password</h5>
    <form method="post">
        <div class="mb-3">
            <label>New Password</label>
            <input type="password" name="newPassword" class="form-control" required>
        </div>
        <button type="submit" name="updatePassword" class="btn btn-custom">Update Password</button>
    </form>
</div>

</div>
</body>
</html>

<%@ page import="java.sql.*, com.utils.DBConnection" %>
<%@ page session="true" %>
<%
    Integer studentId = (Integer) session.getAttribute("studentId");
    String studentName = (String) session.getAttribute("studentName");

    if(studentId == null){
        response.sendRedirect("studentLogin.jsp");
        return;
    }

    String msg = "";

    if(request.getParameter("updatePassword") != null){
        String newPassword = request.getParameter("newPassword");
        if(newPassword != null && !newPassword.isEmpty()){
            try(Connection con = DBConnection.getConnection()){
                PreparedStatement ps = con.prepareStatement("UPDATE student SET password=? WHERE id=?");
                ps.setString(1, newPassword);
                ps.setInt(2, studentId);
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

    String email="", className="", sectionName="", dob="", phone="", address="", imagePath="";
    try(Connection con = DBConnection.getConnection()){
        PreparedStatement ps = con.prepareStatement(
            "SELECT s.name, s.email, s.dob, s.phone, s.address, s.image, " +
            "c.name AS class_name, sec.name AS section_name " +
            "FROM student s " +
            "LEFT JOIN class c ON s.class_id=c.id " +
            "LEFT JOIN section sec ON s.section_id=sec.id " +
            "WHERE s.id=?"
        );
        ps.setInt(1, studentId);
        ResultSet rs = ps.executeQuery();
        if(rs.next()){
            studentName = rs.getString("name");
            email = rs.getString("email");
            dob = rs.getString("dob");
            phone = rs.getString("phone");
            address = rs.getString("address");
            className = rs.getString("class_name");
            sectionName = rs.getString("section_name");

            String img = rs.getString("image");
            if(img != null && !img.isEmpty()){
                imagePath = request.getContextPath() + "/" + img; // Use the path exactly as stored in DB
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
<title>Student Profile</title>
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
.profile-img {width:150px; height:150px; object-fit:cover; border-radius:50%; border:3px solid #4b4ac7; margin-bottom:15px;}
</style>
</head>
<body>

<div class="sidebar">
    <h4>Student Panel</h4>
    <a href="studentDashboard.jsp"><i class="fas fa-home me-2"></i>Dashboard</a>
    <a href="studentProfile.jsp" class="active"><i class="fas fa-user me-2"></i>Profile</a>
    <a href="studentAttendance.jsp"><i class="fas fa-clipboard-list me-2"></i>Attendance</a>
    <a href="studentMaterials.jsp"><i class="fas fa-book-open me-2"></i>Study Materials</a>
    <a href="studentHomework.jsp"><i class="fas fa-book me-2"></i>Homework</a>
    <a href="studentScheduledExam.jsp"><i class="fas fa-calendar-check me-2"></i>Scheduled Exams</a>
    <a href="studentMarks.jsp"><i class="fas fa-pen me-2"></i>Marks</a>
    <a href="studentCircular.jsp"><i class="fas fa-bullhorn me-2"></i>Circulars</a>
    <a href="studentEvents.jsp"><i class="fas fa-calendar-alt me-2"></i>Events & Holidays</a>
    <a href="studentLogin.jsp"><i class="fas fa-sign-out-alt me-2"></i>Logout</a>
</div>

<div class="main-content">
<h2 class="dashboard-title"><i class="fas fa-user me-2"></i>My Profile</h2>

<% if(!msg.isEmpty()) { %>
    <div class="msg"><%= msg %></div>
<% } %>


<div class="card mb-4">
  
    <table class="table table-bordered">
        <img src="<%= imagePath %>" alt="Profile Image" class="profile-img" style="display:block; margin:0 auto;">

        <tr><th>Name</th><td><%= studentName %></td></tr>
        <tr><th>Email</th><td><%= email %></td></tr>
        <tr><th>Date of Birth</th><td><%= dob %></td></tr>
        <tr><th>Phone</th><td><%= phone %></td></tr>
        <tr><th>Address</th><td><%= address %></td></tr>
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

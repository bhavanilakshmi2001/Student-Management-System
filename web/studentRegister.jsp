<%@ page import="java.sql.*, com.utils.DBConnection" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Student Registration - Student Management</title>
<link href="css/bootstrap.min.css" rel="stylesheet">
<link href="css/all.min.css" rel="stylesheet">
<script src="js/bootstrap.bundle.min.js"></script>
<style>
body {
    font-family:'Poppins',sans-serif;
    background: linear-gradient(to right,#f8f9fa,#e9f2ff);
}
nav { background-color:#4b4ac7; }
nav a { color:white; font-weight:500; transition:0.3s; }
nav a:hover { color:#ffd600; }
.register-card {
    max-width: 600px;
    margin: 40px auto;
    background: #fff;
    border-radius: 12px;
    padding: 30px;
    box-shadow: 0 0 15px rgba(0,0,0,0.1);
}
.register-card h3 {
    text-align:center;
    color:#4b4ac7;
    font-weight:700;
    margin-bottom:25px;
}
.btn-custom {
    background:#4b4ac7;
    color:white;
}
.btn-custom:hover {
    background:#3b3ab0;
}
</style>
</head>
<body>

<!-- Navbar -->
<nav class="navbar navbar-expand-lg navbar-dark px-5">
    <a class="navbar-brand fw-bold" href="#">StudentMS</a>
</nav>

<div class="register-card">
    <h3><i class="fas fa-user-plus me-2"></i>Student Registration</h3>
    <form method="post" action="StudentRegisterServlet" enctype="multipart/form-data">
        <div class="row">
            <div class="col-md-6 mb-3">
                <label>Name</label>
                <input type="text" name="name" class="form-control" required>
            </div>
            <div class="col-md-6 mb-3">
                <label>Email</label>
                <input type="email" name="email" class="form-control" required>
            </div>
        </div>

        <div class="row">
            <div class="col-md-6 mb-3">
                <label>Password</label>
                <input type="password" name="password" class="form-control" required>
            </div>
            <div class="col-md-6 mb-3">
                <label>Phone</label>
                <input type="text" name="phone" class="form-control" required>
            </div>
        </div>

        <div class="mb-3">
            <label>Address</label>
            <textarea name="address" class="form-control" rows="2"></textarea>
        </div>

        <div class="row">
            <div class="col-md-6 mb-3">
                <label>Date of Birth</label>
                <input type="date" name="dob" class="form-control" required>
            </div>
            <div class="col-md-6 mb-3">
                <label>Profile Image</label>
                <input type="file" name="profile_image" class="form-control" accept="image/*">
            </div>
        </div>

        <div class="row">
            <div class="col-md-6 mb-3">
                <label>Class</label>
                <select name="class_id" class="form-select" required>
                    <option value="">Select Class</option>
                    <%
                        try(Connection con = DBConnection.getConnection()){
                            Statement st = con.createStatement();
                            ResultSet rs = st.executeQuery("SELECT * FROM class ORDER BY name");
                            while(rs.next()){
                    %>
                        <option value="<%= rs.getInt("id") %>"><%= rs.getString("name") %></option>
                    <%
                            }
                        } catch(Exception e){ e.printStackTrace(); }
                    %>
                </select>
            </div>
            <div class="col-md-6 mb-3">
                <label>Section</label>
                <select name="section_id" class="form-select" required>
                    <option value="">Select Section</option>
                    <%
                        try(Connection con = DBConnection.getConnection()){
                            Statement st = con.createStatement();
                            ResultSet rs = st.executeQuery("SELECT * FROM section ORDER BY name");
                            while(rs.next()){
                    %>
                        <option value="<%= rs.getInt("id") %>"><%= rs.getString("name") %></option>
                    <%
                            }
                        } catch(Exception e){ e.printStackTrace(); }
                    %>
                </select>
            </div>
        </div>

        <button type="submit" class="btn btn-custom w-100 mt-3">
            <i class="fas fa-user-plus me-2"></i>Register
        </button>
        <p class="text-center mt-3">
          Already have an account?  <a href="studentLogin.jsp" style="text-decoration:none;"> Login</a>
        </p>
        <p class="mt-3 text-center"><a href="index.html" style="text-decoration:none;">Back to Home</a></p>
    </form>
</div>

</body>
</html>

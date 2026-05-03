<%@ page import="java.sql.*, com.utils.DBConnection" %>
<%@ page session="true" %>
<%
    String msg = "";
    if(request.getParameter("login") != null){
        String email = request.getParameter("email");
        String password = request.getParameter("password");

        try(Connection con = DBConnection.getConnection()){
            PreparedStatement ps = con.prepareStatement("SELECT * FROM student WHERE email=? AND password=? And status='approve'");
            ps.setString(1, email);
            ps.setString(2, password);
            ResultSet rs = ps.executeQuery();
            if(rs.next()){
                session.setAttribute("studentId", rs.getInt("id"));
                session.setAttribute("studentName", rs.getString("name"));
                response.sendRedirect("studentDashboard.jsp");
            } else {
                msg = "Invalid email or password!";
            }
        } catch(Exception e){ e.printStackTrace(); }
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Student Login - Student Management</title>
    <link href="css/bootstrap.min.css" rel="stylesheet">
    <link href="css/all.min.css" rel="stylesheet">
    <script src="js/bootstrap.bundle.min.js"></script>

    <style>
        body {
            font-family:'Poppins',sans-serif;
            background: linear-gradient(to right,#f8f9fa,#e9f2ff);
            height:100vh;
        }
        .login-card {
            max-width: 400px;
            margin: 100px auto;
            padding: 30px;
            border-radius: 12px;
            box-shadow: 0 0 15px rgba(0,0,0,0.1);
            background-color: #fff;
        }
        .login-card h3 {
            color: #4b4ac7;
            font-weight: 700;
            margin-bottom: 25px;
            text-align: center;
        }
        .btn-custom {
            background-color: #4b4ac7;
            color: white;
        }
        .btn-custom:hover {
            background-color: #3b3ab0;
        }
           nav {
            background-color:#4b4ac7;
        }
        nav a {
            color:white;
            font-weight:500;
            transition:0.3s;
        }
        nav a:hover, nav a.active {
            color:#ffd600;
        }
    </style>

    <script>
        function showAlert(message){
            if(message !== ""){
                alert(message);
            }
        }
    </script>
</head>
<body onload="showAlert('<%= msg %>')">
  <!-- Navbar -->
    <nav class="navbar navbar-expand-lg navbar-dark px-5">
        <a class="navbar-brand fw-bold" href="#">StudentMS</a>
        <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navMenu">
            <span class="navbar-toggler-icon"></span>
        </button>
     
    </nav>
    <div class="login-card">
        <h3><i class="fas fa-user-graduate me-2"></i>Student Login</h3>
        <form method="post">
            <div class="mb-3">
                <label>Email</label>
                <input type="email" name="email" class="form-control" placeholder="Enter email" required>
            </div>
            <div class="mb-3">
                <label>Password</label>
                <input type="password" name="password" class="form-control" placeholder="Enter password" required>
            </div>
            <button type="submit" name="login" class="btn btn-custom w-100"><i class="fas fa-sign-in-alt me-2"></i>Login</button>
        </form>
         <p class="mt-3 text-center">Don't have an account? <a href="studentRegister.jsp" style="text-decoration:none;">Register here</a></p>
        <p class="mt-3 text-center"><a href="index.html" style="text-decoration:none;">Back to Home</a></p>
    </div>

</body>
</html>

<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Login | StudentMS</title>

    <!-- Offline Bootstrap & Font Awesome -->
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
</head>
<body>
  <!-- Navbar -->
    <nav class="navbar navbar-expand-lg navbar-dark px-5">
        <a class="navbar-brand fw-bold" href="#">StudentMS</a>
        <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navMenu">
            <span class="navbar-toggler-icon"></span>
        </button>
       
    </nav>
    <div class="login-card">
      
        <h3>   <i class="fas fa-user-shield"></i>Admin Login</h3>
        <form id="adminLoginForm" onsubmit="return validateAdminLogin()">
            <div class="mb-3">
                <input type="text" id="username" class="form-control" placeholder="Enter Username" required>
            </div>
            <div class="mb-3">
                <input type="password" id="password" class="form-control" placeholder="Enter Password" required>
            </div>
            <button type="submit" name="login" class="btn btn-custom w-100"><i class="fas fa-sign-in-alt me-2"></i>Login</button>
        </form>
       <p class="mt-3 text-center"><a href="index.html" style="text-decoration:none;">Back to Home</a></p>
    </div>

    <script>
        function validateAdminLogin() {
            const username = document.getElementById("username").value.trim();
            const password = document.getElementById("password").value.trim();

            if (username === "admin" && password === "admin") {
                alert("Login Successful! Welcome Admin.");
                window.location.href = "adminDashboard.jsp"; // Redirect after success
                return false; // prevent form submission
            } else {
                alert("Invalid Username or Password! Try again.");
                return false;
            }
        }
    </script>
</body>
</html>

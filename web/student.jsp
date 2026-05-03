<%@ page import="java.sql.*, com.utils.DBConnection" %>
<%@ page session="true" %>
<%@ page import="java.sql.*, com.utils.DBConnection" %>
<%@ page session="true" %>
<%
    String approveId = request.getParameter("approveId");
    String rejectId = request.getParameter("rejectId");

    if(approveId != null){
        try(Connection con = DBConnection.getConnection()){
            PreparedStatement ps = con.prepareStatement("UPDATE student SET status='approve' WHERE id=?");
            ps.setInt(1, Integer.parseInt(approveId));
            ps.executeUpdate();
            response.sendRedirect("student.jsp"); // refresh page after update
        } catch(Exception e){ e.printStackTrace(); }
    }

    if(rejectId != null){
        try(Connection con = DBConnection.getConnection()){
            PreparedStatement ps = con.prepareStatement("UPDATE student SET status='reject' WHERE id=?");
            ps.setInt(1, Integer.parseInt(rejectId));
            ps.executeUpdate();
            response.sendRedirect("student.jsp"); // refresh page after update
        } catch(Exception e){ e.printStackTrace(); }
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Student Approvals - Admin Panel</title>

<!-- Bootstrap & Font Awesome -->
<link href="css/bootstrap.min.css" rel="stylesheet">
<link href="css/all.min.css" rel="stylesheet">
<script src="js/bootstrap.bundle.min.js"></script>

<style>
body {
  font-family: 'Poppins', sans-serif;
  background-color: #f8f9fc;
  color: #333;
  margin: 0;
}

        /* Sidebar */
        .sidebar {
            width: 250px;
            height: 100vh;
            background-color: #4b4ac7;
            color: white;
            position: fixed;
            top: 0;
            left: 0;
            padding-top: 20px;
            overflow-y: auto;  /* Make sidebar scrollable */
            overflow-x: hidden;
        }

        .sidebar h4 {
            text-align: center;
            color: #fff;
            font-weight: bold;
            margin-bottom: 20px;
        }

        .sidebar a {
            color: #ddd;
            display: block;
            padding: 12px 20px;
            text-decoration: none;
            font-size: 15px;
            transition: 0.3s;
        }

        .sidebar a:hover,
        .sidebar a.active {
            background-color: #fff;
            color: #4b4ac7;
            font-weight: 600;
            border-radius: 8px;
            margin: 5px 15px;
        }

        .sidebar::-webkit-scrollbar {
            width: 6px;
        }

        .sidebar::-webkit-scrollbar-thumb {
            background-color: rgba(255,255,255,0.3);
            border-radius: 3px;
        }
.main-content {
  margin-left: 250px;
  padding: 30px;
}
.dashboard-title {
  font-weight: 700;
  color: #4b4ac7;
  margin-bottom: 30px;
}
.card {
  border: none;
  border-radius: 12px;
  box-shadow: 0 0 10px rgba(0, 0, 0, 0.08);
  padding: 20px;
}
.table thead {
  background-color: #4b4ac7;
  color: white;
}
img.profile-img {
  width:40px; 
  height:40px; 
  border-radius:50%; 
  object-fit:cover;
}
.status-pending { color: #ff9800; font-weight: 600; }
.status-approved { color: #4caf50; font-weight: 600; }
.status-rejected { color: #f44336; font-weight: 600; }
.btn-custom { background-color: #4b4ac7; color:white; }
.btn-custom:hover { background-color: #3b3ab0; }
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
    <a href="adminMarksOverview.jsp" ><i class="fas fa-pen me-2"></i>Marks Overview</a>
    <a href="adminAttendance.jsp"><i class="fas fa-clipboard-list me-2"></i>Attendance</a>
    <a href="adminChart.jsp"><i class="fas fa-chart-bar me-2"></i>Charts</a>
    <a href="LogoutServlet"><i class="fas fa-sign-out-alt me-2"></i>Logout</a>
</div>

<!-- Main Content -->
<div class="main-content">
    <h2 class="dashboard-title"><i class="fas fa-user-graduate me-2"></i>Student Approvals</h2>

    <div class="card">
        <table class="table table-bordered text-center align-middle">
            <thead>
                <tr>
                    <th>ID</th>
                    <th>Profile</th>
                    <th>Name</th>
                    <th>Email</th>
                    <th>Class</th>
                    <th>Section</th>
                    <th>DOB</th>
                    <th>Phone</th>
                    <th>Status</th>
                    <th>Action</th>
                </tr>
            </thead>
            <tbody>
            <%
                try (Connection con = DBConnection.getConnection()) {
                    Statement st = con.createStatement();
                    ResultSet rs = st.executeQuery(
                        "SELECT s.id, s.name, s.email, s.dob, s.phone, s.status, s.image, " +
                        "c.name AS class_name, sec.name AS section_name " +
                        "FROM student s " +
                        "LEFT JOIN class c ON s.class_id = c.id " +
                        "LEFT JOIN section sec ON s.section_id = sec.id " +
                        "ORDER BY s.id DESC"
                    );
                    while (rs.next()) {
                        String status = rs.getString("status");
                        String statusClass =
                            status.equalsIgnoreCase("approve") ? "status-approved"
                            : status.equalsIgnoreCase("reject") ? "status-rejected"
                            : "status-pending";
                        String statusDisplay =
                            status.equalsIgnoreCase("approve") ? "Approved"
                            : status.equalsIgnoreCase("reject") ? "Rejected"
                            : "Pending";
                        String imagePath = rs.getString("image");
                        if(imagePath == null || imagePath.isEmpty()){
                            imagePath = "images/default-user.png"; // default image
                        }
            %>
                <tr>
                    <td><%= rs.getInt("id") %></td>
                    <td><img src="<%= imagePath %>" alt="Profile" class="profile-img"></td>
                    <td><%= rs.getString("name") %></td>
                    <td><%= rs.getString("email") %></td>
                    <td><%= rs.getString("class_name") %></td>
                    <td><%= rs.getString("section_name") %></td>
                    <td><%= rs.getDate("dob") %></td>
                    <td><%= rs.getString("phone") %></td>
                    <td class="<%= statusClass %>"><%= statusDisplay %></td>
                    <td>
                        <% if(status.equalsIgnoreCase("pending")) { %>
                            <a href="student.jsp?approveId=<%= rs.getInt("id") %>" class="btn btn-sm btn-success">
                                <i class="fas fa-check"></i> Approve
                            </a>
                            <a href="student.jsp?rejectId=<%= rs.getInt("id") %>" class="btn btn-sm btn-danger">
                                <i class="fas fa-times"></i> Reject
                            </a>
                        <% } else { %>
                            <span class="text-muted">-</span>
                        <% } %>
                    </td>
                </tr>
            <%
                    }
                } catch (Exception e) { e.printStackTrace(); }
            %>
            </tbody>
        </table>
    </div>
</div>

</body>
</html>

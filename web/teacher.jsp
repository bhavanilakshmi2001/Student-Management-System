<%@ page import="java.sql.*, com.utils.DBConnection" %>
<%@ page session="true" %>

<%
    // Handle Approve / Reject actions
    String approveId = request.getParameter("approveId");
    String rejectId = request.getParameter("rejectId");

    try (Connection con = DBConnection.getConnection()) {
        if (approveId != null) {
            PreparedStatement ps = con.prepareStatement("UPDATE teacher SET status='approve' WHERE id=?");
            ps.setInt(1, Integer.parseInt(approveId));
            ps.executeUpdate();
        } else if (rejectId != null) {
            PreparedStatement ps = con.prepareStatement("UPDATE teacher SET status='reject' WHERE id=?");
            ps.setInt(1, Integer.parseInt(rejectId));
            ps.executeUpdate();
        }
    } catch (Exception e) {
        e.printStackTrace();
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Manage Teachers</title>

<link href="css/bootstrap.min.css" rel="stylesheet">
<link href="css/all.min.css" rel="stylesheet">
<script src="js/bootstrap.bundle.min.js"></script>

<style>
body {font-family:'Poppins',sans-serif;background-color:#f8f9fc;margin:0;}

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
.main-content{margin-left:250px;padding:30px;}
.dashboard-title{color:#4b4ac7;font-weight:700;margin-bottom:30px;}
.card{border:none;border-radius:12px;box-shadow:0 0 10px rgba(0,0,0,0.08);}
.table thead{background:#4b4ac7;color:white;}
.btn-custom{background:#4b4ac7;color:white;}
.btn-custom:hover{background:#3b3ab0;}
.teacher-img{width:50px;height:50px;border-radius:50%;object-fit:cover;border:2px solid #4b4ac7;}
.teacher-name{display:flex;align-items:center;gap:10px;justify-content:center;}
.status-pending{color:#ff9800;font-weight:600;}
.status-approved{color:#4caf50;font-weight:600;}
</style>
</head>
<body>

<!-- Sidebar -->
<div class="sidebar">
    <h4>Admin Panel</h4>
    <a href="adminDashboard.jsp" ><i class="fas fa-home me-2"></i>Dashboard</a>
    <a href="student.jsp"><i class="fas fa-user-graduate me-2"></i>Students</a>
    <a href="teacher.jsp" class="active"><i class="fas fa-chalkboard-teacher me-2"></i>Teachers</a>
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

<div class="main-content">
    <h2 class="dashboard-title"><i class="fas fa-chalkboard-teacher me-2"></i>Manage Teachers</h2>

    <!-- Unified Teacher Table -->
    <div class="card p-3">
        <table class="table table-bordered text-center align-middle">
            <thead>
                <tr>
                    <th>ID</th>
                    <th>Profile</th>
                    <th>Email</th>
                    <th>Status</th>
                    <th>Class - Section</th>
                    <th>Actions</th>
                </tr>
            </thead>
            <tbody>
            <%
                try (Connection con = DBConnection.getConnection()) {
                    Statement st = con.createStatement();
                    ResultSet rs = st.executeQuery(
                        "SELECT t.id, t.name, t.email, t.status, t.image, " +
                        "c.name AS class_name, s.name AS section_name " +
                        "FROM teacher t " +
                        "LEFT JOIN class c ON t.class_id = c.id " +
                        "LEFT JOIN section s ON t.section_id = s.id " +
                        "ORDER BY t.id DESC"
                    );
                    while (rs.next()) {
                        String imgPath = rs.getString("image");
                        if (imgPath == null || imgPath.trim().equals("")) {
                            imgPath = "images/default-avatar.png";
                        }

                        String status = rs.getString("status");
                        String statusClass = status.equalsIgnoreCase("Approved") ? "status-approved" : "status-pending";
            %>
                <tr>
                    <td><%= rs.getInt("id") %></td>
                    <td class="teacher-name">
                        <img src="<%= imgPath %>" class="teacher-img" alt="Profile">
                        <span><%= rs.getString("name") %></span>
                    </td>
                    <td><%= rs.getString("email") %></td>
                    <td class="<%= statusClass %>"><%= status %></td>
                    <td><%= rs.getString("class_name") != null ? rs.getString("class_name") : "-" %> 
                        - <%= rs.getString("section_name") != null ? rs.getString("section_name") : "-" %></td>
                    <td>
                        <% if ("Pending".equalsIgnoreCase(status)) { %>
                            <a href="teacher.jsp?approveId=<%= rs.getInt("id") %>" 
                               class="btn btn-success btn-sm">
                                <i class="fas fa-check"></i> Approve
                            </a>
                            <a href="teacher.jsp?rejectId=<%= rs.getInt("id") %>" 
                               class="btn btn-danger btn-sm" 
                               onclick="return confirm('Reject this teacher?');">
                                <i class="fas fa-times"></i> Reject
                            </a>
                        <% } else { %>
                            <span class="text-success fw-bold">-</span>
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

<%@ page import="java.sql.*, com.utils.DBConnection" %>
<%@ page session="true" %>
<%
    Integer studentId = (Integer) session.getAttribute("studentId");
    String studentName = (String) session.getAttribute("studentName");

    if(studentId == null){
        response.sendRedirect("studentLogin.jsp");
        return;
    }

    String selectedDate = request.getParameter("date");
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>My Attendance</title>
<link href="css/bootstrap.min.css" rel="stylesheet">
<link href="css/all.min.css" rel="stylesheet">
<script src="js/bootstrap.bundle.min.js"></script>
<style>
body {
    font-family:'Poppins',sans-serif;
    background:#f8f9fc;
    margin:0;
    color:#333;
}
.sidebar {
    width:250px;
    height:100vh;
    background-color:#4b4ac7;
    color:white;
    position:fixed;
    top:0;
    left:0;
    padding-top:20px;
}
.sidebar h4 {
    text-align:center;
    color:#fff;
    font-weight:bold;
    margin-bottom:30px;
}
.sidebar a {
    color:#ddd;
    display:block;
    padding:12px 20px;
    text-decoration:none;
    font-size:15px;
    transition:0.3s;
}
.sidebar a:hover,
.sidebar a.active {
    background-color:#fff;
    color:#4b4ac7;
    border-radius:8px;
    margin:5px 15px;
}
.main-content {
    margin-left:250px;
    padding:30px;
}
.dashboard-title {
    font-weight:700;
    color:#4b4ac7;
    margin-bottom:30px;
}
.card {
    border:none;
    border-radius:12px;
    box-shadow:0 0 10px rgba(0,0,0,0.08);
    padding:20px;
    margin-bottom:20px;
}
.card:hover {
    transform:translateY(-5px);
    box-shadow:0 6px 18px rgba(0,0,0,0.1);
}
.btn-custom {
    background-color:#4b4ac7;
    color:white;
}
.btn-custom:hover {
    background-color:#3b3ab0;
}
.table thead {
    background-color:#4b4ac7;
    color:white;
}
</style>
</head>
<body>

<div class="sidebar">
    <h4>Student Panel</h4>
    <a href="studentDashboard.jsp"><i class="fas fa-home me-2"></i>Dashboard</a>
    <a href="studentProfile.jsp"><i class="fas fa-user me-2"></i>Profile</a>
    <a href="studentAttendance.jsp" class="active"><i class="fas fa-clipboard-list me-2"></i>Attendance</a>
    <a href="studentMaterials.jsp"><i class="fas fa-book-open me-2"></i>Study Materials</a>
    <a href="studentHomework.jsp" ><i class="fas fa-book me-2"></i>Homework</a>
    <a href="studentScheduledExam.jsp"><i class="fas fa-calendar-check me-2"></i>Scheduled Exams</a>
    <a href="studentMarks.jsp"><i class="fas fa-pen me-2"></i>Marks</a>
    <a href="studentCircular.jsp"><i class="fas fa-bullhorn me-2"></i>Circulars</a>
    <a href="studentEvents.jsp"><i class="fas fa-calendar-alt me-2"></i>Events & Holidays</a>
    <a href="studentLogin.jsp"><i class="fas fa-sign-out-alt me-2"></i>Logout</a>
</div>

<!-- Main Content -->
<div class="main-content">
    <h2 class="dashboard-title"><i class="fas fa-clipboard-list me-2"></i>My Attendance</h2>

    <!-- Date Filter -->
    <div class="card p-3 mb-4">
        <form method="get" class="row g-3 align-items-end">
            <div class="col-md-4">
                <label class="form-label">Select Date</label>
                <input type="date" name="date" class="form-control" value="<%= selectedDate != null ? selectedDate : "" %>" required>
            </div>
            <div class="col-md-4">
                <button type="submit" class="btn btn-custom w-100"><i class="fas fa-search me-2"></i>View Attendance</button>
            </div>
        </form>
    </div>

    <!-- Attendance Table -->
    <div class="card p-3">
        <table class="table table-bordered text-center align-middle">
            <thead>
                <tr>
                  
                    <th>Status</th>
                    <th>Teacher</th>
                    <th>Date</th>
                </tr>
            </thead>
            <tbody>
            <%
                if(selectedDate != null){
                    try(Connection con = DBConnection.getConnection()){
                        String sql = "SELECT s.name AS subject_name, a.status, a.attendance_date, t.name AS teacher_name " +
                                     "FROM attendance a " +
                                     "JOIN subject s ON a.subject_id = s.id " +
                                     "LEFT JOIN teacher t ON t.class_id = s.class_id " +
                                     "WHERE a.student_id = ? AND a.attendance_date = ?";
                        PreparedStatement ps = con.prepareStatement(sql);
                        ps.setInt(1, studentId);
                        ps.setString(2, selectedDate);
                        ResultSet rs = ps.executeQuery();
                        boolean hasData = false;
                        while(rs.next()){
                            hasData = true;
            %>
                <tr>
                
                    <td>
                        <% String status = rs.getString("status"); %>
                        <span class="<%= status.equalsIgnoreCase("present") ? "text-success fw-bold" : "text-danger fw-bold" %>">
                            <%= status.equalsIgnoreCase("present") ? "Present" : "Absent" %>
                        </span>
                    </td>
                    <td><%= rs.getString("teacher_name") != null ? rs.getString("teacher_name") : "-" %></td>
                    <td><%= rs.getDate("attendance_date") %></td>
                </tr>
            <%
                        }
                        if(!hasData){
            %>
                <tr>
                    <td colspan="4">No attendance records found for this date.</td>
                </tr>
            <%
                        }
                    } catch (Exception e) {
                        e.printStackTrace();
            %>
                <tr>
                    <td colspan="4" class="text-danger">Error loading attendance data.</td>
                </tr>
            <%
                    }
                } else {
            %>
                <tr>
                    <td colspan="4">Please select a date to view attendance.</td>
                </tr>
            <%
                }
            %>
            </tbody>
        </table>
    </div>

</div>

</body>
</html>

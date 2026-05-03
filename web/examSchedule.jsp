<%@ page import="java.sql.*, com.utils.DBConnection" %>
<%@ page session="true" %>
<%
    // Handle Delete
    String deleteId = request.getParameter("deleteId");
    if(deleteId != null){
        try(Connection con = DBConnection.getConnection()){
            PreparedStatement ps = con.prepareStatement("DELETE FROM exam_schedule WHERE id=?");
            ps.setInt(1, Integer.parseInt(deleteId));
            ps.executeUpdate();
        } catch(Exception e){ e.printStackTrace(); }
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Exam Schedule - Admin Panel</title>
<link href="css/bootstrap.min.css" rel="stylesheet">
<link href="css/all.min.css" rel="stylesheet">
<script src="js/bootstrap.bundle.min.js"></script>

<style>
body {font-family:'Poppins', sans-serif; background:#f8f9fc; margin:0;}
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
.main-content {margin-left:250px; padding:30px;}
.dashboard-title {color:#4b4ac7; font-weight:700; margin-bottom:30px;}
.card {border:none; border-radius:12px; box-shadow:0 0 10px rgba(0,0,0,0.08);}
.btn-custom{background:#4b4ac7; color:white;}
.btn-custom:hover{background:#3b3ab0;}
.table thead{background:#4b4ac7; color:white;}
</style>
</head>
<body>


<!-- Sidebar -->
<div class="sidebar">
    <h4>Admin Panel</h4>
    <a href="adminDashboard.jsp" ><i class="fas fa-home me-2"></i>Dashboard</a>
    <a href="student.jsp"><i class="fas fa-user-graduate me-2"></i>Students</a>
    <a href="teacher.jsp"><i class="fas fa-chalkboard-teacher me-2"></i>Teachers</a>
    <a href="courses.jsp"><i class="fas fa-book me-2"></i>Classes</a>
    <a href="subjects.jsp"><i class="fas fa-book-open me-2"></i>Subjects</a>
    <a href="circular.jsp"><i class="fas fa-file-alt me-2"></i>Circulars</a>
    <a href="events.jsp"><i class="fas fa-calendar-alt me-2"></i>Events</a>
    <a href="examSchedule.jsp" class="active"><i class="fas fa-calendar-check me-2"></i>Exam Schedule</a>
    <a href="adminMarksOverview.jsp" ><i class="fas fa-pen me-2"></i>Marks Overview</a>
    <a href="adminAttendance.jsp"><i class="fas fa-clipboard-list me-2"></i>Attendance</a>
    <a href="adminChart.jsp"><i class="fas fa-chart-bar me-2"></i>Charts</a>
    <a href="LogoutServlet"><i class="fas fa-sign-out-alt me-2"></i>Logout</a>
</div>
<div class="main-content">
    <h2 class="dashboard-title"><i class="fas fa-calendar-alt me-2"></i>Exam Schedule</h2>

    <!-- Add Exam Button -->
    <div class="text-end mb-3">
        <button class="btn btn-custom" data-bs-toggle="modal" data-bs-target="#addExamModal">
            <i class="fas fa-plus me-2"></i>Add Exam
        </button>
    </div>

    <!-- Exam Table -->
    <div class="card p-3">
        <table class="table table-bordered text-center align-middle">
            <thead>
                <tr>
                    <th>ID</th>
                    <th>Class</th>
                    <th>Subject</th>
                    <th>Exam Date</th>
                    <th>Time</th>
                    <th>Exam Name</th>
                    <th>Actions</th>
                </tr>
            </thead>
            <tbody>
            <%
                try(Connection con = DBConnection.getConnection()){
                    Statement st = con.createStatement();
                    ResultSet rs = st.executeQuery(
                        "SELECT e.id, e.subject, e.exam_date, e.exam_time, e.exam_name, c.name AS class_name " +
                        "FROM exam_schedule e LEFT JOIN class c ON e.class_id=c.id ORDER BY e.exam_date DESC"
                    );
                    while(rs.next()){
            %>
                <tr>
                    <td><%= rs.getInt("id") %></td>
                    <td><%= rs.getString("class_name") %></td>
                    <td><%= rs.getString("subject") %></td>
                    <td><%= rs.getDate("exam_date") %></td>
                    <td><%= rs.getString("exam_time") %></td>
                    <td><%= rs.getString("exam_name") %></td>
                    <td>
                       
                        <a href="examSchedule.jsp?deleteId=<%= rs.getInt("id") %>" class="btn btn-sm btn-danger"
                           onclick="return confirm('Are you sure you want to delete this exam?');"><i class="fas fa-trash"></i></a>
                    </td>
                </tr>
            <%
                    }
                } catch(Exception e){ e.printStackTrace(); }
            %>
            </tbody>
        </table>
    </div>
</div>

<!-- Add Exam Modal -->
<div class="modal fade" id="addExamModal" tabindex="-1">
<div class="modal-dialog">
<div class="modal-content">
<form action="AddExamServlet" method="post">
    <div class="modal-header">
        <h5 class="modal-title">Add Exam Schedule</h5>
        <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
    </div>
    <div class="modal-body">
        <div class="mb-3">
            <label class="form-label">Select Class</label>
            <select name="class_id" class="form-select" required>
                <option value="">-- Select Class --</option>
                <%
                    try(Connection con = DBConnection.getConnection()){
                        Statement st = con.createStatement();
                        ResultSet rs = st.executeQuery("SELECT * FROM class");
                        while(rs.next()){
                %>
                <option value="<%= rs.getInt("id") %>"><%= rs.getString("name") %></option>
                <%
                        }
                    } catch(Exception e){ e.printStackTrace(); }
                %>
            </select>
        </div>

        <div class="mb-3">
            <label class="form-label">Subject</label>
            <input type="text" name="subject" class="form-control" required>
        </div>

        <div class="row mb-3">
            <div class="col-md-6">
                <label class="form-label">Exam Date</label>
                <input type="date" name="exam_date" class="form-control" required>
            </div>
            <div class="col-md-6">
                <label class="form-label">Exam Time</label>
                <input type="text" name="exam_time" class="form-control" placeholder="e.g., 10:00 AM - 1:00 PM" required>
            </div>
        </div>

        <div class="mb-3">
            <label class="form-label">Exam Name</label>
            <input type="text" name="exam_name" class="form-control" required>
        </div>
    </div>
    <div class="modal-footer">
        <button type="submit" class="btn btn-custom">Add Exam</button>
    </div>
</form>
</div>
</div>
</div>

</body>
</html>

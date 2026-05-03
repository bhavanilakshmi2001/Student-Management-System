<%@ page import="java.sql.*, com.utils.DBConnection" %>
<%@ page session="true" %>
<%
    // Optional session validation
    // if(session.getAttribute("adminUser") == null){
    //     response.sendRedirect("LogoutServlet");
    //     return;
    // }

    // Handle delete action
    String deleteId = request.getParameter("deleteId");
    if(deleteId != null) {
        try(Connection con = DBConnection.getConnection()) {
            PreparedStatement ps = con.prepareStatement("DELETE FROM subject WHERE id = ?");
            ps.setInt(1, Integer.parseInt(deleteId));
            ps.executeUpdate();
        } catch(Exception e) {
            e.printStackTrace();
        }
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Manage Subjects - Admin Panel</title>

<!-- Bootstrap & Font Awesome -->
<link href="css/bootstrap.min.css" rel="stylesheet">
<link href="css/all.min.css" rel="stylesheet">
<script src="js/bootstrap.bundle.min.js"></script>

<style>
body { font-family: 'Poppins', sans-serif; background-color: #f8f9fc; margin:0; }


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

.main-content { margin-left:250px; padding:30px; }
.dashboard-title { font-weight:700; color:#4b4ac7; margin-bottom:30px; }

.card { border:none; border-radius:12px; box-shadow:0 0 10px rgba(0,0,0,0.08); }
.table thead { background-color:#4b4ac7; color:white; }
.btn-custom { background-color:#4b4ac7; color:white; }
.btn-custom:hover { background-color:#3b3ab0; }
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
    <a href="subjects.jsp" class="active"><i class="fas fa-book-open me-2"></i>Subjects</a>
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
    <h2 class="dashboard-title"><i class="fas fa-book-open me-2"></i>Manage Subjects</h2>

    <!-- Add Subject Button -->
    <div class="text-end mb-3">
        <button class="btn btn-custom" data-bs-toggle="modal" data-bs-target="#addSubjectModal">
            <i class="fas fa-plus me-2"></i>Add New Subject
        </button>
    </div>

    <!-- Subjects Table -->
    <div class="card p-3">
        <table class="table table-bordered text-center align-middle">
            <thead>
                <tr>
                    <th>Class</th>
                    <th>Subjects</th>
                </tr>
            </thead>
            <tbody>
            <%
                try(Connection con = DBConnection.getConnection()) {
                    Statement st = con.createStatement();
                    ResultSet rsClasses = st.executeQuery("SELECT id, name FROM class");

                    while(rsClasses.next()) {
                        int classId = rsClasses.getInt("id");
                        String className = rsClasses.getString("name");

                        PreparedStatement psSubjects = con.prepareStatement("SELECT id, name FROM subject WHERE class_id=?");
                        psSubjects.setInt(1, classId);
                        ResultSet rsSubjects = psSubjects.executeQuery();
            %>
                <tr>
                    <td><%= className %></td>
                    <td>
                        <%
                            boolean first = true;
                            while(rsSubjects.next()) {
                                int subjectId = rsSubjects.getInt("id");
                                String subjectName = rsSubjects.getString("name");
                                if(!first) out.print(", ");
                                first = false;
                        %>
                        <span><%= subjectName %></span>
                        <a href="subjects.jsp?deleteId=<%= subjectId %>" class="btn btn-sm btn-danger" onclick="return confirm('Delete this subject?');">
                            <i class="fas fa-trash"></i>
                        </a>
                        <% } 
                            if(first) { out.print("No subjects added"); }
                        %>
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

<!-- Add Subject Modal -->
<div class="modal fade" id="addSubjectModal" tabindex="-1">
    <div class="modal-dialog">
        <div class="modal-content">
            <form action="AddSubjectServlet" method="post">
                <div class="modal-header">
                    <h5 class="modal-title">Add New Subject</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body">
                    <div class="mb-3">
                        <label class="form-label">Subject Name</label>
                        <input type="text" name="name" class="form-control" required>
                    </div>
                    <div class="mb-3">
                        <label class="form-label">Select Class</label>
                        <select name="class_id" class="form-select" required>
                            <option value="">-- Select Class --</option>
                            <%
                                try(Connection con = DBConnection.getConnection()) {
                                    Statement st = con.createStatement();
                                    ResultSet rs = st.executeQuery("SELECT id, name FROM class");
                                    while(rs.next()) {
                            %>
                            <option value="<%= rs.getInt("id") %>"><%= rs.getString("name") %></option>
                            <%
                                    }
                                } catch(Exception e) { e.printStackTrace(); }
                            %>
                        </select>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="submit" class="btn btn-custom">Add Subject</button>
                </div>
            </form>
        </div>
    </div>
</div>

</body>
</html>

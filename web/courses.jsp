<%@ page import="java.sql.*, com.utils.DBConnection" %>
<%@ page session="true" %>
<%
    // Optional: session validation
    // if(session.getAttribute("adminUser") == null){ response.sendRedirect("adminLogin.jsp"); return; }

    // Handle delete section
    String deleteId = request.getParameter("deleteId");
    if(deleteId != null){
        try(Connection con = DBConnection.getConnection()) {
            PreparedStatement ps = con.prepareStatement("DELETE FROM section WHERE id = ?");
            ps.setInt(1, Integer.parseInt(deleteId));
            ps.executeUpdate();
        } catch(Exception e){ e.printStackTrace(); }
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Manage Classes & Sections</title>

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

/* Main Content */
.main-content { margin-left:250px; padding:30px; }
.dashboard-title { font-weight:700; color:#4b4ac7; margin-bottom:30px; }

/* Cards / Table */
.card { border:none; border-radius:12px; box-shadow:0 0 10px rgba(0,0,0,0.08); transition:0.3s; }
.card:hover { transform:translateY(-5px); box-shadow:0 6px 18px rgba(0,0,0,0.1); }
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
    <a href="courses.jsp" class="active"><i class="fas fa-book me-2"></i>Classes</a>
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
    <h2 class="dashboard-title"><i class="fas fa-book me-2"></i>Manage Classes & Sections</h2>

    <!-- Add Section Button -->
    <div class="text-end mb-3">
        <button class="btn btn-custom" data-bs-toggle="modal" data-bs-target="#addSectionModal">
            <i class="fas fa-plus me-2"></i>Add Class / Section
        </button>
    </div>

    <!-- Classes & Sections Table -->
    <div class="card p-3">
        <table class="table table-bordered text-center align-middle">
            <thead>
                <tr>
                    <th>Class ID</th>
                    <th>Class Name</th>
                    <th>Sections & Actions</th>
                </tr>
            </thead>
            <tbody>
            <%
                try(Connection con = DBConnection.getConnection()) {
                    Statement st = con.createStatement();
                    ResultSet rsClasses = st.executeQuery("SELECT * FROM class");
                    while(rsClasses.next()) {
                        int classId = rsClasses.getInt("id");
                        String className = rsClasses.getString("name");

                        PreparedStatement ps = con.prepareStatement("SELECT * FROM section WHERE class_id=?");
                        ps.setInt(1, classId);
                        ResultSet rsSections = ps.executeQuery();

                        StringBuilder sectionsHTML = new StringBuilder();
                        while(rsSections.next()) {
                            sectionsHTML.append(rsSections.getString("name"))
                                        .append(" <a href='courses.jsp?deleteId=")
                                        .append(rsSections.getInt("id"))
                                        .append("' class='btn btn-sm btn-danger' onclick=\"return confirm('Delete this section?');\">")
                                        .append("<i class='fas fa-trash'></i></a><br>");
                        }
            %>
                <tr>
                    <td><%= classId %></td>
                    <td><%= className %></td>
                    <td><%= sectionsHTML.toString() %></td>
                </tr>
            <%
                    }
                } catch(Exception e){ e.printStackTrace(); }
            %>
            </tbody>
        </table>
    </div>
</div>

<!-- Add Class & Section Modal -->
<div class="modal fade" id="addSectionModal" tabindex="-1">
    <div class="modal-dialog">
        <div class="modal-content">
            <form action="AddSectionServlet" method="post">
                <div class="modal-header">
                    <h5 class="modal-title">Add New Class & Section</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body">

                    <!-- Option 1: Select Existing Class -->
                    <div class="mb-3">
                        <label>Select Existing Class</label>
                        <select name="class_id" class="form-select">
                            <option value="">-- Select Class --</option>
                            <%
                                try(Connection con = DBConnection.getConnection()) {
                                    Statement st = con.createStatement();
                                    ResultSet rs = st.executeQuery("SELECT * FROM class");
                                    while(rs.next()) {
                            %>
                            <option value="<%= rs.getInt("id") %>"><%= rs.getString("name") %></option>
                            <%
                                    }
                                } catch(Exception e) { e.printStackTrace(); }
                            %>
                        </select>
                        <small class="text-muted">Or add a new class below</small>
                    </div>

                    <!-- Option 2: Add New Class -->
                    <div class="mb-3">
                        <label>Or Add New Class</label>
                        <input type="text" name="new_class_name" class="form-control" placeholder="Enter class name">
                    </div>

                    <!-- Section Name -->
                    <div class="mb-3">
                        <label>Section Name</label>
                        <input type="text" name="section_name" class="form-control" required>
                    </div>

                </div>
                <div class="modal-footer">
                    <button type="submit" class="btn btn-custom">Add Section</button>
                </div>
            </form>
        </div>
    </div>
</div>

</body>
</html>

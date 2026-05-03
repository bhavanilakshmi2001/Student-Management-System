<%@ page import="java.sql.*, com.utils.DBConnection" %>
<%@ page session="true" %>
<%
    // Handle Add Event
    if(request.getParameter("addEvent") != null){
        String title = request.getParameter("title");
        String description = request.getParameter("description");
        String type = request.getParameter("type");
        String eventDate = request.getParameter("event_date");
        try(Connection con = DBConnection.getConnection()){
            PreparedStatement ps = con.prepareStatement("INSERT INTO events(title, description, event_date, type) VALUES(?,?,?,?)");
            ps.setString(1, title);
            ps.setString(2, description);
            ps.setDate(3, java.sql.Date.valueOf(eventDate));
            ps.setString(4, type);
            ps.executeUpdate();
            out.println("<script>alert('Event added successfully'); window.location='events.jsp';</script>");
        } catch(Exception e){ e.printStackTrace(); }
    }

    // Handle Delete Event
    if(request.getParameter("deleteId") != null){
        int deleteId = Integer.parseInt(request.getParameter("deleteId"));
        try(Connection con = DBConnection.getConnection()){
            PreparedStatement ps = con.prepareStatement("DELETE FROM events WHERE id=?");
            ps.setInt(1, deleteId);
            ps.executeUpdate();
            out.println("<script>alert('Event deleted successfully'); window.location='events.jsp';</script>");
        } catch(Exception e){ e.printStackTrace(); }
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Manage Events</title>

    <!-- Offline Bootstrap & Font Awesome -->
    <link href="css/bootstrap.min.css" rel="stylesheet">
    <link href="css/all.min.css" rel="stylesheet">
    <script src="js/bootstrap.bundle.min.js"></script>

    <style>
        body {font-family:'Poppins',sans-serif; background-color:#f8f9fc; margin:0; color:#333;}
      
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
        .main-content{margin-left:250px; padding:30px;}
        .dashboard-title{font-weight:700; color:#4b4ac7; margin-bottom:30px;}
        .card{border:none; border-radius:12px; box-shadow:0 0 10px rgba(0,0,0,0.08);}
        footer{text-align:center; padding:15px; color:#777; border-top:1px solid #ddd; margin-top:30px;}
        .btn-custom{background-color:#4b4ac7; color:white;}
        .btn-custom:hover{background-color:#3b3ab0;}
        .table thead{background-color:#4b4ac7;color:white;}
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
    <a href="events.jsp" class="active"><i class="fas fa-calendar-alt me-2"></i>Events</a>
    <a href="examSchedule.jsp"><i class="fas fa-calendar-check me-2"></i>Exam Schedule</a>
    <a href="adminMarksOverview.jsp" ><i class="fas fa-pen me-2"></i>Marks Overview</a>
    <a href="adminAttendance.jsp"><i class="fas fa-clipboard-list me-2"></i>Attendance</a>
    <a href="adminChart.jsp"><i class="fas fa-chart-bar me-2"></i>Charts</a>
    <a href="LogoutServlet"><i class="fas fa-sign-out-alt me-2"></i>Logout</a>
</div>

    <!-- Main Content -->
    <div class="main-content">
        <h2 class="dashboard-title"><i class="fas fa-calendar-alt me-2"></i>Manage Events</h2>

        <!-- Add Event Form -->
        <div class="card p-4 mb-4">
            <h5 class="mb-3">Add New Event / Holiday</h5>
            <form method="post">
                <div class="mb-3">
                    <label class="form-label">Title</label>
                    <input type="text" name="title" class="form-control" required>
                </div>
                <div class="mb-3">
                    <label class="form-label">Description</label>
                    <textarea name="description" class="form-control" rows="3" required></textarea>
                </div>
                <div class="mb-3">
                    <label class="form-label">Type</label>
                    <select name="type" class="form-select" required>
                        <option value="event">Event</option>
                        
                    </select>
                </div>
                <div class="mb-3">
                    <label class="form-label">Event Date</label>
                    <input type="date" name="event_date" class="form-control" required>
                </div>
                <button type="submit" name="addEvent" class="btn btn-custom"><i class="fas fa-plus me-2"></i>Add Event</button>
            </form>
        </div>

        <!-- Events Table -->
        <div class="card p-3">
            <h5 class="mb-3 text-center" style="color:#4b4ac7;">All Events</h5>
            <table class="table table-bordered text-center align-middle">
                <thead>
                    <tr>
                        <th>Title</th>
                        <th>Description</th>
                        <th>Type</th>
                        <th>Date</th>
                        <th>Action</th>
                    </tr>
                </thead>
                <tbody>
                    <%
                        try(Connection con = DBConnection.getConnection()){
                            Statement st = con.createStatement();
                            ResultSet rs = st.executeQuery("SELECT * FROM events ORDER BY event_date DESC");
                            while(rs.next()){
                    %>
                        <tr>
                            <td><%=rs.getString("title")%></td>
                            <td><%=rs.getString("description")%></td>
                            <td><%=rs.getString("type")%></td>
                            <td><%=rs.getDate("event_date")%></td>
                            <td>
                                <a href="events.jsp?deleteId=<%=rs.getInt("id")%>" class="btn btn-danger btn-sm" onclick="return confirm('Are you sure to delete?');">
                                    <i class="fas fa-trash-alt"></i> Delete
                                </a>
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

</body>
</html>

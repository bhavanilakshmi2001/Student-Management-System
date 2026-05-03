<%@ page import="java.sql.*, com.utils.DBConnection" %>
<%@ page session="true" %>
<%
    int studentCount = 0, teacherCount = 0, classCount = 0, subjectCount = 0;
    int circularCount = 0, eventCount = 0;

    try(Connection con = DBConnection.getConnection()) {
        Statement st = con.createStatement();

        ResultSet rs1 = st.executeQuery("SELECT COUNT(*) FROM student");
        if(rs1.next()) studentCount = rs1.getInt(1);

        ResultSet rs2 = st.executeQuery("SELECT COUNT(*) FROM teacher");
        if(rs2.next()) teacherCount = rs2.getInt(1);

        ResultSet rs3 = st.executeQuery("SELECT COUNT(*) FROM class");
        if(rs3.next()) classCount = rs3.getInt(1);

        ResultSet rs4 = st.executeQuery("SELECT COUNT(*) FROM subject");
        if(rs4.next()) subjectCount = rs4.getInt(1);

        ResultSet rs5 = st.executeQuery("SELECT COUNT(*) FROM circulars");
        if(rs5.next()) circularCount = rs5.getInt(1);

        ResultSet rs6 = st.executeQuery("SELECT COUNT(*) FROM events");
        if(rs6.next()) eventCount = rs6.getInt(1);

        st.close();
    } catch(Exception e){
        e.printStackTrace();
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Dashboard - Student Management System</title>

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

        /* Main Content */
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
            box-shadow: 0 0 10px rgba(0,0,0,0.08);
            transition: all 0.3s ease;
        }

        .card:hover {
            transform: translateY(-5px);
            box-shadow: 0 6px 18px rgba(0,0,0,0.1);
        }

        .card i {
            font-size: 35px;
            color: #4b4ac7;
        }

        .count-number {
            font-size: 1.8rem;
            font-weight: 700;
            color: #333;
        }

        .table thead {
            background-color: #4b4ac7;
            color: white;
        }
    </style>
</head>

<body>

<!-- Sidebar -->
<div class="sidebar">
    <h4>Admin Panel</h4>
    <a href="adminDashboard.jsp" class="active"><i class="fas fa-home me-2"></i>Dashboard</a>
    <a href="student.jsp"><i class="fas fa-user-graduate me-2"></i>Students</a>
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
    <h2 class="dashboard-title"><i class="fas fa-tachometer-alt me-2"></i>Admin Dashboard</h2>

    <!-- Cards Section -->
    <div class="row g-4 mb-4">
        <div class="col-md-3">
            <div class="card p-3 text-center">
                <i class="fas fa-user-graduate mb-2"></i>
                <div class="count-number"><%= studentCount %></div>
                <p class="mb-0">Total Students</p>
            </div>
        </div>
        <div class="col-md-3">
            <div class="card p-3 text-center">
                <i class="fas fa-chalkboard-teacher mb-2"></i>
                <div class="count-number"><%= teacherCount %></div>
                <p class="mb-0">Total Teachers</p>
            </div>
        </div>
        <div class="col-md-3">
            <div class="card p-3 text-center">
                <i class="fas fa-school mb-2"></i>
                <div class="count-number"><%= classCount %></div>
                <p class="mb-0">Total Classes</p>
            </div>
        </div>
        <div class="col-md-3">
            <div class="card p-3 text-center">
                <i class="fas fa-book-open mb-2"></i>
                <div class="count-number"><%= subjectCount %></div>
                <p class="mb-0">Total Subjects</p>
            </div>
        </div>
    </div>

    <!-- More Count Cards -->
    <div class="row g-4 mb-5">
        <div class="col-md-6">
            <div class="card p-3 text-center">
                <i class="fas fa-bullhorn mb-2"></i>
                <div class="count-number"><%= circularCount %></div>
                <p class="mb-0">Total Circulars</p>
            </div>
        </div>
        <div class="col-md-6">
            <div class="card p-3 text-center">
                <i class="fas fa-calendar-alt mb-2"></i>
                <div class="count-number"><%= eventCount %></div>
                <p class="mb-0">Total Events</p>
            </div>
        </div>
    </div>

    <!-- Circulars & Events Table -->
    <div class="row">
        <div class="col-md-6">
            <div class="card p-3">
                <h5 class="mb-3 text-center" style="color:#4b4ac7;">Latest Circulars</h5>
                <table class="table table-bordered text-center align-middle">
                    <thead>
                        <tr>
                            <th>Title</th>
                            <th>Date</th>
                        </tr>
                    </thead>
                    <tbody>
                    <%
                        try(Connection con = DBConnection.getConnection()) {
                            Statement st = con.createStatement();
                            ResultSet rs = st.executeQuery("SELECT title, DATE(date_posted) FROM circulars ORDER BY date_posted DESC LIMIT 5");
                            while(rs.next()) {
                    %>
                        <tr>
                            <td><%= rs.getString(1) %></td>
                            <td><%= rs.getString(2) %></td>
                        </tr>
                    <%
                            }
                        } catch(Exception e) { e.printStackTrace(); }
                    %>
                    </tbody>
                </table>
            </div>
        </div>

        <div class="col-md-6">
            <div class="card p-3">
                <h5 class="mb-3 text-center" style="color:#4b4ac7;">Upcoming Events</h5>
                <table class="table table-bordered text-center align-middle">
                    <thead>
                        <tr>
                            <th>Event</th>
                            <th>Date</th>
                        </tr>
                    </thead>
                    <tbody>
                    <%
                        try(Connection con = DBConnection.getConnection()) {
                            Statement st = con.createStatement();
                            ResultSet rs = st.executeQuery("SELECT title, event_date FROM events WHERE event_date >= CURDATE() ORDER BY event_date ASC LIMIT 5");
                            while(rs.next()) {
                    %>
                        <tr>
                            <td><%= rs.getString(1) %></td>
                            <td><%= rs.getString(2) %></td>
                        </tr>
                    <%
                            }
                        } catch(Exception e) { e.printStackTrace(); }
                    %>
                    </tbody>
                </table>
            </div>
        </div>
    </div>

</div>
</body>
</html>

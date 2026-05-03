<%@ page import="java.sql.*, com.utils.DBConnection" %>
<%@ page session="true" %>
<%
    // Fetch counts from DB (same as dashboard)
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
<title>Admin Charts - Student Management System</title>
<link href="css/bootstrap.min.css" rel="stylesheet">
<link href="css/all.min.css" rel="stylesheet">
<script src="js/bootstrap.bundle.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/chart.js"></script> <!-- Chart.js CDN -->
<style>
    body {font-family:'Poppins',sans-serif; background:#f8f9fc; margin:0; color:#333;}
 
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
    .dashboard-title{font-weight:700; color:#4b4ac7; margin-bottom:30px;}
    .card {border:none; border-radius:12px; box-shadow:0 0 10px rgba(0,0,0,0.08); padding:20px; margin-bottom:20px;}
    .card:hover {transform:translateY(-5px); box-shadow:0 6px 18px rgba(0,0,0,0.1);}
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
    <a href="examSchedule.jsp"><i class="fas fa-calendar-check me-2"></i>Exam Schedule</a>
    <a href="adminMarksOverview.jsp" ><i class="fas fa-pen me-2"></i>Marks Overview</a>
    <a href="adminAttendance.jsp"><i class="fas fa-clipboard-list me-2"></i>Attendance</a>
    <a href="adminChart.jsp" class="active"><i class="fas fa-chart-bar me-2"></i>Charts</a>
    <a href="LogoutServlet"><i class="fas fa-sign-out-alt me-2"></i>Logout</a>
</div>

<div class="main-content">
<h2 class="dashboard-title"><i class="fas fa-chart-bar me-2"></i>Admin Charts</h2>

<div class="row g-4">
    <!-- Chart 1: Students & Teachers -->
    <div class="col-md-6">
        <div class="card p-3">
            <h5 class="text-center mb-3" style="color:#4b4ac7;">Students & Teachers</h5>
            <canvas id="chart1"></canvas>
        </div>
    </div>
    <!-- Chart 2: Classes & Subjects -->
    <div class="col-md-6">
        <div class="card p-3">
            <h5 class="text-center mb-3" style="color:#4b4ac7;">Classes & Subjects</h5>
            <canvas id="chart2"></canvas>
        </div>
    </div>
    <!-- Chart 3: Events & Circulars -->
    <div class="col-md-6">
        <div class="card p-3">
            <h5 class="text-center mb-3" style="color:#4b4ac7;">Events & Circulars</h5>
            <canvas id="chart3"></canvas>
        </div>
    </div>
</div>

<script>
    // Chart 1: Students & Teachers
    const ctx1 = document.getElementById('chart1').getContext('2d');
    new Chart(ctx1, {
        type: 'bar',
        data: {
            labels: ['Students', 'Teachers'],
            datasets: [{
                label: 'Count',
                data: [<%=studentCount%>, <%=teacherCount%>],
                backgroundColor: ['#4b4ac7','#2c75f2']
            }]
        },
        options: {responsive:true, plugins:{legend:{display:false}}}
    });

    // Chart 2: Classes & Subjects
    const ctx2 = document.getElementById('chart2').getContext('2d');
    new Chart(ctx2, {
        type: 'bar',
        data: {
            labels: ['Classes', 'Subjects'],
            datasets: [{
                label: 'Count',
                data: [<%=classCount%>, <%=subjectCount%>],
                backgroundColor: ['#4b4ac7','#2c75f2']
            }]
        },
        options: {responsive:true, plugins:{legend:{display:false}}}
    });

    // Chart 3: Events & Circulars
    const ctx3 = document.getElementById('chart3').getContext('2d');
    new Chart(ctx3, {
        type: 'bar',
        data: {
            labels: ['Events', 'Circulars'],
            datasets: [{
                label: 'Count',
                data: [<%=eventCount%>, <%=circularCount%>],
                backgroundColor: ['#4b4ac7','#2c75f2']
            }]
        },
        options: {responsive:true, plugins:{legend:{display:false}}}
    });
</script>

</div>
</body>
</html>

<%@ page import="java.sql.*, com.utils.DBConnection" %>
<%@ page session="true" %>
<%
    String selectedClass = request.getParameter("class_id");
    String selectedSection = request.getParameter("section_id");
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Admin Attendance Overview</title>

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
    <a href="events.jsp"><i class="fas fa-calendar-alt me-2"></i>Events</a>
    <a href="examSchedule.jsp"><i class="fas fa-calendar-check me-2"></i>Exam Schedule</a>
    <a href="adminMarksOverview.jsp" ><i class="fas fa-pen me-2"></i>Marks Overview</a>
    <a href="adminAttendance.jsp" class="active"><i class="fas fa-clipboard-list me-2"></i>Attendance</a>
    <a href="adminChart.jsp"><i class="fas fa-chart-bar me-2"></i>Charts</a>
    <a href="LogoutServlet"><i class="fas fa-sign-out-alt me-2"></i>Logout</a>
</div>

<div class="main-content">
<h2 class="dashboard-title"><i class="fas fa-clipboard-list me-2"></i>Attendance Overview</h2>

<div class="card p-3 mb-4">
    <form method="get" class="row g-3 align-items-end">
        <div class="col-md-6">
            <label class="form-label">Select Class</label>
            <select name="class_id" class="form-select" onchange="this.form.submit()">
                <option value="">-- All Classes --</option>
                <%
                    try(Connection con = DBConnection.getConnection()) {
                        Statement st = con.createStatement();
                        ResultSet rs = st.executeQuery("SELECT id,name FROM class ORDER BY name");
                        while(rs.next()){
                            int cid = rs.getInt("id");
                            String cname = rs.getString("name");
                %>
                <option value="<%=cid%>" <%= (selectedClass!=null && selectedClass.equals(String.valueOf(cid)))?"selected":"" %>><%=cname%></option>
                <%
                        }
                    } catch(Exception e){ e.printStackTrace(); }
                %>
            </select>
        </div>

        <div class="col-md-6">
            <label class="form-label">Select Section</label>
            <select name="section_id" class="form-select" onchange="this.form.submit()">
                <option value="">-- All Sections --</option>
                <%
                    if(selectedClass != null && !selectedClass.isEmpty()) {
                        try(Connection con = DBConnection.getConnection()) {
                            PreparedStatement ps = con.prepareStatement("SELECT id,name FROM section WHERE class_id=? ORDER BY name");
                            ps.setInt(1,Integer.parseInt(selectedClass));
                            ResultSet rs = ps.executeQuery();
                            while(rs.next()) {
                                int sid = rs.getInt("id");
                                String sname = rs.getString("name");
                %>
                <option value="<%=sid%>" <%= (selectedSection!=null && selectedSection.equals(String.valueOf(sid)))?"selected":"" %>><%=sname%></option>
                <%
                            }
                        } catch(Exception e){ e.printStackTrace(); }
                    }
                %>
            </select>
        </div>
    </form>
</div>

<div class="card p-3">
    <table class="table table-bordered text-center align-middle">
        <thead>
            <tr>
                <th>Class</th>
                <th>Section</th>
                <th>Teacher</th>
                <th>Total Students</th>
                <th>Attendance Marked</th>
                <th>Last Attendance Date</th>
            </tr>
        </thead>
        <tbody>
        <%
            try(Connection con = DBConnection.getConnection()) {
                String sql = "SELECT c.name AS class_name, sec.name AS section_name, " +
                             "t.name AS teacher_name, " +
                             "COUNT(DISTINCT s.id) AS total_students, " +
                             "CASE WHEN COUNT(DISTINCT a.id) > 0 THEN 'Yes' ELSE 'No' END AS attendance_marked, " +
                             "MAX(a.attendance_date) AS last_date " +
                             "FROM class c " +
                             "JOIN section sec ON sec.class_id = c.id " +
                             "LEFT JOIN student s ON s.class_id = c.id AND s.section_id = sec.id " +
                             "LEFT JOIN teacher t ON t.class_id = c.id AND t.section_id = sec.id " +
                             "LEFT JOIN attendance a ON a.student_id = s.id " +
                             "WHERE 1=1 ";

                if(selectedClass != null && !selectedClass.isEmpty()) sql += " AND c.id="+selectedClass;
                if(selectedSection != null && !selectedSection.isEmpty()) sql += " AND sec.id="+selectedSection;

                sql += " GROUP BY c.id, sec.id, t.id ORDER BY c.name, sec.name";

                Statement st = con.createStatement();
                ResultSet rs = st.executeQuery(sql);
                while(rs.next()){
        %>
            <tr>
                <td><%=rs.getString("class_name")%></td>
                <td><%=rs.getString("section_name")%></td>
                <td><%=rs.getString("teacher_name") != null ? rs.getString("teacher_name") : "-" %></td>
                <td><%=rs.getInt("total_students")%></td>
                <td><%=rs.getString("attendance_marked")%></td>
                <td><%=rs.getString("last_date") != null ? rs.getString("last_date") : "-" %></td>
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

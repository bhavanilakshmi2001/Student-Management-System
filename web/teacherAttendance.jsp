<%@ page import="java.sql.*, com.utils.DBConnection" %>
<%@ page session="true" %>
<%
    Integer teacherId = (Integer) session.getAttribute("teacherId");
    if (teacherId == null) {
        response.sendRedirect("teacherLogin.jsp");
        return;
    }

    String msg = "";
    int classId = 0, sectionId = 0, subjectId = 0;
    String className = "", sectionName = "", subjectName = "";

    java.sql.Date selectedDate = null;
    if (request.getParameter("attendance_date") != null && !request.getParameter("attendance_date").isEmpty()) {
        selectedDate = java.sql.Date.valueOf(request.getParameter("attendance_date"));
    } else {
        selectedDate = new java.sql.Date(System.currentTimeMillis());
    }

    boolean alreadyMarked = false;

    try (Connection con = DBConnection.getConnection()) {
        PreparedStatement psTeacher = con.prepareStatement(
            "SELECT t.class_id, t.section_id, s.id AS subject_id, s.name AS subject_name " +
            "FROM teacher t JOIN subject s ON t.class_id = s.class_id WHERE t.id=? LIMIT 1"
        );
        psTeacher.setInt(1, teacherId);
        ResultSet rsTeacher = psTeacher.executeQuery();
        if (rsTeacher.next()) {
            classId = rsTeacher.getInt("class_id");
            sectionId = rsTeacher.getInt("section_id");
            subjectId = rsTeacher.getInt("subject_id");
            subjectName = rsTeacher.getString("subject_name");
        }

        PreparedStatement psClass = con.prepareStatement("SELECT name FROM class WHERE id=?");
        psClass.setInt(1, classId);
        ResultSet rsClass = psClass.executeQuery();
        if (rsClass.next()) className = rsClass.getString("name");

        PreparedStatement psSection = con.prepareStatement("SELECT name FROM section WHERE id=?");
        psSection.setInt(1, sectionId);
        ResultSet rsSection = psSection.executeQuery();
        if (rsSection.next()) sectionName = rsSection.getString("name");

        PreparedStatement psCheck = con.prepareStatement(
            "SELECT COUNT(*) AS cnt FROM attendance WHERE subject_id=? AND attendance_date=?"
        );
        psCheck.setInt(1, subjectId);
        psCheck.setDate(2, selectedDate);
        ResultSet rsCheck = psCheck.executeQuery();
        if (rsCheck.next() && rsCheck.getInt("cnt") > 0) {
            alreadyMarked = true;
        }

        if (request.getParameter("submitAttendance") != null) {
            if (!alreadyMarked) {
                String[] studentIds = request.getParameterValues("studentId");
                for (String sid : studentIds) {
                    String status = request.getParameter("status_" + sid);
                    int present = "present".equals(status) ? 1 : 0;
                    PreparedStatement psInsert = con.prepareStatement(
                        "INSERT INTO attendance (student_id, subject_id, total_classes, attended_classes, attendance_date, status) VALUES (?, ?, 1, ?, ?, ?)"
                    );
                    psInsert.setInt(1, Integer.parseInt(sid));
                    psInsert.setInt(2, subjectId);
                    psInsert.setInt(3, present);
                    psInsert.setDate(4, selectedDate);
                    psInsert.setString(5, status);
                    psInsert.executeUpdate();
                }
                msg = "Attendance marked successfully for " + selectedDate + ".";
                alreadyMarked = true;
            } else {
                msg = "Attendance already marked for this date.";
            }
        }
    } catch (Exception e) {
        e.printStackTrace();
        msg = "Error marking attendance.";
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Teacher Attendance</title>
<link href="css/bootstrap.min.css" rel="stylesheet">
<link href="css/all.min.css" rel="stylesheet">
<script src="js/bootstrap.bundle.min.js"></script>
<style>
body{font-family:'Poppins',sans-serif;background-color:#f8f9fc;margin:0;color:#333;}
.sidebar{width:250px;height:100vh;background-color:#4b4ac7;color:white;position:fixed;padding-top:20px;}
.sidebar h4{text-align:center;margin-bottom:30px;}
.sidebar a{color:#ddd;display:block;padding:12px 20px;text-decoration:none;}
.sidebar a:hover,.sidebar a.active{background-color:#fff;color:#4b4ac7;border-radius:8px;margin:5px 15px;}
.main-content{margin-left:250px;padding:30px;}
.dashboard-title{font-weight:700;color:#4b4ac7;margin-bottom:30px;}
.card{border:none;border-radius:12px;box-shadow:0 0 10px rgba(0,0,0,0.08);margin-bottom:20px;padding:20px;}
.table thead{background-color:#4b4ac7;color:white;}
.btn-custom{background-color:#4b4ac7;color:white;}
.btn-custom:hover{background-color:#3b3ab0;}
.alert{margin-top:15px;}
.status-present{color:green;font-weight:600;}
.status-absent{color:red;font-weight:600;}
</style>
</head>
<body>

<!-- Sidebar -->
<div class="sidebar">
    <h4>Teacher Panel</h4>
    <a href="teacherDashboard.jsp"><i class="fas fa-home me-2"></i>Dashboard</a>
    <a href="teacherProfile.jsp"><i class="fas fa-user me-2"></i>Profile</a>
    <a href="teacherStudents.jsp"><i class="fas fa-user-graduate me-2"></i>My Students</a>
    <a href="teacherMaterials.jsp"><i class="fas fa-book-open me-2"></i>Study Materials</a>
    <a href="teacherHomework.jsp" ><i class="fas fa-book me-2"></i>Homework</a>
    <a href="teacherAttendance.jsp" class="active" ><i class="fas fa-clipboard-list me-2"></i>Attendance</a>
    <a href="teacherExams.jsp"><i class="fas fa-calendar-alt me-2"></i>Exam Schedule</a>
    <a href="teacherMarks.jsp"><i class="fas fa-pen me-2"></i>Marks Entry</a>
    <a href="teacherevents.jsp"><i class="fas fa-calendar me-2"></i>Circular & Events</a>
    <a href="teacherLogin.jsp"><i class="fas fa-sign-out-alt me-2"></i>Logout</a>
</div>

<div class="main-content">
    <h2 class="dashboard-title"><i class="fas fa-clipboard-list me-2"></i>Attendance</h2>
    <% if(!msg.isEmpty()){ %><div class="alert alert-info"><%= msg %></div><% } %>

    <div class="card">
        <form method="get">
            <label>Select Date:</label>
            <input type="date" name="attendance_date" value="<%= selectedDate %>" class="form-control mb-3" onchange="this.form.submit()">
        </form>

        <h5>Class: <%= className %> | Section: <%= sectionName %> | Subject: <%= subjectName %></h5>

        <% if (alreadyMarked) { %>
            <h6 class="text-success mt-3">Attendance already marked for <%= selectedDate %>. View below:</h6>
            <table class="table table-bordered text-center mt-3">
                <thead>
                    <tr><th>#</th><th>Student Name</th><th>Status</th></tr>
                </thead>
                <tbody>
                <%
                    try(Connection con = DBConnection.getConnection()){
                        PreparedStatement psView = con.prepareStatement(
                            "SELECT st.name, a.status FROM attendance a JOIN student st ON a.student_id = st.id WHERE a.subject_id=? AND a.attendance_date=?"
                        );
                        psView.setInt(1, subjectId);
                        psView.setDate(2, selectedDate);
                        ResultSet rsView = psView.executeQuery();
                        int i = 1;
                        while(rsView.next()){
                            String status = rsView.getString("status");
                %>
                    <tr>
                        <td><%= i++ %></td>
                        <td><%= rsView.getString("name") %></td>
                        <td class="<%= "present".equals(status) ? "status-present" : "status-absent" %>">
                            <%= status.substring(0,1).toUpperCase() + status.substring(1) %>
                        </td>
                    </tr>
                <%
                        }
                    } catch(Exception e){ e.printStackTrace(); }
                %>
                </tbody>
            </table>
        <% } else { %>
            <form method="post">
                <input type="hidden" name="attendance_date" value="<%= selectedDate %>">
                <table class="table table-bordered text-center align-middle mt-3">
                    <thead><tr><th>#</th><th>Student Name</th><th>Status</th></tr></thead>
                    <tbody>
                    <%
                        try(Connection con = DBConnection.getConnection()){
                            PreparedStatement psStu = con.prepareStatement(
                                "SELECT id, name FROM student WHERE class_id=? AND section_id=?"
                            );
                            psStu.setInt(1, classId);
                            psStu.setInt(2, sectionId);
                            ResultSet rsStu = psStu.executeQuery();
                            int i = 1;
                            while(rsStu.next()){
                                int sid = rsStu.getInt("id");
                    %>
                        <tr>
                            <td><%= i++ %></td>
                            <td><%= rsStu.getString("name") %></td>
                            <td>
                                <input type="hidden" name="studentId" value="<%= sid %>">
                                <label class="me-3 text-success"><input type="radio" name="status_<%= sid %>" value="present" checked> Present</label>
                                <label class="text-danger"><input type="radio" name="status_<%= sid %>" value="absent"> Absent</label>
                            </td>
                        </tr>
                    <%
                            }
                        } catch(Exception e){ e.printStackTrace(); }
                    %>
                    </tbody>
                </table>
                <button type="submit" name="submitAttendance" class="btn btn-custom w-100 mt-3">Submit Attendance</button>
            </form>
        <% } %>
    </div>
</div>
</body>
</html>

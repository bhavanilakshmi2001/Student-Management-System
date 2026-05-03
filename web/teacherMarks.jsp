<%@ page import="java.sql.*, com.utils.DBConnection" %>
<%@ page session="true" %>
<%
    Integer teacherId = (Integer) session.getAttribute("teacherId");
    if(teacherId == null){
        response.sendRedirect("teacherLogin.jsp");
        return;
    }

    String msg = request.getParameter("msg") != null ? request.getParameter("msg") : "";

    int teacherClassId = 0;
    try(Connection con = DBConnection.getConnection()){
        PreparedStatement psClass = con.prepareStatement("SELECT class_id FROM teacher WHERE id=?");
        psClass.setInt(1, teacherId);
        ResultSet rsClass = psClass.executeQuery();
        if(rsClass.next()) teacherClassId = rsClass.getInt("class_id");
    } catch(Exception e){ e.printStackTrace(); }

    String selectedExamIdStr = request.getParameter("examId");
    int selectedExamId = selectedExamIdStr != null && !selectedExamIdStr.isEmpty() ? Integer.parseInt(selectedExamIdStr) : 0;

    String selectedStudentIdStr = request.getParameter("studentId");
    int selectedStudentId = selectedStudentIdStr != null && !selectedStudentIdStr.isEmpty() ? Integer.parseInt(selectedStudentIdStr) : 0;
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Teacher Marks Entry</title>
<link href="css/bootstrap.min.css" rel="stylesheet">
<link href="css/all.min.css" rel="stylesheet">
<script src="js/bootstrap.bundle.min.js"></script>
<style>
body{font-family:'Poppins',sans-serif; background:#f8f9fc; margin:0;}
.sidebar{width:250px;height:100vh;background-color:#4b4ac7;color:white;position:fixed;padding-top:20px;}
.sidebar h4{text-align:center;margin-bottom:30px;}
.sidebar a{color:#ddd;display:block;padding:12px 20px;text-decoration:none;}
.sidebar a:hover,.sidebar a.active{background-color:#fff;color:#4b4ac7;border-radius:8px;margin:5px 15px;}
.main-content{margin-left:250px;padding:30px;}
.card{border:none;border-radius:12px;box-shadow:0 0 10px rgba(0,0,0,0.08);margin-bottom:20px;}
.btn-custom{background-color:#4b4ac7;color:white;}
.btn-custom:hover{background-color:#3b3ab0;}
.table thead{background-color:#4b4ac7;color:white;}
.msg{color:green;text-align:center;font-weight:600;margin-bottom:15px;}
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
    <a href="teacherAttendance.jsp"><i class="fas fa-clipboard-list me-2"></i>Attendance</a>
    <a href="teacherExams.jsp"><i class="fas fa-calendar-alt me-2"></i>Exam Schedule</a>
    <a href="teacherMarks.jsp" class="active"><i class="fas fa-pen me-2"></i>Marks Entry</a>
    <a href="teacherevents.jsp"><i class="fas fa-calendar me-2"></i>Circular & Events</a>
    <a href="teacherLogin.jsp"><i class="fas fa-sign-out-alt me-2"></i>Logout</a>
</div>
<div class="main-content">
<h2 class="dashboard-title"><i class="fas fa-pen me-2"></i>Marks Entry</h2>

<% if(!msg.isEmpty()){ %>
<div class="msg"><%= msg %></div>
<% } %>

<div class="card p-3 mb-3">
    <form method="get">
        <div class="row g-3 align-items-end">
            <div class="col-md-4">
                <label>Select Exam:</label>
                <select name="examId" class="form-select" onchange="this.form.submit()">
                    <option value="">--Select Exam--</option>
                    <%
                    try(Connection con = DBConnection.getConnection()){
                        if(teacherClassId > 0){
                            // Fetch distinct exam names (avoid duplicates)
                            PreparedStatement psExam = con.prepareStatement(
                                "SELECT MIN(id) AS id, exam_name FROM exam_schedule WHERE class_id=? GROUP BY exam_name ORDER BY exam_name"
                            );
                            psExam.setInt(1, teacherClassId);
                            ResultSet rsExam = psExam.executeQuery();
                            while(rsExam.next()){
                                int examId = rsExam.getInt("id");
                                String examName = rsExam.getString("exam_name");
                    %>
                        <option value="<%= examId %>" <%= (selectedExamId==examId?"selected":"") %>><%= examName %></option>
                    <%
                            }
                        }
                    } catch(Exception e){ e.printStackTrace(); }
                    %>
                </select>
            </div>

            <% if(selectedExamId > 0){ %>
            <div class="col-md-4">
                <label>Select Student:</label>
                <select name="studentId" class="form-select" onchange="this.form.submit()">
                    <option value="">--Select Student--</option>
                    <%
                    try(Connection con = DBConnection.getConnection()){
                        PreparedStatement psStudent = con.prepareStatement("SELECT id, name FROM student WHERE class_id=?");
                        psStudent.setInt(1, teacherClassId);
                        ResultSet rsStudent = psStudent.executeQuery();
                        while(rsStudent.next()){
                            int sid = rsStudent.getInt("id");
                            String sname = rsStudent.getString("name");
                    %>
                        <option value="<%= sid %>" <%= (selectedStudentId==sid?"selected":"") %>><%= sname %></option>
                    <%
                        }
                    } catch(Exception e){ e.printStackTrace(); }
                    %>
                </select>
            </div>
            <% } %>
        </div>
    </form>
</div>

<%
if(selectedExamId > 0 && selectedStudentId > 0){
    try(Connection con = DBConnection.getConnection()){
        // Fetch exam name for heading
        String examName = "";
        PreparedStatement psExamName = con.prepareStatement("SELECT exam_name FROM exam_schedule WHERE id=?");
        psExamName.setInt(1, selectedExamId);
        ResultSet rsName = psExamName.executeQuery();
        if(rsName.next()) examName = rsName.getString("exam_name");

        String sql = "SELECT s.id AS subject_id, s.name AS subject_name, " +
                     "(SELECT m.marks FROM marks m WHERE m.student_id=? AND m.subject_id=s.id AND m.exam_id=?) AS marks " +
                     "FROM subject s WHERE s.class_id=?";
        PreparedStatement ps = con.prepareStatement(sql);
        ps.setInt(1, selectedStudentId);
        ps.setInt(2, selectedExamId);
        ps.setInt(3, teacherClassId);
        ResultSet rs = ps.executeQuery();
%>

<div class="card p-4">
    <h5 class="mb-3 text-primary"><%= examName %> - Marks Entry</h5>
    <form method="post" action="SaveMarksServlet">
        <table class="table table-bordered text-center align-middle">
            <thead>
                <tr>
                    <th>Subject</th>
                    <th>Marks</th>
                </tr>
            </thead>
            <tbody>
            <%
                while(rs.next()){
            %>
                <tr>
                    <td><%= rs.getString("subject_name") %></td>
                    <td>
                        <input type="number" name="marks_<%= rs.getInt("subject_id") %>" 
                        value="<%= rs.getObject("marks") != null ? rs.getInt("marks") : "" %>" 
                        min="0" max="100" class="form-control">
                    </td>
                </tr>
            <%
                }
            %>
            </tbody>
        </table>
        <input type="hidden" name="examId" value="<%= selectedExamId %>">
        <input type="hidden" name="studentId" value="<%= selectedStudentId %>">
        <button type="submit" class="btn btn-custom">Save Marks</button>
    </form>
</div>
<%
    } catch(Exception e){ e.printStackTrace(); }
}
%>

</div>
</body>
</html>

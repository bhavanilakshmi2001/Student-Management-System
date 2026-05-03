<%@ page import="java.sql.*, com.utils.DBConnection" %>
<%@ page session="true" %>
<%
    Integer studentId = (Integer) session.getAttribute("studentId");
    String studentName = (String) session.getAttribute("studentName");

    if (studentId == null) {
        response.sendRedirect("studentLogin.jsp");
        return;
    }

    String selectedExam = request.getParameter("exam");
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>My Marks / Report Card</title>
<link href="css/bootstrap.min.css" rel="stylesheet">
<link href="css/all.min.css" rel="stylesheet">
<script src="js/bootstrap.bundle.min.js"></script>
<style>
body {font-family:'Poppins',sans-serif; background:#f8f9fc; margin:0; color:#333;}
.sidebar {width:250px;height:100vh;background-color:#4b4ac7;color:white;position:fixed;top:0;left:0;padding-top:20px;}
.sidebar h4{text-align:center;color:#fff;font-weight:bold;margin-bottom:30px;}
.sidebar a{color:#ddd;display:block;padding:12px 20px;text-decoration:none;font-size:15px;transition:0.3s;}
.sidebar a:hover,.sidebar a.active{background-color:#fff;color:#4b4ac7;border-radius:8px;margin:5px 15px;}
.main-content{margin-left:250px;padding:30px;}
.dashboard-title{font-weight:700; color:#4b4ac7; margin-bottom:30px;}
.card {border:none; border-radius:12px; box-shadow:0 0 10px rgba(0,0,0,0.08); padding:20px; margin-bottom:20px;}
.card:hover {transform:translateY(-5px); box-shadow:0 6px 18px rgba(0,0,0,0.1);}
.btn-custom{background-color:#4b4ac7; color:white;}
.btn-custom:hover{background-color:#3b3ab0;}
.table thead{background-color:#4b4ac7;color:white;}
</style>
</head>
<body>

<div class="sidebar">
    <h4>Student Panel</h4>
    <a href="studentDashboard.jsp"><i class="fas fa-home me-2"></i>Dashboard</a>
    <a href="studentProfile.jsp"><i class="fas fa-user me-2"></i>Profile</a>
    <a href="studentAttendance.jsp"><i class="fas fa-clipboard-list me-2"></i>Attendance</a>
    <a href="studentMaterials.jsp"><i class="fas fa-book-open me-2"></i>Study Materials</a>
    <a href="studentHomework.jsp" ><i class="fas fa-book me-2"></i>Homework</a>
    <a href="studentScheduledExam.jsp"><i class="fas fa-calendar-check me-2"></i>Scheduled Exams</a>
    <a href="studentMarks.jsp" class="active"><i class="fas fa-pen me-2"></i>Marks</a>
    <a href="studentCircular.jsp"><i class="fas fa-bullhorn me-2"></i>Circulars</a>
    <a href="studentEvents.jsp"><i class="fas fa-calendar-alt me-2"></i>Events & Holidays</a>
    <a href="studentLogin.jsp"><i class="fas fa-sign-out-alt me-2"></i>Logout</a>
</div>
<div class="main-content">
<h2 class="dashboard-title"><i class="fas fa-pen me-2"></i>My Report Card</h2>

<!-- Exam Selection -->
<div class="card p-3 mb-4">
    <form method="get" class="row g-3 align-items-end">
        <div class="col-md-4">
            <label class="form-label">Select Exam</label>
            <select name="exam" class="form-select" required>
                <option value="">-- Select Exam --</option>
                <%
                    try (Connection con = DBConnection.getConnection()) {
                        // Get student's class_id
                        int classId = 0;
                        PreparedStatement psClass = con.prepareStatement("SELECT class_id FROM student WHERE id=?");
                        psClass.setInt(1, studentId);
                        ResultSet rsClass = psClass.executeQuery();
                        if(rsClass.next()) classId = rsClass.getInt("class_id");

                        if(classId > 0) {
                            // Select unique exam names for student's class
                            PreparedStatement ps = con.prepareStatement(
                                "SELECT MIN(id) AS exam_id, exam_name " +
                                "FROM exam_schedule " +
                                "WHERE class_id=? " +
                                "GROUP BY exam_name " +
                                "ORDER BY MIN(exam_date) DESC"
                            );
                            ps.setInt(1, classId);
                            ResultSet rs = ps.executeQuery();
                            while (rs.next()) {
                                int examId = rs.getInt("exam_id");
                                String examName = rs.getString("exam_name");
                %>
                <option value="<%= examId %>" <%= (selectedExam != null && selectedExam.equals(String.valueOf(examId))) ? "selected" : "" %>><%= examName %></option>
                <%
                            }
                        }
                    } catch (Exception e) {
                        e.printStackTrace();
                    }
                %>
            </select>
        </div>
        <div class="col-md-4">
            <button type="submit" class="btn btn-custom w-100"><i class="fas fa-eye me-2"></i>View Report</button>
        </div>
    </form>
</div>

<!-- Report Card Display -->
<%
    if (selectedExam != null && !selectedExam.isEmpty()) {
        try (Connection con = DBConnection.getConnection()) {
            int examIdInt = Integer.parseInt(selectedExam);

            // Get exam name for heading
            String examName = "";
            PreparedStatement psExam = con.prepareStatement("SELECT exam_name FROM exam_schedule WHERE id=?");
            psExam.setInt(1, examIdInt);
            ResultSet rsExam = psExam.executeQuery();
            if(rsExam.next()) examName = rsExam.getString("exam_name");

            // Get all subjects for the student's class
            PreparedStatement psSubjects = con.prepareStatement(
                "SELECT s.id AS subject_id, s.name AS subject_name, " +
                "(SELECT m.marks FROM marks m WHERE m.student_id=? AND m.subject_id=s.id AND m.exam_id=?) AS marks, " +
                "(SELECT m.totalmarks FROM marks m WHERE m.student_id=? AND m.subject_id=s.id AND m.exam_id=?) AS totalmarks " +
                "FROM subject s WHERE s.class_id=(SELECT class_id FROM student WHERE id=?)"
            );
            psSubjects.setInt(1, studentId);
            psSubjects.setInt(2, examIdInt);
            psSubjects.setInt(3, studentId);
            psSubjects.setInt(4, examIdInt);
            psSubjects.setInt(5, studentId);

            ResultSet rs = psSubjects.executeQuery();

            int totalMarks = 0, totalOutOf = 0, subjectCount = 0;
%>

<div class="card p-3">
    <h4 class="text-center mb-4">Report Card - <%= examName %></h4>
    <h5>Student: <%= studentName %></h5>

    <table class="table table-bordered text-center">
        <thead>
            <tr>
                <th>Subject</th>
                <th>Marks Obtained</th>
                <th>Total Marks</th>
            </tr>
        </thead>
        <tbody>
<%
            while (rs.next()) {
                subjectCount++;
                int marks = rs.getObject("marks") != null ? rs.getInt("marks") : 0;
                int total = rs.getObject("totalmarks") != null ? rs.getInt("totalmarks") : 100;
                totalMarks += marks;
                totalOutOf += total;
%>
            <tr>
                <td><%= rs.getString("subject_name") %></td>
                <td><%= (rs.getObject("marks") != null ? rs.getInt("marks") : "-") %></td>
                <td><%= total %></td>
            </tr>
<%
            }

            if(subjectCount > 0){
                int percentage = totalOutOf > 0 ? (int)((totalMarks * 100.0) / totalOutOf) : 0;
                String grade = (percentage >= 90) ? "A+" :
                               (percentage >= 80) ? "A" :
                               (percentage >= 70) ? "B" :
                               (percentage >= 60) ? "C" : "D";
%>
            <tr>
                <th>Total</th>
                <th><%= totalMarks %></th>
                <th><%= totalOutOf %></th>
            </tr>
            <tr>
                <th>Percentage</th>
                <th colspan="2"><%= percentage %> %</th>
            </tr>
            <tr>
                <th>Grade</th>
                <th colspan="2"><%= grade %></th>
            </tr>
<%
            } else {
%>
            <tr><td colspan="3" class="text-muted">No subjects found.</td></tr>
<%
            }
%>
        </tbody>
    </table>
</div>

<%
        } catch(Exception e){
            e.printStackTrace();
        }
    }
%>

<% if(selectedExam != null && !selectedExam.isEmpty()) { %>
    <a href="GenerateReportCardPDF?exam=<%=selectedExam%>" class="btn btn-custom mt-2">
        <i class="fas fa-file-pdf me-2"></i>Download PDF
    </a>
<% } %>

</div>
</body>
</html>

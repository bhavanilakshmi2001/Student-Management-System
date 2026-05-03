<%@ page import="java.sql.*, java.util.*, com.utils.DBConnection" %>
<%@ page session="true" %>
<%
    String selectedClass = request.getParameter("class_id");
    String selectedExam = request.getParameter("exam_id");
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Admin Marks Overview</title>
<link href="css/bootstrap.min.css" rel="stylesheet">
<link href="css/all.min.css" rel="stylesheet">
<script src="js/bootstrap.bundle.min.js"></script>
<style>
body{font-family:'Poppins',sans-serif;background-color:#f8f9fc;margin:0;color:#333;}
.sidebar {width:250px;height:100vh;background-color:#4b4ac7;color:white;position:fixed;top:0;left:0;padding-top:20px;overflow-y:auto;overflow-x:hidden;}
.sidebar h4{text-align:center;color:#fff;font-weight:bold;margin-bottom:20px;}
.sidebar a{color:#ddd;display:block;padding:12px 20px;text-decoration:none;font-size:15px;transition:0.3s;}
.sidebar a:hover,.sidebar a.active{background-color:#fff;color:#4b4ac7;font-weight:600;border-radius:8px;margin:5px 15px;}
.main-content{margin-left:250px;padding:30px;}
.dashboard-title{font-weight:700;color:#4b4ac7;margin-bottom:30px;}
.card{border:none;border-radius:12px;box-shadow:0 0 10px rgba(0,0,0,0.08);margin-bottom:20px;}
.table thead{background-color:#4b4ac7;color:white;}
.btn-custom{background-color:#4b4ac7;color:white;}
.btn-custom:hover{background-color:#3b3ab0;}
</style>
</head>
<body>

<div class="sidebar">
    <h4>Admin Panel</h4>
    <a href="adminDashboard.jsp"><i class="fas fa-home me-2"></i>Dashboard</a>
    <a href="student.jsp"><i class="fas fa-user-graduate me-2"></i>Students</a>
    <a href="teacher.jsp"><i class="fas fa-chalkboard-teacher me-2"></i>Teachers</a>
    <a href="courses.jsp"><i class="fas fa-book me-2"></i>Classes</a>
    <a href="subjects.jsp"><i class="fas fa-book-open me-2"></i>Subjects</a>
    <a href="circular.jsp"><i class="fas fa-file-alt me-2"></i>Circulars</a>
    <a href="events.jsp"><i class="fas fa-calendar-alt me-2"></i>Events</a>
    <a href="examSchedule.jsp"><i class="fas fa-calendar-check me-2"></i>Exam Schedule</a>
    <a href="adminMarksOverview.jsp" class="active"><i class="fas fa-pen me-2"></i>Marks Overview</a>
    <a href="adminAttendance.jsp"><i class="fas fa-clipboard-list me-2"></i>Attendance</a>
    <a href="adminChart.jsp"><i class="fas fa-chart-bar me-2"></i>Charts</a>
    <a href="LogoutServlet"><i class="fas fa-sign-out-alt me-2"></i>Logout</a>
</div>

<div class="main-content">
<h2 class="dashboard-title"><i class="fas fa-pen me-2"></i>Marks Overview</h2>

<div class="card p-3 mb-4">
<form method="get" class="row g-3 align-items-end">
    <div class="col-md-6">
        <label class="form-label">Select Class</label>
        <select name="class_id" class="form-select" onchange="this.form.submit()">
            <option value="">-- Select Class --</option>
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
        <label class="form-label">Select Exam</label>
        <select name="exam_id" class="form-select" onchange="this.form.submit()">
            <option value="">-- Select Exam --</option>
            <%
                if(selectedClass!=null && !selectedClass.isEmpty()){
                    try(Connection con = DBConnection.getConnection()){
                        PreparedStatement ps = con.prepareStatement(
                            "SELECT MIN(id) AS id, exam_name FROM exam_schedule WHERE class_id=? GROUP BY exam_name ORDER BY exam_name");
                        ps.setInt(1,Integer.parseInt(selectedClass));
                        ResultSet rs = ps.executeQuery();
                        while(rs.next()){
                            String examName = rs.getString("exam_name");
                            String examId = rs.getString("id");
            %>
                <option value="<%=examId%>" <%= (selectedExam!=null && selectedExam.equals(examId))?"selected":"" %>><%=examName%></option>
            <%
                        }
                    } catch(Exception e){ e.printStackTrace(); }
                }
            %>
        </select>
    </div>
</form>
</div>

<%
if(selectedClass!=null && !selectedClass.isEmpty() && selectedExam!=null && !selectedExam.isEmpty()){
    try(Connection con = DBConnection.getConnection()){

        // Get all subjects for the class
        List<Integer> subjectIds = new ArrayList<>();
        List<String> subjectNames = new ArrayList<>();
        PreparedStatement psSub = con.prepareStatement("SELECT id,name FROM subject WHERE class_id=? ORDER BY id");
        psSub.setInt(1,Integer.parseInt(selectedClass));
        ResultSet rsSub = psSub.executeQuery();
        while(rsSub.next()){
            subjectIds.add(rsSub.getInt("id"));
            subjectNames.add(rsSub.getString("name"));
        }

        // Get all students for the class (all sections)
        PreparedStatement psStu = con.prepareStatement("SELECT s.id, s.name, sec.name AS section_name FROM student s JOIN section sec ON s.section_id=sec.id WHERE s.class_id=? ORDER BY s.section_id, s.name");
        psStu.setInt(1,Integer.parseInt(selectedClass));
        ResultSet rsStu = psStu.executeQuery();
%>

<div class="card p-4">
    <table class="table table-bordered text-center align-middle">
        <thead>
            <tr>
                <th>Student Name</th>
                <th>Section</th>
                <% for(String subName : subjectNames){ %>
                    <th><%= subName %></th>
                <% } %>
                <th>Total Marks</th>
            </tr>
        </thead>
        <tbody>
        <%
            while(rsStu.next()){
                int studentId = rsStu.getInt("id");
                int totalMarks = 0; // To calculate total marks
        %>
            <tr>
                <td><%= rsStu.getString("name") %></td>
                <td><%= rsStu.getString("section_name") %></td>
                <%
                    for(int subId : subjectIds){
                        PreparedStatement psMark = con.prepareStatement("SELECT marks FROM marks WHERE student_id=? AND subject_id=? AND exam_id=?");
                        psMark.setInt(1, studentId);
                        psMark.setInt(2, subId);
                        psMark.setInt(3, Integer.parseInt(selectedExam));
                        ResultSet rsMark = psMark.executeQuery();
                        if(rsMark.next()){
                            int mark = rsMark.getInt("marks");
                            totalMarks += mark;
                            out.print("<td>"+mark+"</td>");
                        } else {
                            out.print("<td>-</td>");
                        }
                        rsMark.close();
                        psMark.close();
                    }
                %>
                <td><%= totalMarks %></td>
            </tr>
        <%
            }
        %>
        </tbody>
    </table>
</div>

<%
    } catch(Exception e){ e.printStackTrace(); }
}
%>

</div>
</body>
</html>

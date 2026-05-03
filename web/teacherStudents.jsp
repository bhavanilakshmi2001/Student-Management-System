<%@ page import="java.sql.*, com.utils.DBConnection" %>
<%@ page session="true" %>
<%
    Integer teacherId = (Integer) session.getAttribute("teacherId");
    String teacherName = (String) session.getAttribute("teacherName");

    if(teacherId == null){
        response.sendRedirect("teacherLogin.jsp");
        return;
    }

    int classId = 0, sectionId = 0;
    String className = "", sectionName = "";

    try(Connection con = DBConnection.getConnection()){
        // Get teacher's class and section
        PreparedStatement psTeacher = con.prepareStatement(
            "SELECT class_id, section_id FROM teacher WHERE id=?"
        );
        psTeacher.setInt(1, teacherId);
        ResultSet rsTeacher = psTeacher.executeQuery();
        if(rsTeacher.next()){
            classId = rsTeacher.getInt("class_id");
            sectionId = rsTeacher.getInt("section_id");
        }

        // Get class and section names
        PreparedStatement psClass = con.prepareStatement(
            "SELECT name FROM class WHERE id=?"
        );
        psClass.setInt(1, classId);
        ResultSet rsClass = psClass.executeQuery();
        if(rsClass.next()) className = rsClass.getString("name");

        PreparedStatement psSection = con.prepareStatement(
            "SELECT name FROM section WHERE id=?"
        );
        psSection.setInt(1, sectionId);
        ResultSet rsSection = psSection.executeQuery();
        if(rsSection.next()) sectionName = rsSection.getString("name");
    } catch(Exception e){ e.printStackTrace(); }
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>My Students - Teacher</title>
<link href="css/bootstrap.min.css" rel="stylesheet">
<link href="css/all.min.css" rel="stylesheet">
<script src="js/bootstrap.bundle.min.js"></script>

<style>
body { font-family:'Poppins',sans-serif; background-color:#f8f9fc; margin:0; color:#333; }
.sidebar { width:250px; height:100vh; background-color:#4b4ac7; color:white; position:fixed; top:0; left:0; padding-top:20px; }
.sidebar h4 { text-align:center; color:#fff; font-weight:bold; margin-bottom:30px; }
.sidebar a { color:#ddd; display:block; padding:12px 20px; text-decoration:none; font-size:15px; transition:0.3s; }
.sidebar a:hover, .sidebar a.active { background-color:#fff; color:#4b4ac7; font-weight:600; border-radius:8px; margin:5px 15px; }

.main-content { margin-left:250px; padding:30px; }
.dashboard-title { font-weight:700; color:#4b4ac7; margin-bottom:30px; }
.card { border:none; border-radius:12px; box-shadow:0 0 10px rgba(0,0,0,0.08); padding:20px; margin-bottom:20px; }
.table thead { background-color:#4b4ac7; color:white; }
img.profile-img { width:50px; height:50px; border-radius:50%; object-fit:cover; }
</style>
</head>
<body>

<!-- Sidebar -->
<div class="sidebar">
    <h4>Teacher Panel</h4>
    <a href="teacherDashboard.jsp"><i class="fas fa-home me-2"></i>Dashboard</a>
    <a href="teacherProfile.jsp"><i class="fas fa-user me-2"></i>Profile</a>
    <a href="teacherStudents.jsp" class="active"><i class="fas fa-user-graduate me-2"></i>My Students</a>
    <a href="teacherMaterials.jsp"><i class="fas fa-book-open me-2"></i>Study Materials</a>
    <a href="teacherHomework.jsp" ><i class="fas fa-book me-2"></i>Homework</a>
    <a href="teacherAttendance.jsp"><i class="fas fa-clipboard-list me-2"></i>Attendance</a>
    <a href="teacherExams.jsp"><i class="fas fa-calendar-alt me-2"></i>Exam Schedule</a>
    <a href="teacherMarks.jsp"><i class="fas fa-pen me-2"></i>Marks Entry</a>
    <a href="teacherevents.jsp"><i class="fas fa-calendar me-2"></i>Circular & Events</a>
    <a href="teacherLogin.jsp"><i class="fas fa-sign-out-alt me-2"></i>Logout</a>
</div>

<!-- Main Content -->
<div class="main-content">
    <h2 class="dashboard-title"><i class="fas fa-user-graduate me-2"></i>My Students</h2>

    <div class="card">
        <h5 class="mb-3">Student List - <%= className %> / <%= sectionName %></h5>

        <table class="table table-bordered text-center align-middle">
            <thead>
                <tr>
                    <th>#</th>
                    <th>Photo</th>
                    <th>Name</th>
                    <th>Email</th>
                    <th>Phone</th>
                    <th>DOB</th>
                    <th>Address</th>
                    <th>Class</th>
                    <th>Section</th>
                </tr>
            </thead>
            <tbody>
                <%
                    try(Connection con = DBConnection.getConnection()){
                        PreparedStatement psStu = con.prepareStatement(
                            "SELECT * FROM student WHERE class_id=? AND section_id=? AND status='approve'"
                        );
                        psStu.setInt(1, classId);
                        psStu.setInt(2, sectionId);
                        ResultSet rsStu = psStu.executeQuery();
                        int counter = 1;
                  while(rsStu.next()){
    String imgPath = rsStu.getString("image"); // <-- Correct column name
    if(imgPath == null || imgPath.isEmpty()) imgPath = "images/default-user.png";
%>
<tr>
    <td><%= counter++ %></td>
    <td><img src="<%= imgPath %>" alt="Profile" class="profile-img"></td>
    <td><%= rsStu.getString("name") %></td>
    <td><%= rsStu.getString("email") %></td>
    <td><%= rsStu.getString("phone") %></td>
    <td><%= rsStu.getString("dob") %></td>
    <td><%= rsStu.getString("address") %></td>
    <td><%= className %></td>
    <td><%= sectionName %></td>
</tr>
<%
}
%>

                <%
                        
                    } catch(Exception e){ e.printStackTrace(); }
                %>
            </tbody>
        </table>
    </div>
</div>

</body>
</html>

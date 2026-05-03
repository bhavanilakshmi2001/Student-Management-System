<%@ page import="java.sql.*, com.utils.DBConnection" %>
<%@ page session="true" %>
<%
    Integer teacherId = (Integer) session.getAttribute("teacherId");
    if(teacherId == null){
        response.sendRedirect("teacherLogin.jsp");
        return;
    }

    String msg = request.getParameter("msg") != null ? "Material uploaded successfully!" : "";

    if(request.getParameter("deleteId") != null){
        int delId = Integer.parseInt(request.getParameter("deleteId"));
        try(Connection con = DBConnection.getConnection()){
            PreparedStatement ps = con.prepareStatement("DELETE FROM materials WHERE id=? AND uploaded_by=?");
            ps.setInt(1, delId);
            ps.setInt(2, teacherId);
            ps.executeUpdate();
        } catch(Exception e){ e.printStackTrace(); }
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Teacher Study Materials</title>
    <link href="css/bootstrap.min.css" rel="stylesheet">
    <link href="css/all.min.css" rel="stylesheet">
    <script src="js/bootstrap.bundle.min.js"></script>
    <style>
        body {font-family:'Poppins',sans-serif; background:#f8f9fc; margin:0; color:#333;}
        .sidebar {width:250px;height:100vh;background-color:#4b4ac7;color:white;position:fixed;top:0;left:0;padding-top:20px;}
        .sidebar h4{text-align:center;color:#fff;font-weight:bold;margin-bottom:30px;}
        .sidebar a{color:#ddd; display:block; padding:12px 20px; text-decoration:none; font-size:15px; transition:0.3s;}
        .sidebar a:hover,.sidebar a.active{background-color:#fff;color:#4b4ac7;border-radius:8px;margin:5px 15px;}
        .main-content{margin-left:250px;padding:30px;}
        .dashboard-title{font-weight:700; color:#4b4ac7; margin-bottom:30px;}
        .card{border:none; border-radius:12px; box-shadow:0 0 10px rgba(0,0,0,0.08); margin-bottom:20px;}
        .btn-custom{background-color:#4b4ac7;color:white;}
        .btn-custom:hover{background-color:#3b3ab0;}
        .table thead{background-color:#4b4ac7;color:white;}
        footer{text-align:center; padding:15px; color:#777; border-top:1px solid #ddd; margin-top:30px;}
    </style>
</head>
<body>

<!-- Sidebar -->
<div class="sidebar">
    <h4>Teacher Panel</h4>
    <a href="teacherDashboard.jsp"><i class="fas fa-home me-2"></i>Dashboard</a>
    <a href="teacherProfile.jsp"><i class="fas fa-user me-2"></i>Profile</a>
    <a href="teacherStudents.jsp"><i class="fas fa-user-graduate me-2"></i>My Students</a>
    <a href="teacherMaterials.jsp" class="active"><i class="fas fa-book-open me-2"></i>Study Materials</a>
    <a href="teacherHomework.jsp" ><i class="fas fa-book me-2"></i>Homework</a>
    <a href="teacherAttendance.jsp"><i class="fas fa-clipboard-list me-2"></i>Attendance</a>
    <a href="teacherExams.jsp"><i class="fas fa-calendar-alt me-2"></i>Exam Schedule</a>
    <a href="teacherMarks.jsp"><i class="fas fa-pen me-2"></i>Marks Entry</a>
    <a href="teacherevents.jsp"><i class="fas fa-calendar me-2"></i>Circular & Events</a>
    <a href="teacherLogin.jsp"><i class="fas fa-sign-out-alt me-2"></i>Logout</a>
</div>

<div class="main-content">
    <h2 class="dashboard-title"><i class="fas fa-book-open me-2"></i>Study Materials</h2>

    <% if(!msg.isEmpty()) { %>
        <div class="alert alert-success"><%= msg %></div>
    <% } %>

    <!-- Upload Form -->
    <div class="card p-3">
        <h5>Add New Material</h5>
        <form method="post" enctype="multipart/form-data" action="UploadMaterialServlet">
            <div class="row g-3">
                <div class="col-md-4">
                    <label class="form-label">Title</label>
                    <input type="text" name="title" class="form-control" required>
                </div>
                <div class="col-md-4">
                    <label class="form-label">Select Subject</label>
                    <select name="subject" class="form-select" required>
                        <option value="">-- Select Subject --</option>
                        <%
                            int teacherClassId = 0;
                            try(Connection con = DBConnection.getConnection()){
                                PreparedStatement psClass = con.prepareStatement("SELECT class_id FROM teacher WHERE id=?");
                                psClass.setInt(1, teacherId);
                                ResultSet rsClass = psClass.executeQuery();
                                if(rsClass.next()){ teacherClassId = rsClass.getInt("class_id"); }

                                if(teacherClassId > 0){
                                    PreparedStatement psSub = con.prepareStatement("SELECT id, name FROM subject WHERE class_id=?");
                                    psSub.setInt(1, teacherClassId);
                                    ResultSet rsSub = psSub.executeQuery();
                                    while(rsSub.next()){
                        %>
                                        <option value="<%= rsSub.getInt("id") %>"><%= rsSub.getString("name") %></option>
                        <%
                                    }
                                }
                            } catch(Exception e){ e.printStackTrace(); }
                        %>
                    </select>
                </div>
                <div class="col-md-4">
                    <label class="form-label">Select File</label>
                    <input type="file" name="file" class="form-control" required>
                </div>
            </div>
            <button type="submit" class="btn btn-custom mt-3"><i class="fas fa-upload me-2"></i>Upload</button>
        </form>
    </div>

    <!-- Materials Table -->
    <div class="card p-3">
        <h5 class="mb-3">Your Uploaded Materials</h5>
        <table class="table table-bordered text-center align-middle">
            <thead>
                <tr>
                    <th>Title</th>
                    <th>Subject</th>
                    <th>File</th>
                    <th>Uploaded On</th>
                    <th>Action</th>
                </tr>
            </thead>
            <tbody>
            <%
                try(Connection con = DBConnection.getConnection()){
                    PreparedStatement ps = con.prepareStatement(
                        "SELECT m.id, m.title, m.file_path, m.uploaded_on, s.name AS subject_name " +
                        "FROM materials m JOIN subject s ON m.subject_id = s.id " +
                        "WHERE m.uploaded_by=? ORDER BY m.uploaded_on DESC"
                    );
                    ps.setInt(1, teacherId);
                    ResultSet rs = ps.executeQuery();
                    while(rs.next()){
            %>
                <tr>
                    <td><%= rs.getString("title") %></td>
                    <td><%= rs.getString("subject_name") %></td>
                    <td><a href="<%=rs.getString("file_path")%>" target="_blank">View</a></td>
                    <td><%= rs.getTimestamp("uploaded_on") %></td>
                    <td>
                        <a href="teacherMaterials.jsp?deleteId=<%=rs.getInt("id")%>" class="btn btn-danger btn-sm" onclick="return confirm('Are you sure to delete?')"><i class="fas fa-trash-alt"></i></a>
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

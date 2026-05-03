<%@ page import="java.sql.*, java.util.*, com.utils.DBConnection" %>
<%@ page session="true" %>

<%
    String teacherId = request.getParameter("id");
    if (teacherId == null) {
        response.sendRedirect("teacher.jsp");
        return;
    }

    String name = "", email = "";
    int classId = 0, sectionId = 0;

    Map<Integer, String> classNames = new LinkedHashMap<>();
    Map<Integer, List<String[]>> classSectionsMap = new HashMap<>();

    try (Connection con = DBConnection.getConnection()) {

        // Load teacher details
        PreparedStatement psT = con.prepareStatement("SELECT * FROM teacher WHERE id = ?");
        psT.setInt(1, Integer.parseInt(teacherId));
        ResultSet rsT = psT.executeQuery();
        if (rsT.next()) {
            name = rsT.getString("name");
            email = rsT.getString("email");
            classId = rsT.getInt("class_id");
            sectionId = rsT.getInt("section_id");
        } else {
            response.sendRedirect("teacher.jsp");
            return;
        }

        // Load class and section data
        Statement stClass = con.createStatement();
        ResultSet rsClass = stClass.executeQuery("SELECT id, name FROM class ORDER BY name");
        while (rsClass.next()) {
            int cid = rsClass.getInt("id");
            String cname = rsClass.getString("name");
            classNames.put(cid, cname);

            PreparedStatement psSec = con.prepareStatement("SELECT id, name FROM section WHERE class_id=? ORDER BY name");
            psSec.setInt(1, cid);
            ResultSet rsSec = psSec.executeQuery();
            List<String[]> secList = new ArrayList<>();
            while (rsSec.next()) {
                secList.add(new String[]{rsSec.getString("id"), rsSec.getString("name")});
            }
            classSectionsMap.put(cid, secList);
        }

    } catch (Exception e) {
        e.printStackTrace();
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Edit Teacher</title>
<link href="css/bootstrap.min.css" rel="stylesheet">
<link href="css/all.min.css" rel="stylesheet">
<script src="js/bootstrap.bundle.min.js"></script>

<style>
body {font-family:'Poppins', sans-serif; background-color:#f8f9fc; margin:0;}
.sidebar {width:250px; height:100vh; background:#4b4ac7; color:white; position:fixed; top:0; left:0; padding-top:20px;}
.sidebar h4 {text-align:center; margin-bottom:30px;}
.sidebar a {color:#ddd; display:block; padding:12px 20px; text-decoration:none;}
.sidebar a:hover, .sidebar a.active {background:white; color:#4b4ac7; border-radius:8px; margin:5px 15px;}
.main-content {margin-left:250px; padding:30px;}
.dashboard-title {color:#4b4ac7; font-weight:700; margin-bottom:30px;}
.card {border:none; border-radius:12px; box-shadow:0 0 10px rgba(0,0,0,0.08);}
.btn-custom{background:#4b4ac7;color:white;}
.btn-custom:hover{background:#3b3ab0;}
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
        <a href="events.jsp" ><i class="fas fa-calendar-alt me-2"></i>Events</a>
           <a href="examSchedule.jsp"><i class="fas fa-calendar-check me-2"></i>Exam Schedule</a>
        <a href="adminAttendance.jsp"><i class="fas fa-clipboard-list me-2"></i>Attendance</a>
        <a href="LogoutServlet"><i class="fas fa-sign-out-alt me-2"></i>Logout</a>
    </div>


<div class="main-content">
<h2 class="dashboard-title"><i class="fas fa-user-edit me-2"></i>Edit Teacher</h2>

<div class="card p-4">
<form action="UpdateTeacherServlet" method="post">
<input type="hidden" name="id" value="<%= teacherId %>">

<div class="mb-3">
<label>Name</label>
<input type="text" name="name" class="form-control" value="<%= name %>" required>
</div>

<div class="mb-3">
<label>Email</label>
<input type="email" name="email" class="form-control" value="<%= email %>" required>
</div>

<div class="mb-3">
<label>Update Password (Optional)</label>
<input type="password" name="password" class="form-control" placeholder="Leave blank to keep old password">
</div>

<div class="mb-3">
<label>Select Class</label>
<select id="classSelect" name="class_id" class="form-select" required onchange="updateSections()">
<option value="">-- Select Class --</option>
<%
for (Map.Entry<Integer, String> e : classNames.entrySet()) {
    int cid = e.getKey();
    String cname = e.getValue();
    String selected = (cid == classId) ? "selected" : "";
%>
<option value="<%= cid %>" <%= selected %>><%= cname %></option>
<%
}
%>
</select>
</div>

<div class="mb-3">
<label>Select Section</label>
<select id="sectionSelect" name="section_id" class="form-select" required>
<option value="">-- Select Section --</option>
</select>
</div>

<div class="text-end">
<button type="submit" class="btn btn-custom">Update Teacher</button>
<a href="teacher.jsp" class="btn btn-secondary">Cancel</a>
</div>
</form>
</div>
</div>

<script>
    // Preload class-section data
    const classSectionsMap = {
        <% for(Map.Entry<Integer, List<String[]>> entry : classSectionsMap.entrySet()) {
            int cid = entry.getKey();
            List<String[]> secs = entry.getValue();
        %>
        "<%= cid %>": [
            <% for(int i=0; i<secs.size(); i++) { String[] s = secs.get(i); %>
                { id: "<%= s[0] %>", name: "<%= s[1] %>" }<%= (i < secs.size()-1) ? "," : "" %>
            <% } %>
        ]<%= "," %>
        <% } %>
    };

    const classSelect = document.getElementById('classSelect');
    const sectionSelect = document.getElementById('sectionSelect');
    const selectedSection = "<%= sectionId %>";

    function updateSections() {
        const classId = classSelect.value;
        sectionSelect.innerHTML = '<option value="">-- Select Section --</option>';
        if (classSectionsMap[classId]) {
            classSectionsMap[classId].forEach(sec => {
                const opt = document.createElement('option');
                opt.value = sec.id;
                opt.textContent = sec.name;
                if (sec.id === selectedSection) opt.selected = true;
                sectionSelect.appendChild(opt);
            });
        }
    }

    // Initialize on page load
    updateSections();
</script>

</body>
</html>

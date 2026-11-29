<%@ page import="java.util.List, model.User, model.Profile, model.Project" %>
<%!
    private static String h(Object o) {
        if (o == null) { return ""; }
        return String.valueOf(o).replace("&", "&amp;").replace("<", "&lt;")
                .replace(">", "&gt;").replace("\"", "&quot;");
    }
%>
<%
    User sessionUser = (User) session.getAttribute("user");
    if (sessionUser == null) {
        response.sendRedirect("login.html");
        return;
    }
    boolean isAdmin = "ADMIN".equals(sessionUser.getRole());

    User target = (User) request.getAttribute("target");
    if (target == null) {
        response.sendRedirect("DashboardServlet");
        return;
    }
    Profile profile = (Profile) request.getAttribute("profile");
    List<Project> theirProjects = (List<Project>) request.getAttribute("theirProjects");

    String bio = (profile != null) ? profile.getBio() : null;
    String contact = (profile != null) ? profile.getContactInfo() : null;
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title><%= h(target.getName()) %></title>
    <link rel="stylesheet" href="css/style.css">
</head>
<body>
    <jsp:include page="navbar.jsp" />

    <div class="container">
        <p class="back"><a href="javascript:history.back()">&larr; Back</a></p>

        <div class="card profile-head">
            <img class="avatar-lg" src="ProfilePictureServlet?userId=<%= target.getUserID() %>" data-name="<%= h(target.getName()) %>" alt="">
            <div>
                <h1><%= h(target.getName()) %></h1>
                <p><span class="status-badge"><%= h(target.getRole()) %></span></p>
                <% if (isAdmin) { %>
                    <p class="muted-line"><%= h(target.getEmail()) %></p>
                <% } %>
            </div>
        </div>

        <div class="card">
            <h2>About</h2>
            <% if (bio != null && !bio.trim().isEmpty()) { %>
                <p class="project-desc"><%= h(bio) %></p>
            <% } else { %>
                <p class="empty">This person has not written a bio yet.</p>
            <% } %>
            <% if (contact != null && !contact.trim().isEmpty()) { %>
                <p><strong>Contact:</strong> <%= h(contact) %></p>
            <% } %>
        </div>

        <div class="card">
            <h2>Projects</h2>
            <% if (theirProjects == null || theirProjects.isEmpty()) { %>
                <p class="empty">Not on any project yet.</p>
            <% } else { %>
                <table>
                    <thead><tr><th>Title</th><th>Status</th></tr></thead>
                    <tbody>
                    <% for (Project p : theirProjects) { %>
                        <tr>
                            <td><a class="project-link" href="ProjectDetailServlet?projectId=<%= p.getProjectID() %>"><%= h(p.getTitle()) %></a></td>
                            <td><span class="status-badge"><%= h(p.getStatus()) %></span></td>
                        </tr>
                    <% } %>
                    </tbody>
                </table>
            <% } %>
        </div>
    </div>
</body>
</html>

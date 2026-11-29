<%@ page import="java.util.List, java.util.Map, model.User, model.Project, model.Collaboration" %>
<%!
    private static String h(Object o) {
        if (o == null) { return ""; }
        return String.valueOf(o).replace("&", "&amp;").replace("<", "&lt;")
                .replace(">", "&gt;").replace("\"", "&quot;");
    }

    private static String statusLabel(String s) {
        if ("ACTIVE".equals(s)) return "Accepted";
        if ("CLOSED".equals(s)) return "Rejected";
        return "Pending";
    }
%>
<%
    User sessionUser = (User) session.getAttribute("user");
    if (sessionUser == null) {
        response.sendRedirect("login.html");
        return;
    }
    boolean isAdmin = "ADMIN".equals(sessionUser.getRole());

    Project project = (Project) request.getAttribute("project");
    if (project == null) {
        response.sendRedirect("DashboardServlet");
        return;
    }
    List<Integer> memberIds = (List<Integer>) request.getAttribute("memberIds");
    List<Collaboration> collaborations = (List<Collaboration>) request.getAttribute("collaborations");
    Map<Integer, String> userNames = (Map<Integer, String>) request.getAttribute("userNames");
    boolean isMember = Boolean.TRUE.equals(request.getAttribute("isMember"));
    String myRequestStatus = (String) request.getAttribute("myRequestStatus");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title><%= h(project.getTitle()) %></title>
    <link rel="stylesheet" href="css/style.css">
</head>
<body>
    <jsp:include page="navbar.jsp" />

    <div class="container">
        <p class="back"><a href="CollaborationServlet">&larr; Back to projects</a></p>

        <div class="card">
            <h1><%= h(project.getTitle()) %></h1>
            <p>
                <span class="status-badge"><%= h(project.getStatus()) %></span>
                <span class="muted">Project #<%= project.getProjectID() %></span>
            </p>
            <p class="project-desc"><%= h(project.getDescription()) %></p>

            <% if (!isAdmin) { %>
                <% if (isMember) { %>
                    <span class="status-badge badge-ok">You are on this project</span>
                <% } else if (myRequestStatus != null) { %>
                    <span class="status-badge">Your request: <%= statusLabel(myRequestStatus) %></span>
                <% } else { %>
                    <form action="CollaborationServlet" method="post">
                        <input type="hidden" name="action" value="request">
                        <input type="hidden" name="projectId" value="<%= project.getProjectID() %>">
                        <button type="submit">Request to Collaborate</button>
                    </form>
                <% } %>
            <% } %>
        </div>

        <div class="card">
            <h2>Team</h2>
            <% if (memberIds == null || memberIds.isEmpty()) { %>
                <p class="empty">Nobody is on this project yet.</p>
            <% } else { %>
                <div class="team">
                <% for (Integer id : memberIds) {
                       String name = userNames.get(id);
                       if (name == null) { name = "User #" + id; } %>
                    <span class="member"><img class="avatar-sm" src="ProfilePictureServlet?userId=<%= id %>" data-name="<%= h(name) %>" alt=""><%= h(name) %><%= id == sessionUser.getUserID() ? " (you)" : "" %></span>
                <% } %>
                </div>
            <% } %>
        </div>

        <% if (isAdmin) { %>
        <div class="card">
            <h2>Collaboration requests</h2>
            <% if (collaborations == null || collaborations.isEmpty()) { %>
                <p class="empty">No one has asked to join this project yet.</p>
            <% } else { %>
                <table>
                    <thead><tr><th>Requested by</th><th>Status</th></tr></thead>
                    <tbody>
                    <% for (Collaboration c : collaborations) {
                           String name = userNames.get(c.getInitiatedBy());
                           if (name == null) { name = "User #" + c.getInitiatedBy(); } %>
                        <tr>
                            <td><img class="avatar-sm" src="ProfilePictureServlet?userId=<%= c.getInitiatedBy() %>" data-name="<%= h(name) %>" alt=""><%= h(name) %></td>
                            <td><span class="status-badge"><%= statusLabel(c.getStatus()) %></span></td>
                        </tr>
                    <% } %>
                    </tbody>
                </table>
                <% if (isAdmin) { %>
                    <p class="muted">Approve or reject requests on the <a href="CollaborationServlet">Collaborations</a> page.</p>
                <% } %>
            <% } %>
        </div>
        <% } %>
    </div>
</body>
</html>

<%@ page import="java.util.List, java.util.Map, model.User, model.Project, model.Collaboration" %>
<%!
    // Escapes text before printing it into HTML
    static String h(Object o) {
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
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Dashboard</title>
    <link rel="stylesheet" href="css/style.css">
</head>
<body>
    <jsp:include page="navbar.jsp" />

    <div class="container">
        <h1>Welcome, <%= h(sessionUser.getName()) %></h1>
        <p class="lead">
            <%= isAdmin ? "Here is where the platform stands today." : "Here is where your work stands today." %>
        </p>

<% if (isAdmin) {
       List<Collaboration> pending = (List<Collaboration>) request.getAttribute("pending");
       List<Project> recent = (List<Project>) request.getAttribute("recentProjects");
       Map<Integer, String> userNames = (Map<Integer, String>) request.getAttribute("userNames");
%>
        <div class="stats">
            <a class="stat" href="UserManagementServlet">
                <span class="stat-num"><%= request.getAttribute("userCount") %></span>
                <span class="stat-label">Users</span>
                <span class="stat-sub"><%= request.getAttribute("researcherCount") %> researchers, <%= request.getAttribute("adminCount") %> admins</span>
            </a>
            <a class="stat" href="ProjectManagementServlet">
                <span class="stat-num"><%= request.getAttribute("projectCount") %></span>
                <span class="stat-label">Projects</span>
                <span class="stat-sub"><%= request.getAttribute("activeProjectCount") %> active</span>
            </a>
            <a class="stat <%= (pending != null && !pending.isEmpty()) ? "stat-alert" : "" %>" href="CollaborationServlet">
                <span class="stat-num"><%= pending == null ? 0 : pending.size() %></span>
                <span class="stat-label">Requests waiting</span>
                <span class="stat-sub">for your decision</span>
            </a>
        </div>

        <div class="card">
            <h2>Waiting for your decision</h2>
            <% if (pending == null || pending.isEmpty()) { %>
                <p class="empty">No requests are waiting. New requests from researchers will show up here.</p>
            <% } else { %>
                <table>
                    <thead><tr><th>Project</th><th>Requested by</th><th>Action</th></tr></thead>
                    <tbody>
                    <% for (Collaboration c : pending) {
                           String who = (userNames != null) ? userNames.get(c.getInitiatedBy()) : null; %>
                        <tr>
                            <td>Project #<%= c.getProjectID() %></td>
                            <td><%= h(who != null ? who : ("User #" + c.getInitiatedBy())) %></td>
                            <td><a class="btn" href="CollaborationServlet">Review</a></td>
                        </tr>
                    <% } %>
                    </tbody>
                </table>
            <% } %>
        </div>

        <div class="card">
            <h2>Newest projects</h2>
            <% if (recent == null || recent.isEmpty()) { %>
                <p class="empty">No projects yet. <a href="ProjectManagementServlet">Create the first one.</a></p>
            <% } else { %>
                <table>
                    <thead><tr><th>ID</th><th>Title</th><th>Status</th></tr></thead>
                    <tbody>
                    <% for (Project p : recent) { %>
                        <tr>
                            <td><%= p.getProjectID() %></td>
                            <td><a class="project-link" href="ProjectDetailServlet?projectId=<%= p.getProjectID() %>"><%= h(p.getTitle()) %></a></td>
                            <td><span class="status-badge"><%= h(p.getStatus()) %></span></td>
                        </tr>
                    <% } %>
                    </tbody>
                </table>
            <% } %>
        </div>

<% } else { %>
        <div class="stats">
            <a class="stat" href="DatasetManagementServlet">
                <span class="stat-num"><%= request.getAttribute("datasetCount") %></span>
                <span class="stat-label">Datasets</span>
                <span class="stat-sub">uploaded by you</span>
            </a>
            <a class="stat" href="ModelTrainingServlet">
                <span class="stat-num"><%= request.getAttribute("modelCount") %></span>
                <span class="stat-label">Models</span>
                <span class="stat-sub">trained or training</span>
            </a>
            <a class="stat" href="CollaborationServlet">
                <span class="stat-num"><%= request.getAttribute("myPendingCount") %></span>
                <span class="stat-label">Your requests</span>
                <span class="stat-sub">waiting for an admin</span>
            </a>
        </div>

        <div class="card">
            <h2>How your work flows</h2>
            <ol class="flow">
                <li>
                    <a href="DatasetManagementServlet">Upload a dataset</a>
                    <span>Add the CSV or data file your model will learn from.</span>
                </li>
                <li>
                    <a href="ModelTrainingServlet">Train a model</a>
                    <span>Pick the dataset, set the parameters and watch the progress bar.</span>
                </li>
                <li>
                    <a href="ExperimentTrackingServlet">Log an experiment</a>
                    <span>Record the parameters and the result so you can compare runs later.</span>
                </li>
                <li>
                    <a href="CollaborationServlet">Join a project</a>
                    <span>Ask to collaborate on a project. An admin approves the request.</span>
                </li>
            </ol>
        </div>
<% } %>
    </div>
</body>
</html>

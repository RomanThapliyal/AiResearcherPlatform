
<%@ page import="model.User" %>
<%!
    private static String attr(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;")
                .replace("\"", "&quot;")
                .replace("<", "&lt;")
                .replace(">", "&gt;");
    }
%>
<%
    User navUser = (User) session.getAttribute("user");
    boolean navAdmin = navUser != null && "ADMIN".equals(navUser.getRole());
%>
<script src="js/avatar.js"></script>
<div class="navbar">
    <div class="brand">AI R&D Platform - <%= navAdmin ? "Admin" : "Researcher" %></div>
    <div class="nav-links">
        <% if (navAdmin) { %>
            <a href="DashboardServlet">Dashboard</a>
            <a href="UserManagementServlet">Users</a>
            <a href="ResourceManagementServlet">Resources</a>
            <a href="ProjectManagementServlet">Projects</a>
            <a href="UsageMonitoringServlet">Usage Logs</a>
            <a href="CollaborationServlet">Collaborations</a>
        <% } else { %>
            <a href="DashboardServlet">Dashboard</a>
            <a href="DatasetManagementServlet">Datasets</a>
            <a href="ModelTrainingServlet">Models</a>
            <a href="ExperimentTrackingServlet">Experiments</a>
            <a href="CollaborationServlet">Collaborations</a>
        <% } %>
        <% if (navUser != null) { %>
            <a href="ProfileServlet" class="nav-user" title="<%= attr(navUser.getName()) %>">
                <img class="avatar-sm"
                     data-name="<%= attr(navUser.getName()) %>"
                     src="ProfilePictureServlet?userId=<%= navUser.getUserID() %>"
                     alt=""
                     style="width:28px;height:28px;min-width:28px;max-width:28px;border-radius:50%;object-fit:cover;vertical-align:middle;margin-right:8px;">
                Profile
            </a>
        <% } %>
        <a href="LogoutServlet">Logout</a>
    </div>
</div>

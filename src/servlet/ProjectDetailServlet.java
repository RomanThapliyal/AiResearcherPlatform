package servlet;

import java.io.IOException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import dao.ProjectDAO;
import model.Collaboration;
import model.Project;
import model.User;
import service.AdminService;
import service.ResearcherService;

/**
 * Shows one project: its details, team and collaboration requests.
 * Read-only. Any signed-in user can open it.
 */
@WebServlet("/ProjectDetailServlet")
public class ProjectDetailServlet extends HttpServlet {

    private ResearcherService researcherService = new ResearcherService();
    private AdminService adminService = new AdminService();
    private ProjectDAO projectDAO = new ProjectDAO();

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        User user = (session == null) ? null : (User) session.getAttribute("user");
        if (user == null) {
            response.sendRedirect("login.html");
            return;
        }

        int projectId;
        try {
            projectId = Integer.parseInt(request.getParameter("projectId"));
        } catch (NumberFormatException e) {
            response.sendRedirect("DashboardServlet");
            return;
        }

        Project project = null;
        List<Project> projects = adminService.getAllProjects();
        if (projects != null) {
            for (Project p : projects) {
                if (p.getProjectID() == projectId) {
                    project = p;
                    break;
                }
            }
        }

        if (project == null) {
            response.sendRedirect("DashboardServlet");
            return;
        }

        List<Collaboration> collaborations = researcherService.getCollaborationsForProject(projectId);
        if (collaborations == null) {
            collaborations = new ArrayList<>();
        }

        // team = listed team members plus researchers with an accepted request
        Set<Integer> memberIds = new LinkedHashSet<>(projectDAO.getTeamForProject(projectId));
        for (Collaboration c : collaborations) {
            if ("ACTIVE".equals(c.getStatus())) {
                memberIds.add(c.getInitiatedBy());
            }
        }

        // this user's own open request, if any
        String myRequestStatus = null;
        for (Collaboration c : collaborations) {
            if (c.getInitiatedBy() == user.getUserID()
                    && ("PENDING".equals(c.getStatus()) || "ACTIVE".equals(c.getStatus()))) {
                myRequestStatus = c.getStatus();
            }
        }

        Map<Integer, String> userNames = new HashMap<>();
        List<User> allUsers = adminService.getAllUsers();
        if (allUsers != null) {
            for (User u : allUsers) {
                userNames.put(u.getUserID(), u.getName());
            }
        }

        request.setAttribute("project", project);
        request.setAttribute("memberIds", new ArrayList<>(memberIds));
        request.setAttribute("collaborations", collaborations);
        request.setAttribute("userNames", userNames);
        request.setAttribute("isMember", memberIds.contains(user.getUserID()));
        request.setAttribute("myRequestStatus", myRequestStatus);

        request.getRequestDispatcher("project_detail.jsp").forward(request, response);
    }
}

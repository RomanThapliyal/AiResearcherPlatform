package servlet;

import java.io.IOException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import model.Collaboration;
import model.Dataset;
import model.MLModel;
import model.Project;
import model.User;
import service.AdminService;
import service.ResearcherService;

/**
 * Landing page after login. Shows a summary for the signed-in role.
 * Only reads data; it changes nothing.
 */
@WebServlet("/DashboardServlet")
public class DashboardServlet extends HttpServlet {

    private AdminService adminService = new AdminService();
    private ResearcherService researcherService = new ResearcherService();

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        User user = (session == null) ? null : (User) session.getAttribute("user");
        if (user == null) {
            response.sendRedirect("login.html");
            return;
        }

        List<Project> projects = adminService.getAllProjects();

        // Collaboration requests that are still waiting for a decision
        List<Collaboration> pending = new ArrayList<>();
        for (Project p : projects) {
            List<Collaboration> list = researcherService.getCollaborationsForProject(p.getProjectID());
            if (list == null) {
                continue;
            }
            for (Collaboration c : list) {
                if ("PENDING".equals(c.getStatus())) {
                    pending.add(c);
                }
            }
        }

        if ("ADMIN".equals(user.getRole())) {
            List<User> users = adminService.getAllUsers();

            int researchers = 0;
            int admins = 0;
            Map<Integer, String> userNames = new HashMap<>();
            for (User u : users) {
                userNames.put(u.getUserID(), u.getName());
                if ("ADMIN".equals(u.getRole())) {
                    admins++;
                } else {
                    researchers++;
                }
            }

            int activeProjects = 0;
            for (Project p : projects) {
                if ("ACTIVE".equals(p.getStatus())) {
                    activeProjects++;
                }
            }

            // newest five projects, newest first
            List<Project> recent = new ArrayList<>();
            for (int i = projects.size() - 1; i >= 0 && recent.size() < 5; i--) {
                recent.add(projects.get(i));
            }

            request.setAttribute("userCount", users.size());
            request.setAttribute("researcherCount", researchers);
            request.setAttribute("adminCount", admins);
            request.setAttribute("projectCount", projects.size());
            request.setAttribute("activeProjectCount", activeProjects);
            request.setAttribute("pending", pending);
            request.setAttribute("recentProjects", recent);
            request.setAttribute("userNames", userNames);

        } else {
            List<Dataset> datasets = researcherService.getMyDatasets(user.getUserID());
            List<MLModel> models = researcherService.getMyModels(user.getUserID());

            int myPending = 0;
            for (Collaboration c : pending) {
                if (c.getInitiatedBy() == user.getUserID()) {
                    myPending++;
                }
            }

            request.setAttribute("datasetCount", datasets == null ? 0 : datasets.size());
            request.setAttribute("modelCount", models == null ? 0 : models.size());
            request.setAttribute("myPendingCount", myPending);
        }

        request.getRequestDispatcher("dashboard.jsp").forward(request, response);
    }
}

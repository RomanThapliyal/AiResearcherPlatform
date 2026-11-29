package servlet;

import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import dao.ProfileDAO;
import dao.ProjectDAO;
import model.Collaboration;
import model.Profile;
import model.Project;
import model.User;
import service.AdminService;
import service.ResearcherService;

/**
 * Read-only profile of any user, opened by clicking a name or picture.
 * the current user's own profile goes to the editable page instead.
 */
@WebServlet("/UserProfileServlet")
public class UserProfileServlet extends HttpServlet {

    private AdminService adminService = new AdminService();
    private ResearcherService researcherService = new ResearcherService();
    private ProjectDAO projectDAO = new ProjectDAO();
    private ProfileDAO profileDAO = new ProfileDAO();

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        User viewer = (session == null) ? null : (User) session.getAttribute("user");
        if (viewer == null) {
            response.sendRedirect("login.html");
            return;
        }

        int userId;
        try {
            userId = Integer.parseInt(request.getParameter("userId"));
        } catch (NumberFormatException e) {
            response.sendRedirect("DashboardServlet");
            return;
        }

        if (userId == viewer.getUserID()) {
            response.sendRedirect("ProfileServlet");
            return;
        }

        User target = null;
        List<User> users = adminService.getAllUsers();
        if (users != null) {
            for (User u : users) {
                if (u.getUserID() == userId) {
                    target = u;
                    break;
                }
            }
        }
        if (target == null) {
            response.sendRedirect("DashboardServlet");
            return;
        }

        Profile profile = profileDAO.getProfileByUserID(userId);

        // projects this person is on: listed in the team, or has an accepted request
        List<Project> theirProjects = new ArrayList<>();
        List<Project> projects = adminService.getAllProjects();
        if (projects != null) {
            for (Project p : projects) {
                boolean member = projectDAO.getTeamForProject(p.getProjectID()).contains(userId);
                if (!member) {
                    List<Collaboration> list = researcherService.getCollaborationsForProject(p.getProjectID());
                    if (list != null) {
                        for (Collaboration c : list) {
                            if (c.getInitiatedBy() == userId && "ACTIVE".equals(c.getStatus())) {
                                member = true;
                                break;
                            }
                        }
                    }
                }
                if (member) {
                    theirProjects.add(p);
                }
            }
        }

        request.setAttribute("target", target);
        request.setAttribute("profile", profile);
        request.setAttribute("theirProjects", theirProjects);
        request.getRequestDispatcher("user_profile.jsp").forward(request, response);
    }
}

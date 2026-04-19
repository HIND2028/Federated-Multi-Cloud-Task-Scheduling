package com.cloudscheduler.servlet;

import com.cloudscheduler.dao.*;
import com.cloudscheduler.model.User;
import javax.servlet.*;
import javax.servlet.http.*;
import java.io.IOException;

public class AdminServlet extends HttpServlet {

    private UserDAO userDAO = new UserDAO();
    private TaskDAO taskDAO = new TaskDAO();
    private CloudNodeDAO nodeDAO = new CloudNodeDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || !"admin".equals(session.getAttribute("role"))) {
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        String action = req.getParameter("action");
        if (action == null) action = "dashboard";

        switch (action) {
            case "users":
                req.setAttribute("users", userDAO.getAllUsers());
                req.getRequestDispatcher("/admin/users.jsp").forward(req, resp);
                break;
            case "toggleUser":
                int uid = Integer.parseInt(req.getParameter("id"));
                String st = req.getParameter("status");
                userDAO.updateUserStatus(uid, st);
                resp.sendRedirect(req.getContextPath() + "/admin?action=users");
                break;
            case "deleteUser":
                int did = Integer.parseInt(req.getParameter("id"));
                userDAO.deleteUser(did);
                resp.sendRedirect(req.getContextPath() + "/admin?action=users");
                break;
            case "tasks":
                req.setAttribute("tasks", taskDAO.getAllTasks());
                req.getRequestDispatcher("/admin/tasks.jsp").forward(req, resp);
                break;
            case "nodes":
                req.setAttribute("nodes", nodeDAO.getAllNodes());
                req.getRequestDispatcher("/admin/nodes.jsp").forward(req, resp);
                break;
            default:
                // Dashboard stats
                req.setAttribute("totalUsers",     userDAO.getTotalUsers());
                req.setAttribute("totalTasks",     taskDAO.getTotalTasks());
                req.setAttribute("completedTasks", taskDAO.getCompletedTasks());
                req.setAttribute("pendingTasks",   taskDAO.getPendingTasks());
                req.setAttribute("failedTasks",    taskDAO.getFailedTasks());
                req.setAttribute("runningTasks",   taskDAO.getRunningTasks());
                req.setAttribute("totalNodes",     nodeDAO.getTotalNodes());
                req.setAttribute("onlineNodes",    nodeDAO.getOnlineNodeCount());
                req.setAttribute("avgCpu",         nodeDAO.getAvgCpuUsage());
                req.setAttribute("avgMemory",      nodeDAO.getAvgMemoryUsage());
                req.setAttribute("allUsers",       userDAO.getAllUsers());
                req.setAttribute("allNodes",       nodeDAO.getAllNodes());
                req.getRequestDispatcher("/admin/dashboard.jsp").forward(req, resp);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        doGet(req, resp);
    }
}

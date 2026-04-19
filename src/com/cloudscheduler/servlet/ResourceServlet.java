package com.cloudscheduler.servlet;

import com.cloudscheduler.dao.CloudNodeDAO;
import javax.servlet.*;
import javax.servlet.http.*;
import java.io.IOException;

public class ResourceServlet extends HttpServlet {
    private CloudNodeDAO nodeDAO = new CloudNodeDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }
        req.setAttribute("nodes", nodeDAO.getAllNodes());
        req.setAttribute("avgCpu", nodeDAO.getAvgCpuUsage());
        req.setAttribute("avgMemory", nodeDAO.getAvgMemoryUsage());
        req.getRequestDispatcher("/user/resources.jsp").forward(req, resp);
    }
}

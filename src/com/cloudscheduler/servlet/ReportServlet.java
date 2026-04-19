package com.cloudscheduler.servlet;

import com.cloudscheduler.dao.*;
import javax.servlet.*;
import javax.servlet.http.*;
import java.io.IOException;

public class ReportServlet extends HttpServlet {

    private SchedulingResultDAO srDAO = new SchedulingResultDAO();
    private TaskDAO taskDAO = new TaskDAO();
    private CloudNodeDAO nodeDAO = new CloudNodeDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        String role = (String) session.getAttribute("role");
        req.setAttribute("metrics",     srDAO.getMetricsForCharts());
        req.setAttribute("results",     srDAO.getAllResults());
        req.setAttribute("avgExecTime", srDAO.getAvgExecutionTime());
        req.setAttribute("avgCost",     srDAO.getAvgCost());
        req.setAttribute("totalTasks",  taskDAO.getTotalTasks());
        req.setAttribute("completed",   taskDAO.getCompletedTasks());
        req.setAttribute("failed",      taskDAO.getFailedTasks());
        req.setAttribute("nodes",       nodeDAO.getAllNodes());

        if ("admin".equals(role)) {
            req.getRequestDispatcher("/admin/reports.jsp").forward(req, resp);
        } else {
            req.getRequestDispatcher("/user/reports.jsp").forward(req, resp);
        }
    }
}

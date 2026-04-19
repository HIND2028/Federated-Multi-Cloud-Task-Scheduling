package com.cloudscheduler.servlet;

import com.cloudscheduler.dao.TaskDAO;
import com.cloudscheduler.model.Task;
import com.cloudscheduler.model.User;
import javax.servlet.*;
import javax.servlet.http.*;
import java.io.IOException;
import java.sql.Timestamp;
import java.text.SimpleDateFormat;

public class TaskServlet extends HttpServlet {

    private TaskDAO taskDAO = new TaskDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }
        String action = req.getParameter("action");
        if ("delete".equals(action)) {
            int taskId = Integer.parseInt(req.getParameter("id"));
            taskDAO.deleteTask(taskId);
            resp.sendRedirect(req.getContextPath() + "/user/tasks.jsp?msg=deleted");
            return;
        }
        req.getRequestDispatcher("/user/tasks.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        User user = (User) session.getAttribute("user");

        try {
            Task task = new Task();
            task.setUserId(user.getId());
            task.setTaskName(req.getParameter("taskName"));
            task.setTaskType(req.getParameter("taskType"));
            task.setTaskSize(Double.parseDouble(req.getParameter("taskSize")));
            task.setBudget(Double.parseDouble(req.getParameter("budget")));
            task.setPriority(req.getParameter("priority"));
            task.setDescription(req.getParameter("description"));

            String deadlineStr = req.getParameter("deadline");
            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd'T'HH:mm");
            java.util.Date parsed = sdf.parse(deadlineStr);
            task.setDeadline(new Timestamp(parsed.getTime()));

            if (taskDAO.createTask(task)) {
                resp.sendRedirect(req.getContextPath() + "/schedule?taskId=latest&userId=" + user.getId());
            } else {
                req.setAttribute("error", "Failed to submit task.");
                req.getRequestDispatcher("/user/submit-task.jsp").forward(req, resp);
            }
        } catch (Exception e) {
            req.setAttribute("error", "Invalid input: " + e.getMessage());
            req.getRequestDispatcher("/user/submit-task.jsp").forward(req, resp);
        }
    }
}

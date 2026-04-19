package com.cloudscheduler.servlet;

import com.cloudscheduler.algorithm.*;
import com.cloudscheduler.dao.*;
import com.cloudscheduler.model.*;
import javax.servlet.*;
import javax.servlet.http.*;
import java.io.IOException;
import java.util.*;

public class SchedulerServlet extends HttpServlet {

    private TaskDAO taskDAO = new TaskDAO();
    private CloudNodeDAO nodeDAO = new CloudNodeDAO();
    private SchedulingResultDAO resultDAO = new SchedulingResultDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        User user = (User) session.getAttribute("user");
        int userId = user.getId();

        // Get the latest pending task for this user
        List<Task> userTasks = taskDAO.getTasksByUser(userId);
        Task task = null;
        for (Task t : userTasks) {
            if ("pending".equals(t.getStatus())) { task = t; break; }
        }

        if (task == null) {
            resp.sendRedirect(req.getContextPath() + "/user/tasks.jsp?msg=no_pending");
            return;
        }

        List<CloudNode> onlineNodes = nodeDAO.getOnlineNodes();
        if (onlineNodes.isEmpty()) {
            req.setAttribute("error", "No cloud nodes available.");
            req.getRequestDispatcher("/user/submit-task.jsp").forward(req, resp);
            return;
        }

        // === NSGA-II Optimization ===
        NSGAIIAlgorithm nsga = new NSGAIIAlgorithm(onlineNodes, task.getTaskSize(), task.getBudget());
        NSGAIIAlgorithm.NSGAResult nsgaResult = nsga.optimize();

        // === RL Agent Refinement ===
        RLAgent rl = new RLAgent();
        int rlNodeIdx = rl.selectNode(task.getPriority(), onlineNodes);

        // Combine: NSGA gives Pareto-optimal node; RL validates / refines
        // If RL agrees or NSGA node has lower load, use NSGA; otherwise use RL
        CloudNode selectedNode;
        int selectedIdx;
        if (nsgaResult != null && nsgaResult.bestNode.getLoadScore() <= onlineNodes.get(rlNodeIdx).getLoadScore()) {
            selectedNode = nsgaResult.bestNode;
            selectedIdx = nsgaResult.bestNodeIndex;
        } else {
            selectedNode = onlineNodes.get(rlNodeIdx);
            selectedIdx = rlNodeIdx;
        }

        // === Load Balancer ===
        double balanceBefore = LoadBalancer.computeBalanceScore(onlineNodes);
        LoadBalancer.simulateLoadUpdate(selectedNode, task.getTaskSize());
        double balanceAfter = LoadBalancer.computeBalanceScore(onlineNodes);

        // Calculate execution metrics
        double execTime = nsgaResult != null ? nsgaResult.executionTime :
                (task.getTaskSize() / Math.max(1, selectedNode.getCpuCapacity() - selectedNode.getCpuUsed())) * 10;
        double cost = task.getTaskSize() * selectedNode.getCostPerUnit();

        // RL reward update
        double reward = rl.updateQTable(task.getPriority(), onlineNodes, selectedIdx, execTime, cost, true);

        // Update task status
        taskDAO.updateTaskStatus(task.getId(), "scheduled");

        // Save scheduling result
        SchedulingResult sr = new SchedulingResult();
        sr.setTaskId(task.getId());
        sr.setNodeId(selectedNode.getId());
        sr.setAlgorithmUsed("NSGA-II+RL");
        sr.setExecutionTime(execTime);
        sr.setCost(cost);
        sr.setCpuUtilized(Math.min(task.getTaskSize() * 0.5, selectedNode.getCpuCapacity()));
        sr.setMemoryUtilized(Math.min(task.getTaskSize() * 0.3, selectedNode.getMemoryCapacity()));
        sr.setParetoRank(nsgaResult != null ? nsgaResult.paretoRank : 1);
        sr.setRlReward(reward);
        sr.setLoadBalanceScore((balanceBefore + balanceAfter) / 2.0);
        resultDAO.saveResult(sr);

        // Update node load in DB
        nodeDAO.updateNodeLoad(selectedNode.getId(), selectedNode.getCpuUsed(), selectedNode.getMemoryUsed());

        // Mark task as completed (simulation)
        taskDAO.updateTaskStatus(task.getId(), "completed");

        // Pass data to JSP
        req.setAttribute("task", task);
        req.setAttribute("selectedNode", selectedNode);
        req.setAttribute("sr", sr);
        req.setAttribute("nsgaResult", nsgaResult);
        req.setAttribute("rlReward", reward);
        req.setAttribute("allNodes", onlineNodes);
        req.getRequestDispatcher("/user/schedule-result.jsp").forward(req, resp);
    }
}

<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.cloudscheduler.model.*,com.cloudscheduler.dao.*,java.util.*" %>
<%
    HttpSession sess = request.getSession(false);
    if(sess==null||sess.getAttribute("user")==null){ response.sendRedirect("../login.jsp"); return; }
    User user = (User)sess.getAttribute("user");
    TaskDAO tDao = new TaskDAO();
    List<Task> tasks = tDao.getTasksByUser(user.getId());
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
<title>My Tasks - CloudScheduler</title>
<link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">
</head>
<body> 
<div class="layout">
  <aside class="sidebar">
    <div class="sidebar-brand"><div class="brand-icon">☁️</div><div class="brand-text"><h2>CloudScheduler</h2><span>User Portal</span></div></div>
    <nav class="sidebar-nav">
      <a href="<%= request.getContextPath() %>/user/dashboard.jsp" class="nav-item"><span class="nav-icon"><i class="fas fa-home"></i></span> Dashboard</a>
      <a href="<%= request.getContextPath() %>/user/submit-task.jsp" class="nav-item"><span class="nav-icon"><i class="fas fa-plus-circle"></i></span> Submit Task</a>
      <a href="<%= request.getContextPath() %>/user/tasks.jsp" class="nav-item active"><span class="nav-icon"><i class="fas fa-tasks"></i></span> My Tasks</a>
      <a href="<%= request.getContextPath() %>/resource" class="nav-item"><span class="nav-icon"><i class="fas fa-server"></i></span> Resources</a>
      <a href="<%= request.getContextPath() %>/report" class="nav-item"><span class="nav-icon"><i class="fas fa-chart-bar"></i></span> My Reports</a>
      <a href="<%= request.getContextPath() %>/logout" class="nav-item"><span class="nav-icon"><i class="fas fa-sign-out-alt"></i></span> Logout</a>
    </nav>
    <div class="sidebar-footer"><div class="user-info"><div class="user-avatar"><%= user.getUsername().substring(0,1).toUpperCase() %></div><div class="user-details"><span><%= user.getUsername() %></span><small>Cloud User</small></div></div></div>
  </aside>
  <div class="main-content">
    <div class="topbar">
      <div class="topbar-left"><h3>My Tasks</h3><p><%= tasks.size() %> submitted tasks</p></div>
      <div class="topbar-right">
        <a href="submit-task.jsp" class="btn btn-primary btn-sm"><i class="fas fa-plus"></i> New Task</a>
        <div class="topbar-user" onclick="location.href='../logout'"><div class="ta"><%= user.getUsername().substring(0,1).toUpperCase() %></div><span><%= user.getUsername() %></span></div>
      </div>
    </div>
    <div class="page-content">
      <div class="page-header">
        <div class="page-header-info">
          <div class="breadcrumb"><a href="dashboard.jsp">Dashboard</a> / <span>My Tasks</span></div>
          <h1>Task Management</h1>
          <p>Monitor and manage your submitted cloud tasks</p>
        </div>
      </div>

      <% String msg=request.getParameter("msg"); if(msg!=null){ %>
        <div class="alert alert-<%= "deleted".equals(msg)?"danger":"success" %>">
          <i class="fas fa-<%= "deleted".equals(msg)?"trash":"check-circle" %>"></i>
          <%= "deleted".equals(msg)?"Task deleted successfully.":"no_pending".equals(msg)?"No pending tasks to schedule.":"Action completed." %>
        </div>
      <% } %>

      <div class="card">
        <div class="card-header">
          <h4><i class="fas fa-list-alt" style="color:var(--pink-500)"></i> Task List</h4>
          <div style="display:flex;gap:8px;">
            <input type="text" id="search" class="form-control" placeholder="Search..." style="width:180px;padding:6px 12px;">
            <select id="filterStatus" class="form-control" style="width:140px;padding:6px 12px;">
              <option value="">All Status</option>
              <option value="pending">Pending</option>
              <option value="completed">Completed</option>
              <option value="failed">Failed</option>
            </select>
          </div>
        </div>

        <% if(tasks.isEmpty()) { %>
        <div class="card-body" style="text-align:center;padding:60px;">
          <div style="font-size:3.5rem;margin-bottom:14px;">📭</div>
          <h3 style="color:var(--gray-500);">No tasks submitted yet</h3>
          <p>Ready to schedule your first cloud workload?</p>
          <a href="submit-task.jsp" class="btn btn-primary mt-3"><i class="fas fa-rocket"></i> Submit First Task</a>
        </div>
        <% } else { %>
        <div class="card-body" style="padding:0;">
          <div class="table-responsive">
            <table id="taskTable">
              <thead><tr><th>#</th><th>Task Name</th><th>Type</th><th>Size (GB)</th><th>Budget (₹)</th><th>Priority</th><th>Status</th><th>Deadline</th><th>Submitted</th><th>Actions</th></tr></thead>
              <tbody>
                <% for(Task t:tasks){ %>
                <tr data-status="<%= t.getStatus() %>">
                  <td>#<%= t.getId() %></td>
                  <td>
                    <strong><%= t.getTaskName() %></strong>
                    <% if(t.getDescription()!=null&&!t.getDescription().isEmpty()){ %><br><small style="color:var(--gray-400);font-size:.72rem;"><%= t.getDescription().length()>50?t.getDescription().substring(0,50)+"...":t.getDescription() %></small><% } %>
                  </td>
                  <td><span class="badge badge-secondary"><%= t.getTaskType() %></span></td>
                  <td><%= t.getTaskSize() %></td>
                  <td>₹<%= String.format("%.2f",t.getBudget()) %></td>
                  <td><span class="badge <%= "critical".equals(t.getPriority())?"badge-danger":"high".equals(t.getPriority())?"badge-primary":"medium".equals(t.getPriority())?"badge-warning":"badge-secondary" %>"><%= t.getPriority() %></span></td>
                  <td><span class="badge <%= "completed".equals(t.getStatus())?"badge-success":"pending".equals(t.getStatus())?"badge-warning":"failed".equals(t.getStatus())?"badge-danger":"badge-info" %>">
                    <i class="fas fa-<%= "completed".equals(t.getStatus())?"check-circle":"pending".equals(t.getStatus())?"hourglass-half":"failed".equals(t.getStatus())?"times-circle":"spinner" %>"></i>
                    <%= t.getStatus() %></span>
                  </td>
                  <td style="font-size:.78rem;color:var(--gray-500);"><%= t.getDeadline()!=null?t.getDeadline().toString().substring(0,16):"-" %></td>
                  <td style="font-size:.78rem;color:var(--gray-400);"><%= t.getSubmittedAt().toString().substring(0,10) %></td>
                  <td>
                    <div style="display:flex;gap:5px;">
                      <% if("pending".equals(t.getStatus())) { %>
                        <a href="../schedule" class="btn btn-sm btn-primary" title="Run NSGA-II+RL Scheduler"><i class="fas fa-play"></i> Schedule</a>
                      <% } %>
                      <a href="../task?action=delete&id=<%= t.getId() %>" class="btn btn-sm btn-danger" onclick="return confirm('Delete this task?')" title="Delete Task"><i class="fas fa-trash"></i></a>
                    </div>
                  </td>
                </tr>
                <% } %>
              </tbody>
            </table>
          </div>
        </div>
        <% } %>
      </div>
    </div>
  </div>
</div>
<script>
function filterTable(){
  const q=document.getElementById('search').value.toLowerCase();
  const status=document.getElementById('filterStatus').value;
  document.querySelectorAll('#taskTable tbody tr').forEach(row=>{
    const matchQ=row.textContent.toLowerCase().includes(q);
    const matchS=!status||row.dataset.status===status;
    row.style.display=matchQ&&matchS?'':'none';
  });
}
document.getElementById('search').addEventListener('input',filterTable);
document.getElementById('filterStatus').addEventListener('change',filterTable);
</script>
</body></html>

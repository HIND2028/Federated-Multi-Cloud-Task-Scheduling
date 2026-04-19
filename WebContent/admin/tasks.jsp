<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.cloudscheduler.model.*,com.cloudscheduler.dao.*,java.util.*" %>
<%
    HttpSession sess = request.getSession(false);
    if(sess==null||!"admin".equals(sess.getAttribute("role"))){ response.sendRedirect("../login.jsp"); return; }
    User adminUser = (User)sess.getAttribute("user");
    TaskDAO tDao = new TaskDAO();
    List<Task> tasks = tDao.getAllTasks();
%> 
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
<title>Task Management - Admin</title>
<link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">
</head>
<body>
<div class="layout">
  <aside class="sidebar">
    <div class="sidebar-brand"><div class="brand-icon">☁️</div><div class="brand-text"><h2>CloudScheduler</h2><span>Admin Panel</span></div></div>
    <nav class="sidebar-nav">
      <a href="<%= request.getContextPath() %>/admin/dashboard.jsp" class="nav-item"><span class="nav-icon"><i class="fas fa-tachometer-alt"></i></span> Dashboard</a>
      <a href="<%= request.getContextPath() %>/admin?action=users" class="nav-item"><span class="nav-icon"><i class="fas fa-users"></i></span> Users</a>
      <a href="<%= request.getContextPath() %>/admin?action=tasks" class="nav-item active"><span class="nav-icon"><i class="fas fa-tasks"></i></span> All Tasks</a>
      <a href="<%= request.getContextPath() %>/admin?action=nodes" class="nav-item"><span class="nav-icon"><i class="fas fa-server"></i></span> Cloud Nodes</a>
      <a href="<%= request.getContextPath() %>/admin/reports.jsp" class="nav-item"><span class="nav-icon"><i class="fas fa-chart-bar"></i></span> Reports</a>
      <a href="<%= request.getContextPath() %>/logout" class="nav-item"><span class="nav-icon"><i class="fas fa-sign-out-alt"></i></span> Logout</a>
    </nav>
    <div class="sidebar-footer"><div class="user-info"><div class="user-avatar"><%= adminUser.getUsername().substring(0,1).toUpperCase() %></div><div class="user-details"><span><%= adminUser.getUsername() %></span><small>Administrator</small></div></div></div>
  </aside>
  <div class="main-content">
    <div class="topbar">
      <div class="topbar-left"><h3>Task Management</h3><p>All <%= tasks.size() %> submitted tasks</p></div>
      <div class="topbar-right">
        <div class="topbar-user" onclick="location.href='<%= request.getContextPath() %>/logout'"><div class="ta"><%= adminUser.getUsername().substring(0,1).toUpperCase() %></div><span><%= adminUser.getUsername() %></span></div>
      </div>
    </div>
    <div class="page-content">
      <div class="page-header">
        <div class="page-header-info">
          <div class="breadcrumb"><a href="<%= request.getContextPath() %>/admin/dashboard.jsp">Dashboard</a> / <span>Tasks</span></div>
          <h1>All Tasks</h1>
          <p>Monitor and manage task submissions from all users</p>
        </div>
      </div>

      <!-- Summary Stats -->
      <div style="display:grid;grid-template-columns:repeat(5,1fr);gap:14px;margin-bottom:24px;">
        <% int c=0,p=0,r=0,f=0; for(Task t:tasks){ if("completed".equals(t.getStatus()))c++; else if("pending".equals(t.getStatus()))p++; else if("running".equals(t.getStatus()))r++; else if("failed".equals(t.getStatus()))f++; } %>
        <div class="card" style="text-align:center;padding:16px;"><div style="font-size:1.6rem;font-weight:800;color:var(--pink-600);"><%= tasks.size() %></div><div style="font-size:.75rem;color:var(--gray-500);">Total</div></div>
        <div class="card" style="text-align:center;padding:16px;"><div style="font-size:1.6rem;font-weight:800;color:var(--success);"><%= c %></div><div style="font-size:.75rem;color:var(--gray-500);">Completed</div></div>
        <div class="card" style="text-align:center;padding:16px;"><div style="font-size:1.6rem;font-weight:800;color:var(--warning);"><%= p %></div><div style="font-size:.75rem;color:var(--gray-500);">Pending</div></div>
        <div class="card" style="text-align:center;padding:16px;"><div style="font-size:1.6rem;font-weight:800;color:var(--info);"><%= r %></div><div style="font-size:.75rem;color:var(--gray-500);">Running</div></div>
        <div class="card" style="text-align:center;padding:16px;"><div style="font-size:1.6rem;font-weight:800;color:var(--danger);"><%= f %></div><div style="font-size:.75rem;color:var(--gray-500);">Failed</div></div>
      </div>

      <div class="card">
        <div class="card-header">
          <h4><i class="fas fa-list-alt" style="color:var(--purple-500)"></i> Task List</h4>
          <input type="text" id="searchTask" class="form-control" placeholder="Search tasks..." style="width:200px;padding:6px 12px;">
        </div>
        <div class="card-body" style="padding:0;">
          <div class="table-responsive">
            <table id="taskTable">
              <thead><tr><th>#</th><th>Task Name</th><th>User</th><th>Type</th><th>Size (GB)</th><th>Budget (₹)</th><th>Priority</th><th>Status</th><th>Deadline</th><th>Submitted</th></tr></thead>
              <tbody>
                <% for(Task t : tasks) { %>
                <tr>
                  <td>#<%= t.getId() %></td>
                  <td><strong><%= t.getTaskName() %></strong><br><small style="color:var(--gray-400);font-size:.72rem;"><%= t.getDescription() != null && t.getDescription().length()>40 ? t.getDescription().substring(0,40)+"..." : (t.getDescription()!=null?t.getDescription():"") %></small></td>
                  <td><span style="background:var(--pink-50);color:var(--pink-700);padding:2px 8px;border-radius:5px;font-size:.78rem;font-weight:600;"><%= t.getUsername() %></span></td>
                  <td><span class="badge badge-secondary"><%= t.getTaskType() %></span></td>
                  <td><%= t.getTaskSize() %></td>
                  <td>₹<%= String.format("%.2f", t.getBudget()) %></td>
                  <td><span class="badge <%= "critical".equals(t.getPriority())?"badge-danger":"high".equals(t.getPriority())?"badge-primary":"medium".equals(t.getPriority())?"badge-warning":"badge-secondary" %>"><%= t.getPriority() %></span></td>
                  <td><span class="badge <%= "completed".equals(t.getStatus())?"badge-success":"pending".equals(t.getStatus())?"badge-warning":"failed".equals(t.getStatus())?"badge-danger":"running".equals(t.getStatus())?"badge-info":"badge-secondary" %>"><%= t.getStatus() %></span></td>
                  <td style="font-size:.78rem;color:var(--gray-500);"><%= t.getDeadline() != null ? t.getDeadline().toString().substring(0,16) : "-" %></td>
                  <td style="font-size:.78rem;color:var(--gray-400);"><%= t.getSubmittedAt().toString().substring(0,16) %></td>
                </tr>
                <% } %>
              </tbody>
            </table>
          </div>
        </div>
      </div>
    </div>
  </div>
</div>
<script>
document.getElementById('searchTask').addEventListener('input', function() {
  const q = this.value.toLowerCase();
  document.querySelectorAll('#taskTable tbody tr').forEach(r => { r.style.display = r.textContent.toLowerCase().includes(q)?'':'none'; });
});
</script>
</body></html>

<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.cloudscheduler.model.*,com.cloudscheduler.dao.*,java.util.*" %>
<%
    HttpSession sess = request.getSession(false);
    if(sess==null||!"admin".equals(sess.getAttribute("role"))){ response.sendRedirect("../login.jsp"); return; }
    User adminUser = (User)sess.getAttribute("user");
    UserDAO uDao = new UserDAO();
    List<User> users = uDao.getAllUsers();
%>
<!DOCTYPE html> 
<html lang="en">
<head>
<meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
<title>User Management - Admin</title>
<link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">
</head>
<body>
<div class="layout">
  <aside class="sidebar">
    <div class="sidebar-brand"><div class="brand-icon">☁️</div><div class="brand-text"><h2>CloudScheduler</h2><span>Admin Panel</span></div></div>
    <nav class="sidebar-nav">
      <div class="nav-section-label">Main</div>
      <a href="<%= request.getContextPath() %>/admin/dashboard.jsp" class="nav-item"><span class="nav-icon"><i class="fas fa-tachometer-alt"></i></span> Dashboard</a>
      <a href="<%= request.getContextPath() %>/admin?action=users" class="nav-item active"><span class="nav-icon"><i class="fas fa-users"></i></span> Users</a>
      <a href="<%= request.getContextPath() %>/admin?action=tasks" class="nav-item"><span class="nav-icon"><i class="fas fa-tasks"></i></span> All Tasks</a>
      <a href="<%= request.getContextPath() %>/admin?action=nodes" class="nav-item"><span class="nav-icon"><i class="fas fa-server"></i></span> Cloud Nodes</a>
      <div class="nav-section-label">Analytics</div>
      <a href="reports.jsp" class="nav-item"><span class="nav-icon"><i class="fas fa-chart-bar"></i></span> Reports</a>
      <a href="<%= request.getContextPath() %>/logout" class="nav-item"><span class="nav-icon"><i class="fas fa-sign-out-alt"></i></span> Logout</a>
    </nav>
    <div class="sidebar-footer"><div class="user-info"><div class="user-avatar"><%= adminUser.getUsername().substring(0,1).toUpperCase() %></div><div class="user-details"><span><%= adminUser.getUsername() %></span><small>Administrator</small></div></div></div>
  </aside>
  <div class="main-content">
    <div class="topbar">
      <div class="topbar-left"><h3>User Management</h3><p>Manage all registered users</p></div>
      <div class="topbar-right">
        <div class="topbar-user" onclick="location.href='<%= request.getContextPath() %>/logout'">
          <div class="ta"><%= adminUser.getUsername().substring(0,1).toUpperCase() %></div>
          <span><%= adminUser.getUsername() %></span>
        </div>
      </div>
    </div>
    <div class="page-content">
      <div class="page-header">
        <div class="page-header-info">
          <div class="breadcrumb"><a href="<%= request.getContextPath() %>/admin/dashboard.jsp">Dashboard</a> / <span>Users</span></div>
          <h1>User Management</h1>
          <p>Total <%= users.size() %> registered accounts</p>
        </div>
      </div>

      <div class="card">
        <div class="card-header">
          <h4><i class="fas fa-users" style="color:var(--pink-500)"></i> All Users</h4>
          <div style="display:flex;gap:8px;align-items:center;">
            <input type="text" id="searchUser" class="form-control" placeholder="Search users..." style="width:200px;padding:6px 12px;">
          </div>
        </div>
        <div class="card-body" style="padding:0;">
          <div class="table-responsive">
            <table id="usersTable">
              <thead>
                <tr><th>#</th><th>Avatar</th><th>Full Name</th><th>Username</th><th>Email</th><th>Role</th><th>Status</th><th>Last Login</th><th>Joined</th><th>Actions</th></tr>
              </thead>
              <tbody>
                <% for(User u : users) { %>
                <tr>
                  <td><%= u.getId() %></td>
                  <td><div style="width:34px;height:34px;background:linear-gradient(135deg,var(--pink-400),var(--pink-600));border-radius:50%;display:flex;align-items:center;justify-content:center;color:#fff;font-weight:700;font-size:.85rem;"><%= u.getUsername().substring(0,1).toUpperCase() %></div></td>
                  <td><strong><%= u.getFullName() != null ? u.getFullName() : "-" %></strong></td>
                  <td><code style="background:var(--gray-100);padding:2px 7px;border-radius:5px;font-size:.8rem;"><%= u.getUsername() %></code></td>
                  <td style="font-size:.82rem;color:var(--gray-600);"><%= u.getEmail() %></td>
                  <td><span class="badge <%= "admin".equals(u.getRole()) ? "badge-primary" : "badge-secondary" %>"><i class="fas fa-<%= "admin".equals(u.getRole()) ? "crown" : "user" %>" style="margin-right:3px;"></i><%= u.getRole() %></span></td>
                  <td><span class="badge <%= "active".equals(u.getStatus()) ? "badge-success" : "badge-danger" %>"><i class="fas fa-circle" style="font-size:.5rem;margin-right:4px;"></i><%= u.getStatus() %></span></td>
                  <td style="font-size:.78rem;color:var(--gray-400);"><%= u.getLastLogin() != null ? u.getLastLogin().toString().substring(0,16) : "Never" %></td>
                  <td style="font-size:.78rem;color:var(--gray-400);"><%= u.getCreatedAt() != null ? u.getCreatedAt().toString().substring(0,10) : "-" %></td>
                  <td>
                    <% if(!"admin".equals(u.getRole())) { %>
                    <div style="display:flex;gap:5px;">
                      <a href="../admin?action=toggleUser&id=<%= u.getId() %>&status=<%= "active".equals(u.getStatus()) ? "inactive" : "active" %>"
                         class="btn btn-sm <%= "active".equals(u.getStatus()) ? "btn-warning" : "btn-success" %>">
                        <i class="fas fa-<%= "active".equals(u.getStatus()) ? "ban" : "check" %>"></i>
                        <%= "active".equals(u.getStatus()) ? "Disable" : "Enable" %>
                      </a>
                      <a href="../admin?action=deleteUser&id=<%= u.getId() %>"
                         class="btn btn-sm btn-danger"
                         onclick="return confirm('Permanently delete user <%= u.getUsername() %>?')">
                        <i class="fas fa-trash"></i>
                      </a>
                    </div>
                    <% } else { %>
                      <span class="badge badge-primary"><i class="fas fa-shield-alt"></i> Protected</span>
                    <% } %>
                  </td>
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
document.getElementById('searchUser').addEventListener('input', function() {
  const q = this.value.toLowerCase();
  document.querySelectorAll('#usersTable tbody tr').forEach(row => {
    row.style.display = row.textContent.toLowerCase().includes(q) ? '' : 'none';
  });
});
</script>
</body></html>

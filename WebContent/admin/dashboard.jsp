<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.cloudscheduler.model.User" %>
<%
    HttpSession sess = request.getSession(false);
    if (sess == null || sess.getAttribute("user") == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    if (!"admin".equals(sess.getAttribute("role"))) {
        response.sendRedirect(request.getContextPath() + "/user/dashboard.jsp");
        return;
    }
    User adminUser = (User) sess.getAttribute("user"); 
    String currentPage = request.getServletPath();
%>
<%@ page import="com.cloudscheduler.dao.*" %>
<%@ page import="com.cloudscheduler.model.*" %>
<%@ page import="java.util.*" %>
<%
    UserDAO uDao = new UserDAO();
    TaskDAO tDao = new TaskDAO();
    CloudNodeDAO nDao = new CloudNodeDAO();
    SchedulingResultDAO srDao = new SchedulingResultDAO();

    int totalUsers     = uDao.getTotalUsers();
    int totalTasks     = tDao.getTotalTasks();
    int completedTasks = tDao.getCompletedTasks();
    int pendingTasks   = tDao.getPendingTasks();
    int failedTasks    = tDao.getFailedTasks();
    int runningTasks   = tDao.getRunningTasks();
    int totalNodes     = nDao.getTotalNodes();
    int onlineNodes    = nDao.getOnlineNodeCount();
    double avgCpu      = nDao.getAvgCpuUsage();
    double avgMemory   = nDao.getAvgMemoryUsage();
    double avgExecTime = srDao.getAvgExecutionTime();
    double avgCost     = srDao.getAvgCost();
    List<Map<String,Object>> metrics = srDao.getMetricsForCharts();
    List<User> allUsers = uDao.getAllUsers();
    List<CloudNode> allNodes = nDao.getAllNodes();
    List<Task> recentTasks = tDao.getAllTasks();
    List<SchedulingResult> recentResults = srDao.getAllResults();

    // Build JS arrays for charts
    StringBuilder dates = new StringBuilder("[");
    StringBuilder totalArr = new StringBuilder("[");
    StringBuilder compArr = new StringBuilder("[");
    StringBuilder execArr = new StringBuilder("[");
    StringBuilder costArr = new StringBuilder("[");
    StringBuilder cpuArr = new StringBuilder("[");
    StringBuilder memArr = new StringBuilder("[");
    StringBuilder thrputArr = new StringBuilder("[");
    StringBuilder energyArr = new StringBuilder("[");
    StringBuilder respArr = new StringBuilder("[");
    StringBuilder cloudAArr = new StringBuilder("[");
    StringBuilder cloudBArr = new StringBuilder("[");
    StringBuilder cloudCArr = new StringBuilder("[");

    int i = 0;
    for (Map<String,Object> m : metrics) {
        String sep = (i++ > 0) ? "," : "";
        dates.append(sep).append("'").append(m.get("date")).append("'");
        totalArr.append(sep).append(m.get("total_tasks"));
        compArr.append(sep).append(m.get("completed_tasks"));
        execArr.append(sep).append(m.get("avg_execution_time"));
        costArr.append(sep).append(m.get("avg_cost"));
        cpuArr.append(sep).append(m.get("avg_cpu_usage"));
        memArr.append(sep).append(m.get("avg_memory_usage"));
        thrputArr.append(sep).append(m.get("throughput"));
        energyArr.append(sep).append(m.get("energy_consumption"));
        respArr.append(sep).append(m.get("response_time"));
        cloudAArr.append(sep).append(m.get("cloud_a_load"));
        cloudBArr.append(sep).append(m.get("cloud_b_load"));
        cloudCArr.append(sep).append(m.get("cloud_c_load"));
    }
    dates.append("]"); totalArr.append("]"); compArr.append("]");
    execArr.append("]"); costArr.append("]"); cpuArr.append("]");
    memArr.append("]"); thrputArr.append("]"); energyArr.append("]");
    respArr.append("]"); cloudAArr.append("]"); cloudBArr.append("]"); cloudCArr.append("]");
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Admin Dashboard - CloudScheduler</title>
<link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">
<script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.0/dist/chart.umd.min.js"></script>
</head>
<body>
<div class="layout">

  <!-- Sidebar -->
  <aside class="sidebar">
    <div class="sidebar-brand">
      <div class="brand-icon">☁️</div>
      <div class="brand-text">
        <h2>CloudScheduler</h2>
        <span>Admin Panel</span>
      </div>
    </div>
    <nav class="sidebar-nav">
      <div class="nav-section-label">Main</div>
      <a href="dashboard.jsp" class="nav-item active">
        <span class="nav-icon"><i class="fas fa-tachometer-alt"></i></span> Dashboard
      </a>
      <a href="<%= request.getContextPath() %>/admin?action=users" class="nav-item">
        <span class="nav-icon"><i class="fas fa-users"></i></span> Users
        <span class="badge"><%= totalUsers %></span>
      </a>
      <a href="<%= request.getContextPath() %>/admin?action=tasks" class="nav-item">
        <span class="nav-icon"><i class="fas fa-tasks"></i></span> All Tasks
        <span class="badge"><%= totalTasks %></span>
      </a>
      <a href="<%= request.getContextPath() %>/admin?action=nodes" class="nav-item">
        <span class="nav-icon"><i class="fas fa-server"></i></span> Cloud Nodes
        <span class="badge"><%= onlineNodes %></span>
      </a>
      <div class="nav-section-label">Analytics</div>
      <a href="reports.jsp" class="nav-item">
        <span class="nav-icon"><i class="fas fa-chart-bar"></i></span> Reports & Graphs
      </a>
      <a href="analytics.jsp" class="nav-item">
        <span class="nav-icon"><i class="fas fa-chart-line"></i></span> Analytics
      </a>
      <div class="nav-section-label">System</div>
      <a href="<%= request.getContextPath() %>/resource" class="nav-item">
        <span class="nav-icon"><i class="fas fa-microchip"></i></span> Resources
      </a>
      <a href="<%= request.getContextPath() %>/index.jsp" class="nav-item">
        <span class="nav-icon"><i class="fas fa-home"></i></span> Home Page
      </a>
      <a href="<%= request.getContextPath() %>/logout" class="nav-item">
        <span class="nav-icon"><i class="fas fa-sign-out-alt"></i></span> Logout
      </a>
    </nav>
    <div class="sidebar-footer">
      <div class="user-info">
        <div class="user-avatar"><%= adminUser.getUsername().substring(0,1).toUpperCase() %></div>
        <div class="user-details">
          <span><%= adminUser.getFullName() != null ? adminUser.getFullName() : adminUser.getUsername() %></span>
          <small>Administrator</small>
        </div>
      </div>
    </div>
  </aside>

  <!-- Main Content -->
  <div class="main-content">
    <div class="topbar">
      <div class="topbar-left">
        <h3>Admin Dashboard</h3>
        <p>Welcome back, <%= adminUser.getUsername() %> · <%= new java.util.Date() %></p>
      </div>
      <div class="topbar-right">
        <div class="topbar-btn"><i class="fas fa-bell"></i><div class="notif-dot"></div></div>
        <div class="topbar-btn"><i class="fas fa-sync-alt"></i></div>
        <div class="topbar-user" onclick="location.href='<%= request.getContextPath() %>/logout'">
          <div class="ta"><%= adminUser.getUsername().substring(0,1).toUpperCase() %></div>
          <span><%= adminUser.getUsername() %></span>
          <i class="fas fa-chevron-down" style="font-size:.7rem;color:var(--pink-400);"></i>
        </div>
      </div>
    </div>

    <div class="page-content">
      <!-- Stat Cards Row -->
      <div class="stat-grid animate-fadeInUp">
        <div class="stat-card stat-pink">
          <div class="stat-icon"><i class="fas fa-users"></i></div>
          <div class="stat-info">
            <div class="stat-value"><%= totalUsers %></div>
            <div class="stat-label">Total Users</div>
            <div class="stat-change" style="color:var(--success)"><i class="fas fa-arrow-up"></i> Active Accounts</div>
          </div>
        </div>
        <div class="stat-card stat-purple">
          <div class="stat-icon"><i class="fas fa-tasks"></i></div>
          <div class="stat-info">
            <div class="stat-value"><%= totalTasks %></div>
            <div class="stat-label">Total Tasks</div>
            <div class="stat-change" style="color:var(--info)"><i class="fas fa-info-circle"></i> All submissions</div>
          </div>
        </div>
        <div class="stat-card stat-green">
          <div class="stat-icon"><i class="fas fa-check-circle"></i></div>
          <div class="stat-info">
            <div class="stat-value"><%= completedTasks %></div>
            <div class="stat-label">Completed</div>
            <div class="stat-change" style="color:var(--success)"><i class="fas fa-arrow-up"></i>
              <%= totalTasks > 0 ? String.format("%.1f", (double)completedTasks/totalTasks*100) : "0" %>% rate
            </div>
          </div>
        </div>
        <div class="stat-card stat-orange">
          <div class="stat-icon"><i class="fas fa-clock"></i></div>
          <div class="stat-info">
            <div class="stat-value"><%= pendingTasks %></div>
            <div class="stat-label">Pending</div>
            <div class="stat-change" style="color:var(--warning)"><i class="fas fa-hourglass-half"></i> Awaiting schedule</div>
          </div>
        </div>
        <div class="stat-card stat-red">
          <div class="stat-icon"><i class="fas fa-times-circle"></i></div>
          <div class="stat-info">
            <div class="stat-value"><%= failedTasks %></div>
            <div class="stat-label">Failed</div>
            <div class="stat-change" style="color:var(--danger)"><i class="fas fa-exclamation"></i> Needs attention</div>
          </div>
        </div>
        <div class="stat-card stat-blue">
          <div class="stat-icon"><i class="fas fa-server"></i></div>
          <div class="stat-info">
            <div class="stat-value"><%= onlineNodes %>/<%= totalNodes %></div>
            <div class="stat-label">Cloud Nodes</div>
            <div class="stat-change" style="color:var(--success)"><i class="fas fa-signal"></i> Nodes Online</div>
          </div>
        </div>
        <div class="stat-card stat-pink">
          <div class="stat-icon"><i class="fas fa-microchip"></i></div>
          <div class="stat-info">
            <div class="stat-value"><%= String.format("%.1f", avgCpu) %>%</div>
            <div class="stat-label">Avg CPU Usage</div>
            <div class="stat-change" style="color:var(--info)"><i class="fas fa-chart-bar"></i> Across nodes</div>
          </div>
        </div>
        <div class="stat-card stat-purple">
          <div class="stat-icon"><i class="fas fa-memory"></i></div>
          <div class="stat-info">
            <div class="stat-value"><%= String.format("%.1f", avgMemory) %>%</div>
            <div class="stat-label">Avg Memory</div>
            <div class="stat-change" style="color:var(--info)"><i class="fas fa-chart-bar"></i> Across nodes</div>
          </div>
        </div>
      </div>

      <!-- System Performance Row -->
      <div style="display:grid;grid-template-columns:1fr 1fr 1fr;gap:16px;margin-bottom:24px;">
        <div class="card">
          <div class="card-body" style="text-align:center;">
            <div style="font-size:2rem;font-weight:800;color:var(--pink-600);"><%= String.format("%.2f", avgExecTime) %>s</div>
            <div style="font-size:.8rem;color:var(--gray-500);font-weight:500;">Avg Execution Time</div>
          </div>
        </div>
        <div class="card">
          <div class="card-body" style="text-align:center;">
            <div style="font-size:2rem;font-weight:800;color:var(--purple-600);">₹<%= String.format("%.4f", avgCost) %></div>
            <div style="font-size:.8rem;color:var(--gray-500);font-weight:500;">Avg Task Cost</div>
          </div>
        </div>
        <div class="card">
          <div class="card-body" style="text-align:center;">
            <div style="font-size:2rem;font-weight:800;color:var(--success);">
              <%= totalTasks > 0 ? String.format("%.1f", (double)completedTasks/totalTasks*100) : "0" %>%
            </div>
            <div style="font-size:.8rem;color:var(--gray-500);font-weight:500;">Task Success Rate</div>
          </div>
        </div>
      </div>

      <!-- Charts Grid Row 1 -->
      <div class="chart-grid">
        <!-- Task Execution Time -->
        <div class="chart-card">
          <div class="chart-header">
            <h4><i class="fas fa-clock" style="color:var(--pink-500)"></i> Task Execution Time</h4>
            <span class="chart-subtitle">Avg seconds per day</span>
          </div>
          <div class="chart-body"><canvas id="chartExecTime"></canvas></div>
        </div>
        <!-- Load Distribution -->
        <div class="chart-card">
          <div class="chart-header">
            <h4><i class="fas fa-balance-scale" style="color:var(--purple-500)"></i> Load Distribution</h4>
            <span class="chart-subtitle">Cloud A vs B vs C</span>
          </div>
          <div class="chart-body"><canvas id="chartLoadDist"></canvas></div>
        </div>
      </div>

      <!-- Charts Grid Row 2 -->
      <div class="chart-grid">
        <!-- Cost Optimization -->
        <div class="chart-card">
          <div class="chart-header">
            <h4><i class="fas fa-dollar-sign" style="color:var(--warning)"></i> Cost Optimization</h4>
            <span class="chart-subtitle">Average cost trend</span>
          </div>
          <div class="chart-body"><canvas id="chartCost"></canvas></div>
        </div>
        <!-- Resource Utilization -->
        <div class="chart-card">
          <div class="chart-header">
            <h4><i class="fas fa-microchip" style="color:var(--info)"></i> Resource Utilization</h4>
            <span class="chart-subtitle">CPU vs Memory %</span>
          </div>
          <div class="chart-body"><canvas id="chartResource"></canvas></div>
        </div>
      </div>

      <!-- Charts Grid Row 3 -->
      <div class="chart-grid">
        <!-- NSGA-II Convergence -->
        <div class="chart-card">
          <div class="chart-header">
            <h4><i class="fas fa-dna" style="color:var(--pink-600)"></i> NSGA-II Convergence</h4>
            <span class="chart-subtitle">Fitness over generations</span>
          </div>
          <div class="chart-body"><canvas id="chartNSGA"></canvas></div>
        </div>
        <!-- RL Learning Curve -->
        <div class="chart-card">
          <div class="chart-header">
            <h4><i class="fas fa-robot" style="color:var(--success)"></i> RL Learning Curve</h4>
            <span class="chart-subtitle">Cumulative reward over time</span>
          </div>
          <div class="chart-body"><canvas id="chartRL"></canvas></div>
        </div>
      </div>

      <!-- Charts Grid Row 4 -->
      <div class="chart-grid">
        <!-- Throughput vs Time -->
        <div class="chart-card">
          <div class="chart-header">
            <h4><i class="fas fa-tachometer-alt" style="color:var(--purple-600)"></i> Throughput vs Time</h4>
            <span class="chart-subtitle">Tasks/min per day</span>
          </div>
          <div class="chart-body"><canvas id="chartThroughput"></canvas></div>
        </div>
        <!-- Task Success Rate -->
        <div class="chart-card">
          <div class="chart-header">
            <h4><i class="fas fa-check-circle" style="color:var(--success)"></i> Task Success Rate</h4>
            <span class="chart-subtitle">Completed vs Failed</span>
          </div>
          <div class="chart-body"><canvas id="chartSuccessRate"></canvas></div>
        </div>
      </div>

      <!-- Charts Grid Row 5 -->
      <div class="chart-grid">
        <!-- Energy Consumption -->
        <div class="chart-card">
          <div class="chart-header">
            <h4><i class="fas fa-bolt" style="color:var(--warning)"></i> Energy Consumption</h4>
            <span class="chart-subtitle">kWh per day</span>
          </div>
          <div class="chart-body"><canvas id="chartEnergy"></canvas></div>
        </div>
        <!-- Response Time Analysis -->
        <div class="chart-card">
          <div class="chart-header">
            <h4><i class="fas fa-stopwatch" style="color:var(--info)"></i> Response Time Analysis</h4>
            <span class="chart-subtitle">Avg response (ms)</span>
          </div>
          <div class="chart-body"><canvas id="chartResponse"></canvas></div>
        </div>
      </div>

      <!-- Task Summary Donut + Node Usage Bar -->
      <div style="display:grid;grid-template-columns:1fr 1fr;gap:22px;margin-bottom:24px;">
        <div class="chart-card">
          <div class="chart-header">
            <h4><i class="fas fa-chart-pie" style="color:var(--pink-500)"></i> Task Status Distribution</h4>
          </div>
          <div class="chart-body" style="min-height:260px;display:flex;align-items:center;justify-content:center;">
            <canvas id="chartTaskStatus" style="max-height:240px;"></canvas>
          </div>
        </div>
        <div class="chart-card">
          <div class="chart-header">
            <h4><i class="fas fa-server" style="color:var(--purple-500)"></i> Node Load Overview</h4>
          </div>
          <div class="chart-body"><canvas id="chartNodeLoad"></canvas></div>
        </div>
      </div>

      <!-- Recent Users Table -->
      <div class="card mb-4">
        <div class="card-header">
          <h4><i class="fas fa-users" style="color:var(--pink-500)"></i> Recent Users</h4>
          <a href="../admin?action=users" class="btn btn-outline btn-sm">View All</a>
        </div>
        <div class="card-body" style="padding:0;">
          <div class="table-responsive">
            <table>
              <thead>
                <tr><th>ID</th><th>Name</th><th>Username</th><th>Email</th><th>Role</th><th>Status</th><th>Joined</th><th>Actions</th></tr>
              </thead>
              <tbody>
                <% int ucnt = 0; for (User u : allUsers) { if (ucnt++ >= 6) break; %>
                <tr>
                  <td>#<%= u.getId() %></td>
                  <td><strong><%= u.getFullName() != null ? u.getFullName() : "-" %></strong></td>
                  <td><%= u.getUsername() %></td>
                  <td style="color:var(--gray-500);font-size:.82rem;"><%= u.getEmail() %></td>
                  <td>
                    <span class="badge <%= "admin".equals(u.getRole()) ? "badge-primary" : "badge-secondary" %>">
                      <%= u.getRole() %>
                    </span>
                  </td>
                  <td>
                    <span class="badge <%= "active".equals(u.getStatus()) ? "badge-success" : "badge-danger" %>">
                      <%= u.getStatus() %>
                    </span>
                  </td>
                  <td style="font-size:.78rem;color:var(--gray-400);">
                    <%= u.getCreatedAt() != null ? u.getCreatedAt().toString().substring(0,10) : "-" %>
                  </td>
                  <td>
                    <% if (!"admin".equals(u.getRole())) { %>
                      <a href="../admin?action=toggleUser&id=<%= u.getId() %>&status=<%= "active".equals(u.getStatus()) ? "inactive" : "active" %>"
                         class="btn btn-sm <%= "active".equals(u.getStatus()) ? "btn-warning" : "btn-success" %>">
                        <%= "active".equals(u.getStatus()) ? "Disable" : "Enable" %>
                      </a>
                      <a href="../admin?action=deleteUser&id=<%= u.getId() %>"
                         class="btn btn-sm btn-danger"
                         onclick="return confirm('Delete this user?')">Del</a>
                    <% } else { %>
                      <span class="text-muted text-sm">Protected</span>
                    <% } %>
                  </td>
                </tr>
                <% } %>
              </tbody>
            </table>
          </div>
        </div>
      </div>

      <!-- Recent Tasks Table -->
      <div class="card mb-4">
        <div class="card-header">
          <h4><i class="fas fa-list-alt" style="color:var(--purple-500)"></i> Recent Tasks</h4>
          <a href="../admin?action=tasks" class="btn btn-outline btn-sm">View All</a>
        </div>
        <div class="card-body" style="padding:0;">
          <div class="table-responsive">
            <table>
              <thead>
                <tr><th>ID</th><th>Task Name</th><th>User</th><th>Type</th><th>Size</th><th>Budget</th><th>Priority</th><th>Status</th><th>Submitted</th></tr>
              </thead>
              <tbody>
                <% int tcnt = 0; for (Task t : recentTasks) { if (tcnt++ >= 8) break; %>
                <tr>
                  <td>#<%= t.getId() %></td>
                  <td><strong><%= t.getTaskName() %></strong></td>
                  <td><%= t.getUsername() %></td>
                  <td><span class="badge badge-secondary"><%= t.getTaskType() %></span></td>
                  <td><%= t.getTaskSize() %> GB</td>
                  <td>₹<%= String.format("%.2f", t.getBudget()) %></td>
                  <td>
                    <span class="badge
                      <%= "critical".equals(t.getPriority()) ? "badge-danger" :
                          "high".equals(t.getPriority()) ? "badge-primary" :
                          "medium".equals(t.getPriority()) ? "badge-warning" : "badge-secondary" %>">
                      <%= t.getPriority() %>
                    </span>
                  </td>
                  <td>
                    <span class="badge
                      <%= "completed".equals(t.getStatus()) ? "badge-success" :
                          "pending".equals(t.getStatus()) ? "badge-warning" :
                          "failed".equals(t.getStatus()) ? "badge-danger" :
                          "running".equals(t.getStatus()) ? "badge-info" : "badge-secondary" %>">
                      <%= t.getStatus() %>
                    </span>
                  </td>
                  <td style="font-size:.78rem;color:var(--gray-400);"><%= t.getSubmittedAt().toString().substring(0,16) %></td>
                </tr>
                <% } %>
              </tbody>
            </table>
          </div>
        </div>
      </div>

      <!-- Cloud Nodes Status -->
      <div class="card">
        <div class="card-header">
          <h4><i class="fas fa-server" style="color:var(--info)"></i> Cloud Node Status</h4>
          <a href="../admin?action=nodes" class="btn btn-outline btn-sm">Manage Nodes</a>
        </div>
        <div class="card-body">
          <div class="node-grid">
            <% for (CloudNode n : allNodes) { %>
            <div class="node-card">
              <div class="node-card-header">
                <h4><i class="fas fa-server" style="color:var(--gray-400);margin-right:6px;"></i><%= n.getNodeName() %></h4>
                <span class="node-provider <%= "Cloud_A".equals(n.getProvider()) ? "provider-a" : "Cloud_B".equals(n.getProvider()) ? "provider-b" : "provider-c" %>">
                  <%= n.getProvider() %>
                </span>
              </div>
              <div class="node-metric">
                <div class="node-metric-label"><span>CPU Usage</span><span><%= String.format("%.1f", n.getCpuUsed()) %>%</span></div>
                <div class="progress"><div class="progress-bar <%= n.getCpuUsed() > 80 ? "danger" : n.getCpuUsed() > 60 ? "warning" : "" %>" style="width:<%= n.getCpuUsed() %>%;"></div></div>
              </div>
              <div class="node-metric">
                <div class="node-metric-label"><span>Memory</span><span><%= String.format("%.1f", n.getMemoryUsed()) %>%</span></div>
                <div class="progress"><div class="progress-bar <%= n.getMemoryUsed() > 80 ? "danger" : n.getMemoryUsed() > 60 ? "warning" : "purple" %>" style="width:<%= n.getMemoryUsed() %>%;"></div></div>
              </div>
              <div style="display:flex;justify-content:space-between;margin-top:12px;font-size:.78rem;color:var(--gray-500);">
                <span><i class="fas fa-map-marker-alt"></i> <%= n.getLocation() %></span>
                <span class="badge <%= "online".equals(n.getStatus()) ? "badge-success" : "badge-danger" %>"><%= n.getStatus() %></span>
              </div>
            </div>
            <% } %>
          </div>
        </div>
      </div>

    </div><!-- /page-content -->
  </div><!-- /main-content -->
</div><!-- /layout -->

<script>
const dates = <%= dates %>;
const pink = 'rgb(236, 72, 153)';
const purple = 'rgb(168, 85, 247)';
const green = 'rgb(16, 185, 129)';
const blue = 'rgb(59, 130, 246)';
const orange = 'rgb(245, 158, 11)';
const red = 'rgb(239, 68, 68)';

const commonOpts = {
  responsive: true, maintainAspectRatio: true,
  plugins: { legend: { position: 'top', labels: { font: { family: 'Inter', size: 11 }, boxWidth: 12, padding: 14 } } },
  scales: {
    x: { grid: { color: 'rgba(0,0,0,.05)' }, ticks: { font: { size: 10 } } },
    y: { grid: { color: 'rgba(0,0,0,.05)' }, ticks: { font: { size: 10 } }, beginAtZero: true }
  }
};

function gradFill(ctx, color) {
  const g = ctx.createLinearGradient(0, 0, 0, 280);
  g.addColorStop(0, color.replace(')', ', 0.25)').replace('rgb', 'rgba'));
  g.addColorStop(1, color.replace(')', ', 0.0)').replace('rgb', 'rgba'));
  return g;
}

// 1. Execution Time Line
const ctx1 = document.getElementById('chartExecTime').getContext('2d');
new Chart(ctx1, { type: 'line', data: { labels: dates, datasets: [{ label: 'Avg Execution Time (s)', data: <%= execArr %>, borderColor: pink, backgroundColor: gradFill(ctx1, pink), fill: true, tension: 0.4, pointRadius: 4, borderWidth: 2.5 }] }, options: { ...commonOpts } });

// 2. Load Distribution
const ctx2 = document.getElementById('chartLoadDist').getContext('2d');
new Chart(ctx2, { type: 'line', data: { labels: dates, datasets: [
  { label: 'Cloud A', data: <%= cloudAArr %>, borderColor: pink, backgroundColor: gradFill(ctx2, pink), fill: false, tension: 0.4, borderWidth: 2.5 },
  { label: 'Cloud B', data: <%= cloudBArr %>, borderColor: purple, backgroundColor: gradFill(ctx2, purple), fill: false, tension: 0.4, borderWidth: 2.5 },
  { label: 'Cloud C', data: <%= cloudCArr %>, borderColor: blue, backgroundColor: gradFill(ctx2, blue), fill: false, tension: 0.4, borderWidth: 2.5 }
]}, options: { ...commonOpts } });

// 3. Cost Optimization
const ctx3 = document.getElementById('chartCost').getContext('2d');
new Chart(ctx3, { type: 'bar', data: { labels: dates, datasets: [{ label: 'Avg Cost (₹)', data: <%= costArr %>, backgroundColor: 'rgba(245,158,11,0.75)', borderColor: orange, borderWidth: 2, borderRadius: 6 }] }, options: { ...commonOpts } });

// 4. Resource Utilization
const ctx4 = document.getElementById('chartResource').getContext('2d');
new Chart(ctx4, { type: 'line', data: { labels: dates, datasets: [
  { label: 'CPU %', data: <%= cpuArr %>, borderColor: pink, backgroundColor: gradFill(ctx4, pink), fill: true, tension: 0.4, borderWidth: 2.5 },
  { label: 'Memory %', data: <%= memArr %>, borderColor: purple, backgroundColor: gradFill(ctx4, purple), fill: true, tension: 0.4, borderWidth: 2.5, borderDash: [5,3] }
]}, options: { ...commonOpts } });

// 5. NSGA-II Convergence
const nsga_gens = Array.from({length:20}, (_,i) => 'Gen '+(i*5+1));
const nsga_fit  = Array.from({length:20}, (_,i) => Math.max(0.5, 10 - i*0.4 - Math.random()*0.3));
const ctx5 = document.getElementById('chartNSGA').getContext('2d');
new Chart(ctx5, { type: 'line', data: { labels: nsga_gens, datasets: [{ label: 'Best Fitness (NSGA-II)', data: nsga_fit, borderColor: pink, backgroundColor: gradFill(ctx5, pink), fill: true, tension: 0.5, borderWidth: 2.5, pointRadius: 3 }] }, options: { ...commonOpts } });

// 6. RL Learning Curve
const rl_eps = Array.from({length:25}, (_,i) => 'Ep '+(i+1));
const rl_rew = Array.from({length:25}, (_,i) => Math.min(9.5, i*0.35 + Math.random()*0.5));
const ctx6 = document.getElementById('chartRL').getContext('2d');
new Chart(ctx6, { type: 'line', data: { labels: rl_eps, datasets: [{ label: 'Cumulative Reward (RL)', data: rl_rew, borderColor: green, backgroundColor: gradFill(ctx6, green), fill: true, tension: 0.4, borderWidth: 2.5, pointRadius: 3 }] }, options: { ...commonOpts } });

// 7. Throughput
const ctx7 = document.getElementById('chartThroughput').getContext('2d');
new Chart(ctx7, { type: 'bar', data: { labels: dates, datasets: [{ label: 'Throughput (tasks/min)', data: <%= thrputArr %>, backgroundColor: 'rgba(168,85,247,0.7)', borderColor: purple, borderWidth: 2, borderRadius: 6 }] }, options: { ...commonOpts } });

// 8. Task Success Rate
const ctx8 = document.getElementById('chartSuccessRate').getContext('2d');
new Chart(ctx8, { type: 'line', data: { labels: dates, datasets: [
  { label: 'Completed', data: <%= compArr %>, borderColor: green, backgroundColor: gradFill(ctx8, green), fill: true, tension: 0.4, borderWidth: 2.5 },
  { label: 'Total', data: <%= totalArr %>, borderColor: blue, fill: false, tension: 0.4, borderWidth: 2, borderDash: [5,3] }
]}, options: { ...commonOpts } });

// 9. Energy Consumption
const ctx9 = document.getElementById('chartEnergy').getContext('2d');
new Chart(ctx9, { type: 'bar', data: { labels: dates, datasets: [{ label: 'Energy (kWh)', data: <%= energyArr %>, backgroundColor: 'rgba(239,68,68,0.65)', borderColor: red, borderWidth: 2, borderRadius: 6 }] }, options: { ...commonOpts } });

// 10. Response Time
const ctx10 = document.getElementById('chartResponse').getContext('2d');
new Chart(ctx10, { type: 'line', data: { labels: dates, datasets: [{ label: 'Response Time (ms)', data: <%= respArr %>, borderColor: blue, backgroundColor: gradFill(ctx10, blue), fill: true, tension: 0.4, borderWidth: 2.5, pointRadius: 4 }] }, options: { ...commonOpts } });

// 11. Task Status Donut
new Chart(document.getElementById('chartTaskStatus'), { type: 'doughnut', data: {
  labels: ['Completed', 'Pending', 'Running', 'Failed'],
  datasets: [{ data: [<%= completedTasks %>, <%= pendingTasks %>, <%= runningTasks %>, <%= failedTasks %>], backgroundColor: ['#10b981','#f59e0b','#3b82f6','#ef4444'], borderWidth: 0, hoverOffset: 6 }]
}, options: { responsive: true, maintainAspectRatio: false, plugins: { legend: { position: 'right', labels: { font: { family:'Inter', size:11 }, boxWidth:12, padding:12 } } }, cutout: '65%' } });

// 12. Node Load Bar
const nodeNames = [<% for(int j=0;j<allNodes.size();j++){ if(j>0)out.print(","); out.print("'" + allNodes.get(j).getNodeName() + "'"); } %>];
const nodeCpu = [<% for(int j=0;j<allNodes.size();j++){ if(j>0)out.print(","); out.print(allNodes.get(j).getCpuUsed()); } %>];
const nodeMem = [<% for(int j=0;j<allNodes.size();j++){ if(j>0)out.print(","); out.print(allNodes.get(j).getMemoryUsed()); } %>];
new Chart(document.getElementById('chartNodeLoad'), { type: 'bar', data: {
  labels: nodeNames,
  datasets: [
    { label: 'CPU %', data: nodeCpu, backgroundColor: 'rgba(236,72,153,0.7)', borderColor: pink, borderWidth: 2, borderRadius: 6 },
    { label: 'Memory %', data: nodeMem, backgroundColor: 'rgba(168,85,247,0.7)', borderColor: purple, borderWidth: 2, borderRadius: 6 }
  ]
}, options: { ...commonOpts, scales: { x: { grid: { display:false } }, y: { beginAtZero:true, max:100, ticks: { callback: v => v+'%' } } } } });
</script>
</body>
</html>

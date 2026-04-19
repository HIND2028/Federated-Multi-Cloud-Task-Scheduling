<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.cloudscheduler.model.*,com.cloudscheduler.dao.*,java.util.*" %>
<%
    HttpSession sess = request.getSession(false);
    if(sess==null||sess.getAttribute("user")==null){ response.sendRedirect("../login.jsp"); return; }
    if("admin".equals(sess.getAttribute("role"))){ response.sendRedirect("../admin/dashboard.jsp"); return; }
    User user = (User)sess.getAttribute("user");
    TaskDAO tDao = new TaskDAO();
    CloudNodeDAO nDao = new CloudNodeDAO();
    SchedulingResultDAO srDao = new SchedulingResultDAO();

    int myTasks     = tDao.getTasksByUserCount(user.getId());
    int myCompleted = tDao.getCompletedByUser(user.getId());
    int myPending   = myTasks - myCompleted;
    int onlineNodes = nDao.getOnlineNodeCount(); 
    double avgCpu   = nDao.getAvgCpuUsage();
    List<Task> myTaskList = tDao.getTasksByUser(user.getId());
    List<SchedulingResult> myResults = srDao.getResultsByUser(user.getId());
    List<CloudNode> nodes = nDao.getAllNodes();
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
<title>Dashboard - CloudScheduler</title>
<link rel="stylesheet" href="../css/style.css">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">
<script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.0/dist/chart.umd.min.js"></script>
</head>
<body>
<div class="layout">
  <aside class="sidebar">
    <div class="sidebar-brand"><div class="brand-icon">☁️</div><div class="brand-text"><h2>CloudScheduler</h2><span>User Portal</span></div></div>
    <nav class="sidebar-nav">
      <div class="nav-section-label">Main</div>
      <a href="<%= request.getContextPath() %>/user/dashboard.jsp" class="nav-item active"><span class="nav-icon"><i class="fas fa-home"></i></span> Dashboard</a>
      <a href="<%= request.getContextPath() %>/user/submit-task.jsp" class="nav-item"><span class="nav-icon"><i class="fas fa-plus-circle"></i></span> Submit Task</a>
      <a href="<%= request.getContextPath() %>/user/tasks.jsp" class="nav-item"><span class="nav-icon"><i class="fas fa-tasks"></i></span> My Tasks <span class="badge"><%= myTasks %></span></a>
      <div class="nav-section-label">Monitoring</div>
      <a href="<%= request.getContextPath() %>/resource" class="nav-item"><span class="nav-icon"><i class="fas fa-server"></i></span> Cloud Resources</a>
      <a href="<%= request.getContextPath() %>/report" class="nav-item"><span class="nav-icon"><i class="fas fa-chart-bar"></i></span> My Reports</a>
      <div class="nav-section-label">Account</div>
      <a href="<%= request.getContextPath() %>/index.jsp" class="nav-item"><span class="nav-icon"><i class="fas fa-home"></i></span> Home</a>
      <a href="<%= request.getContextPath() %>/logout" class="nav-item"><span class="nav-icon"><i class="fas fa-sign-out-alt"></i></span> Logout</a>
    </nav>
    <div class="sidebar-footer">
      <div class="user-info">
        <div class="user-avatar"><%= user.getUsername().substring(0,1).toUpperCase() %></div>
        <div class="user-details">
          <span><%= user.getFullName()!=null?user.getFullName():user.getUsername() %></span>
          <small>Cloud User</small>
        </div>
      </div>
    </div>
  </aside>

  <div class="main-content">
    <div class="topbar">
      <div class="topbar-left">
        <h3>My Dashboard</h3>
        <p>Welcome back, <strong><%= user.getUsername() %></strong> 👋</p>
      </div>
      <div class="topbar-right">
        <div class="topbar-btn"><i class="fas fa-bell"></i><div class="notif-dot"></div></div>
        <a href="submit-task.jsp" class="btn btn-primary btn-sm"><i class="fas fa-plus"></i> New Task</a>
        <div class="topbar-user" onclick="location.href='../logout'">
          <div class="ta"><%= user.getUsername().substring(0,1).toUpperCase() %></div>
          <span><%= user.getUsername() %></span>
        </div>
      </div>
    </div>

    <div class="page-content">
      <!-- Stat Cards -->
      <div class="stat-grid animate-fadeInUp">
        <div class="stat-card stat-pink">
          <div class="stat-icon"><i class="fas fa-tasks"></i></div>
          <div class="stat-info"><div class="stat-value"><%= myTasks %></div><div class="stat-label">My Tasks</div><div class="stat-change" style="color:var(--info)"><i class="fas fa-info-circle"></i> Total submitted</div></div>
        </div>
        <div class="stat-card stat-green">
          <div class="stat-icon"><i class="fas fa-check-circle"></i></div>
          <div class="stat-info"><div class="stat-value"><%= myCompleted %></div><div class="stat-label">Completed</div><div class="stat-change" style="color:var(--success)"><i class="fas fa-arrow-up"></i> Successfully done</div></div>
        </div>
        <div class="stat-card stat-orange">
          <div class="stat-icon"><i class="fas fa-clock"></i></div>
          <div class="stat-info"><div class="stat-value"><%= myPending %></div><div class="stat-label">Pending</div><div class="stat-change" style="color:var(--warning)"><i class="fas fa-hourglass-half"></i> Awaiting schedule</div></div>
        </div>
        <div class="stat-card stat-blue">
          <div class="stat-icon"><i class="fas fa-server"></i></div>
          <div class="stat-info"><div class="stat-value"><%= onlineNodes %></div><div class="stat-label">Online Nodes</div><div class="stat-change" style="color:var(--success)"><i class="fas fa-signal"></i> Available now</div></div>
        </div>
        <div class="stat-card stat-purple">
          <div class="stat-icon"><i class="fas fa-microchip"></i></div>
          <div class="stat-info"><div class="stat-value"><%= String.format("%.1f",avgCpu) %>%</div><div class="stat-label">Cloud CPU Avg</div><div class="stat-change" style="color:var(--info)"><i class="fas fa-chart-bar"></i> Federation load</div></div>
        </div>
        <div class="stat-card stat-pink">
          <div class="stat-icon"><i class="fas fa-percent"></i></div>
          <div class="stat-info">
            <div class="stat-value"><%= myTasks>0?String.format("%.0f",(double)myCompleted/myTasks*100):"0" %>%</div>
            <div class="stat-label">Success Rate</div>
            <div class="stat-change" style="color:var(--success)"><i class="fas fa-star"></i> Task completion</div>
          </div>
        </div>
      </div>

      <!-- Quick Actions -->
      <div style="display:grid;grid-template-columns:repeat(4,1fr);gap:14px;margin-bottom:24px;">
        <a href="submit-task.jsp" class="card" style="padding:18px;text-align:center;text-decoration:none;transition:all .2s;border:2px dashed var(--pink-300);">
          <div style="font-size:1.6rem;margin-bottom:8px;">➕</div>
          <div style="font-weight:700;font-size:.85rem;color:var(--pink-600);">Submit Task</div>
        </a>
        <a href="../schedule" class="card" style="padding:18px;text-align:center;text-decoration:none;transition:all .2s;">
          <div style="font-size:1.6rem;margin-bottom:8px;">🧬</div>
          <div style="font-weight:700;font-size:.85rem;color:var(--purple-600);">Run Scheduler</div>
        </a>
        <a href="../resource" class="card" style="padding:18px;text-align:center;text-decoration:none;transition:all .2s;">
          <div style="font-size:1.6rem;margin-bottom:8px;">📡</div>
          <div style="font-weight:700;font-size:.85rem;color:var(--info);">View Resources</div>
        </a>
        <a href="reports.jsp" class="card" style="padding:18px;text-align:center;text-decoration:none;transition:all .2s;">
          <div style="font-size:1.6rem;margin-bottom:8px;">📊</div>
          <div style="font-weight:700;font-size:.85rem;color:var(--success);">My Reports</div>
        </a>
      </div>

      <!-- Charts Row -->
      <div class="chart-grid">
        <!-- Task Status Chart -->
        <div class="chart-card">
          <div class="chart-header"><h4><i class="fas fa-chart-pie" style="color:var(--pink-500)"></i> My Task Status</h4></div>
          <div class="chart-body" style="min-height:240px;display:flex;align-items:center;justify-content:center;">
            <canvas id="myTaskChart" style="max-height:220px;"></canvas>
          </div>
        </div>
        <!-- Cloud Load Chart -->
        <div class="chart-card">
          <div class="chart-header"><h4><i class="fas fa-server" style="color:var(--purple-500)"></i> Cloud Node Load</h4></div>
          <div class="chart-body"><canvas id="cloudLoadChart"></canvas></div>
        </div>
      </div>

      <!-- Recent Tasks -->
      <div class="card mt-3 mb-4">
        <div class="card-header">
          <h4><i class="fas fa-history" style="color:var(--pink-500)"></i> Recent Tasks</h4>
          <a href="submit-task.jsp" class="btn btn-primary btn-sm"><i class="fas fa-plus"></i> New Task</a>
        </div>
        <% if(myTaskList.isEmpty()) { %>
        <div class="card-body" style="text-align:center;padding:48px;">
          <div style="font-size:3rem;margin-bottom:12px;">📭</div>
          <h3 style="color:var(--gray-500);margin-bottom:8px;">No Tasks Yet</h3>
          <p>Submit your first task to get started with intelligent cloud scheduling.</p>
          <a href="submit-task.jsp" class="btn btn-primary mt-3"><i class="fas fa-plus"></i> Submit First Task</a>
        </div>
        <% } else { %>
        <div class="card-body" style="padding:0;">
          <div class="table-responsive">
            <table>
              <thead><tr><th>Task Name</th><th>Type</th><th>Size</th><th>Budget</th><th>Priority</th><th>Status</th><th>Submitted</th><th>Actions</th></tr></thead>
              <tbody>
                <% int cnt=0; for(Task t:myTaskList){ if(cnt++>=6)break; %>
                <tr>
                  <td><strong><%= t.getTaskName() %></strong></td>
                  <td><span class="badge badge-secondary"><%= t.getTaskType() %></span></td>
                  <td><%= t.getTaskSize() %> GB</td>
                  <td>₹<%= String.format("%.2f",t.getBudget()) %></td>
                  <td><span class="badge <%= "critical".equals(t.getPriority())?"badge-danger":"high".equals(t.getPriority())?"badge-primary":"medium".equals(t.getPriority())?"badge-warning":"badge-secondary" %>"><%= t.getPriority() %></span></td>
                  <td><span class="badge <%= "completed".equals(t.getStatus())?"badge-success":"pending".equals(t.getStatus())?"badge-warning":"failed".equals(t.getStatus())?"badge-danger":"badge-info" %>"><%= t.getStatus() %></span></td>
                  <td style="font-size:.78rem;color:var(--gray-400);"><%= t.getSubmittedAt().toString().substring(0,10) %></td>
                  <td>
                    <% if("pending".equals(t.getStatus())) { %>
                    <a href="../schedule" class="btn btn-sm btn-primary"><i class="fas fa-play"></i> Schedule</a>
                    <% } %>
                  </td>
                </tr>
                <% } %>
              </tbody>
            </table>
          </div>
        </div>
        <% } %>
      </div>

      <!-- Cloud Node Cards -->
      <div class="card">
        <div class="card-header"><h4><i class="fas fa-cloud" style="color:var(--info)"></i> Available Cloud Nodes</h4><a href="../resource" class="btn btn-outline btn-sm">Monitor All</a></div>
        <div class="card-body">
          <div class="node-grid">
            <% for(CloudNode n:nodes){ %>
            <div class="node-card">
              <div class="node-card-header">
                <h4><%= n.getNodeName() %></h4>
                <span class="node-provider <%= "Cloud_A".equals(n.getProvider())?"provider-a":"Cloud_B".equals(n.getProvider())?"provider-b":"provider-c" %>"><%= n.getProvider() %></span>
              </div>
              <div class="node-metric">
                <div class="node-metric-label"><span>CPU</span><span><%= String.format("%.1f",n.getCpuUsed()) %>%</span></div>
                <div class="progress"><div class="progress-bar <%= n.getCpuUsed()>80?"danger":n.getCpuUsed()>60?"warning":"" %>" style="width:<%= n.getCpuUsed() %>%;"></div></div>
              </div>
              <div class="node-metric">
                <div class="node-metric-label"><span>Memory</span><span><%= String.format("%.1f",n.getMemoryUsed()) %>%</span></div>
                <div class="progress"><div class="progress-bar purple" style="width:<%= n.getMemoryUsed() %>%;"></div></div>
              </div>
              <div style="text-align:center;margin-top:10px;">
                <span class="badge <%= "online".equals(n.getStatus())?"badge-success":"badge-danger" %>"><%= n.getStatus() %></span>
              </div>
            </div>
            <% } %>
          </div>
        </div>
      </div>
    </div>
  </div>
</div>

<script>
// Task Status Donut
new Chart(document.getElementById('myTaskChart'),{type:'doughnut',data:{
  labels:['Completed','Pending','Running','Failed'],
  datasets:[{data:[<%= myCompleted %>,<%= myPending %>,0,0],backgroundColor:['#10b981','#f59e0b','#3b82f6','#ef4444'],borderWidth:0,hoverOffset:5}]
},options:{responsive:true,maintainAspectRatio:false,plugins:{legend:{position:'right',labels:{font:{family:'Inter',size:11},boxWidth:12,padding:10}}},cutout:'65%'}});

// Cloud Load Bar
const nNames=[<% for(int j=0;j<nodes.size();j++){if(j>0)out.print(",");out.print("'"+nodes.get(j).getNodeName()+"'");} %>];
const nCpu=[<% for(int j=0;j<nodes.size();j++){if(j>0)out.print(",");out.print(nodes.get(j).getCpuUsed());} %>];
const nMem=[<% for(int j=0;j<nodes.size();j++){if(j>0)out.print(",");out.print(nodes.get(j).getMemoryUsed());} %>];
new Chart(document.getElementById('cloudLoadChart'),{type:'bar',data:{labels:nNames,datasets:[
  {label:'CPU %',data:nCpu,backgroundColor:'rgba(236,72,153,.7)',borderColor:'rgb(236,72,153)',borderWidth:2,borderRadius:6},
  {label:'Memory %',data:nMem,backgroundColor:'rgba(168,85,247,.7)',borderColor:'rgb(168,85,247)',borderWidth:2,borderRadius:6}
]},options:{responsive:true,maintainAspectRatio:true,scales:{y:{beginAtZero:true,max:100,ticks:{callback:v=>v+'%'}}}}});
</script>
</body></html>

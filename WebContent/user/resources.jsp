<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.cloudscheduler.model.*,com.cloudscheduler.dao.*,java.util.*" %>
<%
    HttpSession sess = request.getSession(false);
    if(sess==null||sess.getAttribute("user")==null){ response.sendRedirect(request.getContextPath()+"/login.jsp"); return; }
    User user = (User)sess.getAttribute("user");
    List<CloudNode> nodes = (List<CloudNode>)request.getAttribute("nodes");
    Double avgCpu = (Double)request.getAttribute("avgCpu");
    Double avgMem = (Double)request.getAttribute("avgMemory");
    
    // Fallback in case accessed directly without servlet
    if(nodes == null) {
        CloudNodeDAO nDao = new CloudNodeDAO();
        nodes = nDao.getAllNodes();
        avgCpu = nDao.getAvgCpuUsage();
        avgMem = nDao.getAvgMemoryUsage();
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
<title>Cloud Resources - CloudScheduler</title>
<link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">
<script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.0/dist/chart.umd.min.js"></script>
</head>
<body> 
<div class="layout">
  <aside class="sidebar">
    <div class="sidebar-brand"><div class="brand-icon">☁️</div><div class="brand-text"><h2>CloudScheduler</h2><span>User Portal</span></div></div>
    <nav class="sidebar-nav">
      <a href="<%= request.getContextPath() %>/user/dashboard.jsp" class="nav-item"><span class="nav-icon"><i class="fas fa-home"></i></span> Dashboard</a>
      <a href="<%= request.getContextPath() %>/user/submit-task.jsp" class="nav-item"><span class="nav-icon"><i class="fas fa-plus-circle"></i></span> Submit Task</a>
      <a href="<%= request.getContextPath() %>/user/tasks.jsp" class="nav-item"><span class="nav-icon"><i class="fas fa-tasks"></i></span> My Tasks</a>
      <a href="<%= request.getContextPath() %>/resource" class="nav-item active"><span class="nav-icon"><i class="fas fa-server"></i></span> Resources</a>
      <a href="<%= request.getContextPath() %>/report" class="nav-item"><span class="nav-icon"><i class="fas fa-chart-bar"></i></span> My Reports</a>
      <a href="<%= request.getContextPath() %>/logout" class="nav-item"><span class="nav-icon"><i class="fas fa-sign-out-alt"></i></span> Logout</a>
    </nav>
    <div class="sidebar-footer"><div class="user-info"><div class="user-avatar"><%= user.getUsername().substring(0,1).toUpperCase() %></div><div class="user-details"><span><%= user.getUsername() %></span><small>Cloud User</small></div></div></div>
  </aside>
  <div class="main-content">
    <div class="topbar">
      <div class="topbar-left"><h3>Cloud Resources</h3><p>Real-time monitoring of cloud federation</p></div>
      <div class="topbar-right"><div class="topbar-user" onclick="location.href='../logout'"><div class="ta"><%= user.getUsername().substring(0,1).toUpperCase() %></div><span><%= user.getUsername() %></span></div></div>
    </div>
    <div class="page-content">
      <div class="page-header">
        <div class="page-header-info">
          <div class="breadcrumb"><a href="dashboard.jsp">Dashboard</a> / <span>Resources</span></div>
          <h1>Cloud Resource Monitor</h1>
          <p>Live status of <%= nodes.size() %> cloud nodes across 3 providers</p>
        </div>
      </div>

      <!-- Summary -->
      <div class="stat-grid mb-4">
        <div class="stat-card stat-pink"><div class="stat-icon"><i class="fas fa-server"></i></div><div class="stat-info"><div class="stat-value"><%= nodes.size() %></div><div class="stat-label">Total Nodes</div></div></div>
        <div class="stat-card stat-green"><div class="stat-icon"><i class="fas fa-signal"></i></div><div class="stat-info"><div class="stat-value"><%= nodes != null ? nodes.stream().filter(n->"online".equals(n.getStatus())).count() : 0 %></div><div class="stat-label">Online</div></div></div>
        <div class="stat-card stat-purple"><div class="stat-icon"><i class="fas fa-microchip"></i></div><div class="stat-info"><div class="stat-value"><%= String.format("%.1f",avgCpu) %>%</div><div class="stat-label">Avg CPU</div></div></div>
        <div class="stat-card stat-blue"><div class="stat-icon"><i class="fas fa-memory"></i></div><div class="stat-info"><div class="stat-value"><%= String.format("%.1f",avgMem) %>%</div><div class="stat-label">Avg Memory</div></div></div>
      </div>

      <div class="chart-grid mb-4">
        <div class="chart-card"><div class="chart-header"><h4><i class="fas fa-chart-bar" style="color:var(--pink-500)"></i> CPU Load by Node</h4></div><div class="chart-body"><canvas id="cpuChart"></canvas></div></div>
        <div class="chart-card"><div class="chart-header"><h4><i class="fas fa-chart-bar" style="color:var(--purple-500)"></i> Memory Load by Node</h4></div><div class="chart-body"><canvas id="memChart"></canvas></div></div>
      </div>

      <!-- Node Cards -->
      <div class="node-grid">
        <% for(CloudNode n:nodes){ %>
        <div class="node-card">
          <div class="node-card-header">
            <h4><i class="fas fa-server" style="color:var(--gray-300);margin-right:6px;"></i><%= n.getNodeName() %></h4>
            <span class="node-provider <%= "Cloud_A".equals(n.getProvider())?"provider-a":"Cloud_B".equals(n.getProvider())?"provider-b":"provider-c" %>"><%= n.getProvider() %></span>
          </div>
          <div class="node-metric">
            <div class="node-metric-label"><span><i class="fas fa-microchip"></i> CPU</span><span><%= String.format("%.1f",n.getCpuUsed()) %>%</span></div>
            <div class="progress"><div class="progress-bar <%= n.getCpuUsed()>80?"danger":n.getCpuUsed()>60?"warning":"" %>" style="width:<%= n.getCpuUsed() %>%;"></div></div>
          </div>
          <div class="node-metric">
            <div class="node-metric-label"><span><i class="fas fa-memory"></i> Memory</span><span><%= String.format("%.1f",n.getMemoryUsed()) %>%</span></div>
            <div class="progress"><div class="progress-bar purple" style="width:<%= n.getMemoryUsed() %>%;"></div></div>
          </div>
          <div style="display:grid;grid-template-columns:1fr 1fr 1fr;gap:8px;margin-top:14px;font-size:.75rem;text-align:center;">
            <div style="background:var(--gray-50);border-radius:6px;padding:7px;"><div style="font-weight:700;"><%= (int)n.getBandwidth() %></div><div style="color:var(--gray-400);">Mbps</div></div>
            <div style="background:var(--gray-50);border-radius:6px;padding:7px;"><div style="font-weight:700;">₹<%= n.getCostPerUnit() %></div><div style="color:var(--gray-400);">/unit</div></div>
            <div style="background:var(--gray-50);border-radius:6px;padding:7px;"><div style="font-weight:700;color:<%= "online".equals(n.getStatus())?"var(--success)":"var(--danger)" %>;"><i class="fas fa-circle" style="font-size:.5rem;"></i></div><div style="color:var(--gray-400);"><%= n.getStatus() %></div></div>
          </div>
          <div style="font-size:.75rem;color:var(--gray-400);margin-top:10px;text-align:center;"><i class="fas fa-map-marker-alt"></i> <%= n.getLocation() %></div>
        </div>
        <% } %>
      </div>
    </div>
  </div>
</div>
<script>
const nNames=[<% for(int j=0;j<nodes.size();j++){if(j>0)out.print(",");out.print("'"+nodes.get(j).getNodeName()+"'");} %>];
const nCpu=[<% for(int j=0;j<nodes.size();j++){if(j>0)out.print(",");out.print(nodes.get(j).getCpuUsed());} %>];
const nMem=[<% for(int j=0;j<nodes.size();j++){if(j>0)out.print(",");out.print(nodes.get(j).getMemoryUsed());} %>];
const colors=['rgba(236,72,153,.7)','rgba(168,85,247,.7)','rgba(59,130,246,.7)','rgba(16,185,129,.7)','rgba(245,158,11,.7)','rgba(239,68,68,.7)'];
new Chart(document.getElementById('cpuChart'),{type:'bar',data:{labels:nNames,datasets:[{label:'CPU %',data:nCpu,backgroundColor:colors,borderWidth:2,borderRadius:8}]},options:{responsive:true,maintainAspectRatio:true,plugins:{legend:{display:false}},scales:{y:{beginAtZero:true,max:100,ticks:{callback:v=>v+'%'}}}}});
new Chart(document.getElementById('memChart'),{type:'bar',data:{labels:nNames,datasets:[{label:'Memory %',data:nMem,backgroundColor:colors,borderWidth:2,borderRadius:8}]},options:{responsive:true,maintainAspectRatio:true,plugins:{legend:{display:false}},scales:{y:{beginAtZero:true,max:100,ticks:{callback:v=>v+'%'}}}}});
</script>
</body></html>

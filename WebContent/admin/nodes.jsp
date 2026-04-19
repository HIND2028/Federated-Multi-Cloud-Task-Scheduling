<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.cloudscheduler.model.*,com.cloudscheduler.dao.*,java.util.*" %>
<%
    HttpSession sess = request.getSession(false);
    if(sess==null||!"admin".equals(sess.getAttribute("role"))){ response.sendRedirect("../login.jsp"); return; }
    User adminUser = (User)sess.getAttribute("user");
    CloudNodeDAO nDao = new CloudNodeDAO();
    List<CloudNode> nodes = nDao.getAllNodes();
%>
<!DOCTYPE html>
<html lang="en"> 
<head>
<meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
<title>Cloud Nodes - Admin</title>
<link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">
<script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.0/dist/chart.umd.min.js"></script>
<body>
<div class="layout">
  <aside class="sidebar">
    <div class="sidebar-brand"><div class="brand-icon">☁️</div><div class="brand-text"><h2>CloudScheduler</h2><span>Admin Panel</span></div></div>
    <nav class="sidebar-nav">
      <a href="<%= request.getContextPath() %>/admin/dashboard.jsp" class="nav-item"><span class="nav-icon"><i class="fas fa-tachometer-alt"></i></span> Dashboard</a>
      <a href="<%= request.getContextPath() %>/admin?action=users" class="nav-item"><span class="nav-icon"><i class="fas fa-users"></i></span> Users</a>
      <a href="<%= request.getContextPath() %>/admin?action=tasks" class="nav-item"><span class="nav-icon"><i class="fas fa-tasks"></i></span> Tasks</a>
      <a href="<%= request.getContextPath() %>/admin?action=nodes" class="nav-item active"><span class="nav-icon"><i class="fas fa-server"></i></span> Cloud Nodes</a>
      <a href="<%= request.getContextPath() %>/admin/reports.jsp" class="nav-item"><span class="nav-icon"><i class="fas fa-chart-bar"></i></span> Reports</a>
      <a href="<%= request.getContextPath() %>/logout" class="nav-item"><span class="nav-icon"><i class="fas fa-sign-out-alt"></i></span> Logout</a>
    </nav>
    <div class="sidebar-footer"><div class="user-info"><div class="user-avatar"><%= adminUser.getUsername().substring(0,1).toUpperCase() %></div><div class="user-details"><span><%= adminUser.getUsername() %></span><small>Administrator</small></div></div></div>
  </aside>
  <div class="main-content">
    <div class="topbar">
      <div class="topbar-left"><h3>Cloud Node Management</h3><p><%= nodes.size() %> nodes in federation</p></div>
      <div class="topbar-right"><div class="topbar-user" onclick="location.href='<%= request.getContextPath() %>/logout'"><div class="ta"><%= adminUser.getUsername().substring(0,1).toUpperCase() %></div><span><%= adminUser.getUsername() %></span></div></div>
    </div>
    <div class="page-content">
      <div class="page-header">
        <div class="page-header-info">
          <div class="breadcrumb"><a href="<%= request.getContextPath() %>/admin/dashboard.jsp">Dashboard</a> / <span>Cloud Nodes</span></div>
          <h1>Cloud Node Federation</h1>
          <p>Monitor and manage cloud nodes across providers</p>
        </div>
      </div>

      <!-- Nodes Grid -->
      <div class="node-grid" style="margin-bottom:28px;">
        <% for(CloudNode n : nodes) { %>
        <div class="node-card">
          <div class="node-card-header">
            <h4><i class="fas fa-server" style="color:var(--gray-400);margin-right:6px;"></i><%= n.getNodeName() %></h4>
            <span class="node-provider <%= "Cloud_A".equals(n.getProvider())?"provider-a":"Cloud_B".equals(n.getProvider())?"provider-b":"provider-c" %>"><%= n.getProvider() %></span>
          </div>
          <div class="node-metric">
            <div class="node-metric-label"><span><i class="fas fa-microchip"></i> CPU</span><span><%= String.format("%.1f",n.getCpuUsed()) %>% / <%= (int)n.getCpuCapacity() %>%</span></div>
            <div class="progress"><div class="progress-bar <%= n.getCpuUsed()>80?"danger":n.getCpuUsed()>60?"warning":"" %>" style="width:<%= n.getCpuUsed() %>%;"></div></div>
          </div>
          <div class="node-metric">
            <div class="node-metric-label"><span><i class="fas fa-memory"></i> Memory</span><span><%= String.format("%.1f",n.getMemoryUsed()) %>% / <%= (int)n.getMemoryCapacity() %> GB</span></div>
            <div class="progress"><div class="progress-bar <%= n.getMemoryUsed()>80?"danger":n.getMemoryUsed()>60?"warning":"purple" %>" style="width:<%= n.getMemoryUsed() %>%;"></div></div>
          </div>
          <div style="display:grid;grid-template-columns:1fr 1fr;gap:8px;margin-top:14px;font-size:.78rem;">
            <div style="background:var(--gray-50);border-radius:7px;padding:8px;text-align:center;">
              <div style="color:var(--gray-800);font-weight:700;"><%= (int)n.getBandwidth() %></div>
              <div style="color:var(--gray-400);">BW (Mbps)</div>
            </div>
            <div style="background:var(--gray-50);border-radius:7px;padding:8px;text-align:center;">
               <div style="color:var(--gray-800);font-weight:700;">₹<%= n.getCostPerUnit() %></div>
              <div style="color:var(--gray-400);">Per Unit</div>
            </div>
          </div>
          <div style="display:flex;justify-content:space-between;align-items:center;margin-top:12px;font-size:.78rem;color:var(--gray-500);">
            <span><i class="fas fa-location-dot"></i> <%= n.getLocation() %></span>
            <span class="badge <%= "online".equals(n.getStatus())?"badge-success":"maintenance".equals(n.getStatus())?"badge-warning":"badge-danger" %>">
              <i class="fas fa-circle" style="font-size:.5rem;"></i> <%= n.getStatus() %>
            </span>
          </div>
        </div>
        <% } %>
      </div>

      <!-- Node Canvas Chart -->
      <div class="chart-card">
        <div class="chart-header"><h4><i class="fas fa-chart-bar" style="color:var(--pink-500)"></i> Node Resource Overview</h4></div>
        <div class="chart-body"><canvas id="nodeChart"></canvas></div>
      </div>

      <!-- Node Table -->
      <div class="card mt-4">
        <div class="card-header"><h4><i class="fas fa-table" style="color:var(--purple-500)"></i> Node Details Table</h4></div>
        <div class="card-body" style="padding:0;">
          <div class="table-responsive">
            <table>
              <thead><tr><th>#</th><th>Node Name</th><th>Provider</th><th>Location</th><th>CPU Cap</th><th>CPU Used</th><th>Mem Cap (GB)</th><th>Mem Used</th><th>Bandwidth</th><th>Cost/Unit</th><th>Status</th><th>Load Score</th></tr></thead>
              <tbody>
                <% for(CloudNode n:nodes) { %>
                <tr>
                  <td><%= n.getId() %></td>
                  <td><strong><%= n.getNodeName() %></strong></td>
                  <td><span class="badge <%= "Cloud_A".equals(n.getProvider())?"badge-primary":"Cloud_B".equals(n.getProvider())?"badge-purple":"badge-info" %>"><%= n.getProvider() %></span></td>
                  <td><i class="fas fa-location-dot" style="color:var(--gray-300);"></i> <%= n.getLocation() %></td>
                  <td><%= (int)n.getCpuCapacity() %>%</td>
                  <td><div style="display:flex;align-items:center;gap:8px;"><div class="progress" style="width:80px;"><div class="progress-bar <%= n.getCpuUsed()>80?"danger":n.getCpuUsed()>60?"warning":"" %>" style="width:<%= n.getCpuUsed() %>%;"></div></div><span style="font-size:.78rem;"><%= String.format("%.1f",n.getCpuUsed()) %>%</span></div></td>
                  <td><%= (int)n.getMemoryCapacity() %> GB</td>
                  <td><div style="display:flex;align-items:center;gap:8px;"><div class="progress" style="width:80px;"><div class="progress-bar purple" style="width:<%= n.getMemoryUsed() %>%;"></div></div><span style="font-size:.78rem;"><%= String.format("%.1f",n.getMemoryUsed()) %>%</span></div></td>
                  <td><%= (int)n.getBandwidth() %> Mbps</td>
                  <td>₹<%= n.getCostPerUnit() %></td>
                  <td><span class="badge <%= "online".equals(n.getStatus())?"badge-success":"badge-danger" %>"><%= n.getStatus() %></span></td>
                  <td><strong style="color:var(--pink-600);"><%= String.format("%.1f",n.getLoadScore()) %>%</strong></td>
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
<script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.0/dist/chart.umd.min.js"></script>
<script>
const nodeNames = [<% for(int j=0;j<nodes.size();j++){if(j>0)out.print(",");out.print("'"+nodes.get(j).getNodeName()+"'");} %>];
const nodeCpu  = [<% for(int j=0;j<nodes.size();j++){if(j>0)out.print(",");out.print(nodes.get(j).getCpuUsed());} %>];
const nodeMem  = [<% for(int j=0;j<nodes.size();j++){if(j>0)out.print(",");out.print(nodes.get(j).getMemoryUsed());} %>];
new Chart(document.getElementById('nodeChart'), { type:'bar', data:{
  labels: nodeNames,
  datasets:[
    {label:'CPU %',data:nodeCpu,backgroundColor:'rgba(236,72,153,.7)',borderColor:'rgb(236,72,153)',borderWidth:2,borderRadius:8},
    {label:'Memory %',data:nodeMem,backgroundColor:'rgba(168,85,247,.7)',borderColor:'rgb(168,85,247)',borderWidth:2,borderRadius:8}
  ]
}, options:{responsive:true,maintainAspectRatio:true,plugins:{legend:{position:'top'}},scales:{y:{beginAtZero:true,max:100,ticks:{callback:v=>v+'%'}}}} });
</script>
</body></html>

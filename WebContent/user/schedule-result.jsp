<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.cloudscheduler.model.*,com.cloudscheduler.dao.*,java.util.*,com.cloudscheduler.algorithm.*" %>
<%
    HttpSession sess = request.getSession(false);
    if(sess==null||sess.getAttribute("user")==null){ response.sendRedirect(request.getContextPath()+"/login.jsp"); return; }
    User user = (User)sess.getAttribute("user");

    Task task = (Task)request.getAttribute("task");
    CloudNode selectedNode = (CloudNode)request.getAttribute("selectedNode");
    SchedulingResult sr = (SchedulingResult)request.getAttribute("sr");
    NSGAIIAlgorithm.NSGAResult nsgaResult = (NSGAIIAlgorithm.NSGAResult)request.getAttribute("nsgaResult");
    Double rlReward = (Double)request.getAttribute("rlReward");
    List<CloudNode> allNodes = (List<CloudNode>)request.getAttribute("allNodes");

    if(task==null){ response.sendRedirect(request.getContextPath()+"/user/dashboard.jsp"); return; }
%>
<!DOCTYPE html>
<html lang="en"> 
<head>
<meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
<title>Scheduling Result - CloudScheduler</title>
<link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">
<script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.0/dist/chart.umd.min.js"></script>
<style>
  .result-hero { background:linear-gradient(135deg,var(--pink-700),var(--purple-600)); border-radius:var(--radius-lg); padding:36px 32px; color:#fff; margin-bottom:24px; position:relative; overflow:hidden; }
  .result-hero::before { content:'✅'; position:absolute; right:24px; top:50%; transform:translateY(-50%); font-size:5rem; opacity:.15; }
  .algo-flow { display:flex; align-items:center; gap:0; margin-bottom:24px; }
  .algo-box { flex:1; background:#fff; border:2px solid var(--gray-200); border-radius:var(--radius-md); padding:18px; text-align:center; transition:all .3s; }
  .algo-box.active { border-color:var(--pink-400); box-shadow:0 0 0 4px rgba(236,72,153,.08); }
  .algo-arrow { font-size:1.5rem; color:var(--pink-400); padding:0 8px; }
  .metric-grid { display:grid; grid-template-columns:repeat(auto-fit,minmax(150px,1fr)); gap:14px; }
  .metric-box { background:var(--gray-50); border:1px solid var(--gray-200); border-radius:var(--radius-md); padding:16px; text-align:center; }
  .metric-box .mv { font-size:1.5rem; font-weight:800; color:var(--pink-600); }
  .metric-box .ml { font-size:.75rem; color:var(--gray-500); font-weight:500; margin-top:4px; }
</style>
</head>
<body>
<div class="layout">
  <aside class="sidebar">
    <div class="sidebar-brand"><div class="brand-icon">☁️</div><div class="brand-text"><h2>CloudScheduler</h2><span>User Portal</span></div></div>
    <nav class="sidebar-nav">
      <a href="<%= request.getContextPath() %>/user/dashboard.jsp" class="nav-item"><span class="nav-icon"><i class="fas fa-home"></i></span> Dashboard</a>
      <a href="<%= request.getContextPath() %>/user/submit-task.jsp" class="nav-item"><span class="nav-icon"><i class="fas fa-plus-circle"></i></span> Submit Task</a>
      <a href="<%= request.getContextPath() %>/user/tasks.jsp" class="nav-item"><span class="nav-icon"><i class="fas fa-tasks"></i></span> My Tasks</a>
      <a href="<%= request.getContextPath() %>/resource" class="nav-item"><span class="nav-icon"><i class="fas fa-server"></i></span> Resources</a>
      <a href="<%= request.getContextPath() %>/report" class="nav-item"><span class="nav-icon"><i class="fas fa-chart-bar"></i></span> My Reports</a>
      <a href="<%= request.getContextPath() %>/logout" class="nav-item"><span class="nav-icon"><i class="fas fa-sign-out-alt"></i></span> Logout</a>
    </nav>
    <div class="sidebar-footer"><div class="user-info"><div class="user-avatar"><%= user.getUsername().substring(0,1).toUpperCase() %></div><div class="user-details"><span><%= user.getUsername() %></span><small>Cloud User</small></div></div></div>
  </aside>

  <div class="main-content">
    <div class="topbar">
      <div class="topbar-left"><h3>Scheduling Result</h3><p>Task successfully scheduled and completed</p></div>
      <div class="topbar-right">
        <a href="submit-task.jsp" class="btn btn-primary btn-sm"><i class="fas fa-plus"></i> New Task</a>
        <div class="topbar-user" onclick="location.href='../logout'"><div class="ta"><%= user.getUsername().substring(0,1).toUpperCase() %></div><span><%= user.getUsername() %></span></div>
      </div>
    </div>

    <div class="page-content">
      <!-- Success Banner -->
      <div class="result-hero animate-fadeInUp">
        <div style="display:flex;align-items:center;gap:16px;margin-bottom:18px;">
          <div style="width:52px;height:52px;background:rgba(255,255,255,.2);border-radius:50%;display:flex;align-items:center;justify-content:center;font-size:1.5rem;">✅</div>
          <div>
            <h2 style="color:#fff;margin-bottom:4px;">Task Scheduled Successfully!</h2>
            <p style="color:rgba(255,255,255,.8);margin:0;">NSGA-II + RL hybrid scheduling completed for <strong><%= task.getTaskName() %></strong></p>
          </div>
        </div>
        <div style="display:flex;gap:20px;flex-wrap:wrap;">
          <div style="background:rgba(255,255,255,.15);border-radius:10px;padding:10px 18px;text-align:center;">
            <div style="font-size:1.3rem;font-weight:800;"><%= selectedNode!=null?selectedNode.getNodeName():"N/A" %></div>
            <div style="font-size:.72rem;color:rgba(255,255,255,.7);">Assigned Node</div>
          </div>
          <div style="background:rgba(255,255,255,.15);border-radius:10px;padding:10px 18px;text-align:center;">
            <div style="font-size:1.3rem;font-weight:800;"><%= selectedNode!=null?selectedNode.getProvider():"--" %></div>
            <div style="font-size:.72rem;color:rgba(255,255,255,.7);">Cloud Provider</div>
          </div>
          <div style="background:rgba(255,255,255,.15);border-radius:10px;padding:10px 18px;text-align:center;">
            <div style="font-size:1.3rem;font-weight:800;">NSGA-II+RL</div>
            <div style="font-size:.72rem;color:rgba(255,255,255,.7);">Algorithm Used</div>
          </div>
          <div style="background:rgba(255,255,255,.15);border-radius:10px;padding:10px 18px;text-align:center;">
            <div style="font-size:1.3rem;font-weight:800;color:#6ee7b7;">Completed</div>
            <div style="font-size:.72rem;color:rgba(255,255,255,.7);">Status</div>
          </div>
        </div>
      </div>

      <!-- Algorithm Flow -->
      <h3 style="margin-bottom:14px;"><i class="fas fa-project-diagram" style="color:var(--pink-500)"></i> Scheduling Pipeline</h3>
      <div class="algo-flow mb-4">
        <div class="algo-box active">
          <div style="font-size:1.5rem;margin-bottom:6px;">📋</div>
          <div style="font-weight:700;font-size:.85rem;color:var(--gray-800);">Task Submitted</div>
          <div style="font-size:.72rem;color:var(--gray-400);">Size: <%= task.getTaskSize() %> GB</div>
        </div>
        <div class="algo-arrow">→</div>
        <div class="algo-box active">
          <div style="font-size:1.5rem;margin-bottom:6px;">📡</div>
          <div style="font-weight:700;font-size:.85rem;color:var(--gray-800);">Resources Fetched</div>
          <div style="font-size:.72rem;color:var(--gray-400);"><%= allNodes!=null?allNodes.size():0 %> nodes scanned</div>
        </div>
        <div class="algo-arrow">→</div>
        <div class="algo-box active">
          <div style="font-size:1.5rem;margin-bottom:6px;">🧬</div>
          <div style="font-weight:700;font-size:.85rem;color:var(--gray-800);">NSGA-II Ran</div>
          <div style="font-size:.72rem;color:var(--gray-400);">100 generations</div>
        </div>
        <div class="algo-arrow">→</div>
        <div class="algo-box active">
          <div style="font-size:1.5rem;margin-bottom:6px;">🤖</div>
          <div style="font-weight:700;font-size:.85rem;color:var(--gray-800);">RL Refined</div>
          <div style="font-size:.72rem;color:var(--gray-400);">Reward: <%= rlReward!=null?String.format("%.2f",rlReward):"N/A" %></div>
        </div>
        <div class="algo-arrow">→</div>
        <div class="algo-box active">
          <div style="font-size:1.5rem;margin-bottom:6px;">✅</div>
          <div style="font-weight:700;font-size:.85rem;color:var(--success);">Completed</div>
          <div style="font-size:.72rem;color:var(--gray-400);">Results stored</div>
        </div>
      </div>

      <!-- Metrics Grid -->
      <div class="card mb-4">
        <div class="card-header"><h4><i class="fas fa-chart-bar" style="color:var(--pink-500)"></i> Performance Metrics</h4></div>
        <div class="card-body">
          <div class="metric-grid">
            <div class="metric-box"><div class="mv"><%= sr!=null?String.format("%.2f",sr.getExecutionTime()):"--" %>s</div><div class="ml">Execution Time</div></div>
            <div class="metric-box"><div class="mv" style="color:var(--warning);">₹<%= sr!=null?String.format("%.4f",sr.getCost()):"--" %></div><div class="ml">Total Cost</div></div>
            <div class="metric-box"><div class="mv" style="color:var(--purple-600);"><%= sr!=null?String.format("%.1f",sr.getCpuUtilized()):"--" %>%</div><div class="ml">CPU Utilized</div></div>
            <div class="metric-box"><div class="mv" style="color:var(--info);"><%= sr!=null?String.format("%.1f",sr.getMemoryUtilized()):"--" %>%</div><div class="ml">Memory Used</div></div>
            <div class="metric-box"><div class="mv" style="color:var(--success);">#<%= sr!=null?sr.getParetoRank():"--" %></div><div class="ml">Pareto Rank</div></div>
            <div class="metric-box"><div class="mv" style="color:var(--success);"><%= rlReward!=null?String.format("%.2f",rlReward):"--" %></div><div class="ml">RL Reward</div></div>
            <div class="metric-box"><div class="mv" style="color:var(--pink-600);"><%= sr!=null?String.format("%.1f",sr.getLoadBalanceScore()):"--" %>%</div><div class="ml">Load Balance</div></div>
            <div class="metric-box"><div class="mv" style="color:var(--pink-700);"><%= task.getPriority().toUpperCase() %></div><div class="ml">Priority</div></div>
          </div>
        </div>
      </div>

      <!-- Node Details -->
      <% if(selectedNode!=null) { %>
      <div class="card mb-4">
        <div class="card-header"><h4><i class="fas fa-server" style="color:var(--purple-500)"></i> Selected Cloud Node Details</h4></div>
        <div class="card-body">
          <div style="display:grid;grid-template-columns:1fr 1fr;gap:24px;">
            <div>
              <div style="display:flex;justify-content:space-between;margin-bottom:16px;">
                <h4 style="color:var(--gray-800);"><i class="fas fa-server"></i> <%= selectedNode.getNodeName() %></h4>
                <span class="badge badge-success">Selected Node</span>
              </div>
              <div style="display:grid;grid-template-columns:1fr 1fr;gap:12px;font-size:.85rem;">
                <div><span style="color:var(--gray-400);">Provider:</span> <strong><%= selectedNode.getProvider() %></strong></div>
                <div><span style="color:var(--gray-400);">Location:</span> <strong><%= selectedNode.getLocation() %></strong></div>
                <div><span style="color:var(--gray-400);">CPU Capacity:</span> <strong><%= (int)selectedNode.getCpuCapacity() %>%</strong></div>
                <div><span style="color:var(--gray-400);">Memory:</span> <strong><%= (int)selectedNode.getMemoryCapacity() %> GB</strong></div>
                <div><span style="color:var(--gray-400);">Bandwidth:</span> <strong><%= (int)selectedNode.getBandwidth() %> Mbps</strong></div>
                <div><span style="color:var(--gray-400);">Cost/Unit:</span> <strong>₹<%= selectedNode.getCostPerUnit() %></strong></div>
              </div>
            </div>
            <div>
              <div class="node-metric mb-2">
                <div class="node-metric-label"><span>CPU Load</span><span><%= String.format("%.1f",selectedNode.getCpuUsed()) %>%</span></div>
                <div class="progress" style="height:10px;"><div class="progress-bar" style="width:<%= selectedNode.getCpuUsed() %>%;"></div></div>
              </div>
              <div class="node-metric">
                <div class="node-metric-label"><span>Memory Load</span><span><%= String.format("%.1f",selectedNode.getMemoryUsed()) %>%</span></div>
                <div class="progress" style="height:10px;"><div class="progress-bar purple" style="width:<%= selectedNode.getMemoryUsed() %>%;"></div></div>
              </div>
            </div>
          </div>
        </div>
      </div>
      <% } %>

      <!-- NSGA-II Convergence mini chart -->
      <% if(nsgaResult!=null && nsgaResult.generationStats!=null && !nsgaResult.generationStats.isEmpty()) { %>
      <div class="chart-card mb-4">
        <div class="chart-header"><h4><i class="fas fa-dna" style="color:var(--pink-600)"></i> NSGA-II Convergence for This Task</h4></div>
        <div class="chart-body"><canvas id="nsgaChart"></canvas></div>
      </div>
      <% } %>

      <div style="display:flex;gap:12px;">
        <a href="submit-task.jsp" class="btn btn-primary btn-lg"><i class="fas fa-plus"></i> Submit Another Task</a>
        <a href="tasks.jsp" class="btn btn-secondary btn-lg"><i class="fas fa-list"></i> View All Tasks</a>
        <a href="reports.jsp" class="btn btn-outline btn-lg"><i class="fas fa-chart-bar"></i> View Reports</a>
      </div>
    </div>
  </div>
</div>

<% if(nsgaResult!=null && nsgaResult.generationStats!=null && !nsgaResult.generationStats.isEmpty()) { %>
<script>
const nsgaGens = [<% for(int j=0;j<nsgaResult.generationStats.size();j++){ if(j>0)out.print(","); out.print(nsgaResult.generationStats.get(j).generation); } %>];
const nsgaExec = [<% for(int j=0;j<nsgaResult.generationStats.size();j++){ if(j>0)out.print(","); out.print(String.format("%.2f",nsgaResult.generationStats.get(j).bestExecTime)); } %>];
const nsgaCost = [<% for(int j=0;j<nsgaResult.generationStats.size();j++){ if(j>0)out.print(","); out.print(String.format("%.2f",nsgaResult.generationStats.get(j).bestCost)); } %>];
const ctx = document.getElementById('nsgaChart').getContext('2d');
new Chart(ctx, {type:'line',data:{labels:nsgaGens,datasets:[
  {label:'Best Exec Time',data:nsgaExec,borderColor:'rgb(236,72,153)',fill:false,tension:0.3,borderWidth:2.5,pointRadius:2},
  {label:'Best Cost',data:nsgaCost,borderColor:'rgb(168,85,247)',fill:false,tension:0.3,borderWidth:2.5,pointRadius:2,borderDash:[5,3]}
]},options:{responsive:true,maintainAspectRatio:true,plugins:{legend:{position:'top'}},scales:{x:{title:{display:true,text:'Generation'}},y:{title:{display:true,text:'Objective Value'}}}}});
</script>
<% } %>
</body></html>

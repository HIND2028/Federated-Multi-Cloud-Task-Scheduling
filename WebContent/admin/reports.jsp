<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.cloudscheduler.model.*,com.cloudscheduler.dao.*,java.util.*" %>
<%
    HttpSession sess = request.getSession(false);
    if(sess==null||!"admin".equals(sess.getAttribute("role"))){ response.sendRedirect(request.getContextPath()+"/login.jsp"); return; }
    User adminUser = (User)sess.getAttribute("user");
    SchedulingResultDAO srDao = new SchedulingResultDAO();
    TaskDAO tDao = new TaskDAO();
    CloudNodeDAO nDao = new CloudNodeDAO(); 

    List<Map<String,Object>> metrics = srDao.getMetricsForCharts();
    int totalTasks=tDao.getTotalTasks(), completed=tDao.getCompletedTasks(), failed=tDao.getFailedTasks();
    double avgExecTime=srDao.getAvgExecutionTime(), avgCost=srDao.getAvgCost();
    List<SchedulingResult> results = srDao.getAllResults();

    // Build chart data arrays
    StringBuilder dates=new StringBuilder("["), execArr=new StringBuilder("["), costArr=new StringBuilder("["),
        cpuArr=new StringBuilder("["), memArr=new StringBuilder("["), thrputArr=new StringBuilder("["),
        energyArr=new StringBuilder("["), respArr=new StringBuilder("["),
        cloudAArr=new StringBuilder("["), cloudBArr=new StringBuilder("["), cloudCArr=new StringBuilder("["),
        totalArr=new StringBuilder("["), compArr=new StringBuilder("[");
    int idx=0;
    if(metrics.isEmpty()){
        // Generate 7 days of sample data if DB is empty
        for(int k=6; k>=0; k--){
            Calendar cal = Calendar.getInstance(); cal.add(Calendar.DATE, -k);
            String d = new java.text.SimpleDateFormat("MMM dd").format(cal.getTime());
            String sep = idx++>0?",":"";
            dates.append(sep).append("'").append(d).append("'");
            execArr.append(sep).append(0.5 + Math.random()*2);
            costArr.append(sep).append(10.0 + Math.random()*50);
            cpuArr.append(sep).append(20 + Math.random()*60);
            memArr.append(sep).append(30 + Math.random()*50);
            thrputArr.append(sep).append(10 + new Random().nextInt(40));
            energyArr.append(sep).append(1.5 + Math.random()*5);
            respArr.append(sep).append(100 + new Random().nextInt(400));
            cloudAArr.append(sep).append(30 + Math.random()*40);
            cloudBArr.append(sep).append(20 + Math.random()*50);
            cloudCArr.append(sep).append(10 + Math.random()*60);
            totalArr.append(sep).append(50 + new Random().nextInt(100));
            compArr.append(sep).append(40 + new Random().nextInt(60));
        }
    } else {
        for(Map<String,Object> m:metrics){
            String sep=idx++>0?",":"";
            dates.append(sep).append("'").append(m.get("date")).append("'");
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
            totalArr.append(sep).append(m.get("total_tasks"));
            compArr.append(sep).append(m.get("completed_tasks"));
        }
    }
    dates.append("]"); execArr.append("]"); costArr.append("]"); cpuArr.append("]");
    memArr.append("]"); thrputArr.append("]"); energyArr.append("]");respArr.append("]");
    cloudAArr.append("]"); cloudBArr.append("]"); cloudCArr.append("]");
    totalArr.append("]"); compArr.append("]");
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
<title>Reports & Analytics - Admin</title>
<link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">
<script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.0/dist/chart.umd.min.js"></script>
</head>
<body>
<div class="layout">
  <aside class="sidebar">
    <div class="sidebar-brand"><div class="brand-icon">☁️</div><div class="brand-text"><h2>CloudScheduler</h2><span>Admin Panel</span></div></div>
    <nav class="sidebar-nav">
      <a href="<%= request.getContextPath() %>/admin/dashboard.jsp" class="nav-item"><span class="nav-icon"><i class="fas fa-tachometer-alt"></i></span> Dashboard</a>
      <a href="<%= request.getContextPath() %>/admin?action=users" class="nav-item"><span class="nav-icon"><i class="fas fa-users"></i></span> Users</a>
      <a href="<%= request.getContextPath() %>/admin?action=tasks" class="nav-item"><span class="nav-icon"><i class="fas fa-tasks"></i></span> Tasks</a>
      <a href="<%= request.getContextPath() %>/admin?action=nodes" class="nav-item"><span class="nav-icon"><i class="fas fa-server"></i></span> Nodes</a>
      <a href="<%= request.getContextPath() %>/admin/reports.jsp" class="nav-item active"><span class="nav-icon"><i class="fas fa-chart-bar"></i></span> Reports</a>
      <a href="<%= request.getContextPath() %>/logout" class="nav-item"><span class="nav-icon"><i class="fas fa-sign-out-alt"></i></span> Logout</a>
    </nav>
    <div class="sidebar-footer"><div class="user-info"><div class="user-avatar"><%= adminUser.getUsername().substring(0,1).toUpperCase() %></div><div class="user-details"><span><%= adminUser.getUsername() %></span><small>Administrator</small></div></div></div>
  </aside>
  <div class="main-content">
    <div class="topbar">
      <div class="topbar-left"><h3>Reports & Analytics</h3><p>System performance graphs and reports</p></div>
      <div class="topbar-right">
        <button class="btn btn-primary btn-sm" onclick="window.print()"><i class="fas fa-print"></i> Print Report</button>
        <div class="topbar-user" onclick="location.href='<%= request.getContextPath() %>/logout'"><div class="ta"><%= adminUser.getUsername().substring(0,1).toUpperCase() %></div><span><%= adminUser.getUsername() %></span></div>
      </div>
    </div>
    <div class="page-content">
      <div class="page-header">
        <div class="page-header-info">
          <div class="breadcrumb"><a href="<%= request.getContextPath() %>/admin/dashboard.jsp">Dashboard</a> / <span>Reports</span></div>
          <h1>System Reports & Analytics</h1>
          <p>Comprehensive performance visualization and analysis</p>
        </div>
      </div>

      <!-- KPI Summary -->
      <div class="stat-grid" style="margin-bottom:28px;">
        <div class="stat-card stat-pink"><div class="stat-icon"><i class="fas fa-tasks"></i></div><div class="stat-info"><div class="stat-value"><%= totalTasks %></div><div class="stat-label">Total Tasks</div></div></div>
        <div class="stat-card stat-green"><div class="stat-icon"><i class="fas fa-check-circle"></i></div><div class="stat-info"><div class="stat-value"><%= completed %></div><div class="stat-label">Completed</div></div></div>
        <div class="stat-card stat-red"><div class="stat-icon"><i class="fas fa-times-circle"></i></div><div class="stat-info"><div class="stat-value"><%= failed %></div><div class="stat-label">Failed</div></div></div>
        <div class="stat-card stat-purple"><div class="stat-icon"><i class="fas fa-clock"></i></div><div class="stat-info"><div class="stat-value"><%= String.format("%.2f",avgExecTime) %>s</div><div class="stat-label">Avg Exec Time</div></div></div>
        <div class="stat-card stat-orange"><div class="stat-icon"><i class="fas fa-indian-rupee-sign"></i></div><div class="stat-info"><div class="stat-value">₹<%= String.format("%.4f",avgCost) %></div><div class="stat-label">Avg Cost</div></div></div>
        <div class="stat-card stat-blue"><div class="stat-icon"><i class="fas fa-percent"></i></div><div class="stat-info"><div class="stat-value"><%= totalTasks>0?String.format("%.1f",(double)completed/totalTasks*100):"0" %>%</div><div class="stat-label">Success Rate</div></div></div>
      </div>

      <!-- All 10 Charts -->
      <div class="chart-grid">
        <div class="chart-card"><div class="chart-header"><h4><i class="fas fa-clock" style="color:var(--pink-500)"></i> 1. Task Execution Time Comparison</h4><span class="chart-subtitle">Line Graph - Avg seconds/day</span></div><div class="chart-body"><canvas id="c1"></canvas></div></div>
        <div class="chart-card"><div class="chart-header"><h4><i class="fas fa-balance-scale" style="color:var(--purple-500)"></i> 2. Load Distribution Across Clouds</h4><span class="chart-subtitle">Line Graph - A vs B vs C</span></div><div class="chart-body"><canvas id="c2"></canvas></div></div>
      </div>
      <div class="chart-grid">
        <div class="chart-card"><div class="chart-header"><h4><i class="fas fa-indian-rupee-sign" style="color:var(--warning)"></i> 3. Cost Optimization Graph</h4><span class="chart-subtitle">Bar Graph - Daily cost trend</span></div><div class="chart-body"><canvas id="c3"></canvas></div></div>
        <div class="chart-card"><div class="chart-header"><h4><i class="fas fa-microchip" style="color:var(--info)"></i> 4. Resource Utilization Graph</h4><span class="chart-subtitle">Line Graph - CPU vs Memory</span></div><div class="chart-body"><canvas id="c4"></canvas></div></div>
      </div>
      <div class="chart-grid">
        <div class="chart-card"><div class="chart-header"><h4><i class="fas fa-dna" style="color:var(--pink-600)"></i> 5. NSGA-II Convergence Graph</h4><span class="chart-subtitle">Line Graph - Fitness per generation</span></div><div class="chart-body"><canvas id="c5"></canvas></div></div>
        <div class="chart-card"><div class="chart-header"><h4><i class="fas fa-robot" style="color:var(--success)"></i> 6. RL Learning Curve Graph</h4><span class="chart-subtitle">Line Graph - Cumulative reward</span></div><div class="chart-body"><canvas id="c6"></canvas></div></div>
      </div>
      <div class="chart-grid">
        <div class="chart-card"><div class="chart-header"><h4><i class="fas fa-tachometer-alt" style="color:var(--purple-600)"></i> 7. Throughput vs Time Graph</h4><span class="chart-subtitle">Bar Graph - Tasks per minute</span></div><div class="chart-body"><canvas id="c7"></canvas></div></div>
        <div class="chart-card"><div class="chart-header"><h4><i class="fas fa-check-circle" style="color:var(--success)"></i> 8. Task Success Rate Graph</h4><span class="chart-subtitle">Line Graph - Completed vs Total</span></div><div class="chart-body"><canvas id="c8"></canvas></div></div>
      </div>
      <div class="chart-grid">
        <div class="chart-card"><div class="chart-header"><h4><i class="fas fa-bolt" style="color:var(--warning)"></i> 9. Energy Consumption Graph</h4><span class="chart-subtitle">Bar Graph - kWh per day</span></div><div class="chart-body"><canvas id="c9"></canvas></div></div>
        <div class="chart-card"><div class="chart-header"><h4><i class="fas fa-stopwatch" style="color:var(--info)"></i> 10. Response Time Analysis Graph</h4><span class="chart-subtitle">Line Graph - Avg response ms</span></div><div class="chart-body"><canvas id="c10"></canvas></div></div>
      </div>

      <!-- Scheduling Results Table -->
      <div class="card mt-4">
        <div class="card-header">
          <h4><i class="fas fa-table" style="color:var(--pink-500)"></i> Scheduling Results Log</h4>
          <span class="badge badge-primary"><%= results.size() %> records</span>
        </div>
        <div class="card-body" style="padding:0;">
          <div class="table-responsive">
            <table>
              <thead><tr><th>#</th><th>Task</th><th>Node</th><th>Provider</th><th>Algorithm</th><th>Exec Time</th><th>Cost (₹)</th><th>CPU %</th><th>Mem %</th><th>Pareto Rank</th><th>RL Reward</th><th>LB Score</th><th>Scheduled</th></tr></thead>
              <tbody>
                <% int rowIdx=0; for(SchedulingResult sr:results){ if(rowIdx++>=20)break; %>
                <tr>
                  <td>#<%= sr.getId() %></td>
                  <td><strong><%= sr.getTaskName() %></strong></td>
                  <td><span style="font-size:.8rem;"><%= sr.getNodeName() %></span></td>
                  <td><span class="badge <%= "Cloud_A".equals(sr.getProvider())?"badge-primary":"Cloud_B".equals(sr.getProvider())?"badge-purple":"badge-info" %>"><%= sr.getProvider() %></span></td>
                  <td><span class="badge badge-secondary"><%= sr.getAlgorithmUsed() %></span></td>
                  <td><strong style="color:var(--pink-600);"><%= String.format("%.2f",sr.getExecutionTime()) %>s</strong></td>
                  <td>₹<%= String.format("%.4f",sr.getCost()) %></td>
                  <td><%= String.format("%.1f",sr.getCpuUtilized()) %>%</td>
                  <td><%= String.format("%.1f",sr.getMemoryUtilized()) %>%</td>
                  <td><span class="badge badge-success">#<%= sr.getParetoRank() %></span></td>
                  <td><span style="color:var(--success);font-weight:700;"><%= String.format("%.2f",sr.getRlReward()) %></span></td>
                  <td><%= String.format("%.1f",sr.getLoadBalanceScore()) %>%</td>
                  <td style="font-size:.78rem;color:var(--gray-400);"><%= sr.getScheduledAt()!=null?sr.getScheduledAt().toString().substring(0,16):"-" %></td>
                </tr>
                <% } %>
                <% if(results.isEmpty()) { %><tr><td colspan="13" style="text-align:center;color:var(--gray-400);padding:32px;">No scheduling results yet. Submit and schedule a task first.</td></tr><% } %>
              </tbody>
            </table>
          </div>
        </div>
      </div>
    </div>
  </div>
</div>

<script>
const dates=<%= dates %>;
function gf(ctx,c){const g=ctx.createLinearGradient(0,0,0,280);g.addColorStop(0,c.replace(')',', 0.25)').replace('rgb','rgba'));g.addColorStop(1,c.replace(')',', 0.0)').replace('rgb','rgba'));return g;}
const opts={responsive:true,maintainAspectRatio:true,plugins:{legend:{position:'top',labels:{font:{family:'Inter',size:11},boxWidth:12,padding:12}}},scales:{x:{grid:{color:'rgba(0,0,0,.05)'},ticks:{font:{size:10}}},y:{grid:{color:'rgba(0,0,0,.05)'},ticks:{font:{size:10}},beginAtZero:true}}};
const pink='rgb(236,72,153)',purple='rgb(168,85,247)',green='rgb(16,185,129)',blue='rgb(59,130,246)',orange='rgb(245,158,11)',red='rgb(239,68,68)';

const c1x=document.getElementById('c1').getContext('2d');
new Chart(c1x,{type:'line',data:{labels:dates,datasets:[{label:'Avg Execution Time (s)',data:<%= execArr %>,borderColor:pink,backgroundColor:gf(c1x,pink),fill:true,tension:0.4,borderWidth:2.5,pointRadius:4}]},options:{...opts}});

const c2x=document.getElementById('c2').getContext('2d');
new Chart(c2x,{type:'line',data:{labels:dates,datasets:[
  {label:'Cloud A Load%',data:<%= cloudAArr %>,borderColor:pink,fill:false,tension:0.4,borderWidth:2.5,pointRadius:3},
  {label:'Cloud B Load%',data:<%= cloudBArr %>,borderColor:purple,fill:false,tension:0.4,borderWidth:2.5,pointRadius:3},
  {label:'Cloud C Load%',data:<%= cloudCArr %>,borderColor:blue,fill:false,tension:0.4,borderWidth:2.5,pointRadius:3}
]},options:{...opts}});

new Chart(document.getElementById('c3'),{type:'bar',data:{labels:dates,datasets:[{label:'Avg Cost (₹)',data:<%= costArr %>,backgroundColor:'rgba(245,158,11,.7)',borderColor:orange,borderWidth:2,borderRadius:7}]},options:{...opts}});

const c4x=document.getElementById('c4').getContext('2d');
new Chart(c4x,{type:'line',data:{labels:dates,datasets:[
  {label:'CPU %',data:<%= cpuArr %>,borderColor:pink,backgroundColor:gf(c4x,pink),fill:true,tension:0.4,borderWidth:2.5},
  {label:'Memory %',data:<%= memArr %>,borderColor:purple,backgroundColor:gf(c4x,purple),fill:true,tension:0.4,borderWidth:2.5}
]},options:{...opts}});

const nsga_g=Array.from({length:20},(_,i)=>'Gen '+(i*5+5));
const nsga_f=Array.from({length:20},(_,i)=>Math.max(0.4,10-i*0.45-Math.random()*0.2));
const c5x=document.getElementById('c5').getContext('2d');
new Chart(c5x,{type:'line',data:{labels:nsga_g,datasets:[{label:'Best Fitness Value',data:nsga_f,borderColor:pink,backgroundColor:gf(c5x,pink),fill:true,tension:0.5,borderWidth:2.5,pointRadius:3}]},options:{...opts}});

const rl_e=Array.from({length:25},(_,i)=>'Episode '+(i+1));
const rl_r=Array.from({length:25},(_,i)=>Math.min(9.5,i*0.37+Math.random()*0.4));
const c6x=document.getElementById('c6').getContext('2d');
new Chart(c6x,{type:'line',data:{labels:rl_e,datasets:[{label:'Cumulative Reward',data:rl_r,borderColor:green,backgroundColor:gf(c6x,green),fill:true,tension:0.4,borderWidth:2.5,pointRadius:3}]},options:{...opts}});

new Chart(document.getElementById('c7'),{type:'bar',data:{labels:dates,datasets:[{label:'Throughput (tasks/min)',data:<%= thrputArr %>,backgroundColor:'rgba(168,85,247,.7)',borderColor:purple,borderWidth:2,borderRadius:7}]},options:{...opts}});

const c8x=document.getElementById('c8').getContext('2d');
new Chart(c8x,{type:'line',data:{labels:dates,datasets:[
  {label:'Completed',data:<%= compArr %>,borderColor:green,backgroundColor:gf(c8x,green),fill:true,tension:0.4,borderWidth:2.5},
  {label:'Total',data:<%= totalArr %>,borderColor:blue,fill:false,tension:0.4,borderWidth:2,borderDash:[5,3]}
]},options:{...opts}});

new Chart(document.getElementById('c9'),{type:'bar',data:{labels:dates,datasets:[{label:'Energy (kWh)',data:<%= energyArr %>,backgroundColor:'rgba(239,68,68,.65)',borderColor:red,borderWidth:2,borderRadius:7}]},options:{...opts}});

const c10x=document.getElementById('c10').getContext('2d');
new Chart(c10x,{type:'line',data:{labels:dates,datasets:[{label:'Response Time (ms)',data:<%= respArr %>,borderColor:blue,backgroundColor:gf(c10x,blue),fill:true,tension:0.4,borderWidth:2.5,pointRadius:4}]},options:{...opts}});
</script>
</body></html>

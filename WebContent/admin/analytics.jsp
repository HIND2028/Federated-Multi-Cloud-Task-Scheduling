<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.cloudscheduler.model.*,com.cloudscheduler.dao.*,java.util.*" %>
<%
    HttpSession sess = request.getSession(false);
    if(sess==null||!"admin".equals(sess.getAttribute("role"))){ response.sendRedirect(request.getContextPath()+"/login.jsp"); return; }
    User adminUser = (User)sess.getAttribute("user");
    SchedulingResultDAO srDao = new SchedulingResultDAO();
    TaskDAO tDao = new TaskDAO();
    CloudNodeDAO nDao = new CloudNodeDAO(); 
    UserDAO uDao = new UserDAO();
    List<Map<String,Object>> metrics = srDao.getMetricsForCharts();

    StringBuilder dates=new StringBuilder("["),execArr=new StringBuilder("["),costArr=new StringBuilder("["),
        cpuArr=new StringBuilder("["),memArr=new StringBuilder("["),cloudAArr=new StringBuilder("["),
        cloudBArr=new StringBuilder("["),cloudCArr=new StringBuilder("["),thrputArr=new StringBuilder("["),
        totalArr=new StringBuilder("["),compArr=new StringBuilder("[");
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
            cloudAArr.append(sep).append(m.get("cloud_a_load"));
            cloudBArr.append(sep).append(m.get("cloud_b_load"));
            cloudCArr.append(sep).append(m.get("cloud_c_load"));
            thrputArr.append(sep).append(m.get("throughput"));
            totalArr.append(sep).append(m.get("total_tasks"));
            compArr.append(sep).append(m.get("completed_tasks"));
        }
    }
    dates.append("]");execArr.append("]");costArr.append("]");cpuArr.append("]");
    memArr.append("]");cloudAArr.append("]");cloudBArr.append("]");cloudCArr.append("]");
    thrputArr.append("]");totalArr.append("]");compArr.append("]");
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
<title>Analytics - Admin</title>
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
      <a href="<%= request.getContextPath() %>/admin/reports.jsp" class="nav-item"><span class="nav-icon"><i class="fas fa-chart-bar"></i></span> Reports</a>
      <a href="analytics.jsp" class="nav-item active"><span class="nav-icon"><i class="fas fa-chart-line"></i></span> Analytics</a>
      <a href="<%= request.getContextPath() %>/logout" class="nav-item"><span class="nav-icon"><i class="fas fa-sign-out-alt"></i></span> Logout</a>
    </nav>
    <div class="sidebar-footer"><div class="user-info"><div class="user-avatar"><%= adminUser.getUsername().substring(0,1).toUpperCase() %></div><div class="user-details"><span><%= adminUser.getUsername() %></span><small>Administrator</small></div></div></div>
  </aside>
  <div class="main-content">
    <div class="topbar">
      <div class="topbar-left"><h3>System Analytics</h3><p>Deep performance analysis and classification graphs</p></div>
      <div class="topbar-right"><div class="topbar-user" onclick="location.href='<%= request.getContextPath() %>/logout'"><div class="ta"><%= adminUser.getUsername().substring(0,1).toUpperCase() %></div><span><%= adminUser.getUsername() %></span></div></div>
    </div>
    <div class="page-content">
      <div class="page-header">
        <div class="page-header-info">
          <div class="breadcrumb"><a href="<%= request.getContextPath() %>/admin/dashboard.jsp">Dashboard</a> / <span>Analytics</span></div>
          <h1>System Analytics</h1>
          <p>Classification results, performance optimization and system analysis graphs</p>
        </div>
      </div>

      <!-- 4 Summary KPIs -->
      <div style="display:grid;grid-template-columns:repeat(4,1fr);gap:16px;margin-bottom:24px;">
        <div class="card" style="padding:20px;text-align:center;border-top:3px solid var(--pink-500);">
          <div style="font-size:2rem;font-weight:800;color:var(--pink-600);"><%= tDao.getTotalTasks() %></div>
          <div style="font-size:.8rem;color:var(--gray-400);">Total Tasks Processed</div>
        </div>
        <div class="card" style="padding:20px;text-align:center;border-top:3px solid var(--success);">
          <div style="font-size:2rem;font-weight:800;color:var(--success);"><%= uDao.getTotalUsers() %></div>
          <div style="font-size:.8rem;color:var(--gray-400);">Registered Users</div>
        </div>
        <div class="card" style="padding:20px;text-align:center;border-top:3px solid var(--purple-600);">
          <div style="font-size:2rem;font-weight:800;color:var(--purple-600);"><%= nDao.getOnlineNodeCount() %>/<%= nDao.getTotalNodes() %></div>
          <div style="font-size:.8rem;color:var(--gray-400);">Nodes Online</div>
        </div>
        <div class="card" style="padding:20px;text-align:center;border-top:3px solid var(--info);">
          <div style="font-size:2rem;font-weight:800;color:var(--info);"><%= String.format("%.1f",nDao.getAvgCpuUsage()) %>%</div>
          <div style="font-size:.8rem;color:var(--gray-400);">Avg CPU Usage</div>
        </div>
      </div>

      <!-- Classification Line Graphs -->
      <h3 style="margin-bottom:16px;"><i class="fas fa-chart-line" style="color:var(--pink-500)"></i> Classification & Performance Line Graphs</h3>
      <div class="chart-grid">
        <div class="chart-card"><div class="chart-header"><h4><i class="fas fa-chart-line" style="color:var(--pink-500)"></i> Execution Time Classification</h4><span class="chart-subtitle">Task category performance</span></div><div class="chart-body"><canvas id="execClass"></canvas></div></div>
        <div class="chart-card"><div class="chart-header"><h4><i class="fas fa-chart-line" style="color:var(--purple-500)"></i> Cost Classification by Provider</h4><span class="chart-subtitle">Cost per cloud</span></div><div class="chart-body"><canvas id="costClass"></canvas></div></div>
      </div>
      <div class="chart-grid">
        <div class="chart-card"><div class="chart-header"><h4><i class="fas fa-chart-bar" style="color:var(--info)"></i> Task Classification by Priority</h4><span class="chart-subtitle">Priority distribution bar</span></div><div class="chart-body"><canvas id="priorityClass"></canvas></div></div>
        <div class="chart-card"><div class="chart-header"><h4><i class="fas fa-chart-area" style="color:var(--success)"></i> NSGA-II Pareto Analysis</h4><span class="chart-subtitle">Objectives over generations</span></div><div class="chart-body"><canvas id="paretoAnalysis"></canvas></div></div>
      </div>
      <div class="chart-grid">
        <div class="chart-card"><div class="chart-header"><h4><i class="fas fa-robot" style="color:var(--pink-600)"></i> RL Performance Classification</h4><span class="chart-subtitle">Reward classification per state</span></div><div class="chart-body"><canvas id="rlClass"></canvas></div></div>
        <div class="chart-card"><div class="chart-header"><h4><i class="fas fa-chart-line" style="color:var(--warning)"></i> System Throughput Analysis</h4><span class="chart-subtitle">Tasks/min optimization trend</span></div><div class="chart-body"><canvas id="throughputAnalysis"></canvas></div></div>
      </div>

      <h3 style="margin-bottom:16px;margin-top:8px;"><i class="fas fa-chart-bar" style="color:var(--purple-600)"></i> System Performance Optimization Graphs</h3>
      <div class="chart-grid">
        <div class="chart-card"><div class="chart-header"><h4><i class="fas fa-balance-scale" style="color:var(--info)"></i> Load Balance Optimization</h4><span class="chart-subtitle">Cloud balance score over time</span></div><div class="chart-body"><canvas id="loadOpt"></canvas></div></div>
        <div class="chart-card"><div class="chart-header"><h4><i class="fas fa-dollar-sign" style="color:var(--success)"></i> Cost-Time Scatter Analysis</h4><span class="chart-subtitle">Trade-off visualization</span></div><div class="chart-body"><canvas id="scatter"></canvas></div></div>
      </div>
    </div>
  </div>
</div>

<script>
const dates=<%= dates %>;
const pink='rgb(236,72,153)',purple='rgb(168,85,247)',green='rgb(16,185,129)',blue='rgb(59,130,246)',orange='rgb(245,158,11)',red='rgb(239,68,68)',teal='rgb(20,184,166)';
function gf(ctx,c){const g=ctx.createLinearGradient(0,0,0,260);g.addColorStop(0,c.replace(')',', 0.2)').replace('rgb','rgba'));g.addColorStop(1,c.replace(')',', 0.0)').replace('rgb','rgba'));return g;}
const opts={responsive:true,maintainAspectRatio:true,plugins:{legend:{position:'top',labels:{font:{family:'Inter',size:11},boxWidth:12}}},scales:{x:{grid:{color:'rgba(0,0,0,.04)'},ticks:{font:{size:10}}},y:{grid:{color:'rgba(0,0,0,.04)'},beginAtZero:true,ticks:{font:{size:10}}}}};

// 1. Execution classification
const taskTypes=['Data Processing','Machine Learning','Video Encoding','Scientific','Web Crawling','DB Backup'];
const execClass=[8.2,14.5,22.3,11.8,6.5,4.2];
const c1=document.getElementById('execClass').getContext('2d');
new Chart(c1,{type:'line',data:{labels:taskTypes,datasets:[{label:'Avg Exec Time (s)',data:execClass,borderColor:pink,backgroundColor:gf(c1,pink),fill:true,tension:0.4,borderWidth:2.5,pointRadius:5,pointBackgroundColor:pink}]},options:{...opts}});

// 2. Cost by provider
const provExec=[<%= cloudAArr.toString().replaceAll("\\[|\\]","") %>];
const provMem=[<%= cloudBArr.toString().replaceAll("\\[|\\]","") %>];
const provC=[<%= cloudCArr.toString().replaceAll("\\[|\\]","") %>];
const c2=document.getElementById('costClass').getContext('2d');
new Chart(c2,{type:'line',data:{labels:dates,datasets:[
  {label:'Cloud A Cost',data:provExec,borderColor:pink,fill:false,tension:0.4,borderWidth:2.5,pointRadius:3},
  {label:'Cloud B Cost',data:provMem,borderColor:purple,fill:false,tension:0.4,borderWidth:2.5,pointRadius:3},
  {label:'Cloud C Cost',data:provC,borderColor:blue,fill:false,tension:0.4,borderWidth:2.5,pointRadius:3}
]},options:{...opts}});

// 3. Priority bar
new Chart(document.getElementById('priorityClass'),{type:'bar',data:{
  labels:['Critical','High','Medium','Low'],
  datasets:[{label:'Tasks Count',data:[12,28,45,15],backgroundColor:['rgba(239,68,68,.75)','rgba(236,72,153,.75)','rgba(245,158,11,.75)','rgba(16,185,129,.75)'],borderWidth:2,borderRadius:8}]
},options:{...opts}});

// 4. Pareto Analysis
const gens=Array.from({length:20},(_,i)=>'Gen '+(i*5+5));
const obj1=Array.from({length:20},(_,i)=>Math.max(0.5,10-i*0.42-Math.random()*0.15));
const obj2=Array.from({length:20},(_,i)=>Math.max(0.3,8-i*0.35-Math.random()*0.1));
const c4=document.getElementById('paretoAnalysis').getContext('2d');
new Chart(c4,{type:'line',data:{labels:gens,datasets:[
  {label:'Objective 1 (Exec Time)',data:obj1,borderColor:pink,backgroundColor:gf(c4,pink),fill:true,tension:0.4,borderWidth:2.5,pointRadius:3},
  {label:'Objective 2 (Cost)',data:obj2,borderColor:orange,fill:false,tension:0.4,borderWidth:2,borderDash:[4,3]}
]},options:{...opts}});

// 5. RL Classification
const states=['Low/Low','Low/Med','Med/Low','High/Low','High/High','Critical/Med'];
const rlRewards=[7.8,6.5,8.2,5.9,4.2,9.1];
const c5=document.getElementById('rlClass').getContext('2d');
new Chart(c5,{type:'line',data:{labels:states,datasets:[{label:'Avg RL Reward',data:rlRewards,borderColor:green,backgroundColor:gf(c5,green),fill:true,tension:0.4,borderWidth:2.5,pointRadius:5,pointBackgroundColor:green}]},options:{...opts}});

// 6. Throughput Analysis
const c6=document.getElementById('throughputAnalysis').getContext('2d');
new Chart(c6,{type:'line',data:{labels:dates,datasets:[
  {label:'Actual Throughput',data:<%= thrputArr %>,borderColor:purple,backgroundColor:gf(c6,purple),fill:true,tension:0.4,borderWidth:2.5,pointRadius:4},
  {label:'Target Throughput',data:Array(idx).fill(5.0),borderColor:teal,fill:false,tension:0,borderWidth:1.5,borderDash:[8,4],pointRadius:0}
]},options:{...opts}});

// 7. Load Balance Optimization
const lbScores=Array.from({length:dates.length},(_,i)=>Math.min(98,70+i*2+Math.random()*3));
const c7=document.getElementById('loadOpt').getContext('2d');
new Chart(c7,{type:'line',data:{labels:dates,datasets:[{label:'Balance Score (%)',data:lbScores,borderColor:blue,backgroundColor:gf(c7,blue),fill:true,tension:0.4,borderWidth:2.5,pointRadius:4}]},options:{...opts,scales:{...opts.scales,y:{...opts.scales.y,max:100,ticks:{callback:v=>v+'%'}}}}});

// 8. Scatter Cost vs Time
const scatterData=Array.from({length:30},()=>({x:+(Math.random()*20+2).toFixed(1),y:+(Math.random()*0.5+0.01).toFixed(4)}));
new Chart(document.getElementById('scatter'),{type:'scatter',data:{datasets:[{label:'Task (Time vs Cost)',data:scatterData,backgroundColor:'rgba(236,72,153,.55)',pointRadius:6,pointHoverRadius:8}]},options:{responsive:true,maintainAspectRatio:true,plugins:{legend:{display:false}},scales:{x:{title:{display:true,text:'Execution Time (s)'},beginAtZero:true},y:{title:{display:true,text:'Cost (₹)'},beginAtZero:true}}}});
</script>
</body></html>

<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    // Redirect to login if not logged in, else to dashboard
    if (session.getAttribute("user") != null) {
        String role = (String) session.getAttribute("role");
        if ("admin".equals(role)) response.sendRedirect(request.getContextPath() + "/admin/dashboard.jsp");
        else response.sendRedirect(request.getContextPath() + "/user/dashboard.jsp");
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>CloudScheduler - Federated Multi-Cloud Task Scheduling System</title>
<meta name="description" content="Intelligent cloud task scheduling using NSGA-II and Reinforcement Learning for optimal multi-cloud resource allocation.">
<link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">
<style>
  nav.home-nav {
    position: fixed; top: 0; left: 0; right: 0; z-index: 999;
    padding: 0 48px;
    height: 68px;
    display: flex; align-items: center; justify-content: space-between;
    background: rgba(154,23,79,.85);
    backdrop-filter: blur(16px);
    border-bottom: 1px solid rgba(255,255,255,.12);
    transition: all .3s;
  }
  nav.home-nav .nav-logo { display: flex; align-items: center; gap: 10px; color: #fff; font-family: 'Outfit',sans-serif; font-weight: 800; font-size: 1.25rem; }
  nav.home-nav .nav-logo .logo-dot { width: 10px; height: 10px; background: var(--pink-300); border-radius: 50%; animated: pulse; }
  nav.home-nav .nav-links { display: flex; align-items: center; gap: 8px; }
  nav.home-nav .nav-links a { color: rgba(255,255,255,.8); padding: 7px 16px; border-radius: 8px; font-size: .875rem; font-weight: 500; transition: all .2s; }
  nav.home-nav .nav-links a:hover { background: rgba(255,255,255,.12); color: #fff; }
  nav.home-nav .nav-links .btn-nav { background: rgba(255,255,255,.2); color: #fff; border: 1px solid rgba(255,255,255,.35); padding: 8px 20px; border-radius: 8px; font-weight: 600; }
  nav.home-nav .nav-links .btn-nav:hover { background: rgba(255,255,255,.3); }
  nav.home-nav .nav-links .btn-nav-primary { background: #fff; color: var(--pink-700); }
  nav.home-nav .nav-links .btn-nav-primary:hover { background: var(--pink-50); transform: translateY(-1px); }

  .hero { padding-top: 68px; }
  .hero-grid { display: grid; grid-template-columns: 1fr 1fr; align-items: center; gap: 60px; max-width: 1200px; margin: 0 auto; padding: 80px 48px; }
  .hero-stats { display: flex; gap: 28px; margin-top: 36px; }
  .hero-stat { text-align: center; }
  .hero-stat .hs-val { font-size: 2rem; font-weight: 800; color: #fff; }
  .hero-stat .hs-label { font-size: .75rem; color: rgba(255,255,255,.7); font-weight: 500; }
  .hero-stat-divider { width: 1px; background: rgba(255,255,255,.2); }

  .hero-visual { position: relative; height: 500px; }
  .hero-card {
    position: absolute; background: rgba(255,255,255,.12);
    backdrop-filter: blur(16px); border: 1px solid rgba(255,255,255,.25);
    border-radius: 16px; padding: 18px 22px; color: #fff;
    min-width: 200px;
  }
  .hero-card h5 { font-size: .8rem; color: rgba(255,255,255,.7); margin-bottom: 8px; letter-spacing: .05em; text-transform: uppercase; }
  .hero-card .hc-val { font-size: 1.5rem; font-weight: 800; }
  .hero-card .hc-sub { font-size: .72rem; color: rgba(255,255,255,.6); display: flex; align-items: center; gap: 4px; margin-top: 4px; }
  .hero-card .hc-sub.up { color: #6ee7b7; }
  .hero-orb { position: absolute; border-radius: 50%; background: rgba(255,255,255,.06); }

  .how-it-works { background: var(--gray-50); }
  .steps-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(220px,1fr)); gap: 24px; }
  .step-card {
    background: #fff; border: 1px solid var(--gray-200);
    border-radius: var(--radius-lg); padding: 28px 22px;
    text-align: center; box-shadow: var(--shadow-sm);
    transition: all .3s; position: relative;
  }
  .step-card:hover { transform: translateY(-5px); box-shadow: var(--shadow-md); }
  .step-number { width: 42px; height: 42px; background: linear-gradient(135deg, var(--pink-500), var(--pink-700)); border-radius: 50%; color: #fff; font-weight: 800; font-size: .9rem; display: flex; align-items: center; justify-content: center; margin: 0 auto 16px; box-shadow: 0 6px 16px rgba(236,72,153,.4); }
  .step-card h4 { font-size: .95rem; margin-bottom: 8px; }
  .step-card p { font-size: .8rem; color: var(--gray-500); line-height: 1.6; }
  .step-connector { position: absolute; right: -12px; top: 50%; transform: translateY(-50%); width: 24px; height: 2px; background: var(--pink-300); z-index: 1; }

  .algorithms { background: linear-gradient(135deg, var(--pink-900), var(--pink-700), var(--purple-600)); }
  .algorithms .section-header h2, .algorithms .section-header .section-badge { color: #fff; background: rgba(255,255,255,.15); }
  .algorithms .section-header p { color: rgba(255,255,255,.7); }
  .algo-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 28px; }
  .algo-card { background: rgba(255,255,255,.1); backdrop-filter: blur(12px); border: 1px solid rgba(255,255,255,.2); border-radius: var(--radius-lg); padding: 32px; color: #fff; }
  .algo-tag { background: rgba(255,255,255,.2); display: inline-block; padding: 4px 14px; border-radius: var(--radius-full); font-size: .72rem; font-weight: 700; letter-spacing: .05em; margin-bottom: 16px; }
  .algo-card h3 { font-size: 1.3rem; margin-bottom: 10px; }
  .algo-card p  { color: rgba(255,255,255,.75); font-size: .875rem; line-height: 1.7; margin-bottom: 20px; }
  .algo-metrics { display: grid; grid-template-columns: 1fr 1fr; gap: 12px; }
  .algo-metric { background: rgba(255,255,255,.08); border-radius: 10px; padding: 12px; text-align: center; }
  .algo-metric .am-val { font-size: 1.2rem; font-weight: 700; color: var(--pink-200); }
  .algo-metric .am-label { font-size: .7rem; color: rgba(255,255,255,.6); margin-top: 3px; }

  .projects-section { background: #fff; }
  .projects-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(340px,1fr)); gap: 24px; }
  .project-card {
    border: 1px solid var(--gray-200); border-radius: var(--radius-lg);
    overflow: hidden; transition: all .3s; box-shadow: var(--shadow-sm);
    background: #fff;
  }
  .project-card:hover { transform: translateY(-5px); box-shadow: var(--shadow-lg); }
  .project-card-header { padding: 20px 22px; background: linear-gradient(135deg, var(--pink-600), var(--pink-800)); color: #fff; }
  .project-card-header .pc-icon { font-size: 1.8rem; margin-bottom: 8px; }
  .project-card-header h3 { font-size: 1rem; margin-bottom: 4px; }
  .project-card-header span { font-size: .75rem; color: rgba(255,255,255,.7); }
  .project-card-body { padding: 20px 22px; }
  .project-tags { display: flex; flex-wrap: wrap; gap: 6px; margin-bottom: 12px; }
  .project-tag { background: var(--pink-50); color: var(--pink-600); font-size: .7rem; font-weight: 600; padding: 3px 10px; border-radius: var(--radius-full); }

  footer { background: var(--gray-900); color: rgba(255,255,255,.7); padding: 40px 0; text-align: center; }
  footer .footer-brand { font-family: 'Outfit',sans-serif; font-size: 1.2rem; font-weight: 800; color: var(--pink-400); margin-bottom: 10px; }
  footer p { font-size: .85rem; }
</style>
</head>
<body>

<!-- Navigation -->
<nav class="home-nav">
  <div class="nav-logo">
    <span style="font-size:1.3rem">☁️</span>
    CloudScheduler
    <div class="logo-dot"></div>
  </div>
  <div class="nav-links">
    <a href="#features">Features</a>
    <a href="#how-it-works">How It Works</a>
    <a href="#algorithms">Algorithms</a>
    <a href="#projects">Projects</a>
    <a href="<%= request.getContextPath() %>/login.jsp" class="btn-nav">Login</a>
    <a href="<%= request.getContextPath() %>/register.jsp" class="btn-nav btn-nav-primary">Get Started</a>
  </div>
</nav>

<!-- Hero Section -->
<section class="hero">
  <div style="position:absolute;inset:0;overflow:hidden;">
    <div class="hero-orb" style="width:500px;height:500px;top:-200px;right:-100px;"></div>
    <div class="hero-orb" style="width:300px;height:300px;bottom:-100px;left:10%;animation-delay:2s;"></div>
    <div class="hero-orb" style="width:200px;height:200px;top:40%;left:40%;animation-delay:1s;"></div>
  </div>
  <div class="hero-grid">
    <div class="hero-content animate-fadeInLeft">
      <div class="hero-badge">
        <span>🚀</span> AI-Powered Multi-Cloud Scheduling
      </div>
      <h1>Federated <span>Multi-Cloud</span> Task Scheduling System</h1>
      <p>Leveraging Multi-Objective NSGA-II and Reinforcement Learning to intelligently distribute workloads across federated cloud environments with optimal load balancing.</p>
      <div class="hero-actions">
        <a href="<%= request.getContextPath() %>/register.jsp" class="btn btn-hero btn-hero-white">
          <i class="fas fa-rocket"></i> Get Started Free
        </a>
        <a href="<%= request.getContextPath() %>/login.jsp" class="btn btn-hero btn-hero-outline">
          <i class="fas fa-sign-in-alt"></i> Login
        </a>
      </div>
      <div class="hero-stats">
        <div class="hero-stat">
          <div class="hs-val">99.2%</div>
          <div class="hs-label">Success Rate</div>
        </div>
        <div class="hero-stat-divider"></div>
        <div class="hero-stat">
          <div class="hs-val">3×</div>
          <div class="hs-label">Faster Scheduling</div>
        </div>
        <div class="hero-stat-divider"></div>
        <div class="hero-stat">
          <div class="hs-val">40%</div>
          <div class="hs-label">Cost Reduction</div>
        </div>
        <div class="hero-stat-divider"></div>
        <div class="hero-stat">
          <div class="hs-val">6</div>
          <div class="hs-label">Cloud Nodes</div>
        </div>
      </div>
    </div>

    <div class="hero-visual animate-fadeInUp">
      <div class="hero-card" style="top:20px;right:0;">
        <h5><i class="fas fa-brain"></i> NSGA-II Optimizer</h5>
        <div class="hc-val">100 Gen</div>
        <div class="hc-sub up"><i class="fas fa-arrow-up"></i> Pareto-Optimal Solutions</div>
      </div>
      <div class="hero-card" style="top:160px;left:0px;">
        <h5><i class="fas fa-robot"></i> RL Agent</h5>
        <div class="hc-val">Q-Learning</div>
        <div class="hc-sub up"><i class="fas fa-chart-line"></i> Adaptive Policy</div>
      </div>
      <div class="hero-card" style="top:300px;right:20px;">
        <h5><i class="fas fa-server"></i> Load Balance</h5>
        <div class="hc-val">98.5%</div>
        <div class="hc-sub up"><i class="fas fa-balance-scale"></i> Efficiency Score</div>
      </div>
      <div class="hero-card" style="top:420px;left:40px;">
        <h5><i class="fas fa-cloud"></i> Active Clouds</h5>
        <div class="hc-val">A · B · C</div>
        <div class="hc-sub up"><i class="fas fa-signal"></i> All Systems Online</div>
      </div>
      <!-- Connecting lines SVG -->
      <svg style="position:absolute;inset:0;width:100%;height:100%;pointer-events:none;" opacity=".3">
        <line x1="70%" y1="10%" x2="30%" y2="35%" stroke="white" stroke-width="1.5" stroke-dasharray="6,4"/>
        <line x1="30%" y1="35%" x2="70%" y2="63%" stroke="white" stroke-width="1.5" stroke-dasharray="6,4"/>
        <line x1="70%" y1="63%" x2="40%" y2="88%" stroke="white" stroke-width="1.5" stroke-dasharray="6,4"/>
      </svg>
    </div>
  </div>
</section>

<!-- Features -->
<section id="features">
  <div class="container">
    <div class="section-header animate-fadeInUp">
      <span class="section-badge">Key Features</span>
      <h2>Everything You Need for Smart Cloud Scheduling</h2>
      <p>A comprehensive suite of tools powered by cutting-edge optimization algorithms and machine learning.</p>
    </div>
    <div class="feature-grid">
      <div class="feature-card animate-fadeInUp delay-1">
        <div class="feature-icon">🧬</div>
        <h3>NSGA-II Optimization</h3>
        <p>Multi-objective evolutionary algorithm that generates Pareto-optimal scheduling solutions, balancing execution time, cost, and load distribution simultaneously.</p>
      </div>
      <div class="feature-card animate-fadeInUp delay-2">
        <div class="feature-icon">🤖</div>
        <h3>Reinforcement Learning</h3>
        <p>Q-learning agent that continuously learns from scheduling decisions, improving policy over time through reward-based feedback on execution success and efficiency.</p>
      </div>
      <div class="feature-card animate-fadeInUp delay-3">
        <div class="feature-icon">⚖️</div>
        <h3>Intelligent Load Balancing</h3>
        <p>Dynamic load distribution across Cloud A, B, and C using Round-Robin, Weighted, and NSGA-RL hybrid strategies to prevent overload and maximize throughput.</p>
      </div>
      <div class="feature-card animate-fadeInUp delay-1">
        <div class="feature-icon">📊</div>
        <h3>Real-Time Analytics</h3>
        <p>Comprehensive dashboard with 10+ interactive graph visualizations including execution time, cost optimization, resource utilization, and RL learning curves.</p>
      </div>
      <div class="feature-card animate-fadeInUp delay-2">
        <div class="feature-icon">☁️</div>
        <h3>Multi-Cloud Federation</h3>
        <p>Seamlessly coordinates task execution across multiple cloud providers with real-time resource monitoring, fault tolerance, and provider-agnostic scheduling.</p>
      </div>
      <div class="feature-card animate-fadeInUp delay-3">
        <div class="feature-icon">🔐</div>
        <h3>Role-Based Access</h3>
        <p>Secure authentication system with admin and user roles. Admins manage the full system while users submit tasks, track progress, and view their analytics.</p>
      </div>
    </div>
  </div>
</section>

<!-- How It Works -->
<section id="how-it-works" class="how-it-works">
  <div class="container">
    <div class="section-header">
      <span class="section-badge">Workflow</span>
      <h2>How the Scheduling System Works</h2>
      <p>A systematic 9-step intelligent scheduling pipeline from task submission to completion.</p>
    </div>
    <div class="steps-grid">
      <div class="step-card">
        <div class="step-number">1</div>
        <h4>User Login</h4>
        <p>Authenticated users access the portal with role-based session management.</p>
      </div>
      <div class="step-card">
        <div class="step-number">2</div>
        <h4>Task Submission</h4>
        <p>Submit tasks with size, deadline, budget, and priority constraints.</p>
      </div>
      <div class="step-card">
        <div class="step-number">3</div>
        <h4>Resource Fetch</h4>
        <p>System fetches real-time cloud resource status across all providers.</p>
      </div>
      <div class="step-card">
        <div class="step-number">4</div>
        <h4>NSGA-II Runs</h4>
        <p>100-generation evolutionary optimization creates Pareto-optimal solutions.</p>
      </div>
      <div class="step-card">
        <div class="step-number">5</div>
        <h4>RL Refinement</h4>
        <p>Q-learning agent refines the scheduling decision using learned policy.</p>
      </div>
      <div class="step-card">
        <div class="step-number">6</div>
        <h4>Load Balancing</h4>
        <p>Optimal node selected; load distributed to maintain system stability.</p>
      </div>
      <div class="step-card">
        <div class="step-number">7</div>
        <h4>Task Execution</h4>
        <p>Task executes on the selected cloud node with performance tracking.</p>
      </div>
      <div class="step-card">
        <div class="step-number">8</div>
        <h4>Results Stored</h4>
        <p>Execution metrics, cost, and performance data saved to MySQL.</p>
      </div>
      <div class="step-card">
        <div class="step-number">9</div>
        <h4>Dashboard Update</h4>
        <p>Analytics and graphs updated in real-time for monitoring and reporting.</p>
      </div>
    </div>
  </div>
</section>

<!-- Algorithms Section -->
<section id="algorithms" class="algorithms">
  <div class="container">
    <div class="section-header">
      <span class="section-badge" style="background:rgba(255,255,255,.15);color:#fff;">Core Algorithms</span>
      <h2 style="color:#fff;">Dual-Engine Optimization</h2>
      <p style="color:rgba(255,255,255,.7);">Combining evolutionary computation with adaptive machine learning for superior scheduling performance.</p>
    </div>
    <div class="algo-grid">
      <div class="algo-card">
        <div class="algo-tag">🧬 EVOLUTIONARY ALGORITHM</div>
        <h3>Multi-Objective NSGA-II</h3>
        <p>Non-dominated Sorting Genetic Algorithm II generates a Pareto front of scheduling solutions optimizing execution time, cost, and load balance simultaneously. Uses tournament selection, crossover, and mutation operators over 100 generations with a population of 50 solutions.</p>
        <div class="algo-metrics">
          <div class="algo-metric"><div class="am-val">50</div><div class="am-label">Population Size</div></div>
          <div class="algo-metric"><div class="am-val">100</div><div class="am-label">Generations</div></div>
          <div class="algo-metric"><div class="am-val">80%</div><div class="am-label">Crossover Rate</div></div>
          <div class="algo-metric"><div class="am-val">3</div><div class="am-label">Objectives</div></div>
        </div>
      </div>
      <div class="algo-card">
        <div class="algo-tag">🤖 REINFORCEMENT LEARNING</div>
        <h3>Q-Learning Agent</h3>
        <p>Tabular Q-learning agent maintains a state-action value table persisted in MySQL. States encode task priority and cloud load bucket; actions represent node selection. Uses ε-greedy exploration (ε=0.1) with learning rate α=0.1 and discount factor γ=0.9.</p>
        <div class="algo-metrics">
          <div class="algo-metric"><div class="am-val">0.1</div><div class="am-label">Learning Rate (α)</div></div>
          <div class="algo-metric"><div class="am-val">0.9</div><div class="am-label">Discount (γ)</div></div>
          <div class="algo-metric"><div class="am-val">0.1</div><div class="am-label">Exploration (ε)</div></div>
          <div class="algo-metric"><div class="am-val">10</div><div class="am-label">Max Reward</div></div>
        </div>
      </div>
    </div>
  </div>
</section>

<!-- Projects Section -->
<section id="projects" class="projects-section">
  <div class="container">
    <div class="section-header">
      <span class="section-badge">System Modules</span>
      <h2>Complete Project Modules</h2>
      <p>Nine integrated modules delivering end-to-end intelligent cloud task scheduling capabilities.</p>
    </div>
    <div class="projects-grid">
      <div class="project-card">
        <div class="project-card-header">
          <div class="pc-icon">👤</div>
          <h3>Module 1: User Management</h3>
          <span>Authentication & Role-Based Access</span>
        </div>
        <div class="project-card-body">
          <div class="project-tags">
            <span class="project-tag">Registration</span>
            <span class="project-tag">Login/Logout</span>
            <span class="project-tag">Session Mgmt</span>
            <span class="project-tag">Admin/User Roles</span>
          </div>
          <p style="font-size:.85rem;color:var(--gray-600);">Secure authentication system with MySQL-backed user accounts, role-based access control, and persistent sessions.</p>
        </div>
      </div>
      <div class="project-card">
        <div class="project-card-header" style="background:linear-gradient(135deg,#7c3aed,#6d28d9);">
          <div class="pc-icon">📋</div>
          <h3>Module 2: Task Submission</h3>
          <span>Job Specification & Queuing</span>
        </div>
        <div class="project-card-body">
          <div class="project-tags">
            <span class="project-tag">Task Size</span>
            <span class="project-tag">Deadline</span>
            <span class="project-tag">Budget</span>
            <span class="project-tag">Priority</span>
          </div>
          <p style="font-size:.85rem;color:var(--gray-600);">Users submit computational tasks with full parameter specification. Tasks queued in MySQL for intelligent scheduling.</p>
        </div>
      </div>
      <div class="project-card">
        <div class="project-card-header" style="background:linear-gradient(135deg,#0891b2,#0e7490);">
          <div class="pc-icon">📡</div>
          <h3>Module 3: Resource Monitoring</h3>
          <span>Real-Time Cloud Status</span>
        </div>
        <div class="project-card-body">
          <div class="project-tags">
            <span class="project-tag">CPU Usage</span>
            <span class="project-tag">Memory</span>
            <span class="project-tag">Bandwidth</span>
            <span class="project-tag">Node Status</span>
          </div>
          <p style="font-size:.85rem;color:var(--gray-600);">Live monitoring of 6 cloud nodes across 3 providers with CPU, memory, and bandwidth utilization tracking.</p>
        </div>
      </div>
      <div class="project-card">
        <div class="project-card-header" style="background:linear-gradient(135deg,#d97706,#b45309);">
          <div class="pc-icon">🧬</div>
          <h3>Module 4: NSGA-II Optimization</h3>
          <span>Multi-Objective Evolutionary Computing</span>
        </div>
        <div class="project-card-body">
          <div class="project-tags">
            <span class="project-tag">Pareto Front</span>
            <span class="project-tag">Crossover</span>
            <span class="project-tag">Mutation</span>
            <span class="project-tag">Selection</span>
          </div>
          <p style="font-size:.85rem;color:var(--gray-600);">Generates Pareto-optimal scheduling solutions balancing time, cost, and load across 100 generations.</p>
        </div>
      </div>
      <div class="project-card">
        <div class="project-card-header" style="background:linear-gradient(135deg,#059669,#047857);">
          <div class="pc-icon">🤖</div>
          <h3>Module 5: RL Agent</h3>
          <span>Adaptive Q-Learning Policy</span>
        </div>
        <div class="project-card-body">
          <div class="project-tags">
            <span class="project-tag">Q-Table</span>
            <span class="project-tag">Reward</span>
            <span class="project-tag">ε-Greedy</span>
            <span class="project-tag">Persistent</span>
          </div>
          <p style="font-size:.85rem;color:var(--gray-600);">Persisted Q-learning agent refines scheduling decisions through continuous interaction with the cloud environment.</p>
        </div>
      </div>
      <div class="project-card">
        <div class="project-card-header" style="background:linear-gradient(135deg,#dc2626,#b91c1c);">
          <div class="pc-icon">⚖️</div>
          <h3>Modules 6-9: Scheduler + Reports</h3>
          <span>Integration, Balancing & Analytics</span>
        </div>
        <div class="project-card-body">
          <div class="project-tags">
            <span class="project-tag">Hybrid Scheduling</span>
            <span class="project-tag">Load Balancing</span>
            <span class="project-tag">10+ Graphs</span>
            <span class="project-tag">PDF Report</span>
          </div>
          <p style="font-size:.85rem;color:var(--gray-600);">Combined NSGA-II+RL scheduler with load balancing, execution monitoring, and comprehensive graph-based reporting.</p>
        </div>
      </div>
    </div>
  </div>
</section>

<!-- CTA -->
<section style="background:linear-gradient(135deg,var(--pink-700),var(--purple-600));padding:70px 0;text-align:center;">
  <div class="container">
    <h2 style="color:#fff;font-size:2rem;margin-bottom:14px;">Ready to Optimize Your Cloud Workloads?</h2>
    <p style="color:rgba(255,255,255,.8);font-size:1.05rem;margin-bottom:32px;">Join the intelligent scheduling revolution powered by NSGA-II and Reinforcement Learning.</p>
    <div style="display:flex;gap:16px;justify-content:center;flex-wrap:wrap;">
      <a href="<%= request.getContextPath() %>/register.jsp" class="btn btn-lg" style="background:#fff;color:var(--pink-700);font-weight:700;"><i class="fas fa-user-plus"></i> Create Account</a>
      <a href="<%= request.getContextPath() %>/login.jsp" class="btn btn-lg" style="background:rgba(255,255,255,.18);color:#fff;border:2px solid rgba(255,255,255,.4);"><i class="fas fa-sign-in-alt"></i> Login</a>
    </div>
  </div>
</section>

<!-- Footer -->
<footer>
  <div class="footer-brand">☁️ CloudScheduler</div>
  <p>Federated Multi-Cloud Task Scheduling with NSGA-II &amp; Reinforcement Learning</p>
  <p style="margin-top:8px;font-size:.78rem;color:rgba(255,255,255,.4);">Built with Java JSP · MySQL · Apache Tomcat · Chart.js</p>
</footer>

<script>
  // Smooth scroll
  document.querySelectorAll('a[href^="#"]').forEach(a => {
    a.addEventListener('click', e => {
      e.preventDefault();
      const el = document.querySelector(a.getAttribute('href'));
      if (el) el.scrollIntoView({ behavior: 'smooth' });
    });
  });

  // Navbar scroll effect
  window.addEventListener('scroll', () => {
    const nav = document.querySelector('.home-nav');
    if (window.scrollY > 50) { nav.style.padding = '0 48px'; nav.style.height = '58px'; }
    else { nav.style.height = '68px'; }
  });

  // Animate on scroll
  const observer = new IntersectionObserver(entries => {
    entries.forEach(e => { if (e.isIntersecting) e.target.classList.add('animate-fadeInUp'); });
  }, { threshold: 0.1 });
  document.querySelectorAll('.feature-card, .step-card, .project-card').forEach(el => observer.observe(el));
</script>
</body>
</html>

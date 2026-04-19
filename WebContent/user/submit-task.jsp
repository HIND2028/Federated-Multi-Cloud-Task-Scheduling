<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.cloudscheduler.model.*" %>
<%
    HttpSession sess = request.getSession(false);
    if(sess==null||sess.getAttribute("user")==null){ response.sendRedirect("../login.jsp"); return; }
    User user = (User)sess.getAttribute("user");
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
<title>Submit Task - CloudScheduler</title>
<link rel="stylesheet" href="../css/style.css"> 
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">
<style>
  .task-wizard { display:flex; gap:0; margin-bottom:32px; }
  .wizard-step { flex:1; text-align:center; padding:14px 8px; background:var(--gray-100); font-size:.8rem; font-weight:600; color:var(--gray-400); position:relative; }
  .wizard-step.active { background:var(--pink-50); color:var(--pink-600); }
  .wizard-step.done   { background:var(--pink-500); color:#fff; }
  .wizard-step::after { content:''; position:absolute; right:-12px; top:0; bottom:0; width:0; height:0; border-top:25px solid transparent; border-bottom:25px solid transparent; border-left:13px solid var(--gray-100); z-index:1; }
  .wizard-step.active::after { border-left-color:var(--pink-50); }
  .wizard-step.done::after   { border-left-color:var(--pink-500); }
  .wizard-step:last-child::after { display:none; }
  .wizard-step .ws-num { width:24px;height:24px;background:currentColor;border-radius:50%;display:flex;align-items:center;justify-content:center;margin:0 auto 5px;font-size:.7rem;color:#fff;font-weight:700; }
  .wizard-step.active .ws-num { background:var(--pink-500); }
  .wizard-step.done .ws-num   { background:rgba(255,255,255,.3); }
  .form-section { background:#fff; border-radius:var(--radius-lg); border:1px solid var(--gray-200); overflow:hidden; margin-bottom:20px; }
  .form-section-header { padding:16px 22px; background:linear-gradient(90deg,var(--pink-50),#fff); border-bottom:1px solid var(--gray-100); display:flex; align-items:center; gap:10px; }
  .form-section-header h4 { font-size:.95rem; color:var(--gray-800); }
  .form-section-body { padding:24px; }
</style>
</head>
<body>
<div class="layout">
  <aside class="sidebar">
    <div class="sidebar-brand"><div class="brand-icon">☁️</div><div class="brand-text"><h2>CloudScheduler</h2><span>User Portal</span></div></div>
    <nav class="sidebar-nav">
      <a href="<%= request.getContextPath() %>/user/dashboard.jsp" class="nav-item"><span class="nav-icon"><i class="fas fa-home"></i></span> Dashboard</a>
      <a href="<%= request.getContextPath() %>/user/submit-task.jsp" class="nav-item active"><span class="nav-icon"><i class="fas fa-plus-circle"></i></span> Submit Task</a>
      <a href="<%= request.getContextPath() %>/user/tasks.jsp" class="nav-item"><span class="nav-icon"><i class="fas fa-tasks"></i></span> My Tasks</a>
      <a href="<%= request.getContextPath() %>/resource" class="nav-item"><span class="nav-icon"><i class="fas fa-server"></i></span> Resources</a>
      <a href="<%= request.getContextPath() %>/report" class="nav-item"><span class="nav-icon"><i class="fas fa-chart-bar"></i></span> My Reports</a>
      <a href="<%= request.getContextPath() %>/logout" class="nav-item"><span class="nav-icon"><i class="fas fa-sign-out-alt"></i></span> Logout</a>
    </nav>
    <div class="sidebar-footer"><div class="user-info"><div class="user-avatar"><%= user.getUsername().substring(0,1).toUpperCase() %></div><div class="user-details"><span><%= user.getUsername() %></span><small>Cloud User</small></div></div></div>
  </aside>

  <div class="main-content">
    <div class="topbar">
      <div class="topbar-left"><h3>Submit New Task</h3><p>Schedule your workload on the cloud federation</p></div>
      <div class="topbar-right">
        <a href="tasks.jsp" class="btn btn-secondary btn-sm"><i class="fas fa-list"></i> View Tasks</a>
        <div class="topbar-user" onclick="location.href='../logout'"><div class="ta"><%= user.getUsername().substring(0,1).toUpperCase() %></div><span><%= user.getUsername() %></span></div>
      </div>
    </div>

    <div class="page-content">
      <div class="page-header">
        <div class="page-header-info">
          <div class="breadcrumb"><a href="dashboard.jsp">Dashboard</a> / <span>Submit Task</span></div>
          <h1>Task Submission</h1>
          <p>Define your computational task for NSGA-II + RL intelligent scheduling</p>
        </div>
      </div>

      <% if(request.getAttribute("error")!=null) { %>
        <div class="alert alert-danger"><i class="fas fa-exclamation-circle"></i> <%= request.getAttribute("error") %></div>
      <% } %>

      <!-- Algorithm Info Banner -->
      <div style="background:linear-gradient(135deg,var(--pink-600),var(--purple-600));border-radius:var(--radius-lg);padding:20px 24px;margin-bottom:24px;color:#fff;display:flex;align-items:center;gap:16px;">
        <div style="font-size:2rem;">🧬</div>
        <div>
          <h4 style="color:#fff;margin-bottom:4px;">NSGA-II + Reinforcement Learning Scheduler</h4>
          <p style="color:rgba(255,255,255,.8);font-size:.875rem;margin:0;">Your task will be optimized using 100-generation NSGA-II with RL refinement to find the best cloud node assignment.</p>
        </div>
      </div>

      <form method="post" action="<%= request.getContextPath() %>/task" id="taskForm">
        <!-- Section 1: Basic Info -->
        <div class="form-section">
          <div class="form-section-header">
            <div style="width:28px;height:28px;background:var(--pink-500);border-radius:50%;display:flex;align-items:center;justify-content:center;color:#fff;font-weight:700;font-size:.8rem;">1</div>
            <h4>Task Information</h4>
          </div>
          <div class="form-section-body">
            <div style="display:grid;grid-template-columns:2fr 1fr;gap:16px;">
              <div class="form-group">
                <label for="taskName">Task Name <span>*</span></label>
                <div class="input-group"><i class="fas fa-tag input-icon"></i>
                  <input type="text" id="taskName" name="taskName" class="form-control" placeholder="e.g. Big Data Analysis Job" required>
                </div>
              </div>
              <div class="form-group">
                <label for="taskType">Task Type <span>*</span></label>
                <select id="taskType" name="taskType" class="form-control" required>
                  <option value="">Select type</option>
                  <option value="Data Processing">Data Processing</option>
                  <option value="Machine Learning">Machine Learning</option>
                  <option value="Video Encoding">Video Encoding</option>
                  <option value="Scientific Computing">Scientific Computing</option>
                  <option value="Web Crawling">Web Crawling</option>
                  <option value="Database Backup">Database Backup</option>
                  <option value="Image Processing">Image Processing</option>
                  <option value="Batch Analytics">Batch Analytics</option>
                </select>
              </div>
            </div>
            <div class="form-group">
              <label for="description">Task Description</label>
              <textarea id="description" name="description" class="form-control" placeholder="Describe your task workload and requirements..."></textarea>
            </div>
          </div>
        </div>

        <!-- Section 2: Parameters -->
        <div class="form-section">
          <div class="form-section-header">
            <div style="width:28px;height:28px;background:var(--purple-600);border-radius:50%;display:flex;align-items:center;justify-content:center;color:#fff;font-weight:700;font-size:.8rem;">2</div>
            <h4>Scheduling Parameters</h4>
          </div>
          <div class="form-section-body">
            <div style="display:grid;grid-template-columns:1fr 1fr 1fr;gap:16px;">
              <div class="form-group">
                <label for="taskSize">Task Size (GB) <span>*</span></label>
                <div class="input-group"><i class="fas fa-hdd input-icon"></i>
                  <input type="number" id="taskSize" name="taskSize" class="form-control" step="0.1" min="0.1" max="1000" placeholder="e.g. 10.5" required>
                </div>
                <p class="form-hint">Data size or compute units in GB</p>
              </div>
              <div class="form-group">
                <label for="budget">Budget (INR) <span>*</span></label>
                <div class="input-group"><i class="fas fa-indian-rupee-sign input-icon"></i>
                  <input type="number" id="budget" name="budget" class="form-control" step="0.01" min="0.01" placeholder="e.g. 500" required>
                </div>
                <p class="form-hint">Maximum spending limit</p>
              </div>
              <div class="form-group">
                <label for="priority">Priority Level <span>*</span></label>
                <select id="priority" name="priority" class="form-control" required>
                  <option value="low">🟢 Low</option>
                  <option value="medium" selected>🟡 Medium</option>
                  <option value="high">🟠 High</option>
                  <option value="critical">🔴 Critical</option>
                </select>
              </div>
            </div>
            <div class="form-group">
              <label for="deadline">Deadline <span>*</span></label>
              <div class="input-group"><i class="fas fa-calendar-alt input-icon"></i>
                <input type="datetime-local" id="deadline" name="deadline" class="form-control" required>
              </div>
            </div>
          </div>
        </div>

        <!-- Live Preview -->
        <div class="form-section">
          <div class="form-section-header">
            <div style="width:28px;height:28px;background:var(--success);border-radius:50%;display:flex;align-items:center;justify-content:center;color:#fff;font-weight:700;font-size:.8rem;">3</div>
            <h4>Task Summary Preview</h4>
          </div>
          <div class="form-section-body">
            <div style="display:grid;grid-template-columns:repeat(4,1fr);gap:12px;" id="previewGrid">
              <div style="background:var(--pink-50);border:1px solid var(--pink-200);border-radius:10px;padding:14px;text-align:center;">
                <div style="font-size:.7rem;color:var(--pink-500);font-weight:600;text-transform:uppercase;margin-bottom:4px;">Task Name</div>
                <div id="prevName" style="font-weight:700;color:var(--gray-800);font-size:.9rem;">-</div>
              </div>
              <div style="background:#f5f3ff;border:1px solid #ddd6fe;border-radius:10px;padding:14px;text-align:center;">
                <div style="font-size:.7rem;color:var(--purple-600);font-weight:600;text-transform:uppercase;margin-bottom:4px;">Size</div>
                <div id="prevSize" style="font-weight:700;color:var(--gray-800);">- GB</div>
              </div>
              <div style="background:#fef3c7;border:1px solid #fde68a;border-radius:10px;padding:14px;text-align:center;">
                <div style="font-size:.7rem;color:var(--warning);font-weight:600;text-transform:uppercase;margin-bottom:4px;">Budget</div>
                <div id="prevBudget" style="font-weight:700;color:var(--gray-800);">₹-</div>
              </div>
              <div style="background:#ecfdf5;border:1px solid #a7f3d0;border-radius:10px;padding:14px;text-align:center;">
                <div style="font-size:.7rem;color:var(--success);font-weight:600;text-transform:uppercase;margin-bottom:4px;">Est. Cost</div>
                <div id="prevCost" style="font-weight:700;color:var(--gray-800);">₹-.--</div>
              </div>
            </div>
          </div>
        </div>

        <div style="display:flex;gap:12px;justify-content:flex-end;">
          <a href="dashboard.jsp" class="btn btn-secondary btn-lg"><i class="fas fa-times"></i> Cancel</a>
          <button type="submit" class="btn btn-primary btn-lg" id="submitBtn">
            <i class="fas fa-rocket"></i> Submit &amp; Schedule Task
          </button>
        </div>
      </form>
    </div>
  </div>
</div>

<script>
  // Set min deadline to now
  const now = new Date(); now.setMinutes(now.getMinutes()+30);
  document.getElementById('deadline').min = now.toISOString().slice(0,16);
  document.getElementById('deadline').value = new Date(Date.now()+3600000).toISOString().slice(0,16);

  // Live preview
  function updatePreview() {
    document.getElementById('prevName').textContent = document.getElementById('taskName').value || '-';
    const sz = parseFloat(document.getElementById('taskSize').value)||0;
    document.getElementById('prevSize').textContent = sz ? sz+' GB' : '- GB';
    const bg = parseFloat(document.getElementById('budget').value)||0;
    document.getElementById('prevBudget').textContent = bg ? '₹'+bg.toFixed(2) : '₹-';
    document.getElementById('prevCost').textContent = sz ? '₹'+( sz*0.05 ).toFixed(4) : '₹-.--';
  }
  ['taskName','taskSize','budget'].forEach(id=>document.getElementById(id).addEventListener('input',updatePreview));

  // Submit
  document.getElementById('taskForm').addEventListener('submit',function(){
    const btn = document.getElementById('submitBtn');
    btn.innerHTML='<i class="fas fa-spinner fa-spin"></i> Submitting...';
    btn.disabled=true;
  });
</script>
</body></html>

<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Login - CloudScheduler</title>
<meta name="description" content="Login to CloudScheduler - Federated Multi-Cloud Task Scheduling System">
<link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">
<style>
  .auth-page-bg {
    min-height: 100vh;
    background: linear-gradient(135deg, var(--pink-900) 0%, var(--pink-700) 45%, var(--purple-600) 100%);
    display: flex; align-items: center; justify-content: center;
    padding: 20px; position: relative; overflow: hidden;
  }
  .orb { position: absolute; border-radius: 50%; background: rgba(255,255,255,.06); animation: pulse 5s ease-in-out infinite; }
  .auth-split { display: grid; grid-template-columns: 1fr 1fr; max-width: 960px; width: 100%; border-radius: 24px; overflow: hidden; box-shadow: 0 30px 80px rgba(0,0,0,.3); }
  .auth-left { background: linear-gradient(160deg, rgba(255,255,255,.12), rgba(255,255,255,.04)); backdrop-filter: blur(20px); border: 1px solid rgba(255,255,255,.2); padding: 60px 44px; display: flex; flex-direction: column; justify-content: center; }
  .auth-left-badge { display: inline-flex; align-items: center; gap: 8px; background: rgba(255,255,255,.15); padding: 6px 14px; border-radius: 30px; color: #fff; font-size: .78rem; font-weight: 600; margin-bottom: 28px; }
  .auth-left h2 { color: #fff; font-size: 1.8rem; margin-bottom: 14px; }
  .auth-left p { color: rgba(255,255,255,.75); font-size: .9rem; line-height: 1.7; margin-bottom: 28px; }
  .auth-feature { display: flex; align-items: center; gap: 12px; color: rgba(255,255,255,.85); font-size: .85rem; margin-bottom: 12px; }
  .auth-feature .af-icon { width: 34px; height: 34px; background: rgba(255,255,255,.15); border-radius: 8px; display: flex; align-items: center; justify-content: center; flex-shrink: 0; }
  .auth-right { background: #fff; padding: 56px 44px; }
  .login-logo { text-align: center; margin-bottom: 36px; }
  .login-logo .logo-icon { width: 58px; height: 58px; background: linear-gradient(135deg, var(--pink-500), var(--pink-700)); border-radius: 14px; display: flex; align-items: center; justify-content: center; margin: 0 auto 14px; font-size: 1.5rem; box-shadow: 0 8px 20px rgba(236,72,153,.4); }
  .login-logo h3 { font-size: 1.4rem; color: var(--gray-900); margin-bottom: 4px; }
  .login-logo p { color: var(--gray-500); font-size: .875rem; }
  .admin-hint { background: var(--pink-50); border: 1px solid var(--pink-200); border-radius: 10px; padding: 12px 16px; margin-bottom: 20px; font-size: .8rem; color: var(--pink-700); display: flex; align-items: center; gap: 10px; }
  @media(max-width:680px){ .auth-split{grid-template-columns:1fr;} .auth-left{display:none;} .auth-right{padding:40px 28px;} }
</style>
</head>
<body>
<div class="auth-page-bg">
  <div class="orb" style="width:500px;height:500px;top:-200px;left:-200px;"></div>
  <div class="orb" style="width:350px;height:350px;bottom:-100px;right:-100px;animation-delay:2s;"></div>
  <div class="orb" style="width:200px;height:200px;top:50%;left:50%;animation-delay:1s;"></div>

  <div class="auth-split">
    <!-- Left Panel -->
    <div class="auth-left">
      <div class="auth-left-badge"><span>☁️</span> CloudScheduler v1.0</div>
      <h2>Intelligent Multi-Cloud Task Scheduling</h2>
      <p>Optimize your cloud workloads with our AI-powered scheduling system using NSGA-II and Reinforcement Learning algorithms.</p>
      <div class="auth-feature">
        <div class="af-icon">🧬</div>
        <div>NSGA-II Pareto-Optimal Solutions</div>
      </div>
      <div class="auth-feature">
        <div class="af-icon">🤖</div>
        <div>Q-Learning Adaptive Scheduling</div>
      </div>
      <div class="auth-feature">
        <div class="af-icon">⚖️</div>
        <div>Dynamic Load Balancing</div>
      </div>
      <div class="auth-feature">
        <div class="af-icon">📊</div>
        <div>Real-Time Analytics Dashboard</div>
      </div>
    </div>

    <!-- Right Panel - Login Form -->
    <div class="auth-right">
      <div class="login-logo">
        <div class="logo-icon">☁️</div>
        <h3>Welcome Back</h3>
        <p>Sign in to your account to continue</p>
      </div>

      <!-- Admin hint -->
      <div class="admin-hint">
        <i class="fas fa-info-circle"></i>
        <div>Admin: <strong>admin</strong> / <strong>admin123</strong></div>
      </div>

      <%-- Error / Success alerts --%>
      <% if (request.getAttribute("error") != null) { %>
        <div class="alert alert-danger">
          <i class="fas fa-exclamation-circle"></i>
          <%= request.getAttribute("error") %>
        </div>
      <% } %>
      <% if (request.getAttribute("success") != null) { %>
        <div class="alert alert-success">
          <i class="fas fa-check-circle"></i>
          <%= request.getAttribute("success") %>
        </div>
      <% } %>

      <form method="post" action="<%= request.getContextPath() %>/login" id="loginForm">
        <div class="form-group">
          <label for="username">Username <span>*</span></label>
          <div class="input-group">
            <i class="fas fa-user input-icon"></i>
            <input type="text" id="username" name="username" class="form-control"
                   placeholder="Enter your username" required autocomplete="username">
          </div>
        </div>

        <div class="form-group">
          <label for="password">Password <span>*</span></label>
          <div class="input-group">
            <i class="fas fa-lock input-icon"></i>
            <input type="password" id="password" name="password" class="form-control"
                   placeholder="Enter your password" required autocomplete="current-password">
            <i class="fas fa-eye input-icon-right" id="togglePwd" style="cursor:pointer;"></i>
          </div>
        </div>

        <div style="display:flex;align-items:center;justify-content:space-between;margin-bottom:22px;">
          <label style="display:flex;align-items:center;gap:8px;font-weight:400;cursor:pointer;margin-bottom:0;">
            <input type="checkbox" style="accent-color:var(--pink-500);width:16px;height:16px;">
            <span style="font-size:.85rem;color:var(--gray-600);">Remember me</span>
          </label>
        </div>

        <button type="submit" class="btn btn-primary btn-block btn-lg" id="loginBtn">
          <i class="fas fa-sign-in-alt"></i> Sign In
        </button>
      </form>

      <div class="divider"></div>
      <p style="text-align:center;font-size:.875rem;color:var(--gray-500);">
        Don't have an account?
        <a href="<%= request.getContextPath() %>/register" style="color:var(--pink-600);font-weight:600;">Create Account</a>
      </p>
      <p style="text-align:center;margin-top:10px;">
        <a href="<%= request.getContextPath() %>/index.jsp" style="font-size:.8rem;color:var(--gray-400);">
          <i class="fas fa-arrow-left"></i> Back to Home
        </a>
      </p>
    </div>
  </div>
</div>

<script>
  // Toggle password
  document.getElementById('togglePwd').addEventListener('click', function() {
    const pwd = document.getElementById('password');
    const type = pwd.type === 'password' ? 'text' : 'password';
    pwd.type = type;
    this.className = type === 'password' ? 'fas fa-eye input-icon-right' : 'fas fa-eye-slash input-icon-right';
  });

  // Button loading state
  document.getElementById('loginForm').addEventListener('submit', function() {
    const btn = document.getElementById('loginBtn');
    btn.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Signing In...';
    btn.disabled = true;
  });
</script>
</body>
</html>

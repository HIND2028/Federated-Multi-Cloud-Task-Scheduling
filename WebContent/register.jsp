<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Register - CloudScheduler</title>
<meta name="description" content="Create your CloudScheduler account for intelligent multi-cloud task scheduling.">
<link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">
<style>
  .auth-page-bg { min-height:100vh; background:linear-gradient(135deg,var(--pink-900) 0%,var(--pink-700) 45%,var(--purple-600) 100%); display:flex; align-items:center; justify-content:center; padding:30px 20px; position:relative; overflow:hidden; }
  .orb { position:absolute; border-radius:50%; background:rgba(255,255,255,.06); animation:pulse 5s ease-in-out infinite; }
  .reg-card { background:#fff; border-radius:20px; padding:48px 44px; width:100%; max-width:520px; box-shadow:0 30px 80px rgba(0,0,0,.3); position:relative; z-index:1; animation:fadeInUp .6s ease; }
  .strength-bar { height:5px; border-radius:5px; background:var(--gray-200); margin-top:6px; transition:all .3s; }
  .strength-bar div { height:100%; border-radius:5px; transition:all .4s; }
  .strength-text { font-size:.72rem; margin-top:4px; font-weight:600; }
</style>
</head>
<body>
<div class="auth-page-bg">
  <div class="orb" style="width:500px;height:500px;top:-200px;right:-200px;"></div>
  <div class="orb" style="width:300px;height:300px;bottom:-100px;left:-100px;animation-delay:2s;"></div>

  <div class="reg-card">
    <div class="login-logo" style="text-align:center;margin-bottom:28px;">
      <div style="width:56px;height:56px;background:linear-gradient(135deg,var(--pink-500),var(--pink-700));border-radius:14px;display:flex;align-items:center;justify-content:center;margin:0 auto 12px;font-size:1.5rem;box-shadow:0 8px 20px rgba(236,72,153,.4);">☁️</div>
      <h3 style="font-size:1.4rem;color:var(--gray-900);margin-bottom:4px;">Create Account</h3>
      <p style="color:var(--gray-500);font-size:.875rem;">Join CloudScheduler today</p>
    </div>

    <% if (request.getAttribute("error") != null) { %>
      <div class="alert alert-danger"><i class="fas fa-exclamation-circle"></i> <%= request.getAttribute("error") %></div>
    <% } %>

    <form method="post" action="<%= request.getContextPath() %>/register" id="regForm">
      <div style="display:grid;grid-template-columns:1fr 1fr;gap:14px;">
        <div class="form-group">
          <label for="fullName">Full Name <span>*</span></label>
          <div class="input-group">
            <i class="fas fa-id-card input-icon"></i>
            <input type="text" id="fullName" name="fullName" class="form-control" placeholder="Full name" required>
          </div>
        </div>
        <div class="form-group">
          <label for="username">Username <span>*</span></label>
          <div class="input-group">
            <i class="fas fa-user input-icon"></i>
            <input type="text" id="username" name="username" class="form-control" placeholder="Username" required>
          </div>
        </div>
      </div>

      <div class="form-group">
        <label for="email">Email Address <span>*</span></label>
        <div class="input-group">
          <i class="fas fa-envelope input-icon"></i>
          <input type="email" id="email" name="email" class="form-control" placeholder="your@email.com" required>
        </div>
      </div>

      <div class="form-group">
        <label for="password">Password <span>*</span></label>
        <div class="input-group">
          <i class="fas fa-lock input-icon"></i>
          <input type="password" id="password" name="password" class="form-control" placeholder="Min. 6 characters" required id="pwdField">
          <i class="fas fa-eye input-icon-right" id="togglePwd" style="cursor:pointer;"></i>
        </div>
        <div class="strength-bar"><div id="strengthBar"></div></div>
        <div class="strength-text" id="strengthText"></div>
      </div>

      <div class="form-group">
        <label for="confirmPassword">Confirm Password <span>*</span></label>
        <div class="input-group">
          <i class="fas fa-lock input-icon"></i>
          <input type="password" id="confirmPassword" name="confirmPassword" class="form-control" placeholder="Repeat password" required>
        </div>
        <div class="form-error hidden" id="matchError"><i class="fas fa-times-circle"></i> Passwords do not match</div>
      </div>

      <div style="margin-bottom:20px;">
        <label style="display:flex;align-items:flex-start;gap:10px;font-weight:400;cursor:pointer;">
          <input type="checkbox" required style="margin-top:3px;accent-color:var(--pink-500);width:16px;height:16px;flex-shrink:0;">
          <span style="font-size:.82rem;color:var(--gray-600);">I agree to the <a href="#" style="color:var(--pink-600)">Terms of Service</a> and <a href="#" style="color:var(--pink-600)">Privacy Policy</a></span>
        </label>
      </div>

      <button type="submit" class="btn btn-primary btn-block btn-lg" id="regBtn">
        <i class="fas fa-user-plus"></i> Create Account
      </button>
    </form>

    <div class="divider"></div>
    <p style="text-align:center;font-size:.875rem;color:var(--gray-500);">
      Already have an account?
      <a href="<%= request.getContextPath() %>/login" style="color:var(--pink-600);font-weight:600;">Sign In</a>
    </p>
    <p style="text-align:center;margin-top:8px;">
      <a href="<%= request.getContextPath() %>/index.jsp" style="font-size:.8rem;color:var(--gray-400);"><i class="fas fa-arrow-left"></i> Back to Home</a>
    </p>
  </div>
</div>

<script>
  // Password toggle
  document.getElementById('togglePwd').addEventListener('click', function() {
    const pwd = document.getElementById('password');
    pwd.type = pwd.type === 'password' ? 'text' : 'password';
    this.className = pwd.type === 'password' ? 'fas fa-eye input-icon-right' : 'fas fa-eye-slash input-icon-right';
  });

  // Password strength
  document.getElementById('password').addEventListener('input', function() {
    const val = this.value;
    const bar = document.getElementById('strengthBar');
    const text = document.getElementById('strengthText');
    let strength = 0;
    if (val.length >= 6) strength++;
    if (val.length >= 10) strength++;
    if (/[A-Z]/.test(val)) strength++;
    if (/[0-9]/.test(val)) strength++;
    if (/[^A-Za-z0-9]/.test(val)) strength++;

    const levels = ['', '#ef4444', '#f59e0b', '#f59e0b', '#10b981', '#10b981'];
    const labels = ['', 'Very Weak', 'Weak', 'Fair', 'Strong', 'Very Strong'];
    bar.style.width = (strength * 20) + '%';
    bar.style.background = levels[strength] || '';
    text.textContent = labels[strength] || '';
    text.style.color = levels[strength] || '';
  });

  // Match check
  document.getElementById('confirmPassword').addEventListener('input', function() {
    const p1 = document.getElementById('password').value;
    const err = document.getElementById('matchError');
    err.classList.toggle('hidden', this.value === p1 || this.value === '');
  });

  // Submit
  document.getElementById('regForm').addEventListener('submit', function(e) {
    const p1 = document.getElementById('password').value;
    const p2 = document.getElementById('confirmPassword').value;
    if (p1 !== p2) { e.preventDefault(); document.getElementById('matchError').classList.remove('hidden'); return; }
    const btn = document.getElementById('regBtn');
    btn.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Creating Account...';
    btn.disabled = true;
  });
</script>
</body>
</html>

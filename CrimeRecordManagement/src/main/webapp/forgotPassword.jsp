<%@ page pageEncoding="UTF-8" contentType="text/html; charset=UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ page import="com.crime.DBConnection" %>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>CRMS - Reset Password</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
<style>
* { box-sizing: border-box; margin: 0; padding: 0; }
body {
    min-height: 100vh;
    background: #060d1a;
    font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
    display: flex; align-items: center; justify-content: center;
    position: relative; overflow: hidden;
}
body::before {
    content: ''; position: absolute; inset: 0;
    background-image:
        linear-gradient(rgba(99,102,241,0.04) 1px, transparent 1px),
        linear-gradient(90deg, rgba(99,102,241,0.04) 1px, transparent 1px);
    background-size: 40px 40px; pointer-events: none;
}
body::after {
    content: ''; position: absolute; width: 600px; height: 600px;
    background: radial-gradient(circle, rgba(99,102,241,0.08) 0%, transparent 70%);
    top: -100px; left: -100px; pointer-events: none;
}
.orb-right {
    position: absolute; width: 500px; height: 500px;
    background: radial-gradient(circle, rgba(245,158,11,0.07) 0%, transparent 70%);
    bottom: -100px; right: -100px; pointer-events: none;
}
.wrapper {
    position: relative; z-index: 10;
    display: flex; width: 900px; min-height: 520px;
    border-radius: 20px; overflow: hidden;
    box-shadow: 0 0 0 1px rgba(255,255,255,0.06), 0 32px 80px rgba(0,0,0,0.7);
}

/* LEFT */
.left-panel {
    flex: 1;
    background: linear-gradient(160deg, #0f1f3d 0%, #0a1628 60%, #060d1a 100%);
    padding: 52px 44px;
    display: flex; flex-direction: column; justify-content: space-between;
    border-right: 1px solid rgba(255,255,255,0.06);
    position: relative; overflow: hidden;
}
.left-panel::before {
    content: ''; position: absolute; top: 0; left: 0;
    width: 100%; height: 3px;
    background: linear-gradient(90deg, transparent, #f59e0b, #6366f1, transparent);
}
.logo-area { display: flex; align-items: center; gap: 16px; margin-bottom: 36px; }
.logo-svg { width: 60px; height: auto; flex-shrink: 0; }
.logo-title { font-size: 18px; font-weight: 800; color: #fff; letter-spacing: 1.5px; text-transform: uppercase; }
.logo-subtitle { font-size: 10px; color: #475569; letter-spacing: 2px; text-transform: uppercase; font-weight: 500; margin-top: 2px; }
.left-tagline { font-size: 26px; font-weight: 700; color: #fff; line-height: 1.35; margin-bottom: 14px; }
.left-tagline span { color: #f59e0b; }
.left-desc { font-size: 13px; color: #475569; line-height: 1.75; margin-bottom: 32px; }
.step-list { list-style: none; }
.step-list li {
    display: flex; align-items: flex-start; gap: 12px;
    padding: 10px 0; border-bottom: 1px solid rgba(255,255,255,0.04);
    font-size: 13px; color: #64748b;
}
.step-list li:last-child { border-bottom: none; }
.step-num {
    width: 20px; height: 20px; border-radius: 50%;
    background: #f59e0b; color: #000;
    font-size: 10px; font-weight: 800;
    display: flex; align-items: center; justify-content: center; flex-shrink: 0;
}
.left-footer { font-size: 11px; color: #1e293b; margin-top: 36px; }

/* RIGHT */
.right-panel {
    width: 400px; background: #0d1526;
    padding: 52px 44px;
    display: flex; flex-direction: column; justify-content: center;
}
.access-label {
    font-size: 10px; font-weight: 700; letter-spacing: 2.5px;
    text-transform: uppercase; color: #f59e0b; margin-bottom: 10px;
    display: flex; align-items: center; gap: 8px;
}
.access-label::before {
    content: ''; display: inline-block; width: 20px; height: 2px;
    background: #f59e0b; border-radius: 2px;
}
.right-panel h2 { font-size: 24px; font-weight: 700; color: #f1f5f9; margin-bottom: 6px; }
.right-panel .sub { font-size: 13px; color: #334155; margin-bottom: 28px; }

/* Steps */
.step-section { display: none; }
.step-section.active { display: block; }

.field-group { margin-bottom: 18px; }
.field-group label {
    display: block; font-size: 10px; font-weight: 700;
    text-transform: uppercase; letter-spacing: 1px; color: #475569; margin-bottom: 8px;
}
.field-group input {
    width: 100%; background: #0f1f3d; border: 1.5px solid #1e293b;
    border-radius: 10px; padding: 13px 16px; font-size: 14px; color: #e2e8f0;
    transition: border-color 0.2s, box-shadow 0.2s;
}
.field-group input::placeholder { color: #1e3a5f; }
.field-group input:focus {
    outline: none; border-color: #f59e0b;
    box-shadow: 0 0 0 3px rgba(245,158,11,0.15); background: #0f1f3d;
}
.btn-main {
    width: 100%; background: linear-gradient(135deg, #f59e0b 0%, #d97706 100%);
    color: #000; border: none; border-radius: 10px; padding: 14px;
    font-size: 14px; font-weight: 700; cursor: pointer;
    transition: opacity 0.2s, transform 0.15s; letter-spacing: 0.5px; margin-top: 6px;
}
.btn-main:hover { opacity: 0.9; transform: translateY(-1px); }

.strength-bar { height: 3px; border-radius: 3px; background: #1e293b; margin-top: 8px; overflow: hidden; }
.strength-fill { height: 100%; border-radius: 3px; width: 0%; transition: width 0.3s, background 0.3s; }
.strength-text { font-size: 10px; color: #334155; margin-top: 4px; }

.msg-box {
    border-radius: 10px; padding: 12px 16px; margin-top: 14px;
    display: flex; align-items: center; gap: 10px;
}
.msg-box.error   { background: rgba(239,68,68,0.08); border: 1px solid rgba(239,68,68,0.25); }
.msg-box.success { background: rgba(34,197,94,0.08);  border: 1px solid rgba(34,197,94,0.25); }
.msg-box.warning { background: rgba(245,158,11,0.08); border: 1px solid rgba(245,158,11,0.25); }
.msg-dot { width: 8px; height: 8px; border-radius: 50%; flex-shrink: 0; }
.msg-box.error   .msg-dot { background: #ef4444; }
.msg-box.success .msg-dot { background: #22c55e; }
.msg-box.warning .msg-dot { background: #f59e0b; }
.msg-box span { font-size: 13px; }
.msg-box.error   span { color: #fca5a5; }
.msg-box.success span { color: #86efac; }
.msg-box.warning span { color: #fcd34d; }

.back-link {
    margin-top: 20px; padding-top: 18px; border-top: 1px solid #0f1e35;
    text-align: center; font-size: 13px; color: #334155;
}
.back-link a { color: #6366f1; text-decoration: none; font-weight: 600; }
.back-link a:hover { color: #818cf8; text-decoration: underline; }
</style>
</head>
<body>
<div class="orb-right"></div>

<%
    // Handle form submissions
    String step      = request.getParameter("step");
    String msgType   = null;
    String msgText   = null;
    String verifiedUser = null;
    boolean resetDone = false;

    // --- STEP 1: Verify username ---
    if ("verify".equals(step)) {
        String uname = request.getParameter("username");
        if (uname == null || uname.trim().isEmpty()) {
            msgType = "error"; msgText = "Please enter your username.";
            step = null;
        } else {
            try {
                Connection con = DBConnection.getConnection();
                PreparedStatement ps = con.prepareStatement("SELECT id FROM users WHERE username = ?");
                ps.setString(1, uname.trim());
                ResultSet rs = ps.executeQuery();
                if (rs.next()) {
                    verifiedUser = uname.trim();
                    step = "verified";
                    msgType = "success"; msgText = "Username found. Now set your new password.";
                } else {
                    msgType = "error"; msgText = "Username not found. Please check and try again.";
                    step = null;
                }
                rs.close(); ps.close(); con.close();
            } catch (Exception e) {
                msgType = "error"; msgText = "Database error: " + e.getMessage();
                step = null;
            }
        }
    }

    // --- STEP 2: Reset password ---
    if ("reset".equals(step)) {
        String uname    = request.getParameter("hiddenUser");
        String newPass  = request.getParameter("newPassword");
        String confPass = request.getParameter("confirmPassword");

        if (uname == null || newPass == null || newPass.trim().isEmpty()) {
            msgType = "error"; msgText = "All fields are required.";
            verifiedUser = uname; step = "verified";
        } else if (newPass.length() < 6) {
            msgType = "error"; msgText = "Password must be at least 6 characters.";
            verifiedUser = uname; step = "verified";
        } else if (!newPass.equals(confPass)) {
            msgType = "error"; msgText = "Passwords do not match.";
            verifiedUser = uname; step = "verified";
        } else {
            try {
                Connection con = DBConnection.getConnection();
                PreparedStatement ps = con.prepareStatement("UPDATE users SET password = ? WHERE username = ?");
                ps.setString(1, newPass);
                ps.setString(2, uname);
                int rows = ps.executeUpdate();
                ps.close(); con.close();
                if (rows > 0) {
                    resetDone = true;
                    msgType = "success"; msgText = "Password reset successfully! You can now sign in.";
                } else {
                    msgType = "error"; msgText = "Update failed. Please try again.";
                    verifiedUser = uname; step = "verified";
                }
            } catch (Exception e) {
                msgType = "error"; msgText = "Database error: " + e.getMessage();
                verifiedUser = uname; step = "verified";
            }
        }
    }
%>

<div class="wrapper">

    <!-- LEFT PANEL -->
    <div class="left-panel">
        <div>
            <div class="logo-area">
                <svg class="logo-svg" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 120 140">
                    <defs>
                        <linearGradient id="sg" x1="0%" y1="0%" x2="100%" y2="100%">
                            <stop offset="0%" style="stop-color:#1e3a5f"/>
                            <stop offset="100%" style="stop-color:#0a1628"/>
                        </linearGradient>
                    </defs>
                    <path d="M60 4 L112 24 L112 72 Q112 108 60 132 Q8 108 8 72 L8 24 Z" fill="url(#sg)" stroke="#2d4f7a" stroke-width="1.5"/>
                    <path d="M8 57 L112 57 L112 66 L8 66 Z" fill="#f59e0b" opacity="0.95"/>
                    <path d="M60 16 L100 30 L100 70 Q100 98 60 116 Q20 98 20 70 L20 30 Z" fill="none" stroke="#1e3a5f" stroke-width="1.2" opacity="0.7"/>
                    <circle cx="60" cy="41" r="15" fill="none" stroke="#f59e0b" stroke-width="1.2" opacity="0.6"/>
                    <polygon points="60,29 63.1,38.1 72.6,38.1 65.2,43.9 68.3,53 60,47.2 51.7,53 54.8,43.9 47.4,38.1 56.9,38.1" fill="#f59e0b"/>
                    <text x="60" y="80" text-anchor="middle" font-family="Segoe UI,Arial,sans-serif" font-size="13" font-weight="800" fill="#ffffff" letter-spacing="3">CRMS</text>
                    <text x="60" y="95" text-anchor="middle" font-family="Segoe UI,Arial,sans-serif" font-size="5.5" fill="#475569" letter-spacing="1.5">CRIME RECORD SYSTEM</text>
                </svg>
                <div>
                    <div class="logo-title">Crime Record</div>
                    <div class="logo-subtitle">Management System</div>
                </div>
            </div>

            <div class="left-tagline">Reset Your<br><span>Account Password</span></div>
            <div class="left-desc">Follow these simple steps to securely reset your CRMS officer account password.</div>

            <ul class="step-list">
                <li><div class="step-num">1</div> Enter your registered username</li>
                <li><div class="step-num">2</div> System verifies your account exists</li>
                <li><div class="step-num">3</div> Enter and confirm your new password</li>
                <li><div class="step-num">4</div> Sign in with your new credentials</li>
            </ul>
        </div>
       
    </div>

    <!-- RIGHT PANEL -->
    <div class="right-panel">

        <div class="access-label">Password Recovery</div>
        <h2>Reset Password</h2>

        <% if (resetDone) { %>
            <p class="sub">Your password has been updated.</p>
            <div class="msg-box success">
                <div class="msg-dot"></div>
                <span>Password reset successfully! You can now sign in.</span>
            </div>
            <div class="back-link" style="margin-top:24px;">
                <a href="login.jsp" style="background:linear-gradient(135deg,#22c55e,#16a34a); color:#fff; padding:12px 28px; border-radius:10px; font-weight:700; font-size:14px; text-decoration:none; display:block; text-align:center;">Go to Sign In</a>
            </div>

        <% } else if ("verified".equals(step) && verifiedUser != null) { %>
            <!-- STEP 2: Set new password -->
            <p class="sub">Username verified. Set your new password below.</p>

            <% if (msgType != null) { %>
            <div class="msg-box <%= msgType %>">
                <div class="msg-dot"></div>
                <span><%= msgText %></span>
            </div>
            <% } %>

            <form action="forgotPassword.jsp" method="post" style="margin-top:20px;" onsubmit="return validateReset()">
                <input type="hidden" name="step" value="reset">
                <input type="hidden" name="hiddenUser" value="<%= verifiedUser %>">

                <div style="background:rgba(245,158,11,0.08); border:1px solid rgba(245,158,11,0.2); border-radius:8px; padding:10px 14px; margin-bottom:18px; font-size:13px; color:#fcd34d;">
                    Resetting password for: <strong><%= verifiedUser %></strong>
                </div>

                <div class="field-group">
                    <label>New Password</label>
                    <input type="password" name="newPassword" id="newPass" placeholder="Enter new password (min 6 chars)" required oninput="checkStrength(this.value)">
                    <div class="strength-bar"><div class="strength-fill" id="strengthFill"></div></div>
                    <div class="strength-text" id="strengthText">Enter a password</div>
                </div>

                <div class="field-group">
                    <label>Confirm New Password</label>
                    <input type="password" name="confirmPassword" id="confPass" placeholder="Re-enter new password" required>
                </div>

                <button type="submit" class="btn-main">Reset Password</button>
            </form>

        <% } else { %>
            <!-- STEP 1: Enter username -->
            <p class="sub">Enter your username to verify your account.</p>

            <% if (msgType != null) { %>
            <div class="msg-box <%= msgType %>">
                <div class="msg-dot"></div>
                <span><%= msgText %></span>
            </div>
            <% } %>

            <form action="forgotPassword.jsp" method="post" style="margin-top:20px;">
                <input type="hidden" name="step" value="verify">
                <div class="field-group">
                    <label>Username</label>
                    <input type="text" name="username" placeholder="Enter your username" required autofocus
                           value="<%= request.getParameter("username") != null ? request.getParameter("username") : "" %>">
                </div>
                <button type="submit" class="btn-main">Verify Username</button>
            </form>

        <% } %>

        <div class="back-link">
            Remembered your password? <a href="login.jsp">Sign In</a>
        </div>

    </div>
</div>

<script>
function checkStrength(val) {
    var fill = document.getElementById('strengthFill');
    var text = document.getElementById('strengthText');
    if (!fill) return;
    if (val.length === 0) {
        fill.style.width='0%'; fill.style.background='#1e293b';
        text.style.color='#334155'; text.textContent='Enter a password';
    } else if (val.length < 4) {
        fill.style.width='25%'; fill.style.background='#ef4444';
        text.style.color='#fca5a5'; text.textContent='Too short';
    } else if (val.length < 6) {
        fill.style.width='50%'; fill.style.background='#f59e0b';
        text.style.color='#fcd34d'; text.textContent='Weak';
    } else if (val.length < 10) {
        fill.style.width='75%'; fill.style.background='#6366f1';
        text.style.color='#a5b4fc'; text.textContent='Good';
    } else {
        fill.style.width='100%'; fill.style.background='#22c55e';
        text.style.color='#86efac'; text.textContent='Strong';
    }
}
function validateReset() {
    var p = document.getElementById('newPass').value;
    var c = document.getElementById('confPass').value;
    if (p !== c) { alert('Passwords do not match!'); return false; }
    if (p.length < 6) { alert('Password must be at least 6 characters!'); return false; }
    return true;
}
</script>
</body>
</html>
